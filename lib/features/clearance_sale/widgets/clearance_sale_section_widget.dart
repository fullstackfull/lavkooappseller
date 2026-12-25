import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class ClearanceSaleSectionWidget extends StatelessWidget {
  final String title;
  final List<Widget> childrens;
  const ClearanceSaleSectionWidget({super.key, required this.title, required this.childrens});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
          child: Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge))),

      Container(
        decoration: LavkooShape.paper(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: childrens,
        ),
      ),
    ],
    );
  }
}