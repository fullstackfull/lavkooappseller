import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_stack_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/temporary_cart_for_customer_model.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/hold_order_product_list_popup.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/spike_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A sale put aside: whose it is, since when, how much, and one touch to go on with it. The one on top of the spike
/// shows its goods and has the lit button.
class HoldOrderItemWidget extends StatelessWidget {
  const HoldOrderItemWidget({
    super.key,
    required this.customerCard,
    required this.name,
    required this.index,
    required this.isOnTop,
    required this.isLast,
  });

  final TemporaryCartListModel customerCard;
  final String name;

  /// Its place among the held sales.
  final int index;
  final bool isOnTop;
  final bool isLast;

  void _goOn(BuildContext context) {
    context.read<CartController>().resumeHoldOrder(customerCard, index);
    Navigator.of(context).pop();
  }

  void _showItsGoods(BuildContext page) => showLavkooSheet<void>(
      page,
      (BuildContext sheet) => HoldOrderProductListPopup(
            sale: customerCard,
            name: name,
            onGoOn: () {
              Navigator.pop(sheet);
              _goOn(page);
            },
          ));

  Future<void> _askToThrowAway(BuildContext context) =>
      LavkooAskWidget.show(context,
          title: getTranslated('throw_the_sale_away', context)!,
          note: getTranslated('throw_the_sale_away_note', context)!,
          action: getTranslated('delete', context)!,
          onYes: () => context.read<CartController>().removeCartItem(index));

  @override
  Widget build(BuildContext context) => SpikeWidget(
        isOnTop: isOnTop,
        isLast: isLast,
        child: LavkooPaneWidget(
          outline: const LavkooReceiptBorder(),
          padding: const EdgeInsetsDirectional.fromSTEB(
              SpikeWidget.room, 16, 12, 22),
          onTap: () => _goOn(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _whoseAndHowMuch(context),
              const SizedBox(height: 12),
              _ways(context),
            ],
          ),
        ),
      );

  Widget _whoseAndHowMuch(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet =
        LavkooType.note.copyWith(color: palette.secondText);
    final String phone = customerCard.phoneNumber ?? '';

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LavkooNameText(name,
                maxLines: 2,
                style: LavkooType.title.copyWith(color: palette.text)),
            const SizedBox(height: 2),
            if (customerCard.heldAt case final DateTime since)
              Text(DayNames.ago(context, since), style: quiet)
            else
              Text(
                  '${getTranslated('hold_Id', context)}${customerCard.userIndex ?? index + 1}',
                  style: quiet),
            if (phone.contains(RegExp('[1-9]')))
              Text(phone, textDirection: TextDirection.ltr, style: quiet),
          ],
        ),
      ),
      const SizedBox(width: 12),
      LavkooFigureText(PriceConverter.convertPrice(context, customerCard.worth),
          size: isOnTop ? 30 : 22, color: palette.text),
    ]);
  }

  Widget _ways(BuildContext context) => Row(children: <Widget>[
        Expanded(child: _Goods(sale: customerCard, onTap: () => _showItsGoods(context))),
        LavkooIconButtonWidget(
          icon: Icons.delete_outline_rounded,
          label: getTranslated('throw_the_sale_away', context)!,
          color: LavkooPalette.of(context).error,
          onTap: () => _askToThrowAway(context),
        ),
        const SizedBox(width: 4),
        if (isOnTop)
          FilledButton(
              onPressed: () => _goOn(context),
              child: Text(getTranslated('resume', context)!))
        else
          OutlinedButton(
              onPressed: () => _goOn(context),
              child: Text(getTranslated('resume', context)!)),
      ]);
}

/// The goods of the sale: their pictures and how many pieces, to be touched for the whole list.
class _Goods extends StatelessWidget {
  const _Goods({required this.sale, required this.onTap});

  final TemporaryCartListModel sale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final List<String> pictures = <String>[
      for (final CartModel line in sale.lines)
        if (line.product?.thumbnailFullUrl?.path case final String url
            when url.isNotEmpty)
          url,
    ];
    final int pieces = sale.lines
        .fold(0, (int sum, CartModel line) => sum + (line.quantity ?? 0));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(LavkooShape.inner),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: LavkooShape.touch),
        child: Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            if (pictures.isNotEmpty)
              LavkooPhotoStackWidget(
                  urls: pictures,
                  count: sale.lines.length,
                  shown: 2,
                  size: 40),
            Text(Counted.pieces.inWords(context, pieces),
                style: LavkooType.small
                    .copyWith(color: LavkooPalette.of(context).accent)),
          ],
        ),
      ),
    );
  }
}
