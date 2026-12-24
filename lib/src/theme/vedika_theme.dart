/// vedika_theme.dart — turns a theme.json into Flutter Colors via the shared derive().
/// Same roles as web/native; end-user recolor = pass a new theme map and rebuild.
library;

import 'package:flutter/widgets.dart';
import 'derive.dart';
export '../../customer_kit.dart';

Color _c(String hex) {
  final h = hex.replaceAll('#', '');
  return Color(int.parse('FF$h', radix: 16));
}

class VedikaRoles {
  final Color bg, surface, surface2, border, divider, text, textMuted, textFaint, accent, accentText, accentSoft, onAccentSoft, danger, skeleton;
  final double radius;

  /// Card skin: `gond` (decorated) or `minimal` (flat).
  final String skin;
  const VedikaRoles({
    required this.bg, required this.surface, required this.surface2, required this.border, required this.divider,
    required this.text, required this.textMuted, required this.textFaint, required this.accent, required this.accentText,
    required this.accentSoft, required this.onAccentSoft, required this.danger, required this.skeleton, required this.radius,
    required this.skin,
  });

  factory VedikaRoles.fromTheme(Map<String, dynamic> theme) {
    final r = derive(theme)['roles'] as Map<String, dynamic>;
    Color g(String k) => _c(r[k] as String);
    // skeleton role is emitted by derive(); fall back to surface2 if absent.
    final skeletonHex = (r['skeleton'] is String) ? r['skeleton'] as String : (r['surface2'] as String);
    return VedikaRoles(
      bg: g('bg'), surface: g('surface'), surface2: g('surface2'), border: g('border'), divider: g('divider'),
      text: g('text'), textMuted: g('textMuted'), textFaint: g('textFaint'), accent: g('accent'), accentText: g('accentText'),
      accentSoft: g('accentSoft'), onAccentSoft: g('onAccentSoft'), danger: g('danger'), skeleton: _c(skeletonHex),
      radius: (r['radius'] is num) ? (r['radius'] as num).toDouble() : 16.0,
      skin: r['skin'] == 'minimal' ? 'minimal' : 'gond',
    );
  }
}
