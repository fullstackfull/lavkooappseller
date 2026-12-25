import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';

/// The page of an order while it is on its way: one tall slab and the groups under it.
class OrderDetailsShimmer extends StatelessWidget {
  const OrderDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: Column(children: <Widget>[
        LavkooBonesWidget(
            height: 190, count: 1, padding: EdgeInsets.fromLTRB(16, 4, 16, 16)),
        LavkooBonesWidget(
            height: 140,
            count: 4,
            padding: EdgeInsets.symmetric(horizontal: 16)),
      ]),
    );
  }
}
