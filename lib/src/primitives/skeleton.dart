/// skeleton.dart — shape-matched shimmer loading placeholder (mirrors web .vw-skel).
///
/// Replaces a plain "Loading…" with placeholders that match the widget's primitive
/// shape (the derived "skeleton role"), so the loading state has the same silhouette
/// as the loaded card. An animated sheen sweeps across each bar; reduced-motion
/// (MediaQuery.disableAnimations) freezes the animation but keeps the static shapes.
library;

import 'package:flutter/widgets.dart';
import '../theme/vedika_theme.dart';

/// The skeleton "role" derived from a primitive — how many bars and what shape the
/// loading placeholder should take so it matches the eventual content silhouette.
class SkeletonRole {
  /// relative widths (0..1) of each shimmer row, top → bottom.
  final List<double> rows;

  /// when true, lay rows out as a grid of cells (numerology/chart-ish) instead of stacked bars.
  final bool grid;
  const SkeletonRole(this.rows, {this.grid = false});
}

/// Derive the skeleton role for a primitive (shape match for the loading state).
SkeletonRole deriveSkeletonRole(String primitive) {
  switch (primitive) {
    case 'card':
      return const SkeletonRole([0.52, 0.88, 0.76, 0.64, 0.52]);
    case 'list':
      return const SkeletonRole([0.52, 0.9, 0.82, 0.74, 0.66, 0.58]);
    case 'timing':
      return const SkeletonRole([0.52, 0.95, 0.95, 0.95, 0.95]);
    case 'grid':
      return const SkeletonRole([0.52, 1, 1, 1, 1, 1, 1], grid: true);
    case 'cards':
      return const SkeletonRole([0.52, 1, 1, 1], grid: true);
    case 'chart':
      return const SkeletonRole([0.52, 0.88], grid: false);
    case 'score':
      return const SkeletonRole([0.52, 0.7, 0.7, 0.7]);
    case 'glance':
      return const SkeletonRole([0.4, 0.6, 0.4]);
    default:
      return const SkeletonRole([0.52, 0.88, 0.76, 0.64]);
  }
}

class VedikaSkeleton extends StatefulWidget {
  final VedikaRoles roles;
  final String primitive;
  const VedikaSkeleton({super.key, required this.roles, required this.primitive});

  @override
  State<VedikaSkeleton> createState() => _VedikaSkeletonState();
}

class _VedikaSkeletonState extends State<VedikaSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.roles;
    final role = deriveSkeletonRole(widget.primitive);
    // respect reduced-motion: freeze the sheen (static shapes still shown).
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    Widget bar(double widthFactor, {double height = 13, double topMargin = 11}) => Padding(
          padding: EdgeInsets.only(top: topMargin),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: widthFactor.clamp(0.0, 1.0),
            child: _Shimmer(controller: _ctrl, color: t.skeleton, reduceMotion: reduceMotion, height: height),
          ),
        );

    Widget cells() => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 1; i < role.rows.length; i++)
              SizedBox(
                width: 96,
                child: _Shimmer(controller: _ctrl, color: t.skeleton, reduceMotion: reduceMotion, height: 48),
              ),
          ],
        );

    final children = <Widget>[
      // title bar (matches the head)
      bar(role.rows.isNotEmpty ? role.rows.first : 0.52, height: 18, topMargin: 2),
      const SizedBox(height: 8),
      if (role.grid) cells()
      else
        for (var i = 1; i < role.rows.length; i++) bar(role.rows[i]),
    ];

    return Semantics(
      label: 'Loading',
      child: Container(
        decoration: BoxDecoration(
          color: t.surface,
          border: Border.all(color: t.border),
          borderRadius: BorderRadius.circular(t.radius),
          boxShadow: const [
            BoxShadow(color: Color(0x0F141228), blurRadius: 2, offset: Offset(0, 1)),
            BoxShadow(color: Color(0x24281458), blurRadius: 30, spreadRadius: -18, offset: Offset(0, 12)),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

/// A single shimmer placeholder bar with an animated sweeping sheen.
class _Shimmer extends StatelessWidget {
  final AnimationController controller;
  final Color color;
  final bool reduceMotion;
  final double height;
  const _Shimmer({required this.controller, required this.color, required this.reduceMotion, required this.height});

  @override
  Widget build(BuildContext context) {
    final base = ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(height: height, color: color),
    );
    if (reduceMotion) return base;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        // sheen sweeps left → right, mirroring the web @keyframes vw-sheen.
        final dx = -1.0 + 2.0 * controller.value;
        return ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(children: [
            Container(height: height, color: color),
            Positioned.fill(
              child: FractionalTranslation(
                translation: Offset(dx, 0),
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0x00FFFFFF), Color(0x73FFFFFF), Color(0x00FFFFFF)],
                    ),
                  ),
                ),
              ),
            ),
          ]),
        );
      },
    );
  }
}
