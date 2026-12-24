/// vedika_widget.dart — the embeddable Flutter widget.
///
/// Mirrors the web <vedika-widget> pipeline exactly:
///   theme.json -> derive() -> roles ;  endpoint -> provider -> raw -> adapt() -> view-model -> primitive
///
/// Usage:
///   VedikaWidget(type: 'daily-horoscope', params: {'sign': 'aries'}, theme: {'seed': '#d97706'})
///   VedikaWidget(type: 'panchang')
///   VedikaWidget(type: 'numerology', input: {'birthDate': '1990-05-15'})
///
/// [params] fills the endpoint path (`{sign}`: one of the twelve signs, trimmed and
/// lower-cased, else 'aries'); [input] is the request input (the JSON body for POST
/// widgets, query parameters for GET widgets) and may hold nested maps.
/// A widget whose required input is missing shows "<Title> needs input: …" and sends
/// no request. Birth details (birth-chart, and male/female for compatibility) need a
/// datetime, latitude and longitude, plus a timezone unless the datetime carries its
/// own offset ('1990-05-15T10:30:00+05:30'). Panchang, choghadiya and rahu-kaal given
/// coordinates but no datetime send the current instant (see [requestInput]).
/// To keep the API key off the device, pass a provider whose `baseUrl` is your own
/// proxy; a provider only accepts an API key with an https `baseUrl`.
library;

import 'package:flutter/widgets.dart';
import 'contracts/view_models.dart';
import 'data/data_provider.dart';
import 'theme/vedika_theme.dart';
import 'primitives/primitives.dart';
import 'primitives/skeleton.dart';

class VedikaWidget extends StatefulWidget {
  final String type;

  /// Path parameters, e.g. {'sign': 'leo'} for daily-horoscope (default 'aries'; see
  /// [pathParam]).
  final Map<String, String> params;

  /// Request input: the JSON body for POST widgets, query parameters for GET widgets.
  final Map<String, dynamic>? input;
  final Map<String, dynamic> theme;
  final VedikaDataProvider? provider;
  const VedikaWidget({super.key, required this.type, this.params = const {}, this.input, this.theme = const {}, this.provider});

  @override
  State<VedikaWidget> createState() => _VedikaWidgetState();
}

bool _deepEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final k in a.keys) {
      if (!b.containsKey(k) || !_deepEquals(a[k], b[k])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_deepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}

class _VedikaWidgetState extends State<VedikaWidget> {
  Object? _vm;
  String? _error; // failure: rendered in the danger role
  String? _notice; // not a failure (e.g. missing input): rendered in the faint role
  bool _loading = true;
  int _seq = 0; // only the newest request may write its result
  VedikaDataProvider? _ownProvider;

  VedikaDataProvider get _provider => widget.provider ?? (_ownProvider ??= VedikaDataProvider());

  @override
  void initState() {
    super.initState();
    _start();
  }

  /// What decides which request a provider sends: mode, key, language and base URL.
  /// No provider means the default (keyless sandbox) one.
  static (String, String?, String, String) _config(VedikaDataProvider? p) =>
      p == null ? ('sandbox', null, 'en', VedikaDataProvider.defaultBaseUrl) : (p.mode, p.apiKey, p.lang, p.baseUrl);

  @override
  void didUpdateWidget(VedikaWidget old) {
    super.didUpdateWidget(old);
    // Like the web element (which re-renders when env, apikey, lang or base-url
    // changes), a provider with a different configuration refetches. A new provider
    // instance with the same configuration does not: a provider built inline in a
    // parent's build() would otherwise refetch on every rebuild. (React Native
    // refetches on neither.)
    var restart = old.type != widget.type ||
        !_deepEquals(old.params, widget.params) ||
        !_deepEquals(old.input, widget.input) ||
        _config(old.provider) != _config(widget.provider);
    if (widget.provider != null && _ownProvider != null) {
      // The caller supplies a provider now; closing the default one aborts its request.
      _ownProvider!.close();
      _ownProvider = null;
      restart = true;
    }
    if (restart) _start();
  }

  @override
  void dispose() {
    _seq++; // drop any in-flight result
    // Closing the default provider cancels its request. A caller-supplied provider is
    // left open (it may be shared); its in-flight result is dropped.
    _ownProvider?.close();
    super.dispose();
  }

  String _resolve(String p) => resolvePath(p, widget.params);

  /// Sets the synchronous state directly: it runs from initState/didUpdateWidget, and
  /// the framework always builds right after those.
  void _start() {
    final seq = ++_seq;
    _vm = null;
    _error = null;
    _notice = null;
    _loading = false;
    final spec = widgets[widget.type];
    if (spec == null) {
      _error = 'Unknown widget "${widget.type}"';
      return;
    }
    if (spec.adapt == null) {
      _notice = '${spec.title}: contract defined, adapter pending';
      return;
    }
    final input = widget.input;
    final missing = missingInput(spec, input);
    if (missing.isNotEmpty) {
      _notice = '${spec.title} needs input: ${missing.join(', ')}';
      return;
    }
    _loading = true;
    _fetch(seq, spec, requestInput(spec, input));
  }

  Future<void> _fetch(int seq, WidgetSpec spec, Map<String, dynamic> input) async {
    Object? vm;
    String? error;
    try {
      final raw = await _provider.fetch(
        spec.endpoint.method,
        _resolve(spec.endpoint.sandboxPath),
        _resolve(spec.endpoint.prodPath),
        params: input,
      );
      if (!mounted || seq != _seq) return;
      vm = spec.adapt!(raw);
    } catch (e) {
      error = _errorText(e);
    }
    if (!mounted || seq != _seq) return;
    setState(() {
      _vm = vm;
      _error = error;
      _loading = false;
    });
  }

  /// The error's message, as web shows `e.message`. The provider's own errors name only
  /// the method, path and status or cause, never the request URL (GET input rides in
  /// its query) or the response body.
  static String _errorText(Object e) {
    final text = e is FormatException ? e.message : e.toString();
    return text.isEmpty ? 'Failed to load' : text;
  }

  Widget _stateBox(VedikaRoles t, String msg, {bool isErr = false}) => Container(
        decoration: BoxDecoration(color: t.surface, border: Border.all(color: t.border), borderRadius: BorderRadius.circular(t.radius)),
        padding: const EdgeInsets.all(22),
        alignment: Alignment.center,
        child: Text(msg, textAlign: TextAlign.center, style: TextStyle(color: isErr ? t.danger : t.textFaint, fontSize: 13, fontFamily: 'PlusJakartaSans')),
      );

  @override
  Widget build(BuildContext context) {
    final t = VedikaRoles.fromTheme(widget.theme);
    final spec = widgets[widget.type];
    if (_error != null) return _stateBox(t, _error!, isErr: true);
    if (_notice != null) return _stateBox(t, _notice!);
    if (_loading || _vm == null) {
      // shape-matched shimmer skeleton (replaces plain "Loading…").
      return VedikaSkeleton(roles: t, primitive: spec?.primitive ?? 'card');
    }
    return renderPrimitive(spec!.primitive, _vm!, t);
  }
}
