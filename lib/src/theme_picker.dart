/// theme_picker.dart — VedikaThemePicker: the end-user live-recolor control (Flutter).
///
/// The headline requirement: let a customer's END-USERS recolor the widgets live,
/// always legibly. This is the native port of the web `<vedika-theme-picker>`:
/// a row of preset accent swatches + a light/dark mode toggle + a gond/minimal skin
/// toggle. On any change it emits a tiny theme map `{seed, mode, skin}` via
/// [onChanged], and the host hands that straight to its `VedikaWidget(theme: …)`
/// instances. Because the widgets run every pick through derive(), each pick is
/// WCAG-clamped automatically — every recolor stays legible.
///
/// Usage:
///   VedikaThemePicker(
///     theme: theme,                       // current {seed, mode, skin}
///     onChanged: (t) => setState(() => theme = t),
///   )
library;

import 'package:flutter/material.dart';

/// Default accent presets — identical set + order to the web picker
/// (`<vedika-theme-picker>`).
const List<String> kVedikaPresetAccents = <String>[
  '#d97706', '#6d3bf5', '#0d9488', '#e11d48', '#2563eb', '#c026d3', '#0891b2', '#111111',
];

/// Available skins, as in the web picker.
const List<String> kVedikaSkins = <String>['gond', 'minimal'];

Color _c(String hex) {
  final h = hex.replaceAll('#', '');
  return Color(int.parse('FF$h', radix: 16));
}

/// A self-contained recolor control. It owns no theme state itself: it reads the
/// current [theme] map and reports every pick through [onChanged] with a fresh
/// `{seed, mode, skin}` map (any unrelated keys on the incoming theme are preserved).
class VedikaThemePicker extends StatelessWidget {
  /// Current theme map. Recognised keys: `seed` (#hex), `mode` (light|dark),
  /// `skin` (gond|minimal). Other keys are passed through untouched.
  final Map<String, dynamic> theme;

  /// Called with the next theme map on any swatch / mode / skin change.
  final ValueChanged<Map<String, dynamic>> onChanged;

  /// Accent swatches to offer. Defaults to [kVedikaPresetAccents].
  final List<String> presets;

  const VedikaThemePicker({
    super.key,
    required this.theme,
    required this.onChanged,
    this.presets = kVedikaPresetAccents,
  });

  String get _seed => (theme['seed'] as String?) ?? '#d97706';
  String get _mode => theme['mode'] == 'dark' ? 'dark' : 'light';
  String get _skin {
    final s = theme['skin'] as String?;
    return kVedikaSkins.contains(s) ? s! : 'gond';
  }

  void _emit(Map<String, dynamic> patch) {
    onChanged(<String, dynamic>{...theme, ...patch});
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFECE9F5)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Wrap(
        spacing: 18,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _group('Accent', _swatches()),
          _group('Mode', _modeToggle()),
          _group('Skin', _skinToggle()),
        ],
      ),
    );
  }

  Widget _group(String label, Widget control) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: Color(0xFF928DA6),
            ),
          ),
        ),
        control,
      ],
    );
  }

  Widget _swatches() {
    final current = _seed.toLowerCase();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final hex in presets)
          Semantics(
            label: 'accent $hex',
            button: true,
            selected: hex.toLowerCase() == current,
            child: GestureDetector(
              onTap: () => _emit({'seed': hex}),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: _c(hex),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: hex.toLowerCase() == current ? const Color(0xFF15131F) : const Color(0xFFE0DCEC),
                      spreadRadius: hex.toLowerCase() == current ? 2 : 1,
                      blurRadius: 0,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _modeToggle() {
    return SegmentedButton<String>(
      showSelectedIcon: false,
      style: _segStyle,
      segments: const [
        ButtonSegment(value: 'light', label: Text('light')),
        ButtonSegment(value: 'dark', label: Text('dark')),
      ],
      selected: {_mode},
      onSelectionChanged: (s) => _emit({'mode': s.first}),
    );
  }

  Widget _skinToggle() {
    return SegmentedButton<String>(
      showSelectedIcon: false,
      style: _segStyle,
      segments: const [
        ButtonSegment(value: 'gond', label: Text('gond')),
        ButtonSegment(value: 'minimal', label: Text('minimal')),
      ],
      selected: {_skin},
      onSelectionChanged: (s) => _emit({'skin': s.first}),
    );
  }

  static final ButtonStyle _segStyle = ButtonStyle(
    visualDensity: VisualDensity.compact,
    textStyle: WidgetStateProperty.all(
      const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? const Color(0xFF4A23B8) : const Color(0xFF5D5870),
    ),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? Colors.white : const Color(0xFFF2F0FA),
    ),
    side: WidgetStateProperty.all(const BorderSide(color: Color(0xFFECE9F5))),
  );
}
