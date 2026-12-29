import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

/// What a changed order comes to, as the server reckons it.
@immutable
class OrderEditSum {
  const OrderEditSum(
      {required this.amount, required this.due, required this.goesBack});

  OrderEditSum.fromJson(Map<dynamic, dynamic> json)
      : amount = doubleOf(json['order_amount']) ?? 0,
        due = doubleOf(json['edit_due_amount']) ?? 0,
        goesBack = doubleOf(json['order_return_amount']) ?? 0;

  final double amount;

  /// What the customer still has to pay of it.
  final double due;

  /// What the customer paid too much.
  final double goesBack;
}
