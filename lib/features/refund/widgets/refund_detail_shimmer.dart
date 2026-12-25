import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';

class RefundDetailShimmer extends StatelessWidget {
  const RefundDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) => const LavkooBonesWidget(height: 170, count: 4, padding: EdgeInsets.fromLTRB(16, 4, 16, 0));
}
