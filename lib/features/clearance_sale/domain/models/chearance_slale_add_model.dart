import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';

class ClearanceSaleAddModel {
  int? id;
  String? type;
  double? amount;
  bool? isWrongAmount;
  TextEditingController amountController;

  /// The money of the product, which a fixed amount in [amountController] is typed in.
  ProductMoney? money;

  ClearanceSaleAddModel(
      {this.id,
      this.type,
      this.amount,
      this.isWrongAmount,
      required this.amountController,
      this.money});
}
