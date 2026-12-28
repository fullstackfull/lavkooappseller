import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where a request for money stands: how it is drawn, and which word says it.
enum RefundStand {
  waiting('pending', LavkooState.waiting),
  approved('approved', LavkooState.confirmed),
  refunded('refunded', LavkooState.delivered),
  rejected('rejected', LavkooState.gone);

  const RefundStand(this.word, this.mark);

  /// As the server writes it, which is also the name of its word.
  final String word;
  final LavkooState mark;

  static RefundStand of(String? status) => values.firstWhere(
        (RefundStand stand) => stand.word == status?.toLowerCase(),
        orElse: () => waiting,
      );

  Color colorOf(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return switch (this) {
      waiting => palette.warning,
      approved => palette.secondText,
      refunded => palette.success,
      rejected => palette.error,
    };
  }
}
