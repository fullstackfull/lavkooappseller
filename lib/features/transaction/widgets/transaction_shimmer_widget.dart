import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';

class TransactionShimmerWidget extends StatelessWidget {
  const TransactionShimmerWidget({super.key, this.count = 8});

  final int count;

  @override
  Widget build(BuildContext context) => LavkooBonesWidget(
      height: 78,
      count: count,
      padding: const EdgeInsets.symmetric(horizontal: 16));
}
