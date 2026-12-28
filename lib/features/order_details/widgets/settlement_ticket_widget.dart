import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ticket_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/order_step_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What an edit left open between the shop and the customer: a difference they still owe, or one that goes
/// back to them. Nothing where the order was not edited or the difference was settled.
class SettlementTicketWidget extends StatelessWidget {
  const SettlementTicketWidget({super.key, required this.line});

  /// Any line of the order: each carries its last edit.
  final OrderDetailsModel line;

  @override
  Widget build(BuildContext context) {
    final Order order = line.order!;
    final OrderEditHistory? edit = line.latestEditHistory;
    if (order.editedStatus != 1 || edit == null) return const SizedBox.shrink();

    final double due = edit.orderDueAmount ?? 0;
    final double toReturn = edit.orderReturnAmount ?? 0;

    return Column(children: <Widget>[
      if (due > 0 && edit.orderDuePaymentMethod != 'cash_on_delivery')
        _Ticket(
          title: getTranslated('amount_due', context)!,
          note: getTranslated(
              'after_editing_the_order_amount_has_increased', context)!,
          amount: due,
          action: OutlinedButton(
            onPressed: () => SwitchToCashSheetWidget.show(context, order),
            child: Text(getTranslated('switch_to_cod', context)!),
          ),
        ),
      if (toReturn > 0 && edit.orderReturnPaymentStatus != 'returned')
        _Ticket(
          title: getTranslated('need_to_return', context)!,
          note: getTranslated(
              'the_order_amount_was_reduced_after_editing', context)!,
          amount: toReturn,
        ),
    ]);
  }
}

class _Ticket extends StatelessWidget {
  const _Ticket({
    required this.title,
    required this.note,
    required this.amount,
    this.action,
  });

  final String title;
  final String note;
  final double amount;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooTicketWidget(
      margin: const EdgeInsets.only(bottom: 12),
      worth: FittedBox(
        fit: BoxFit.scaleDown,
        child: LavkooFigureText(PriceConverter.convertPrice(context, amount),
            size: 24, color: palette.text),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: LavkooType.title.copyWith(color: palette.warning)),
          const SizedBox(height: 4),
          Text(note,
              style: LavkooType.note
                  .copyWith(height: 1.5, color: palette.secondText)),
          if (action != null)
            Padding(padding: const EdgeInsets.only(top: 12), child: action),
        ],
      ),
    );
  }
}

/// Asks before the difference of an edited order is collected in cash when it arrives.
class SwitchToCashSheetWidget extends StatelessWidget {
  const SwitchToCashSheetWidget({super.key, required this.order});

  final Order order;

  static Future<void> show(BuildContext context, Order order) =>
      showLavkooSheet<void>(
          context, (_) => SwitchToCashSheetWidget(order: order));

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('switch_to_cash_on_delivery', context)!,
        action: getTranslated('cash_on_delivery_cod', context)!,
        icon: Icons.payments_outlined,
        done: getTranslated('switched_to_cash_on_delivery', context)!,
        refused: getTranslated('order_did_not_move', context)!,
        onDeed: () =>
            context.read<OrderEditController>().switchToCod(order.id!),
        about: (BuildContext context, bool isDone) => Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: OrderInShortWidget(order: order),
        ),
        child: Text(
            getTranslated(
                'before_switching_this_order_to_cash_on_delivery', context)!,
            style: LavkooType.words(
                    15, FontWeight.w500, LavkooPalette.of(context).secondText)
                .copyWith(height: 1.6)),
      );
}
