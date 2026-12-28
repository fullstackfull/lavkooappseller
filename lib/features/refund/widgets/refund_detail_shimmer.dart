import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';

/// A request while it is read: its stage, the letter, the goods.
class RefundDetailShimmer extends StatelessWidget {
  const RefundDetailShimmer({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        children: const <Widget>[
          LavkooBonesWidget(
              of: LavkooBones.stage, height: 240, padding: EdgeInsets.zero),
          SizedBox(height: 18),
          LavkooBonesWidget(
              of: LavkooBones.row, count: 1, padding: EdgeInsets.zero),
          SizedBox(height: 12),
          LavkooBonesWidget(height: 96, count: 2, padding: EdgeInsets.zero),
        ],
      );
}
