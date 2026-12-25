import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';

class FilterIconWidget extends StatelessWidget {
  final int? filterCount;
  final double? height;
  final double? width;
  final GestureTapCallback? onTap;

  const FilterIconWidget({super.key, this.filterCount = 0, required this.onTap, this.height = 40, this.width = 40});

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: (filterCount ?? 0) > 0,
      label: Text('$filterCount'),
      backgroundColor: LavkooPalette.of(context).error,
      child: LavkooIconButtonWidget(
        icon: Icons.tune_rounded,
        label: getTranslated('filter_data', context) ?? '',
        onTap: onTap,
      ),
    );
  }
}
