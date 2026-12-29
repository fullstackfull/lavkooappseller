import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/variant_type_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapter_frame_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_figure_input_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The price list of a product that comes in several kinds: a line for each with its price and its pieces, and the sum of
/// the pieces under them.
class KindsPriceListWidget extends StatelessWidget {
  const KindsPriceListWidget(
      {super.key, required this.draft, required this.at});

  final ProductDraft draft;
  final PlaceOfPart at;

  List<VariantTypeModel> get _kinds => draft.kinds.variantTypeList;

  static bool _isUnpriced(VariantTypeModel kind) =>
      ProductDraft.numberOf(kind.controller) <= 0;
  static bool _isUncounted(VariantTypeModel kind) =>
      kind.qtyController.text.trim().isEmpty;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaperWidget(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (int place, VariantTypeModel kind)
              in _kinds.indexed) ...<Widget>[
            if (place > 0) LavkooDottedLineWidget(color: palette.border),
            _line(context, kind, isLast: place == _kinds.length - 1),
          ],
          LavkooDottedLineWidget(color: palette.strongBorder),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(children: <Widget>[
              Expanded(
                child: Text(getTranslated('pieces_in_all', context)!,
                    style: LavkooType.label.copyWith(color: palette.text)),
              ),
              LavkooFigureText(draft.pieces.grouped,
                  size: 24, color: palette.text),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, VariantTypeModel kind,
          {required bool isLast}) =>
      Padding(
        key: ObjectKey(kind),
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _placesOf(kind),
            LavkooNameText(
                listed(context, <String>[
                  for (final String option in kind.options)
                    ServedWords.ofShade(option, context),
                ]),
                maxLines: 2,
                style: LavkooType.words(
                    15, FontWeight.w700, LavkooPalette.of(context).text)),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: <Widget>[
                Expanded(
                  flex: 3,
                  child: ProductFigureInputWidget.amount(
                    controller: kind.controller,
                    focusNode: kind.node,
                    label: getTranslated('price', context)!,
                    money: draft.original?.money,
                    fault: _isUnpriced(kind)
                        ? draft.fault(ProductPart.kindPrices, context)
                        : null,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: ProductFigureInputWidget.count(
                    controller: kind.qtyController,
                    focusNode: kind.qtyNode,
                    label: getTranslated('quantity', context)!,
                    fault: _isUncounted(kind)
                        ? draft.fault(ProductPart.kindStocks, context)
                        : null,
                    isLast: isLast,
                    onChanged: (_) => draft.kinds.calculateVariationQuantity(),
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  /// Where the page looks for a missing price or stock: at the first line that lacks one. It takes no room, and no field is
  /// built anew when the place moves on to the next line.
  Widget _placesOf(VariantTypeModel kind) => Column(children: <Widget>[
        if (kind == _kinds.where(_isUnpriced).firstOrNull)
          at(ProductPart.kindPrices, const SizedBox.shrink()),
        if (kind == _kinds.where(_isUncounted).firstOrNull)
          at(ProductPart.kindStocks, const SizedBox.shrink()),
      ]);
}
