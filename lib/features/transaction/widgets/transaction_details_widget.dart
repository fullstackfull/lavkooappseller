import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_edit_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/transaction/domain/models/transaction_model.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The whole of one withdrawal request, and what can still be done about it while it waits.
class TransactionDetailsWidget extends StatelessWidget {
  final TransactionModel transactionModel;
  const TransactionDetailsWidget({super.key, required this.transactionModel});

  @override
  Widget build(BuildContext context) => AmountsInWidget(
        currencyCode: transactionModel.currencyCode,
        child: Builder(builder: _content),
      );

  Widget _content(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isAnswered =
        transactionModel.approved == 1 || transactionModel.approved == 2;
    final bool isApproved = transactionModel.approved == 1;

    return LavkooSheetWidget(
      title: getTranslated('withdraw_request', context) ?? '',
      actions: <Widget>[
        if (transactionModel.approved == 0) ...<Widget>[
          OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
              cancelTransaction(context, transactionModel);
            },
            style: OutlinedButton.styleFrom(
                foregroundColor: palette.error,
                side: BorderSide(color: palette.error.withValues(alpha: .5))),
            child: Text(getTranslated('delete_request', context)!),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              showModalBottomSheet<void>(
                backgroundColor: palette.surface,
                isScrollControlled: true,
                context: context,
                builder: (_) => CustomEditDialogWidget(
                    totalEarning: transactionModel.amount ?? 0.0,
                    existingTransaction: transactionModel),
              );
            },
            child: Text(getTranslated('edit_info_bt', context)!),
          ),
        ],
      ],
      child:
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(getTranslated('withdraw_amount', context) ?? '',
            style: robotoRegular.copyWith(
                fontSize: 13.5, color: palette.mutedText)),
        Row(children: <Widget>[
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                  PriceConverter.convertPrice(
                      context, transactionModel.amount ?? 0),
                  style: robotoBold.copyWith(
                      fontSize: 28, height: 1.35, color: palette.text)),
            ),
          ),
          const SizedBox(width: 12),
          WithdrawStatePill(approved: transactionModel.approved),
        ]),
        const SizedBox(height: 14),
        LavkooFactWidget(
            name: getTranslated('transaction_id', context)!,
            value: '#${transactionModel.id}'),
        LavkooFactWidget(
            name: getTranslated('request_time', context) ?? '',
            value: DayNames.dayAndHour(context, transactionModel.createdAt)),
        if (isAnswered &&
            (transactionModel.transactionNote ?? '').isNotEmpty) ...<Widget>[
          const SizedBox(height: 14),
          LavkooNoticeWidget(
            icon: isApproved
                ? Icons.check_circle_outline_rounded
                : Icons.block_rounded,
            color: isApproved ? palette.success : palette.error,
            title: getTranslated(
                isApproved ? 'approve_note' : 'denied_note', context),
            child: Text(transactionModel.transactionNote!),
          ),
        ],
      ]),
    );
  }
}
