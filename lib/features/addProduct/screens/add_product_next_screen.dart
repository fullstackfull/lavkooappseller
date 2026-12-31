import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_quantity_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_vessel_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/tax_vat_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/chapter_part_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/count_field_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapter_frame_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapters.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_figure_input_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_price_stage_widget.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The fourth chapter: what it costs, how many there are, and what it takes to send it.
class AddProductNextScreen extends StatelessWidget {
  const AddProductNextScreen({super.key, required this.draft});

  final ProductDraft draft;

  @override
  Widget build(BuildContext context) => ProductChapterFrameWidget(
        draft: draft,
        chapter: ProductChapter.price,
        builder: (BuildContext context, PlaceOfPart at) => <Widget>[
          ProductPriceStageWidget(draft: draft, at: at),
          if (draft.taxesAreAsked) at(ProductPart.tax, _taxes(context)),
          if (draft.isPhysical)
            ChapterPartWidget(
              title: getTranslated('current_stock', context)!,
              children: <Widget>[
                at(ProductPart.stock,
                    draft.hasKinds ? _sum(context) : _stock(context)),
              ],
            ),
          ChapterPartWidget(
            title: getTranslated(
                draft.isPhysical
                    ? 'how_it_is_ordered'
                    : 'how_a_file_is_ordered',
                context)!,
            children: <Widget>[
              at(ProductPart.smallestOrder, _smallestOrder(context)),
              if (draft.isPhysical)
                at(ProductPart.shipping, _shipping(context)),
            ],
          ),
        ],
      );

  Widget _taxes(BuildContext context) => ChapterPartWidget(
        title: getTranslated('select_tax_rate', context)!,
        note: getTranslated('taxes_come_on_top', context),
        children: <Widget>[
          Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
            for (final TaxVatModel tax in draft.taxes.taxVatList)
              LavkooChipWidget(
                label: '${tax.name}: ${AmountInWords.percent('${tax.taxRate}', language: AmountInWords.languageOf(context))}',
                isChosen: draft.taxes.isSelected(tax),
                onTap: () => draft.taxes.isSelected(tax)
                    ? draft.taxes.removeToSelectedTaxList(tax)
                    : draft.taxes.addToSelectedTaxList(tax),
              ),
          ]),
          if (draft.fault(ProductPart.tax, context) case final String fault)
            LavkooFaultWidget(fault),
        ],
      );

  Widget _stock(BuildContext context) => LavkooPaneWidget(
        padding: const EdgeInsets.all(16),
        child: LavkooQuantityWidget(
          quantity: draft.pieces,
          words: getTranslated('pieces_on_the_shelf', context)!,
          bottle: LavkooBottle.ofProduct(draft.original?.id),
          onChanged: (int pieces) =>
              draft.kinds.totalQuantityController.text = '$pieces',
        ),
      );

  /// Every kind has a stock of its own, so here is only what they come to, and the way to them.
  Widget _sum(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaneWidget(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 14, 14),
      child: Row(children: <Widget>[
        LavkooVesselWidget(
            product: draft.original?.id, left: draft.pieces, height: 84),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooCountWidget(draft.pieces.grouped, size: 40),
              Text(getTranslated('pieces_in_all', context)!,
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () =>
                    ProductChapter.kinds.openInstead(context, draft),
                child: Text(getTranslated('stock_of_every_kind', context)!),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _smallestOrder(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? fault = draft.fault(ProductPart.smallestOrder, context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 8,
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, end: 12),
              child: Text(getTranslated('minimum_order_quantity', context)!,
                  style: LavkooType.label.copyWith(color: palette.text)),
            ),
            CountFieldWidget(
              controller: draft.form.minimumOrderQuantityController,
              edge: fault == null ? null : palette.error,
            ),
          ],
        ),
        if (fault != null) LavkooFaultWidget(fault),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _shipping(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ProductFigureInputWidget.amount(
            controller: draft.form.shippingCostController,
            label: getTranslated('shipping_cost', context)!,
            money: draft.money,
            fault: draft.fault(ProductPart.shipping, context),
            isLast: true,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: LavkooSwitchFieldWidget(
              title: getTranslated('shipping_cost_multiply', context)!,
              note: getTranslated(
                  draft.form.isMultiply
                      ? 'shipping_for_every_piece'
                      : 'shipping_once',
                  context),
              value: draft.form.isMultiply,
              onChanged: (_) => draft.form.toggleMultiply(),
            ),
          ),
        ],
      );
}
