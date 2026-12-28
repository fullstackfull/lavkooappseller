import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_key_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/analytics_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What people looked at most: each product by the length of its line, and the part of it that went into a
/// basket.
class MostViewedWidget extends StatelessWidget {
  const MostViewedWidget({super.key, required this.products});

  final List<AnalyticsProductModel> products;

  @override
  Widget build(BuildContext context) {
    final int most = products
        .map((AnalyticsProductModel product) => product.views)
        .fold(1, math.max);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooSectionTitleWidget(
              title: getTranslated('most_viewed_products', context)!),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: LavkooKeyWidget(marks: <String, Color>{
              getTranslated('views', context)!:
                  LavkooPalette.of(context).accent,
              getTranslated('cart_adds', context)!:
                  LavkooPalette.of(context).successMark,
            }),
          ),
          for (final (int place, AnalyticsProductModel product)
              in products.indexed)
            _Viewed(place: place + 1, product: product, most: most),
        ]);
  }
}

class _Viewed extends StatelessWidget {
  const _Viewed(
      {required this.place, required this.product, required this.most});

  final int place;
  final AnalyticsProductModel product;
  final int most;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 13, 20, 13),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SizedBox(
                width: 40,
                child: LavkooFigureText('$place',
                    size: 30, color: palette.mutedText),
              ),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      LavkooProductNameWidget(
                          name: product.name ?? '#${product.productId}',
                          maxLines: 3),
                      const SizedBox(height: 9),
                      LavkooGrown(
                        data: '${product.views} ${product.cartAdds}',
                        painted: (LavkooGrowth growth) => _Line(
                          views: product.views / most,
                          basket: product.cartAdds / most,
                          isRtl:
                              Directionality.of(context) == TextDirection.rtl,
                          palette: palette,
                          growth: growth,
                        ),
                        child:
                            const SizedBox(height: 10, width: double.infinity),
                      ),
                      const SizedBox(height: 9),
                      Wrap(spacing: 18, runSpacing: 2, children: <Widget>[
                        for (final (String name, int amount) in <(String, int)>[
                          ('views', product.views),
                          ('cart_adds', product.cartAdds),
                          ('visitors', product.visitors),
                        ])
                          Text.rich(
                            TextSpan(
                                text: '${getTranslated(name, context)}  ',
                                children: <InlineSpan>[
                                  lavkooFigureSpan('$amount',
                                      size: 15.5, color: palette.text)
                                ]),
                            style: LavkooType.note
                                .copyWith(color: palette.mutedText),
                          ),
                      ]),
                    ]),
              ),
            ]),
      ),
    );
  }
}

class _Line extends CustomPainter {
  _Line({
    required this.views,
    required this.basket,
    required this.isRtl,
    required this.palette,
    required this.growth,
  }) : super(repaint: growth.way);

  final double views;
  final double basket;
  final bool isRtl;
  final LavkooPalette palette;
  final LavkooGrowth growth;

  @override
  void paint(Canvas canvas, Size size) {
    void line(double part, Color color, double height) {
      if (part <= 0) return;
      final double width = math.max(height, size.width * part * growth.of(0));
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(isRtl ? size.width - width : 0,
                  (size.height - height) / 2, width, height),
              Radius.circular(height / 2)),
          Paint()..color = color);
    }

    line(1, palette.fill, 2);
    line(views, palette.accent, size.height);
    line(math.min(basket, views), palette.successMark, size.height);
  }

  @override
  bool shouldRepaint(_Line old) =>
      old.views != views || old.basket != basket || old.palette != palette;
}
