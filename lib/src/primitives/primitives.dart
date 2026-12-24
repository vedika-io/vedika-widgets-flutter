/// primitives.dart — Flutter render primitives, the same set the web widgets draw.
/// Each takes a view-model + resolved roles and returns a themed widget.
///
/// Gond skin: every card shell carries a painted accent top-rule (3px gradient bar),
/// a soft elevation shadow, and a faint folk-art corner-dot flourish. The minimal
/// skin is a flat card with neither. The North-Indian chart is a real diamond (square frame +
/// both diagonals + inner diamond) with planets dropped into their house by glyph,
/// painted with CustomPainter (no SVG dep) using the SAME house→coord map as web.
library;

import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import '../contracts/view_models.dart';
import '../core/glyphs.dart';
import '../theme/vedika_theme.dart';

const String _kFont = 'PlusJakartaSans';

TextStyle _t(Color c, double size, {FontWeight w = FontWeight.w400, double? h}) =>
    TextStyle(color: c, fontSize: size, fontWeight: w, height: h, fontFamily: _kFont);

/// Card shell. The gond skin adds the accent top-rule, a deeper shadow and a faint corner flourish.
Widget _shell(VedikaRoles t, List<Widget> children) {
  final gond = t.skin != 'minimal';
  final content = Container(
    decoration: BoxDecoration(
      color: t.surface,
      border: Border.all(color: t.border),
      borderRadius: BorderRadius.circular(t.radius),
      // soft elevation shadow (mirrors web box-shadow 0 12px 30px -18px)
      boxShadow: [
        const BoxShadow(color: Color(0x0F141228), blurRadius: 2, offset: Offset(0, 1)),
        if (gond) const BoxShadow(color: Color(0x24281458), blurRadius: 30, spreadRadius: -18, offset: Offset(0, 12)),
      ],
    ),
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: children),
  );
  return ClipRRect(
    borderRadius: BorderRadius.circular(t.radius),
    child: Stack(children: [
      content,
      // faint folk-art corner-dot flourish (top-right radial wash)
      if (gond) Positioned(
        top: -22, right: -22,
        child: IgnorePointer(
          child: Container(
            width: 74, height: 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [t.accentSoft.withValues(alpha: 0.6), t.accentSoft.withValues(alpha: 0.0)]),
            ),
          ),
        ),
      ),
      // accent top-rule (3px gradient bar)
      if (gond) Positioned(
        top: 0, left: 0, right: 0,
        child: IgnorePointer(
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [t.accent.withValues(alpha: 0.9), t.accentSoft.withValues(alpha: 0.9)]),
            ),
          ),
        ),
      ),
    ]),
  );
}

List<Widget> _head(VedikaRoles t, String title, String? subtitle) => [
      Text(title, style: _t(t.text, 17, w: FontWeight.w800)),
      if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(subtitle, style: _t(t.textFaint, 12))),
      const SizedBox(height: 10),
    ];

Widget renderCard(CardVM vm, VedikaRoles t) {
  return _shell(t, [
    ..._head(t, vm.title, vm.subtitle),
    if (vm.badges.isNotEmpty)
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final b in vm.badges)
          Container(
            decoration: BoxDecoration(color: t.accentSoft, borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('${b.label}  ', style: _t(t.onAccentSoft, 10, w: FontWeight.w700)),
              Text(b.value, style: _t(t.onAccentSoft, 13, w: FontWeight.w700)),
            ]),
          ),
      ]),
    if (vm.body != null) Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(vm.body!, style: _t(t.text, 14, h: 1.5))),
    for (final s in vm.sections)
      Container(
        margin: const EdgeInsets.only(top: 9),
        padding: const EdgeInsets.only(top: 9),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: t.divider))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.label.toUpperCase(), style: _t(t.accent, 11, w: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(s.text, style: _t(t.textMuted, 13, h: 1.5)),
        ]),
      ),
  ]);
}

Widget renderList(ListVM vm, VedikaRoles t) {
  return _shell(t, [
    ..._head(t, vm.title, vm.subtitle),
    for (var i = 0; i < vm.items.length; i++)
      Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(border: i == vm.items.length - 1 ? null : Border(bottom: BorderSide(color: t.divider))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Flexible(child: Text(vm.items[i].label, style: _t(t.textMuted, 13))),
          Text(vm.items[i].value, style: _t(t.text, 13, w: FontWeight.w700)),
        ]),
      ),
  ]);
}

Widget renderTiming(TimingVM vm, VedikaRoles t) {
  return _shell(t, [
    ..._head(t, vm.title, vm.subtitle),
    for (final b in vm.bands)
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: b.active ? t.accentSoft : null,
          borderRadius: BorderRadius.circular(9),
          border: b.active ? null : Border(bottom: BorderSide(color: t.divider)),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            // quality glyph (auspicious vs not) leading the band label
            if (qualityGlyph(b.quality).isNotEmpty)
              Padding(padding: const EdgeInsets.only(right: 7),
                child: Text(qualityGlyph(b.quality), style: _t(t.accent, 12, w: FontWeight.w700))),
            Text(b.label, style: _t(b.active ? t.onAccentSoft : t.text, 13, w: FontWeight.w700)),
            if (b.active) Padding(padding: const EdgeInsets.only(left: 7),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                decoration: BoxDecoration(color: t.accent, borderRadius: BorderRadius.circular(5)),
                child: Text('NOW', style: _t(t.accentText, 8.5, w: FontWeight.w700)))),
          ]),
          Row(children: [
            Text(b.range, style: _t(t.textMuted, 11.5)),
            if (b.quality != null) Padding(padding: const EdgeInsets.only(left: 8), child: Text(b.quality!, style: _t(t.textFaint, 10, w: FontWeight.w700))),
          ]),
        ]),
      ),
  ]);
}

// grid cell — canonical (web .vw-cell): surface2 bg, value in the ACCENT role,
// label in textMuted, hint in textFaint.
Widget _cell(VedikaRoles t, String value, String label, {String? hint}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(10), border: Border.all(color: t.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text(value, style: _t(t.accent, 18, w: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label, style: _t(t.textMuted, 11, w: FontWeight.w700)),
        if (hint != null) Padding(padding: const EdgeInsets.only(top: 3), child: Text(hint, style: _t(t.textFaint, 10.5))),
      ]),
    );

Widget renderGrid(ListVM vm, VedikaRoles t) {
  return _shell(t, [
    ..._head(t, vm.title, vm.subtitle),
    Wrap(spacing: 8, runSpacing: 8, children: [
      for (final it in vm.items) _cell(t, it.value, it.label, hint: it.hint),
    ]),
  ]);
}

Widget renderCards(CardsVM vm, VedikaRoles t) {
  return _shell(t, [
    ..._head(t, vm.title, null),
    Wrap(spacing: 8, runSpacing: 8, children: [
      for (final card in vm.cards)
        // Canonical (web .vw-tarot / .vw-tarot.vw-rev): surface2 fill ALWAYS; a
        // reversed card only swaps its border to the DANGER role (not an accentSoft
        // flood). Position label = textFaint, name = text — unchanged by reversal.
        Container(
          width: 150,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: t.surface2,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: card.reversed ? t.danger : t.border),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            if (card.position != null) ...[
              Text(card.position!.toUpperCase(), style: _t(t.textFaint, 10, w: FontWeight.w700)),
              const SizedBox(height: 4),
            ],
            Text(card.name + (card.reversed ? ' (R)' : ''), style: _t(t.text, 14, w: FontWeight.w800)),
            if (card.meaning != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(card.meaning!, style: _t(t.textMuted, 12, h: 1.4))),
          ]),
        ),
    ]),
  ]);
}

// score — the compatibility/strength primitive (mirrors web renderScore + .vw-ring/
// .vw-factor CSS): a conic ring (accent arc filling `pct%` of the circle over a
// surface2 track) with the rounded score centered in an inner surface disc, an
// optional accent verdict label, then factor bars (surface2 track, accent fill,
// textMuted label) — the same view-model + theme render identically here and on web.
class _ScoreRingPainter extends CustomPainter {
  final double pct; // 0..100
  final VedikaRoles t;
  const _ScoreRingPainter(this.pct, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    // track: full surface2 ring (web: conic-gradient(... var(--vw-surface2) 0)).
    canvas.drawCircle(center, radius, Paint()..color = t.surface2..style = PaintingStyle.fill);
    // accent arc: pct% of the circle, swept clockwise from 12 o'clock (matches the
    // CSS conic-gradient which starts at the top and goes clockwise).
    final frac = (pct.clamp(0, 100)) / 100.0;
    if (frac > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2, // start at top (12 o'clock)
        2 * math.pi * frac, // clockwise sweep
        true,
        Paint()..color = t.accent..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(_ScoreRingPainter old) => old.pct != pct || old.t != t;
}

Widget renderScore(ScoreVM vm, VedikaRoles t) {
  final pct = vm.score.clamp(0, 100).toDouble();
  return _shell(t, [
    ..._head(t, vm.title, null),
    // 104px ring with a 78px inner disc holding the rounded score (web .vw-ring).
    Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 10),
        child: SizedBox(
          width: 104, height: 104,
          child: Stack(alignment: Alignment.center, children: [
            CustomPaint(size: const Size(104, 104), painter: _ScoreRingPainter(pct, t)),
            Container(
              width: 78, height: 78,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.surface, shape: BoxShape.circle),
              child: Text('${pct.round()}', style: _t(t.text, 26, w: FontWeight.w800)),
            ),
          ]),
        ),
      ),
    ),
    if (vm.label != null)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SizedBox(width: double.infinity, child: Text(vm.label!, textAlign: TextAlign.center, style: _t(t.accent, 14, w: FontWeight.w700))),
      ),
    // factor bars: label (88px, textMuted) + surface2 track with an accent fill.
    for (final f in vm.factors)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          SizedBox(width: 88, child: Text(f.label, style: _t(t.textMuted, 12))),
          const SizedBox(width: 9),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: Container(
                height: 7,
                color: t.surface2,
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: (f.score.clamp(0, 100) / 100.0),
                  child: Container(color: t.accent),
                ),
              ),
            ),
          ),
        ]),
      ),
  ]);
}

// North-Indian diamond chart — the recognizable Vedic form (was a plain cell grid).
// Same house→coordinate map as web (NI_HOUSE_XY, viewBox 0..200). Planet mark =
// planetGlyph(name) || 2-letter abbrev. Ascendant marked in house 1.
const Map<int, List<double>> niHouseXY = {
  1: [100, 50], 2: [50, 25], 3: [25, 50], 4: [50, 100], 5: [25, 150], 6: [50, 175],
  7: [100, 150], 8: [150, 175], 9: [175, 150], 10: [150, 100], 11: [175, 50], 12: [150, 25],
};
const Map<String, String> _planetAbbr = {
  'sun': 'Su', 'moon': 'Mo', 'mercury': 'Me', 'venus': 'Ve', 'mars': 'Ma', 'jupiter': 'Ju',
  'saturn': 'Sa', 'rahu': 'Ra', 'ketu': 'Ke', 'uranus': 'Ur', 'neptune': 'Ne', 'pluto': 'Pl',
  'ascendant': 'Asc', 'lagna': 'Asc',
};
String planetMark(String name) {
  final g = planetGlyph(name);
  if (g.isNotEmpty) return g;
  final lower = name.toLowerCase();
  return _planetAbbr[lower] ?? (name.length >= 2 ? name.substring(0, 2) : name);
}

class _NorthIndianChartPainter extends CustomPainter {
  final ChartVM vm;
  final VedikaRoles t;
  const _NorthIndianChartPainter(this.vm, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    // viewBox 0..200 → scale to the drawable square.
    final scale = size.width / 200.0;
    Offset p(double x, double y) => Offset(x * scale, y * scale);
    final line = Paint()
      ..color = t.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, 1.0 * scale);

    // frame
    canvas.drawRect(Rect.fromLTRB(p(1, 1).dx, p(1, 1).dy, p(199, 199).dx, p(199, 199).dy), line);
    // both diagonals
    canvas.drawLine(p(1, 1), p(199, 199), line);
    canvas.drawLine(p(199, 1), p(1, 199), line);
    // inner diamond (4 edge-midpoints)
    final diamond = Path()
      ..moveTo(p(100, 1).dx, p(100, 1).dy)
      ..lineTo(p(199, 100).dx, p(199, 100).dy)
      ..lineTo(p(100, 199).dx, p(100, 199).dy)
      ..lineTo(p(1, 100).dx, p(1, 100).dy)
      ..close();
    canvas.drawPath(diamond, line);

    // group planets by house
    final byHouse = <int, List<Planet>>{};
    for (final pl in vm.planets) {
      final h = pl.house;
      if (h != null && h >= 1 && h <= 12) (byHouse[h] ??= []).add(pl);
    }

    void drawText(String s, double cx, double cy, Color color, double fontSize, FontWeight weight) {
      final tp = TextPainter(
        text: TextSpan(text: s, style: TextStyle(color: color, fontSize: fontSize * scale, fontWeight: weight, fontFamily: _kFont)),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(cx * scale - tp.width / 2, cy * scale - tp.height / 2));
    }

    for (var h = 1; h <= 12; h++) {
      final xy = niHouseXY[h]!;
      final x = xy[0], y = xy[1];
      // ascendant house marker (house 1)
      if (h == 1) drawText('1', x, y - 14, t.textFaint, 8, FontWeight.w700);
      final marks = byHouse[h] ?? const [];
      for (var i = 0; i < marks.length; i++) {
        final cols = math.min(marks.length, 3);
        final dx = (i % cols - (cols - 1) / 2) * 14;
        final dy = (i ~/ cols) * 13.0;
        drawText(planetMark(marks[i].name), x + dx, y + dy, t.accent, 11, FontWeight.w700);
      }
    }
  }

  @override
  bool shouldRepaint(_NorthIndianChartPainter old) => old.vm != vm || old.t != t;
}

Widget renderChart(ChartVM vm, VedikaRoles t) {
  return _shell(t, [
    ..._head(t, vm.title, vm.subtitle),
    if (vm.ascendant != null)
      Padding(padding: const EdgeInsets.only(bottom: 9), child: Text('Ascendant: ${vm.ascendant}', style: _t(t.accent, 13, w: FontWeight.w700))),
    Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: AspectRatio(
          aspectRatio: 1,
          child: CustomPaint(
            painter: _NorthIndianChartPainter(vm, t),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  ]);
}

// glance — the watch/complication primitive: one datum, centered, big value,
// glyph+title top row, sub in accent, footnote muted. tone='bad' recolors the
// value + sub with the danger role (mirrors web .vw-glance / .vw-tone-bad).
Widget renderGlance(GlanceVM vm, VedikaRoles t) {
  final bad = vm.tone == 'bad';
  final valueColor = bad ? t.danger : t.text;
  final subColor = bad ? t.danger : t.accent;
  return _shell(t, [
    // top row: glyph + uppercase title (+ optional stale tag), centered.
    Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.max, children: [
      if (vm.glyph != null && vm.glyph!.isNotEmpty)
        Padding(padding: const EdgeInsets.only(right: 6), child: Text(vm.glyph!, style: _t(t.accent, 15))),
      Flexible(child: Text(vm.title.toUpperCase(), textAlign: TextAlign.center, style: _t(t.textFaint, 11, w: FontWeight.w700))),
      if (vm.stale)
        Padding(padding: const EdgeInsets.only(left: 6),
          child: Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(border: Border.all(color: t.border), borderRadius: BorderRadius.circular(4)),
            child: Text('stale', style: _t(t.textFaint, 8, w: FontWeight.w700)))),
    ]),
    const SizedBox(height: 8),
    // big value
    SizedBox(width: double.infinity, child: Text(vm.value, textAlign: TextAlign.center, style: _t(valueColor, 30, w: FontWeight.w800, h: 1.05))),
    // sub in accent (or danger when tone=bad)
    if (vm.sub != null) ...[
      const SizedBox(height: 4),
      SizedBox(width: double.infinity, child: Text(vm.sub!, textAlign: TextAlign.center, style: _t(subColor, 13, w: FontWeight.w700))),
    ],
    // footnote muted
    if (vm.footnote != null) ...[
      const SizedBox(height: 6),
      SizedBox(width: double.infinity, child: Text(vm.footnote!, textAlign: TextAlign.center, style: _t(t.textMuted, 11.5))),
    ],
  ]);
}

/// Dispatch a view-model to its primitive renderer.
Widget renderPrimitive(String primitive, Object vm, VedikaRoles t) {
  if (primitive == 'card' && vm is CardVM) return renderCard(vm, t);
  if (primitive == 'list' && vm is ListVM) return renderList(vm, t);
  if (primitive == 'timing' && vm is TimingVM) return renderTiming(vm, t);
  if (primitive == 'grid' && vm is ListVM) return renderGrid(vm, t);
  if (primitive == 'cards' && vm is CardsVM) return renderCards(vm, t);
  if (primitive == 'score' && vm is ScoreVM) return renderScore(vm, t);
  if (primitive == 'chart' && vm is ChartVM) return renderChart(vm, t);
  if (primitive == 'glance' && vm is GlanceVM) return renderGlance(vm, t);
  return _shell(t, [Text('Unsupported primitive: $primitive', style: _t(t.textFaint, 13))]);
}
