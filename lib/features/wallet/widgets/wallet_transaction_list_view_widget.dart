import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/transaction/controllers/transaction_controller.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_widget.dart';

/// The newest withdrawal requests, as many as are asked for.
class WalletTransactionListViewWidget extends StatelessWidget {
  final TransactionController? transactionProvider;
  final int? limit;
  const WalletTransactionListViewWidget(
      {super.key, this.transactionProvider, this.limit});

  @override
  Widget build(BuildContext context) {
    final items = transactionProvider!.transactionList!;

    return Column(children: <Widget>[
      for (final (int index, item)
          in items.take(limit ?? items.length).indexed)
        TransactionWidget(transactionModel: item).animateListEntrance(index),
    ]);
  }
}
