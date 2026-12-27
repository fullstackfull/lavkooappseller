import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart' show Get;
import 'package:syriacosmeticsmanger/features/transaction/controllers/transaction_controller.dart';
import 'package:syriacosmeticsmanger/features/transaction/domain/models/transaction_model.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_details_widget.dart';
import 'package:syriacosmeticsmanger/features/wallet/controllers/wallet_controller.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One request to take money out: what was asked for and how it was answered, then its number and when.
class TransactionWidget extends StatelessWidget {
  final TransactionModel transactionModel;
  const TransactionWidget({super.key, required this.transactionModel});

  @override
  Widget build(BuildContext context) => AmountsInWidget(
        currencyCode: transactionModel.currencyCode,
        child: Builder(builder: _content),
      );

  Widget _content(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 16, 13),
      corner: 20,
      onTap: () => _onTap(context),
      child: Column(children: <Widget>[
        Row(children: <Widget>[
          Expanded(
            child: Text(
                PriceConverter.convertPrice(context, transactionModel.amount),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(fontSize: 17, color: palette.text)),
          ),
          const SizedBox(width: 12),
          WithdrawStatePill(approved: transactionModel.approved),
        ]),
        const SizedBox(height: 4),
        Row(children: <Widget>[
          Expanded(
            child: Text(
              '#${transactionModel.id} · ${DayNames.dayAndHour(context, transactionModel.createdAt)}',
              style: robotoRegular.copyWith(
                  fontSize: 13, color: palette.mutedText),
            ),
          ),
          if (transactionModel.approved != 1 && transactionModel.approved != 2)
            TextButton(
              onPressed: () => cancelTransaction(context, transactionModel),
              style: TextButton.styleFrom(
                foregroundColor: palette.error,
                minimumSize: const Size(LavkooShape.touch, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Text(getTranslated('cancel', context)!),
            ),
        ]),
      ]),
    );
  }

  void _onTap(BuildContext context) {
    showModalBottomSheet<void>(
      backgroundColor: LavkooPalette.of(context).surface,
      isScrollControlled: true,
      context: context,
      builder: (_) =>
          TransactionDetailsWidget(transactionModel: transactionModel),
    );
  }
}

/// How the request was answered.
class WithdrawStatePill extends StatelessWidget {
  const WithdrawStatePill({super.key, required this.approved});

  final int? approved;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final (String word, Color color) = switch (approved) {
      1 => ('approved', palette.success),
      2 => ('denied', palette.error),
      _ => ('pending', palette.warning),
    };

    return LavkooPillWidget(text: getTranslated(word, context)!, color: color);
  }
}

void cancelTransaction(
    BuildContext context, TransactionModel transactionModel) {
  showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Consumer<WalletController>(
          builder: (context, walletController, child) {
            return ConfirmationDialogWidget(
              icon: Images.deleteIcon,
              description: getTranslated('are_you_sure_you_want', context),
              refund: false,
              isLoading: walletController.isLoading,
              onYesPressed: () {
                walletController.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : walletController
                        .closeWithdrawRequest(transactionModel.id ?? 0,
                            transactionModel.amount.toString())
                        .then((value) {
                        if (value.response?.statusCode == 200) {
                          Navigator.pop(Get.context!);
                          Provider.of<TransactionController>(Get.context!,
                                  listen: false)
                              .getTransactionList(Get.context!, 'all', '', '');
                          showCustomSnackBarWidget(
                              getTranslated(
                                  'withdraw_request_deleted', Get.context!),
                              Get.context!,
                              isError: false);
                        }
                      });
              },
            );
          },
        );
      });
}
