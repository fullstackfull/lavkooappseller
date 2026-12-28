import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A hundred of what the shop sells, a stroke for each: the tall ones at the end are the discount, in the colour of whoever pays for them
/// today, and the line over them is the part the shop is asked for. Only the widths are drawn; the figures are the server's, in words.
class HundredSoldWidget extends StatelessWidget {
  const HundredSoldWidget(
      {super.key,
      required this.discountPercent,
      required this.shopPercent,
      required this.isShopPaying});

  final double discountPercent;

  /// Of the discount, not of the price.
  final double shopPercent;
  final bool isShopPaying;

  static const double _height = 54;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isShared = shopPercent < 100;

    return ExcludeSemantics(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: <Widget>[
            LavkooGrown(
              data: (discountPercent, shopPercent, isShopPaying),
              painted: (LavkooGrowth growth) => _Strokes(
                growth: growth,
                discount: discountPercent.clamp(0, 100),
                shop: shopPercent.clamp(0, 100),
                isShopPaying: isShopPaying,
                quiet: palette.strongBorder,
                ofThePlatform: palette.accent,
                ofTheShop: palette.primary,
                isRtl: Directionality.of(context) == TextDirection.rtl,
              ),
              child: const SizedBox(height: _height, width: double.infinity),
            ),
            Wrap(spacing: 18, runSpacing: 6, children: <Widget>[
              if (isShared || !isShopPaying)
                _Mark(
                    colour: palette.accent,
                    isTall: true,
                    words:
                        getTranslated('offer_part_of_the_platform', context)!),
              _Mark(
                  colour: palette.primary,
                  isTall: isShopPaying,
                  words: getTranslated(
                      isShopPaying
                          ? 'offer_part_of_your_shop'
                          : 'offer_part_asked_of_you',
                      context)!),
            ]),
          ]),
    );
  }
}

/// What a colour of the strokes stands for.
class _Mark extends StatelessWidget {
  const _Mark(
      {required this.colour, required this.isTall, required this.words});

  final Color colour;

  /// A stroke of the discount, or the line that lies over them.
  final bool isTall;
  final String words;

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, spacing: 7, children: <Widget>[
        Container(
            width: isTall ? 4 : 16,
            height: isTall ? 16 : 3,
            decoration: BoxDecoration(
                color: colour, borderRadius: BorderRadius.circular(2))),
        Flexible(
            child: Text(words,
                style: LavkooType.small
                    .copyWith(color: LavkooPalette.of(context).secondText))),
      ]);
}

class _Strokes extends CustomPainter {
  _Strokes({
    required this.growth,
    required this.discount,
    required this.shop,
    required this.isShopPaying,
    required this.quiet,
    required this.ofThePlatform,
    required this.ofTheShop,
    required this.isRtl,
  }) : super(repaint: growth.way);

  final LavkooGrowth growth;
  final double discount;
  final double shop;
  final bool isShopPaying;
  final Color quiet;
  final Color ofThePlatform;
  final Color ofTheShop;
  final bool isRtl;

  static const int _sold = 100;

  @override
  void paint(Canvas canvas, Size size) {
    final double step = size.width / _sold;
    final double full = size.height - 10;
    final double low = full * .3;
    final double cut = _sold - discount;
    final double asked = _sold - discount * shop / 100;
    double across(double sold) =>
        isRtl ? size.width - sold * step : sold * step;
    final Paint stroke = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = (step * .56).clamp(1.1, 3.4);

    for (int at = 0; at < _sold; at++) {
      // A part of one sold is a stroke of a part of the height.
      final double share = (at + 1 - cut).clamp(0, 1);
      final double height = low + (full - low) * share * growth.of(at ~/ 5);
      final double x = across(at + .5);
      stroke.color = share == 0
          ? quiet
          : isShopPaying && at + 1 > asked
              ? ofTheShop
              : ofThePlatform;
      canvas.drawLine(Offset(x, size.height - 2),
          Offset(x, size.height - 2 - height), stroke);
    }

    if (discount == 0 || shop == 0) return;
    canvas.drawLine(
        Offset(across(asked) + (isRtl ? -1.5 : 1.5), 2),
        Offset(across(_sold.toDouble()) + (isRtl ? 1.5 : -1.5), 2),
        Paint()
          ..color = ofTheShop
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 3);
  }

  @override
  bool shouldRepaint(_Strokes old) =>
      old.discount != discount ||
      old.shop != shop ||
      old.isShopPaying != isShopPaying ||
      old.quiet != quiet ||
      old.ofTheShop != ofTheShop ||
      old.isRtl != isRtl;
}
