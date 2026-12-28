import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A picture on the wall of the shop with the lamp for it above: lit while customers see it, and under its cloth
/// while they do not. The words of the banner stand on it as they do in the shop.
class PlatformHungPicture extends StatelessWidget {
  const PlatformHungPicture({
    super.key,
    required this.picture,
    required this.isLit,
    this.title,
    this.subTitle,
    this.buttonText,
    this.height = 168,
  });

  final Widget picture;
  final bool isLit;
  final String? title;
  final String? subTitle;
  final String? buttonText;
  final double height;

  static const double _lamp = 26;

  static String? _given(String? words) =>
      words == null || words.trim().isEmpty ? null : words.trim();

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);
    final String? title = _given(this.title);
    final String? subTitle = _given(this.subTitle);
    final String? buttonText = _given(this.buttonText);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: isLit ? 1 : 0),
      duration: LavkooMotion.isReducedByDevice(context)
          ? Duration.zero
          : LavkooMotion.grow,
      curve: LavkooMotion.open,
      child: Stack(fit: StackFit.passthrough, children: <Widget>[
        Positioned.fill(child: picture),
        if (title != null || subTitle != null || buttonText != null)
          Container(
            constraints: BoxConstraints(minHeight: height),
            alignment: AlignmentDirectional.bottomStart,
            padding: const EdgeInsets.fromLTRB(16, 56, 16, 14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0x00071F18), Color(0xD9071F18)],
              ),
            ),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (title != null)
                    Text(title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: LavkooType.words(
                            18, FontWeight.w800, LavkooPalette.dark.text)),
                  if (subTitle != null)
                    Text(subTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: LavkooType.words(14, FontWeight.w500,
                            LavkooPalette.dark.secondText)),
                  if (buttonText != null)
                    Container(
                      margin: const EdgeInsets.only(top: 9),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                          gradient: LavkooLight.lampOf(LavkooLight.sandLamp),
                          borderRadius:
                              BorderRadius.circular(LavkooShape.button)),
                      child: Text(buttonText,
                          style: LavkooType.words(
                              13, FontWeight.w700, LavkooLight.onSandLamp)),
                    ),
                ]),
          )
        else
          SizedBox(height: height, width: double.infinity),
      ]),
      builder: (BuildContext context, double lit, Widget? child) => Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: _lamp),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(LavkooShape.photo),
                border: Border.all(
                    color:
                        Color.lerp(palette.strongBorder, palette.badge, lit)!),
                boxShadow: light.paneShadow,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(LavkooShape.photo - 5),
                child: CustomPaint(
                  foregroundPainter: _Cloth(
                      drawn: 1 - lit,
                      cloth: palette.surfaceAlt,
                      fold: palette.strongBorder,
                      hem: palette.badge),
                  child: child,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                  painter: _PictureLamp(
                      lit: lit,
                      brass: palette.badge,
                      quiet: palette.mutedText,
                      foot: _lamp)),
            ),
          ),
        ],
      ),
    );
  }
}

/// The brass lamp over the frame, and the light it throws down the picture.
class _PictureLamp extends CustomPainter {
  const _PictureLamp(
      {required this.lit,
      required this.brass,
      required this.quiet,
      required this.foot});

  final double lit;
  final Color brass;
  final Color quiet;
  final double foot;

  @override
  void paint(Canvas canvas, Size size) {
    final double middle = size.width / 2;
    final Color metal = Color.lerp(quiet, brass, lit)!;
    if (lit > 0) {
      final Path beam = Path()
        ..moveTo(middle - 40, 13)
        ..lineTo(middle + 40, 13)
        ..lineTo(middle + size.width * .44, size.height * .74)
        ..lineTo(middle - size.width * .44, size.height * .74)
        ..close();
      canvas.drawPath(
          beam,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                const Color(0xFFF8E8CC).withValues(alpha: .42 * lit),
                const Color(0x00F8E8CC)
              ],
            ).createShader(Offset.zero & size)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
    }
    canvas.drawPath(
        Path()
          ..moveTo(middle, foot + 2)
          ..quadraticBezierTo(middle, 8, middle, 8),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = metal);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(middle, 8), width: 84, height: 9),
            const Radius.circular(5)),
        Paint()..color = metal);
  }

  @override
  bool shouldRepaint(_PictureLamp old) =>
      old.lit != lit || old.brass != brass || old.quiet != quiet;
}

/// The cloth in front of a picture nobody is shown, drawn up as the lamp comes on.
class _Cloth extends CustomPainter {
  const _Cloth(
      {required this.drawn,
      required this.cloth,
      required this.fold,
      required this.hem});

  final double drawn;
  final Color cloth;
  final Color fold;
  final Color hem;

  static const int _folds = 7;
  static const double _part = .52;

  @override
  void paint(Canvas canvas, Size size) {
    if (drawn <= 0) return;
    final double low = size.height * _part * drawn;
    final double wide = size.width / _folds;
    final Path edge = Path()..moveTo(0, low);
    for (int at = 0; at < _folds; at++) {
      edge.quadraticBezierTo(
          wide * (at + .5), low + 13 * drawn, wide * (at + 1), low);
    }
    final Path sheet = Path.from(edge)
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(sheet, Paint()..color = cloth);
    for (int at = 1; at < _folds; at++) {
      canvas.drawLine(
          Offset(wide * at, 0),
          Offset(wide * at, low),
          Paint()
            ..color = fold.withValues(alpha: .55)
            ..strokeWidth = 1);
    }
    canvas.drawPath(
        edge,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = hem);
  }

  @override
  bool shouldRepaint(_Cloth old) => old.drawn != drawn || old.cloth != cloth;
}
