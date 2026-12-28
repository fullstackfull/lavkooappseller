import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/bulk_change.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A second look before a change is sent: what becomes of the first few products.
class WhatBecomesOfThemWidget extends StatelessWidget {
  const WhatBecomesOfThemWidget(
      {super.key, required this.goods, required this.change});

  final List<Product> goods;
  final BulkChange change;

  static const int _shown = 3;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    // What would not change is what one has to know about, so it stands first.
    final List<Product> first = <Product>[
      for (final bool isRefused in const <bool>[true, false])
        ...goods.where((Product product) =>
            (change.on(product).whyNot != null) == isRefused),
    ].take(_shown).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(getTranslated('bulk_what_becomes', context) ?? '',
            style: LavkooType.label.copyWith(color: palette.text)),
        for (final Product product in first)
          _OneOfThem(product: product, change: change),
        if (goods.length > first.length)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
                '${getTranslated('bulk_other_products', context)}: ${goods.length - first.length}',
                style: LavkooType.note.copyWith(color: palette.mutedText)),
          ),
      ],
    );
  }
}

class _OneOfThem extends StatelessWidget {
  const _OneOfThem({required this.product, required this.change});

  final Product product;
  final BulkChange change;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Becoming becoming = change.on(product);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(children: <Widget>[
        LavkooPhotoWidget.arched(
            url: product.thumbnailFullUrl?.path ?? '', size: 46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: <Widget>[
              LavkooNameText(product.name ?? '',
                  maxLines: 2,
                  style: LavkooType.words(14, FontWeight.w500, palette.text)),
              if (becoming.whyNot case final String why)
                Text(getTranslated(why, context) ?? '',
                    style: LavkooType.small
                        .copyWith(height: 1.4, color: palette.warning))
              else
                change.isPrice
                    ? _price(context, becoming.after)
                    : _stock(context, becoming.after),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _price(BuildContext context, num? after) {
    final double? before = product.unitPrice;
    final String? now =
        before == null ? null : PriceConverter.convertPrice(context, before);
    if (after == null) return _unknown(context);

    return LavkooPriceWidget(
        now: PriceConverter.convertPrice(context, after.toDouble()),
        before: now,
        isInLine: true);
  }

  Widget _stock(BuildContext context, num? after) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int? before = product.currentStock;
    if (after == null) return _unknown(context);

    return Row(children: <Widget>[
      LavkooBottleWidget(
        bottle:
            LavkooBottle.values[(product.id ?? 0) % LavkooBottle.values.length],
        level: after / math.max(1, math.max(after, before ?? 0)),
        state: after == 0 ? LavkooLevel.gone : LavkooLevel.plenty,
        height: 34,
      ),
      const SizedBox(width: 10),
      if (before != null) ...<Widget>[
        Text('$before',
            style:
                LavkooType.figure(15, weight: 450, color: palette.mutedText)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(Icons.arrow_forward_rounded,
              size: 16, color: palette.mutedText),
        ),
      ],
      Text(plainNumber(after.toDouble()),
          style: LavkooType.figure(20, weight: 450, color: palette.text)),
    ]);
  }

  /// A product chosen from a receipt, whose price is not known until the list has come to it.
  Widget _unknown(BuildContext context) => Text(
      getTranslated('bulk_change_price_unknown', context) ?? '',
      style:
          LavkooType.note.copyWith(color: LavkooPalette.of(context).mutedText));
}
