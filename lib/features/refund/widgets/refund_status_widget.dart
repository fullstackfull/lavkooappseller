import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where a refund stands, in the same colour wherever it is said.
class RefundStatusWidget extends StatelessWidget {
  const RefundStatusWidget({super.key, required this.status});

  final String? status;

  static Color colorOf(BuildContext context, String? status) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return switch (status?.toLowerCase()) {
      'pending' => palette.warning,
      'approved' || 'refunded' => palette.success,
      _ => palette.error,
    };
  }

  @override
  Widget build(BuildContext context) => LavkooPillWidget(
      text: getTranslated(status, context) ?? '',
      color: colorOf(context, status));
}
