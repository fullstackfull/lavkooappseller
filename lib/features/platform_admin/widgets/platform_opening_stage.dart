import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A place where customers see the shop: what stands there now, and whether the draft takes its place.
typedef PlatformOpeningPlace = ({
  bool isTelephone,
  String name,
  String now,
  bool changes
});

/// What customers see on the website and in the apps, and the draft that waits behind the stage. A cord leads from the draft
/// to each place it is about to take.
class PlatformOpeningStage extends StatelessWidget {
  const PlatformOpeningStage(
      {super.key,
      required this.places,
      required this.draft,
      required this.markets});

  final List<PlatformOpeningPlace> places;
  final String? draft;
  final String markets;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        margin: EdgeInsets.zero,
        child: Builder(builder: (BuildContext context) {
          final LavkooPalette palette = LavkooPalette.of(context);

          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                    getTranslated(
                        'platform_admin_what_customers_see', context)!,
                    style: LavkooType.title.copyWith(color: palette.text)),
                const SizedBox(height: 4),
                _markets(context, palette),
                const SizedBox(height: 20),
                Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 14,
                    children: <Widget>[
                      for (final PlatformOpeningPlace place in places)
                        Expanded(child: _Place(place: place)),
                    ]),
                if (draft case final String draft) ...<Widget>[
                  SizedBox(
                    height: 38,
                    child: CustomPaint(
                      painter: _Cords(
                        lit: <bool>[
                          for (final PlatformOpeningPlace place
                              in Directionality.of(context) == TextDirection.rtl
                                  ? places.reversed
                                  : places)
                            place.changes
                        ],
                        on: palette.badge,
                        off: palette.border,
                      ),
                    ),
                  ),
                  _Draft(name: draft),
                ],
              ]);
        }),
      );

  Widget _markets(BuildContext context, LavkooPalette palette) => Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text('${getTranslated('platform_admin_theme_markets', context)!}:',
                style: LavkooType.note.copyWith(color: palette.mutedText)),
            Text(markets,
                style: LavkooType.label
                    .copyWith(height: 1.5, color: palette.text)),
          ]);
}

/// The website as a screen on its foot, or the apps as a telephone, with the version that is on it now.
class _Place extends StatelessWidget {
  const _Place({required this.place});

  final PlatformOpeningPlace place;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: Column(children: <Widget>[
        ExcludeSemantics(
          child: SizedBox(
            height: 74,
            width: 100,
            child: CustomPaint(
              painter: _Device(
                isTelephone: place.isTelephone,
                edge: place.changes ? palette.badge : palette.strongBorder,
                glass: palette.surfaceAlt,
                lines: palette.border,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(place.name,
            textAlign: TextAlign.center,
            style: LavkooType.note.copyWith(color: palette.mutedText)),
        const SizedBox(height: 2),
        Text(place.now,
            textAlign: TextAlign.center,
            style: LavkooType.words(15, FontWeight.w700, palette.text)
                .copyWith(height: 1.4)),
      ]),
    );
  }
}

class _Draft extends StatelessWidget {
  const _Draft({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            gradient: LavkooLight.lampOf(LavkooLight.sandLamp),
            borderRadius: BorderRadius.circular(LavkooShape.inner),
          ),
          child: Text(
              '${getTranslated('platform_admin_draft', context)!}: $name',
              textAlign: TextAlign.center,
              style:
                  LavkooType.words(14, FontWeight.w700, LavkooLight.onSandLamp)
                      .copyWith(height: 1.4)),
        ),
      );
}

class _Device extends CustomPainter {
  const _Device(
      {required this.isTelephone,
      required this.edge,
      required this.glass,
      required this.lines});

  final bool isTelephone;
  final Color edge;
  final Color glass;
  final Color lines;

  @override
  void paint(Canvas canvas, Size size) {
    final double middle = size.width / 2;
    final Rect screen = isTelephone
        ? Rect.fromCenter(
            center: Offset(middle, size.height / 2),
            width: size.height * .52,
            height: size.height - 2)
        : Rect.fromLTRB(1, 1, size.width - 1, size.height - 14);
    final RRect outline =
        RRect.fromRectAndRadius(screen, Radius.circular(isTelephone ? 9 : 7));
    final Paint pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = edge;
    canvas
      ..drawRRect(outline, Paint()..color = glass)
      ..drawRRect(outline, pen);
    if (!isTelephone) {
      canvas
        ..drawLine(
            Offset(middle, screen.bottom), Offset(middle, size.height - 2), pen)
        ..drawLine(Offset(middle - 16, size.height - 2),
            Offset(middle + 16, size.height - 2), pen);
    }
    final Rect inside = screen.deflate(screen.width * .13);
    final Paint fill = Paint()..color = lines;
    canvas
      ..drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(inside.left, inside.top + 4, inside.width,
                  inside.height * .4),
              const Radius.circular(3)),
          fill)
      ..drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(inside.left, inside.top + inside.height * .62,
                  inside.width * .44, inside.height * .3),
              const Radius.circular(3)),
          fill)
      ..drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(
                  inside.right - inside.width * .44,
                  inside.top + inside.height * .62,
                  inside.width * .44,
                  inside.height * .3),
              const Radius.circular(3)),
          fill);
  }

  @override
  bool shouldRepaint(_Device old) =>
      old.edge != edge || old.isTelephone != isTelephone || old.glass != glass;
}

/// From the draft below to each place above it: lit where the draft goes.
class _Cords extends CustomPainter {
  const _Cords({required this.lit, required this.on, required this.off});

  /// From the left.
  final List<bool> lit;
  final Color on;
  final Color off;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset from = Offset(size.width / 2, size.height);
    for (final (int index, bool isLit) in lit.indexed) {
      final double x = size.width * (index * 2 + 1) / (lit.length * 2);
      final Path cord = Path()
        ..moveTo(from.dx, from.dy)
        ..cubicTo(from.dx, size.height * .3, x, size.height * .7, x, 7);
      canvas.drawPath(
          cord,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = isLit ? 2 : 1.2
            ..color = isLit ? on : off);
      if (isLit) {
        canvas.drawPath(
            Path()
              ..moveTo(x - 6, 9)
              ..lineTo(x, 2)
              ..lineTo(x + 6, 9),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..color = on);
      }
    }
  }

  @override
  bool shouldRepaint(_Cords old) =>
      !listEquals(old.lit, lit) || old.on != on || old.off != off;
}
