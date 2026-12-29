import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A page of the shop on a small telephone, made of the pictures of its own sections in their own order. A section that is
/// moved travels to its new place, and one that is hidden is not on it.
class PlatformShopInSmall extends StatelessWidget {
  const PlatformShopInSmall(
      {super.key, required this.sections, this.height = 248});

  final List<PlatformThemeSectionRow> sections;
  final double height;

  static const double _wide = .5;

  @override
  Widget build(BuildContext context) {
    final double width = height * _wide;
    final double frame = width * .045;
    final double strip = (width - frame * 2) * .46;
    final double line = strip * .42;
    const double gap = 3;
    final List<(PlatformThemeSectionRow, double, double)> laid =
        <(PlatformThemeSectionRow, double, double)>[];
    double at = width * .16;
    for (final PlatformThemeSectionRow section in sections) {
      if (!section.isVisible) continue;
      final double tall = section.picture == null ? line : strip;
      laid.add((section, at, tall));
      at += tall + gap;
    }

    return ExcludeSemantics(
      child: PlatformSmallPhone(
        height: height,
        child: Stack(children: <Widget>[
          for (final (PlatformThemeSectionRow section, double top, double tall)
              in laid)
            AnimatedPositioned(
              key: ValueKey<int>(section.id),
              duration: LavkooMotion.of(context).duration,
              curve: LavkooMotion.travel,
              left: 0,
              right: 0,
              top: top,
              height: tall,
              child: _Strip(section: section, height: tall),
            ),
        ]),
      ),
    );
  }
}

/// The outline of a telephone with something on its glass.
class PlatformSmallPhone extends StatelessWidget {
  const PlatformSmallPhone(
      {super.key,
      required this.height,
      required this.child,
      this.isLit = false,
      this.isEmpty = false});

  final double height;
  final Widget? child;
  final bool isLit;

  /// Nothing is on it yet: the outline is broken.
  final bool isEmpty;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double width = height * PlatformShopInSmall._wide;

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        foregroundPainter: _Frame(
            edge: isLit ? palette.accent : palette.strongBorder,
            isBroken: isEmpty,
            thick: width * .035),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(width * .16),
          child: ColoredBox(
            color: isEmpty ? Colors.transparent : palette.surface,
            child: Padding(
                padding: EdgeInsets.symmetric(horizontal: width * .06),
                child: child),
          ),
        ),
      ),
    );
  }
}

class _Frame extends CustomPainter {
  const _Frame(
      {required this.edge, required this.isBroken, required this.thick});

  final Color edge;
  final bool isBroken;
  final double thick;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect outline = RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(thick / 2),
        Radius.circular(size.width * .15));
    final Paint pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isBroken ? 1.4 : thick
      ..color = edge;
    if (isBroken) {
      LavkooTexture.broken(canvas, Path()..addRRect(outline), edge,
          stroke: 5, gap: 4);
    } else {
      canvas.drawRRect(outline, pen);
    }
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(size.width / 2, size.width * .09),
                width: size.width * .24,
                height: size.width * .045),
            const Radius.circular(8)),
        Paint()..color = edge);
  }

  @override
  bool shouldRepaint(_Frame old) =>
      old.edge != edge || old.isBroken != isBroken || old.thick != thick;
}

/// A section as it stands on the small page: its picture, or two lines of its words.
class _Strip extends StatelessWidget {
  const _Strip({required this.section, required this.height});

  final PlatformThemeSectionRow section;
  final double height;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: section.picture == null
          ? ColoredBox(
              color: palette.surfaceAlt,
              child: Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: 6, vertical: height * .22),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      for (final double part in <double>[.62, .4])
                        FractionallySizedBox(
                          widthFactor: part,
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                                color: palette.strongBorder,
                                borderRadius: BorderRadius.circular(2)),
                          ),
                        ),
                    ]),
              ),
            )
          : PlatformPicture(
              address: section.picture,
              size: height,
              width: double.infinity,
              isBare: true),
    );
  }
}
