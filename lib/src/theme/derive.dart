/// derive.dart — turns a theme.json into the colour of every role.
///
/// No Flutter import, so it runs under `dart test`. It is a byte-for-byte port of
/// the JS theming engine: the same theme.json produces the SAME 40 role hex values
/// here as in the web widgets.
/// This is what makes "one theme.json, identical everywhere" true for Flutter, and
/// powers end-user live recolor on device with a WCAG auto-contrast guard.
library;

import 'dart:math' as math;

double _clamp(double n, double lo, double hi) => n < lo ? lo : (n > hi ? hi : n);

List<int> hexToRgb(String hex) {
  var h = hex.trim().replaceAll('#', '');
  if (h.length == 3) h = h.split('').map((c) => '$c$c').join();
  final n = int.parse(h, radix: 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
}

String rgbToHex(List<num> rgb) {
  String h(num v) => _clamp(v.roundToDouble(), 0, 255).toInt().toRadixString(16).padLeft(2, '0');
  return '#${h(rgb[0])}${h(rgb[1])}${h(rgb[2])}';
}

double luminance(String hex) {
  final rgb = hexToRgb(hex);
  double lin(int c) {
    final cc = c / 255;
    return cc <= 0.03928 ? cc / 12.92 : math.pow((cc + 0.055) / 1.055, 2.4).toDouble();
  }
  return 0.2126 * lin(rgb[0]) + 0.7152 * lin(rgb[1]) + 0.0722 * lin(rgb[2]);
}

double contrast(String a, String b) {
  final la = luminance(a), lb = luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

// JS `%` is truncated-remainder (sign of dividend) — Dart `.remainder()` matches it; Dart `%` does NOT.
List<double> _rgbToHsl(List<int> rgb) {
  final r = rgb[0] / 255, g = rgb[1] / 255, b = rgb[2] / 255;
  final maxv = math.max(r, math.max(g, b)), minv = math.min(r, math.min(g, b));
  final d = maxv - minv;
  final l = (maxv + minv) / 2;
  final s = d == 0 ? 0.0 : d / (1 - (2 * l - 1).abs());
  double h = 0;
  if (d != 0) {
    if (maxv == r) {
      h = ((g - b) / d).remainder(6).toDouble();
    } else if (maxv == g) {
      h = (b - r) / d + 2;
    } else {
      h = (r - g) / d + 4;
    }
    h *= 60;
    if (h < 0) h += 360;
  }
  return [h, s, l];
}

String _hslToHex(double h, double s, double l) {
  final c = (1 - (2 * l - 1).abs()) * s;
  final x = c * (1 - (((h / 60).remainder(2)) - 1).abs());
  final m = l - c / 2;
  double r = 0, g = 0, b = 0;
  if (h < 60) { r = c; g = x; b = 0; }
  else if (h < 120) { r = x; g = c; b = 0; }
  else if (h < 180) { r = 0; g = c; b = x; }
  else if (h < 240) { r = 0; g = x; b = c; }
  else if (h < 300) { r = x; g = 0; b = c; }
  else { r = c; g = 0; b = x; }
  return rgbToHex([(r + m) * 255, (g + m) * 255, (b + m) * 255]);
}

String withLightness(String hex, double l) {
  final hsl = _rgbToHsl(hexToRgb(hex));
  return _hslToHex(hsl[0], hsl[1], _clamp(l, 0, 1));
}

String mix(String a, String b, double t) {
  final A = hexToRgb(a), B = hexToRgb(b);
  return rgbToHex([A[0] + (B[0] - A[0]) * t, A[1] + (B[1] - A[1]) * t, A[2] + (B[2] - A[2]) * t]);
}

/// Auto-contrast guard: keep `desired` if it passes AA on `bg`, else nudge its
/// lightness until it does; fall back to black/white. Mirrors legibleOn() in JS.
String legibleOn(String bg, String? desired, [double target = 4.5]) {
  if (desired != null && contrast(desired, bg) >= target) return desired;
  if (desired != null) {
    final bgL = luminance(bg);
    final hsl = _rgbToHsl(hexToRgb(desired));
    for (var step = 0; step <= 20; step++) {
      final dir = bgL > 0.4 ? -1 : 1;
      final cand = _hslToHex(hsl[0], hsl[1], _clamp(hsl[2] + dir * step * 0.05, 0.02, 0.98));
      if (contrast(cand, bg) >= target) return cand;
    }
  }
  return contrast('#ffffff', bg) >= contrast('#111111', bg) ? '#ffffff' : '#111111';
}

/// derive(theme) -> the full role set (hex strings), identical to the JS engine.
/// `seed2`, a second accent, feeds only the `info` and `chart` roles: no widget here
/// draws those, they are for your own views.
Map<String, dynamic> derive(Map<String, dynamic> input) {
  final seed = (input['seed'] as String?) ?? '#7c5cf0';
  final seed2 = (input['seed2'] as String?) ?? seed;
  final mode = input['mode'] == 'dark' ? 'dark' : 'light';
  final neutralHue = (input['neutral'] as String?) ?? seed;
  final dark = mode == 'dark';

  final bg = dark ? withLightness(mix('#0c0a14', neutralHue, 0.10), 0.07) : withLightness(mix('#ffffff', neutralHue, 0.04), 0.985);
  final surface = dark ? withLightness(mix('#13111d', neutralHue, 0.12), 0.12) : withLightness(mix('#ffffff', neutralHue, 0.06), 0.965);
  final surface2 = dark ? withLightness(mix('#1b1828', neutralHue, 0.14), 0.17) : withLightness(mix('#ffffff', neutralHue, 0.10), 0.93);
  final border = dark ? withLightness(neutralHue, 0.30) : withLightness(neutralHue, 0.86);
  final divider = dark ? withLightness(neutralHue, 0.22) : withLightness(neutralHue, 0.91);

  final text = legibleOn(surface, dark ? '#f4f2fb' : '#1a1830', 7);
  final textMuted = legibleOn(surface, dark ? '#b9b4cf' : '#6b6880', 4.5);
  final textFaint = legibleOn(surface, dark ? '#857f9e' : '#9a97b0', 3);

  final accent = seed;
  final accentText = legibleOn(accent, '#ffffff', 4.5);
  final accentSoft = dark ? withLightness(accent, 0.20) : withLightness(accent, 0.92);
  final onAccentSoft = legibleOn(accentSoft, accent, 4.5);
  final accentBorder = withLightness(accent, dark ? 0.40 : 0.70);

  Map<String, String> sem(String base) {
    final fill = base;
    final soft = dark ? withLightness(base, 0.18) : withLightness(base, 0.93);
    return {
      'fill': fill,
      'on': legibleOn(fill, '#ffffff', 4.5),
      'soft': soft,
      'onSoft': legibleOn(soft, withLightness(base, dark ? 0.7 : 0.35), 4.5),
    };
  }

  final good = sem('#2e9e5b'), warn = sem('#c98a1e'), bad = sem('#c0413b'), info = sem(seed2);
  final series = [accent, seed2, '#2e9e5b', '#c98a1e', '#c0413b', '#3a8dde', '#9b59b6', '#16a085']
      .map((c) => legibleOn(surface, c, 3))
      .toList();

  final roles = <String, dynamic>{
    'bg': bg, 'surface': surface, 'surface2': surface2, 'border': border, 'divider': divider,
    'overlay': dark ? 'rgba(0,0,0,.55)' : 'rgba(20,18,40,.45)',
    'text': text, 'textMuted': textMuted, 'textFaint': textFaint, 'textInverse': legibleOn(text, bg, 4.5),
    'accent': accent, 'accentText': accentText, 'accentSoft': accentSoft, 'onAccentSoft': onAccentSoft, 'accentBorder': accentBorder,
    'link': legibleOn(surface, accent, 4.5), 'focusRing': withLightness(accent, dark ? 0.55 : 0.55),
    'success': good['fill'], 'onSuccess': good['on'], 'successSoft': good['soft'], 'onSuccessSoft': good['onSoft'],
    'warning': warn['fill'], 'onWarning': warn['on'], 'warningSoft': warn['soft'], 'onWarningSoft': warn['onSoft'],
    'danger': bad['fill'], 'onDanger': bad['on'], 'dangerSoft': bad['soft'], 'onDangerSoft': bad['onSoft'],
    'info': info['fill'], 'onInfo': info['on'], 'infoSoft': info['soft'], 'onInfoSoft': info['onSoft'],
    'skeleton': dark ? withLightness(neutralHue, 0.18) : withLightness(neutralHue, 0.90),
    'chart': series,
    'radius': input['radius'] ?? 14,
    'density': input['density'] ?? 'comfortable',
    'skin': input['skin'] ?? 'gond',
  };
  if (input['overrides'] is Map) {
    (input['overrides'] as Map).forEach((k, v) => roles[k as String] = v);
  }
  return {'mode': mode, 'seed': seed, 'roles': roles};
}
