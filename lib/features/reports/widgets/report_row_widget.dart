import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// One figure of a report and what it is called.
class ReportRowWidget extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const ReportRowWidget(
      {super.key, required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) => LavkooFactWidget(
      name: getTranslated(label, context) ?? label,
      value: value,
      color: valueColor);
}
