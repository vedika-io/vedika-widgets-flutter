/// Customer-native panels using the shared adapters, palette and host font assets.
library;

import 'dart:convert';
import 'package:flutter/material.dart';
import 'src/contracts/view_models.dart';
import 'src/data/data_provider.dart';
import 'src/theme/vedika_theme.dart';

String? _proxy(String mode, String? proxyUrl) {
  if (mode != 'prod') {
    if (proxyUrl != null) {
      throw ArgumentError('Sandbox uses its fixed keyless endpoint.');
    }
    return null;
  }
  final uri = Uri.tryParse(proxyUrl ?? '');
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      uri.host.toLowerCase() == 'api.vedika.io') {
    throw ArgumentError('Production requires your HTTPS backend.');
  }
  return proxyUrl;
}

/// Credentials are intentionally absent. Production calls go to your backend.
class CustomerDataProvider extends VedikaDataProvider {
  CustomerDataProvider(
      {super.mode = 'sandbox',
      String? proxyUrl,
      super.lang = 'en',
      super.client})
      : super(baseUrl: _proxy(mode, proxyUrl));

  @override
  Future<Map<String, dynamic>> fetch(
      String method, String sandboxPath, String prodPath,
      {Map<String, dynamic> params = const {}, String? lang}) async {
    try {
      return await super
          .fetch(method, sandboxPath, prodPath, params: params, lang: lang);
    } catch (_) {
      throw const FormatException('Unable to load. Please try again.');
    }
  }
}

/// Native Material controls. Patches preserve the entire customer theme map.
class CustomerThemePicker extends StatelessWidget {
  final Map<String, dynamic> theme;
  final ValueChanged<Map<String, dynamic>> onChanged;
  const CustomerThemePicker(
      {super.key, required this.theme, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final roles = VedikaRoles.fromTheme(theme);
    final dark = theme['mode'] == 'dark';
    final font = theme['fontFamily'] as String?;
    void patch(Map<String, dynamic> value) => onChanged({...theme, ...value});
    return Theme(
      data: Theme.of(context)
          .copyWith(brightness: dark ? Brightness.dark : Brightness.light),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: roles.surface,
            border: Border.all(color: roles.border),
            borderRadius: BorderRadius.circular(roles.radius)),
        child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Accent',
                  style: TextStyle(color: roles.text, fontFamily: font)),
              for (final seed in ['#d97706', '#6d3bf5', '#0d9488', '#e11d48'])
                Semantics(
                  label: 'accent $seed',
                  button: true,
                  selected: theme['seed'] == seed,
                  child: InkWell(
                      onTap: () => patch({'seed': seed}),
                      child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                              color: Color(int.parse('FF${seed.substring(1)}',
                                  radix: 16)),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: theme['seed'] == seed
                                      ? roles.text
                                      : roles.border,
                                  width: 2)))),
                ),
              SegmentedButton<String>(
                showSelectedIcon: false,
                style: ButtonStyle(
                  textStyle:
                      WidgetStatePropertyAll(TextStyle(fontFamily: font)),
                  foregroundColor: WidgetStatePropertyAll(roles.text),
                  backgroundColor: WidgetStateProperty.resolveWith((states) =>
                      states.contains(WidgetState.selected)
                          ? roles.accentSoft
                          : roles.surface2),
                ),
                segments: const [
                  ButtonSegment(value: 'light', label: Text('Light')),
                  ButtonSegment(value: 'dark', label: Text('Dark'))
                ],
                selected: {dark ? 'dark' : 'light'},
                onSelectionChanged: (value) => patch({'mode': value.first}),
              ),
            ]),
      ),
    );
  }
}

Map<String, Object?> _model(Object vm) => switch (vm) {
      CardVM() => vm.toJson(),
      ListVM() => vm.toJson(),
      TimingVM() => vm.toJson(),
      CardsVM() => vm.toJson(),
      ScoreVM() => vm.toJson(),
      ChartVM() => vm.toJson(),
      GlanceVM() => vm.toJson(),
      _ => throw const FormatException('Widget unavailable.'),
    };

/// Compact native readout of all shared view-model fields (charts use labeled rows).
/// There is no provider footer in any state, including loading and failures.
class CustomerWidget extends StatefulWidget {
  final String type;
  final Map<String, String> params;
  final Map<String, dynamic>? input;
  final Map<String, dynamic> theme;
  final CustomerDataProvider? provider;
  const CustomerWidget(
      {super.key,
      required this.type,
      this.params = const {},
      this.input,
      this.theme = const {},
      this.provider});
  @override
  State<CustomerWidget> createState() => _CustomerWidgetState();
}

class _CustomerWidgetState extends State<CustomerWidget> {
  CustomerDataProvider? _owned;
  late Future<Map<String, Object?>> _future;
  String _signature(CustomerWidget widget) =>
      jsonEncode([widget.type, widget.params, widget.input]);
  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didUpdateWidget(CustomerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_signature(oldWidget) != _signature(widget) ||
        oldWidget.provider != widget.provider) {
      _future = _load();
    }
  }

  @override
  void dispose() {
    _owned?.close();
    super.dispose();
  }

  Future<Map<String, Object?>> _load() async {
    final spec = widgets[widget.type];
    final missing =
        spec == null ? <String>[] : missingInput(spec, widget.input);
    if (missing.isNotEmpty) {
      throw FormatException('Needs input: ${missing.join(', ')}');
    }
    if (spec?.adapt == null) {
      throw const FormatException('Widget unavailable.');
    }
    final provider = widget.provider ?? (_owned ??= CustomerDataProvider());
    final raw = await provider.fetch(
        spec!.endpoint.method,
        resolvePath(spec.endpoint.sandboxPath, widget.params),
        resolvePath(spec.endpoint.prodPath, widget.params),
        params: requestInput(spec, widget.input));
    return _model(spec.adapt!(raw));
  }

  @override
  Widget build(BuildContext context) {
    final roles = VedikaRoles.fromTheme(widget.theme);
    final font = widget.theme['fontFamily'] as String? ??
        DefaultTextStyle.of(context).style.fontFamily;
    Widget text(String value, {bool title = false, Color? color}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Text(
              value
                  .replaceAll(RegExp(r'\bvedika\b', caseSensitive: false), '')
                  .trim(),
              style: TextStyle(
                  color: color ?? roles.text,
                  fontFamily: font,
                  fontSize: title ? 18 : 14,
                  fontWeight: title ? FontWeight.w700 : FontWeight.w400)),
        );
    List<Widget> rows(Map<String, Object?> data) {
      final result = <Widget>[];
      for (final entry in data.entries) {
        final value = entry.value;
        if (entry.key == 'tone') {
          continue;
        }
        if (['stale', 'active', 'reversed'].contains(entry.key)) {
          if (value == true) {
            result.add(text({
              'stale': 'Out of date',
              'active': 'Current period',
              'reversed': 'Reversed'
            }[entry.key]!));
          }
          continue;
        }
        if (value == null || value == false) {
          continue;
        }
        if (value is List) {
          for (final item in value) {
            if (item is Map<String, Object?>) {
              result.addAll(rows(item));
            }
          }
        } else {
          final plain = [
            'title',
            'subtitle',
            'body',
            'text',
            'hint',
            'meaning',
            'sub',
            'footnote',
            'glyph',
            'value',
            'label',
            'name'
          ].contains(entry.key);
          result.add(text(plain ? '$value' : '${entry.key}: $value',
              title: entry.key == 'title',
              color: entry.key == 'value'
                  ? (data['tone'] == 'bad'
                      ? roles.danger
                      : data['tone'] == 'good'
                          ? roles.accent
                          : null)
                  : null));
        }
      }
      return result;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: roles.surface,
          border: Border.all(color: roles.border),
          borderRadius: BorderRadius.circular(roles.radius)),
      child: FutureBuilder<Map<String, Object?>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return text('Loading…');
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            final message = error is FormatException &&
                    error.message.startsWith('Needs input:')
                ? error.message
                : 'Unable to load. Please try again.';
            return text(message, color: roles.danger);
          }
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: rows(snapshot.data!));
        },
      ),
    );
  }
}
