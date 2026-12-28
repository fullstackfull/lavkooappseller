import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/features/transaction/controllers/transaction_controller.dart';
import 'package:syriacosmeticsmanger/features/transaction/domain/models/transaction_model.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_widget.dart';

/// The newest withdrawal requests along one road, as many as are asked for.
class WalletTransactionListViewWidget extends StatelessWidget {
  final TransactionController? transactionProvider;
  final int? limit;
  const WalletTransactionListViewWidget(
      {super.key, this.transactionProvider, this.limit});

  @override
  Widget build(BuildContext context) {
    final List<TransactionModel> all = transactionProvider!.transactionList!;
    final List<TransactionModel> shown = all.take(limit ?? all.length).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(children: <Widget>[
        for (final (int index, TransactionModel request) in shown.indexed)
          TransactionWidget(
              transactionModel: request,
              on: index == shown.length - 1
                  ? LavkooRoadOn.ends
                  : LavkooRoadOn.travelled),
      ]),
    );
  }
}
