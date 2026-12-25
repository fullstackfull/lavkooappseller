import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/pos_product_list_widget.dart';

class PosProductShimmerWidget extends StatelessWidget {
  const PosProductShimmerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return PosProductGridWidget(
      itemCount: 8,
      itemBuilder: (BuildContext context, int index) =>
          const LavkooBonesWidget(height: 210, padding: EdgeInsets.zero),
    );
  }
}
