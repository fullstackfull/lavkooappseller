import 'package:syriacosmeticsmanger/common/basewidgets/dropdown_decorator_widget.dart';

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

class CustomDropDownItemWidget extends StatelessWidget {
  final String? title;
  final Widget? widget;
  final double? borderRadius;
  const CustomDropDownItemWidget({super.key, this.title, this.widget, this.borderRadius});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: 4),
      child: DropdownDecoratorWidget(title: title, child: widget ?? const SizedBox()),
    );
  }
}
