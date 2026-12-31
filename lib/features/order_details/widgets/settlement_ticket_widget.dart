import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ticket_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/order_step_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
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
      if (due > 0 &&
          edit.orderDuePaymentStatus != 'paid' &&
          edit.orderDuePaymentMethod == 'cash_on_delivery')
        _Ticket(
          title: getTranslated('amount_due', context)!,
          note: getTranslated('cash_is_collected_at_the_door', context)!,
          amount: due,
          action: OutlinedButton(
            onPressed: () =>
                RecordCashSheetWidget.show(context, order, amount: due),
            child: Text(getTranslated('record_the_cash', context)!),
          ),
        ),
      if (due > 0 &&
          edit.orderDuePaymentStatus != 'paid' &&
          edit.orderDuePaymentMethod != 'cash_on_delivery')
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
          action: OutlinedButton(
            onPressed: () => ReturnDifferenceSheetWidget.show(context, order,
                amount: toReturn),
            child: Text(getTranslated('return_the_difference', context)!),
          ),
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

/// Writes down that the shop has the cash an edit added to the order.
class RecordCashSheetWidget extends StatelessWidget {
  const RecordCashSheetWidget(
      {super.key, required this.order, required this.amount});

  final Order order;
  final double amount;

  static Future<void> show(BuildContext context, Order order,
          {required double amount}) =>
      showLavkooSheet<void>(
          context, (_) => RecordCashSheetWidget(order: order, amount: amount));

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('record_the_cash', context)!,
        action: getTranslated('record_the_cash', context)!,
        icon: Icons.payments_outlined,
        done: getTranslated('cash_was_recorded', context)!,
        refused: getTranslated('cash_was_not_recorded', context)!,
        onDeed: () => context
            .read<OrderEditController>()
            .recordCashOfDifference(order.id!),
        about: (_, __) => _Difference(order: order, amount: amount),
        child: Text(getTranslated('record_the_cash_ask', context)!,
            style: _wordsOf(context)),
      );
}

/// Gives the customer back what an edit made the order cheaper by. The amount is the one the order owes and is
/// not typed: only the way it goes and what is known of it.
class ReturnDifferenceSheetWidget extends StatefulWidget {
  const ReturnDifferenceSheetWidget(
      {super.key, required this.order, required this.amount});

  final Order order;
  final double amount;

  static Future<void> show(BuildContext context, Order order,
          {required double amount}) =>
      showLavkooSheet<void>(context,
          (_) => ReturnDifferenceSheetWidget(order: order, amount: amount));

  @override
  State<ReturnDifferenceSheetWidget> createState() =>
      _ReturnDifferenceSheetWidgetState();
}

class _ReturnDifferenceSheetWidgetState
    extends State<ReturnDifferenceSheetWidget> {
  final TextEditingController _note = TextEditingController();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  /// A guest has no wallet, and a shop may have closed its wallets.
  late final bool _hasWallet = !(widget.order.isGuest ?? false) &&
      (context.read<SplashController>().configModel?.walletStatus ?? false);
  late bool _isToWallet = _hasWallet;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('return_the_difference', context)!,
        action: getTranslated('return_the_difference', context)!,
        icon: Icons.undo_rounded,
        done: getTranslated('difference_was_returned', context)!,
        refused: getTranslated('difference_did_not_go_back', context)!,
        filled: (_isToWallet, _note.text),
        mayGo: () => _form.currentState!.validate(),
        onDeed: () => context.read<OrderEditController>().returnDifference(
            widget.order.id!,
            amount: widget.amount,
            isToWallet: _isToWallet,
            note: _note.text.trim()),
        about: (_, __) =>
            _Difference(order: widget.order, amount: widget.amount),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (_hasWallet)
                LavkooFieldWidget(
                  name: getTranslated('where_does_the_difference_go', context)!,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: LavkooSegmentsWidget<bool>(
                    segments: <bool, String>{
                      true: getTranslated(
                          'into_the_wallet_of_the_customer', context)!,
                      false: getTranslated('handed_over_by_the_shop', context)!,
                    },
                    chosen: _isToWallet,
                    onChosen: (bool isToWallet) =>
                        setState(() => _isToWallet = isToWallet),
                  ),
                ),
              Text(
                  getTranslated(
                      _isToWallet
                          ? 'difference_goes_into_the_wallet_note'
                          : 'difference_is_handed_over_note',
                      context)!,
                  style: _wordsOf(context)),
              const SizedBox(height: 18),
              LavkooFieldWidget(
                name: getTranslated('how_was_it_handed_over', context)!,
                isRequired: true,
                margin: EdgeInsets.zero,
                child: TextFormField(
                  controller: _note,
                  maxLength: 255,
                  textCapitalization: TextCapitalization.sentences,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                      counterText: '',
                      hintText: getTranslated(
                          'how_was_it_handed_over_hint', context)),
                  validator: (String? note) => note?.trim().isNotEmpty ?? false
                      ? null
                      : getTranslated(
                          'write_how_the_customer_gets_it', context),
                ),
              ),
            ],
          ),
        ),
      );
}

TextStyle _wordsOf(BuildContext context) =>
    LavkooType.words(15, FontWeight.w500, LavkooPalette.of(context).secondText)
        .copyWith(height: 1.6);

/// The order, and the amount that is settled.
class _Difference extends StatelessWidget {
  const _Difference({required this.order, required this.amount});

  final Order order;
  final double amount;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            OrderInShortWidget(order: order),
            const SizedBox(height: 14),
            AmountsInWidget(
              currencyCode: order.currencyCode,
              child: Builder(
                builder: (BuildContext context) => LavkooFigureText(
                    PriceConverter.convertPrice(context, amount),
                    size: 32,
                    color: LavkooPalette.of(context).text),
              ),
            ),
          ],
        ),
      );
}
