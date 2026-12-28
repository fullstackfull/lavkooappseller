import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The code of a coupon, on the strip that is cut off. Pressed, it is copied.
class CouponCodeWidget extends StatelessWidget {
  const CouponCodeWidget(
      {super.key, required this.code, this.size = 15, this.isWide = false});

  final String code;
  final double size;

  /// Whether the strip goes from one side to the other, with the code in its middle.
  final bool isWide;

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: code));
    showCustomSnackBarWidget(
        getTranslated('coupon_code_copied', context), context,
        isError: false);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: true,
      label: '${getTranslated('coupon_code', context)} $code',
      excludeSemantics: true,
      onTap: () => _copy(context),
      child: LavkooPressWidget(
        onTap: () => _copy(context),
        child: CustomPaint(
          painter: _CutStrip(palette.strongBorder),
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: 12, vertical: isWide ? 14 : 11),
            child: Row(
              mainAxisSize: isWide ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.copy_rounded, size: size + 2, color: palette.accent),
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(code,
                        textDirection: TextDirection.ltr,
                        style: LavkooType.words(
                                size, FontWeight.w700, palette.text)
                            .copyWith(letterSpacing: isWide ? 2 : .4)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CutStrip extends CustomPainter {
  const _CutStrip(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => LavkooTexture.broken(
      canvas,
      Path()
        ..addRRect(RRect.fromRectAndRadius(
            Offset.zero & size, const Radius.circular(12))),
      color);

  @override
  bool shouldRepaint(_CutStrip old) => old.color != color;
}
