import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The papers of the payment: what the customer wrote about a transfer they made, and what was paid or
/// given back after an edit. Nothing for an order that has neither.
class PaymentStatusWidget extends StatelessWidget {
  const PaymentStatusWidget({super.key, required this.line});

  /// Any line of the order: each carries the payments of the whole.
  final OrderDetailsModel line;

  @override
  Widget build(BuildContext context) {
    final Order order = line.order!;
    final OfflinePayments? transfer = order.offlinePayments;
    final List<EditOrderPaymentHistoryModel> afterEdits =
        line.editOrderPaymentHistory ?? const <EditOrderPaymentHistoryModel>[];
    if (transfer == null && afterEdits.isEmpty) return const SizedBox.shrink();

    return LavkooGroupWidget(
      title: getTranslated('payment', context)!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (transfer != null)
            _Written(
              title: getTranslated('customer_payment_info', context)!,
              names: transfer.infoKey,
              values: transfer.infoValue,
              isChecked: order.paymentStatus == 'paid' ||
                  order.paymentMethod != 'offline_payment',
            ),
          if (transfer != null && afterEdits.isNotEmpty)
            const LavkooDottedLineWidget(height: 29),
          if (afterEdits.isNotEmpty)
            Text(getTranslated('another_payment_info', context)!,
                style: LavkooType.label
                    .copyWith(color: LavkooPalette.of(context).text)),
          for (final EditOrderPaymentHistoryModel payment in afterEdits)
            _AfterAnEdit(payment: payment),
        ],
      ),
    );
  }
}

/// A difference that was collected or given back, how, and whether it is settled.
class _AfterAnEdit extends StatelessWidget {
  const _AfterAnEdit({required this.payment});

  final EditOrderPaymentHistoryModel payment;

  @override
  Widget build(BuildContext context) {
    final double due = payment.orderDueAmount ?? 0;
    final double returned = payment.orderReturnAmount ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (due > 0)
          _Slip(
            name: payment.orderDuePaymentStatus == 'unpaid' ? 'due' : 'pay_by',
            method: payment.orderDuePaymentMethod,
            amount: due,
            status: payment.orderDuePaymentStatus,
            isSettled: payment.orderDuePaymentStatus == 'paid',
          ),
        if (payment.orderDuePaymentInfo != null)
          _Written(
            title: getTranslated('receiving_account_details', context)!,
            names: payment.orderDuePaymentInfo!.infoKey,
            values: payment.orderDuePaymentInfo!.infoValue,
            isChecked: payment.orderDuePaymentMethod != 'offline_payment' ||
                payment.orderDuePaymentStatus == 'paid',
          ),
        if (returned > 0)
          _Slip(
            name:
                payment.orderReturnPaymentStatus == 'paid' ? 'paid_by' : 'pay_by',
            method: payment.orderReturnPaymentMethod,
            amount: returned,
            status: payment.orderReturnPaymentStatus,
            isSettled: const <String>{'returned', 'paid'}
                .contains(payment.orderReturnPaymentStatus),
          ),
        if (payment.orderReturnPaymentInfo != null)
          _Written(
            title: getTranslated('sending_account_details', context)!,
            names: payment.orderReturnPaymentInfo!.infoKey,
            values: payment.orderReturnPaymentInfo!.infoValue,
          ),
      ],
    );
  }
}

class _Slip extends StatelessWidget {
  const _Slip({
    required this.name,
    required this.method,
    required this.amount,
    required this.status,
    required this.isSettled,
  });

  final String name;
  final String? method;
  final double amount;
  final String? status;
  final bool isSettled;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: LavkooFairLineWidget(
        words: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
                <String?>[
                  getTranslated(name, context),
                  if (method != null) getTranslated(method, context),
                ].nonNulls.join(' '),
                style: LavkooType.note.copyWith(color: palette.text)),
            Text(getTranslated(status ?? '', context) ?? '',
                style: LavkooType.small.copyWith(
                    color: isSettled ? palette.success : palette.warning)),
          ],
        ),
        figure: LavkooFigureText(PriceConverter.convertPrice(context, amount),
            size: 21, color: palette.text),
      ),
    );
  }
}

/// What somebody filled in about a transfer, name by name.
class _Written extends StatelessWidget {
  const _Written({
    required this.title,
    required this.names,
    required this.values,
    this.isChecked = true,
  });

  final String title;
  final List<dynamic>? names;
  final List<dynamic>? values;
  final bool isChecked;

  /// The number of the way it was paid means nothing to a reader.
  static const String _notToBeRead = 'method id';

  /// The platform names its fields itself; the usual ones have a word in both languages.
  String _inWords(BuildContext context, String name) {
    final String words = getTranslated(name, context) ?? name;
    return words == name ? name.replaceAll('_', ' ').toCapitalized() : words;
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<dynamic> given = values ?? const <dynamic>[];

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(
          color: palette.fill,
          borderRadius: BorderRadius.circular(LavkooShape.input)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title,
              style: LavkooType.label.copyWith(color: palette.secondText)),
          const SizedBox(height: 4),
          for (final (int index, dynamic name)
              in (names ?? const <dynamic>[]).indexed)
            if (index < given.length &&
                '$name'.replaceAll('_', ' ') != _notToBeRead)
              LavkooFactWidget(
                name: _inWords(context, '$name'),
                valueWidget: Text('${given[index]}',
                    textAlign: TextAlign.end,
                    style: LavkooType.label.copyWith(color: palette.text)),
              ),
          if (!isChecked)
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 4),
              child: Text(
                  getTranslated(
                      'this_payment_has_not_been_verified_yet', context)!,
                  style: LavkooType.note.copyWith(color: palette.warning)),
            ),
        ],
      ),
    );
  }
}
