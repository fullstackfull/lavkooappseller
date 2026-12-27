import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_rings_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Stands in the middle of a page that waits for its answer.
class CustomLoaderWidget extends StatelessWidget {
  final double height;
  const CustomLoaderWidget({super.key, this.height = 1200});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: Center(child: LavkooRingsWidget(label: getTranslated('loading', context))),
      );
}
