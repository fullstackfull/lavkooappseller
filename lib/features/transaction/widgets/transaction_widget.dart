import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/transaction/controllers/transaction_controller.dart';
import 'package:syriacosmeticsmanger/features/transaction/domain/models/transaction_model.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_details_widget.dart';
import 'package:syriacosmeticsmanger/features/wallet/controllers/wallet_controller.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One request to take money out, beside the road of them all: the mark of its answer, how much, and when.
class TransactionWidget extends StatelessWidget {
  final TransactionModel transactionModel;

  /// How the road goes on to the request before this one.
  final LavkooRoadOn on;
  const TransactionWidget(
      {super.key, required this.transactionModel, this.on = LavkooRoadOn.ends});

  @override
  Widget build(BuildContext context) => AmountsInWidget(
        currencyCode: transactionModel.currencyCode,
        child: Builder(builder: _content),
      );

  Widget _content(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final WithdrawAnswer answer = WithdrawAnswer.of(transactionModel.approved);

    return LavkooWaysideWidget(
      on: on,
      mark: LavkooStateMark(answer.mark, size: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          LavkooPressWidget(
            onTap: () => showLavkooSheet<void>(
                context,
                (_) => TransactionDetailsWidget(
                    transactionModel: transactionModel)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: LavkooShape.touch),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LavkooFairLineWidget(
                    words:
                        WithdrawStatePill(approved: transactionModel.approved),
                    figure: LavkooFigureText(
                        PriceConverter.convertPrice(
                            context, transactionModel.amount),
                        size: 23,
                        markColor: palette.accent),
                  ),
                  const SizedBox(height: 4),
                  Text(DayNames.dayAndHour(context, transactionModel.createdAt),
                      style:
                          LavkooType.note.copyWith(color: palette.mutedText)),
                ],
              ),
            ),
          ),
          if (answer == WithdrawAnswer.none)
            TextButton(
              onPressed: () => cancelTransaction(context, transactionModel),
              style: TextButton.styleFrom(
                  foregroundColor: palette.error,
                  minimumSize: const Size(LavkooShape.touch, 44),
                  padding: EdgeInsets.zero),
              child: Text(getTranslated('delete_request', context)!),
            ),
        ],
      ),
    );
  }
}

/// What the platform said to a request for money.
enum WithdrawAnswer {
  none('pending', LavkooState.waiting, Icons.hourglass_empty_rounded),
  yes('approved', LavkooState.delivered, Icons.check_rounded),
  no('denied', LavkooState.gone, Icons.close_rounded);

  const WithdrawAnswer(this.word, this.mark, this.icon);

  final String word;
  final LavkooState mark;
  final IconData icon;

  static WithdrawAnswer of(int? approved) =>
      switch (approved) { 1 => yes, 2 => no, _ => none };

  Color colour(LavkooPalette palette) => switch (this) {
        yes => palette.success,
        no => palette.error,
        none => palette.warning,
      };
}

/// How the request was answered, in a word.
class WithdrawStatePill extends StatelessWidget {
  const WithdrawStatePill({super.key, required this.approved});

  final int? approved;

  @override
  Widget build(BuildContext context) {
    final WithdrawAnswer answer = WithdrawAnswer.of(approved);

    return LavkooPillWidget(
        text: getTranslated(answer.word, context)!,
        color: answer.colour(LavkooPalette.of(context)));
  }
}

/// Takes a request back that nobody has answered yet, once it was asked whether that is meant.
void cancelTransaction(
        BuildContext context, TransactionModel transactionModel) =>
    LavkooAskWidget.show(
      context,
      title: getTranslated('delete_request', context)!,
      note: getTranslated('are_you_sure_you_want', context)!,
      action: getTranslated('delete_request', context)!,
      onYes: () => _takeBack(transactionModel),
    );

Future<void> _takeBack(TransactionModel transactionModel) async {
  final ApiResponse answer =
      await Provider.of<WalletController>(Get.context!, listen: false)
          .closeWithdrawRequest(
              transactionModel.id ?? 0, transactionModel.amount.toString());
  if (answer.response?.statusCode != 200) return;

  Provider.of<TransactionController>(Get.context!, listen: false)
      .getTransactionList(Get.context!, 'all', '', '');
  showCustomSnackBarWidget(
      getTranslated('withdraw_request_deleted', Get.context!), Get.context!,
      isError: false);
}
