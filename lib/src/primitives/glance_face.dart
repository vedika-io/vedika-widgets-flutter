/// glance_face.dart — the NATIVE WATCH SURFACE for Flutter.
///
/// A compact `GlanceFace` consuming the SAME [GlanceVM] view-model the web/Swift/
/// Kotlin watch surfaces render. Where [renderGlance] (primitives.dart) draws the
/// full themed card shell, this is the small-surface variant: NO card chrome, tight
/// padding, value sized to dominate, tuned for a watch face / home-screen widget /
/// `home_widget`-driven Android app-widget or a small wearable tile.
///
/// View-model contract is identical across platforms — only the surface differs.
/// (watchOS WidgetKit View = Watch.swift · Wear OS Tile composable = WearGlance.kt.)
library;

import 'package:flutter/widgets.dart';
import '../contracts/view_models.dart';
import '../theme/vedika_theme.dart';

const String _kFont = 'PlusJakartaSans';

/// Compact glance face for a watch / home-screen widget surface.
///
/// ```dart
/// GlanceFace(vm: glanceVm, roles: VedikaRoles.fromTheme(theme))
/// ```
class GlanceFace extends StatelessWidget {
  final GlanceVM vm;
  final VedikaRoles roles;

  /// When true (default), paints the themed background fill so the face is
  /// self-contained on a bare watch face / widget host. Set false to inherit the host bg.
  final bool filled;

  const GlanceFace({super.key, required this.vm, required this.roles, this.filled = true});

  @override
  Widget build(BuildContext context) {
    final t = roles;
    final bad = vm.tone == 'bad';
    final valueColor = bad ? t.danger : t.text;
    final subColor = bad ? t.danger : t.accent;

    TextStyle s(Color c, double size, {FontWeight w = FontWeight.w400, double? h}) =>
        TextStyle(color: c, fontSize: size, fontWeight: w, height: h, fontFamily: _kFont);

    final children = <Widget>[
      // top: glyph + uppercase title (+ stale tag), centered.
      Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
        if (vm.glyph != null && vm.glyph!.isNotEmpty)
          Padding(padding: const EdgeInsets.only(right: 4), child: Text(vm.glyph!, style: s(t.accent, 12))),
        Flexible(
          child: Text(vm.title.toUpperCase(), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: s(t.textFaint, 9, w: FontWeight.w700)),
        ),
        if (vm.stale)
          Padding(padding: const EdgeInsets.only(left: 4),
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              decoration: BoxDecoration(border: Border.all(color: t.border), borderRadius: BorderRadius.circular(3)),
              child: Text('stale', style: s(t.textFaint, 7, w: FontWeight.w700)))),
      ]),
      const SizedBox(height: 4),
      // big value — dominates the small surface.
      Text(vm.value, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: s(valueColor, 24, w: FontWeight.w800, h: 1.0)),
      if (vm.sub != null) ...[
        const SizedBox(height: 2),
        Text(vm.sub!, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: s(subColor, 11, w: FontWeight.w700)),
      ],
      if (vm.footnote != null) ...[
        const SizedBox(height: 3),
        Text(vm.footnote!, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: s(t.textMuted, 9.5, h: 1.2)),
      ],
    ];

    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: children),
    );

    if (!filled) return Center(child: body);

    return Container(
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(t.radius)),
      alignment: Alignment.center,
      child: body,
    );
  }
}
