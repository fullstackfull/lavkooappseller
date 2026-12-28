import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_edit_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/shop/helper/words_of_a_field.dart';
import 'package:syriacosmeticsmanger/features/transaction/domain/models/transaction_model.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The whole of one withdrawal request on the paper it leaves behind, with the stamp of its answer, and
/// what can still be done about it while it waits.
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
    final WithdrawAnswer answer = WithdrawAnswer.of(transactionModel.approved);

    return LavkooSheetWidget(
      title: getTranslated('withdraw_request', context)!,
      actions: <Widget>[
        if (answer == WithdrawAnswer.none) ...<Widget>[
          OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
              cancelTransaction(context, transactionModel);
            },
            style: OutlinedButton.styleFrom(
                foregroundColor: palette.error,
                side: BorderSide(color: palette.error.withValues(alpha: .5))),
            child: Text(getTranslated('delete_request', context)!, textAlign: TextAlign.center),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              showLavkooSheet<void>(
                  context,
                  (_) => CustomEditDialogWidget(
                      totalEarning: transactionModel.amount ?? 0.0,
                      existingTransaction: transactionModel));
            },
            child: Text(getTranslated('edit_info_bt', context)!),
          ),
        ],
      ],
      child: LavkooReceiptWidget(
        head: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(getTranslated('withdraw_amount', context)!,
                style: LavkooType.note.copyWith(color: palette.secondText)),
            LavkooCountWidget(
                PriceConverter.convertPrice(
                    context, transactionModel.amount ?? 0),
                size: 44,
                markColor: palette.accent),
          ],
        ),
        lines: <Widget>[
          for (final MapEntry<String, String> way in _wayOut(context).entries)
            LavkooFactWidget(name: way.key, value: way.value),
          LavkooFactWidget(
              name: getTranslated('transaction_id', context)!,
              value: '${transactionModel.id}'),
          LavkooFactWidget(
              name: getTranslated('request_time', context)!,
              value: DayNames.dayAndHour(context, transactionModel.createdAt)),
        ],
        foot: _answered(context, answer),
      ),
    );
  }

  /// Where the money was asked to go: the way, then what that way needed to know.
  Map<String, String> _wayOut(BuildContext context) {
    final Map<String, dynamic> asked = transactionModel
            .withdrawalMethodFields ??
        const <String, dynamic>{};

    return <String, String>{
      if (asked['method_name'] != null)
        getTranslated('withdrawn_method', context)!:
            nameOfWay('${asked['method_name']}', context),
      for (final MapEntry<String, dynamic> field in asked.entries)
        if (field.key != 'method_name' && field.value != null)
          nameOfField(field.key, context): '${field.value}',
    };
  }

  Widget _answered(BuildContext context, WithdrawAnswer answer) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String note = transactionModel.transactionNote ?? '';

    return Column(children: <Widget>[
      const LavkooDottedLineWidget(),
      Row(spacing: 16, children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (note.isNotEmpty && answer != WithdrawAnswer.none)
                Text(
                    getTranslated(
                        answer == WithdrawAnswer.yes
                            ? 'approve_note'
                            : 'denied_note',
                        context)!,
                    style: LavkooType.label.copyWith(color: palette.text)),
              Text(
                  note.isNotEmpty && answer != WithdrawAnswer.none
                      ? note
                      : getTranslated(
                          'withdraw_answer_${answer.word}', context)!,
                  style: LavkooType.note
                      .copyWith(height: 1.5, color: palette.secondText)),
            ],
          ),
        ),
        LavkooStampWidget(
            words: getTranslated(answer.word, context)!,
            icon: answer.icon,
            color: answer.colour(palette)),
      ]),
    ]);
  }
}
