import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_flag_widget.dart';

/// The flag of a market. A market without one is known by its name alone.
class MarketFlagWidget extends StatelessWidget {
  const MarketFlagWidget({super.key, required this.code, this.width = 24});

  final String code;
  final double width;

  @override
  Widget build(BuildContext context) =>
      LavkooFlagWidget(code: code, width: width);
}
