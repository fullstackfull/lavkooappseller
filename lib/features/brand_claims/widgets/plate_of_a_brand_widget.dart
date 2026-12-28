import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/domain/models/brand_claim_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A brand the shop may sell, as its plate on the wall: its name between two screws, and how many products bear it. A touch opens the
/// letter that proves the shop's right to it.
class PlateOfABrandWidget extends StatelessWidget {
  const PlateOfABrandWidget(
      {super.key, required this.brand, required this.onTap});

  final BrandExposureModel brand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: true,
      hint: getTranslated('claim_this_brand', context),
      child: LavkooPaperWidget(
        corner: 10,
        onTap: onTap,
        child: CustomPaint(
          painter: _Screws(palette.accent),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                LavkooNameText(brand.nameOrNumber,
                    maxLines: 2,
                    style: LavkooType.words(16, FontWeight.w800, palette.text)
                        .copyWith(height: 1.3)),
                const SizedBox(height: 2),
                Text(
                    '${getTranslated('products', context) ?? ''}: ${brand.products}',
                    textAlign: TextAlign.center,
                    style: LavkooType.note.copyWith(color: palette.mutedText)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What holds the plate to the wall, at the middle of its two sides.
class _Screws extends CustomPainter {
  const _Screws(this.brass);

  final Color brass;

  @override
  void paint(Canvas canvas, Size size) {
    for (final double at in <double>[11, size.width - 11]) {
      final Offset middle = Offset(at, size.height / 2);
      canvas
        ..drawCircle(middle, 3.5, Paint()..color = brass)
        ..drawLine(
            middle + const Offset(-2, -2),
            middle + const Offset(2, 2),
            Paint()
              ..color = Colors.black.withValues(alpha: .45)
              ..strokeWidth = 1);
    }
  }

  @override
  bool shouldRepaint(_Screws old) => old.brass != brass;
}
