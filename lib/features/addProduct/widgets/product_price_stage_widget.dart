import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/tax_vat_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapter_frame_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_figure_input_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/models/pricing_model.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/helper_pen_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/figure_field_widget.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The price of one piece on the stage, the discount under it, and at the foot what a customer pays in the end.
class ProductPriceStageWidget extends StatelessWidget {
  const ProductPriceStageWidget(
      {super.key, required this.draft, required this.at});

  final ProductDraft draft;
  final PlaceOfPart at;

  static const int _percent = 0;
  static const int _amount = 1;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        child: Builder(
          builder: (BuildContext context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _pen(context),
              const SizedBox(height: 8),
              at(ProductPart.price, _price(context)),
              const SizedBox(height: 20),
              at(ProductPart.discount, _discount(context)),
              LavkooGrowWidget(child: _paid(context)),
            ],
          ),
        ),
      );

  TextStyle _mark(BuildContext context) =>
      LavkooType.label.copyWith(color: LavkooPalette.of(context).secondText);

  Widget _figure(
    BuildContext context, {
    required TextEditingController controller,
    required String mark,
    required double size,
    required String? fault,
    List<TextInputFormatter>? formatters,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            textDirection: TextDirection.ltr,
            children: <Widget>[
              Expanded(
                child: FigureFieldWidget(
                  controller: controller,
                  onChanged: (_) {},
                  isAmount: true,
                  textInputAction: TextInputAction.next,
                  inputFormatters: formatters,
                  edge: fault == null ? null : LavkooPalette.of(context).error,
                  size: size,
                ),
              ),
              const SizedBox(width: 12),
              Text(mark, style: _mark(context)),
            ],
          ),
          if (fault != null) LavkooFaultWidget(fault),
        ],
      );

  Widget _price(BuildContext context) => _figure(
        context,
        controller: draft.form.unitPriceController,
        mark:
            PriceConverter.currencyMark(context, money: draft.original?.money),
        size: 46,
        fault: draft.fault(ProductPart.price, context),
        formatters: ProductMoneyInput.formatters(draft.original?.money),
      );

  Widget _discount(BuildContext context) {
    final bool isPercent = draft.form.discountTypeIndex == _percent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(getTranslated('discount', context)!, style: _mark(context)),
        const SizedBox(height: 8),
        LavkooSegmentsWidget<int>(
          segments: <int, String>{
            _percent: getTranslated('percent', context)!,
            _amount: getTranslated('amount', context)!,
          },
          chosen: isPercent ? _percent : _amount,
          onChosen: (int type) => draft.form.setDiscountTypeIndex(type, true),
        ),
        const SizedBox(height: 10),
        _figure(
          context,
          controller: draft.form.discountController,
          mark: isPercent
              ? '%'
              : PriceConverter.currencyMark(context,
                  money: draft.original?.money),
          size: 26,
          fault: draft.fault(ProductPart.discount, context),
          formatters: isPercent
              ? null
              : ProductMoneyInput.formatters(draft.original?.money),
        ),
      ],
    );
  }

  /// What a discount leaves to pay, in the money of the product as it was typed: these are not amounts of the server.
  Widget _paid(BuildContext context) {
    final double price = draft.price;
    final double paid = draft.reducedPrice;
    if (paid <= 0 || paid >= price) {
      return const SizedBox(width: double.infinity);
    }

    String written(double amount) =>
        PriceConverter.getUnitCurrency(context, amount,
            money: draft.original?.money);

    return Column(children: <Widget>[
      const SizedBox(height: 18),
      LavkooDottedLineWidget(color: LavkooPalette.of(context).strongBorder),
      const SizedBox(height: 14),
      LavkooFairLineWidget(
        words: Text(getTranslated('customers_pay', context)!,
            style: LavkooType.words(
                16, FontWeight.w800, LavkooPalette.of(context).text)),
        figure: LavkooPriceWidget(
          now: written(paid),
          before: written(price),
          size: 26,
          align: CrossAxisAlignment.end,
        ),
      ),
    ]);
  }

  // What the helper suggests for the price and the stock.

  Widget _pen(BuildContext context) => HelperPenWidget<PricingModel>(
        head: LavkooStageNameWidget(
            getTranslated('price_of_one_piece', context)!,
            buttons: 0),
        about: getTranslated('pricing_and_others', context)!,
        whyNot: draft.whyTheHelperCannotBegin(context),
        asksAtOnce: draft.chaptersAskTheHelper && draft.price <= 0,
        ask: () => draft.helper.generatePricing(
            title: draft.nameFor(context),
            description: draft.descriptionFor(context)),
        facts: (PricingModel suggestion) => _factsOf(context, suggestion.data!),
        onTake: (PricingModel suggestion) => _take(suggestion.data!),
      );

  List<SuggestedFact> _factsOf(BuildContext context, Data suggestion) {
    String money(double amount) =>
        PriceConverter.getUnitCurrency(context, amount,
            money: draft.original?.money);

    return <SuggestedFact>[
      for (final (String name, String? words) in <(String, String?)>[
        (
          'unit_price',
          suggestion.unitPrice == null ? null : money(suggestion.unitPrice!)
        ),
        (
          'discount_amount',
          suggestion.discountAmount == null
              ? null
              : suggestion.discountType == 'percent'
                  ? AmountInWords.percent(typed(suggestion.discountAmount!), language: AmountInWords.languageOf(context))
                  : money(suggestion.discountAmount!)
        ),
        ('current_stock', suggestion.currentStock?.toString()),
        ('minimum_order_quantity', suggestion.minimumOrderQuantity?.toString()),
        (
          'shipping_cost',
          suggestion.shippingCost == null
              ? null
              : money(suggestion.shippingCost!)
        ),
        (
          'tax',
          !draft.taxesAreAsked || (suggestion.vatTax?.isEmpty ?? true)
              ? null
              : listed(context, <String?>[
                  for (final TaxVatModel tax in suggestion.vatTax!) tax.name,
                ])
        ),
      ])
        if (words != null) (name: getTranslated(name, context), words: words),
    ];
  }

  void _take(Data suggestion) {
    void write(TextEditingController field, num? figure) {
      if (figure != null) field.text = typed(figure);
    }

    write(draft.form.unitPriceController, suggestion.unitPrice);
    write(draft.form.minimumOrderQuantityController,
        suggestion.minimumOrderQuantity);
    write(draft.form.shippingCostController, suggestion.shippingCost);
    if (!draft.hasKinds) {
      write(draft.kinds.totalQuantityController, suggestion.currentStock);
    }
    if (suggestion.discountType != null) {
      draft.form.setDiscountTypeIndex(
          suggestion.discountType == 'percent' ? _percent : _amount, true);
    }
    write(draft.form.discountController, suggestion.discountAmount);
    if (suggestion.isShippingCostMultil case final int each
        when (each != 0) != draft.form.isMultiply) {
      draft.form.toggleMultiply();
    }
    if (suggestion.vatTax case final List<TaxVatModel> taxes
        when taxes.isNotEmpty) {
      draft.taxes.setAIProductVatTax(taxes);
    }
  }
}
