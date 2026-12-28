import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_product_row_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What sold best, on a podium of three niches with the first in the middle; whoever comes after them stands
/// in a row below.
class SellersPodiumWidget extends StatelessWidget {
  const SellersPodiumWidget({super.key, required this.products});

  final List<TopProductModel> products;

  /// The server names the file of a picture; where the files stand is known to the app.
  static String pictureOf(BuildContext context, String? file) {
    final String? folder = Provider.of<SplashController>(context, listen: false)
        .baseUrls
        ?.productThumbnailUrl;

    return file == null || folder == null ? '' : '$folder/$file';
  }

  @override
  Widget build(BuildContext context) {
    final List<TopProductModel> first = products.take(3).toList();
    final List<TopProductModel> rest = products.skip(3).toList();

    return Column(children: <Widget>[
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 10,
            children: <Widget>[
              for (final int place in <int>[1, 0, 2])
                Expanded(
                    child: place < first.length
                        ? _Step(product: first[place], place: place)
                        : const SizedBox()),
            ]),
      ),
      const _Floor(),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: <Widget>[
              for (final int place in <int>[1, 0, 2])
                Expanded(
                    child: place < first.length
                        ? _Name(product: first[place])
                        : const SizedBox()),
            ]),
      ),
      if (rest.isNotEmpty) const SizedBox(height: 14),
      for (final (int place, TopProductModel product) in rest.indexed)
        ReportProductRowWidget(
          picture: product.thumbnail,
          name: product.name ?? '#${product.productId}',
          figure: PriceConverter.convertPrice(context, product.totalAmount),
          facts: <String, String>{
            'quantity_sold': product.totalQuantity.toStringAsFixed(0)
          },
          trailing: LavkooFigureText('${place + 4}',
              size: 24, color: LavkooPalette.of(context).mutedText),
        ),
    ]);
  }
}

/// One of the three: its picture under an arch, on a step as high as its place.
class _Step extends StatelessWidget {
  const _Step({required this.product, required this.place});

  final TopProductModel product;
  final int place;

  static const List<double> _heights = <double>[74, 50, 34];

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isFirst = place == 0;

    return Column(children: <Widget>[
      LayoutBuilder(builder: (BuildContext context, BoxConstraints box) {
        final double size = math.min(box.maxWidth, isFirst ? 112 : 92);

        return LavkooPhotoWidget(
          url: SellersPodiumWidget.pictureOf(context, product.thumbnail),
          width: size,
          height: size * 1.12,
          corners: BorderRadius.vertical(
              top: Radius.circular(size / 2),
              bottom: const Radius.circular(14)),
          label: product.name,
        );
      }),
      const SizedBox(height: 8),
      Container(
        width: double.infinity,
        height: _heights[place],
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              isFirst ? palette.accent.withValues(alpha: .5) : palette.fill,
              palette.fill.withValues(alpha: 0),
            ],
          ),
          border: Border(
              top: BorderSide(
                  color: isFirst ? palette.accent : palette.strongBorder,
                  width: 1.5)),
        ),
        child: LavkooFigureText('${place + 1}',
            size: isFirst ? 34 : 24, color: palette.text),
      ),
    ]);
  }
}

class _Floor extends StatelessWidget {
  const _Floor();

  @override
  Widget build(BuildContext context) => Container(
      height: 1.5,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: LavkooPalette.of(context).strongBorder);
}

class _Name extends StatelessWidget {
  const _Name({required this.product});

  final TopProductModel product;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            FittedBox(
              fit: BoxFit.scaleDown,
              child: LavkooFigureText(
                  PriceConverter.convertPrice(context, product.totalAmount),
                  size: 16,
                  color: palette.text,
                  markColor: palette.accent),
            ),
            Text.rich(
              TextSpan(
                text: '${getTranslated('sold', context)}  ',
                children: <InlineSpan>[
                  lavkooFigureSpan(product.totalQuantity.toStringAsFixed(0),
                      size: 15, color: palette.text),
                ],
              ),
              style: LavkooType.note.copyWith(color: palette.mutedText),
            ),
            const SizedBox(height: 4),
            LavkooProductNameWidget(
                name: product.name ?? '#${product.productId}',
                maxLines: 4,
                style: LavkooType.note.copyWith(color: palette.secondText)),
          ]),
    );
  }
}
