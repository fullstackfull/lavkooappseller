import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/category_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The departments of the shop at the side of the counter, each by its picture. The ones whose goods lie on the counter
/// are lit.
class DepartmentRailWidget extends StatelessWidget {
  const DepartmentRailWidget({
    super.key,
    required this.departments,
    required this.chosen,
    required this.onChosen,
    this.foot = 0,
  });

  final List<CategoryModel> departments;

  /// Their numbers. None of them means the goods of all.
  final List<String> chosen;

  /// Called without a number for the goods of all departments.
  final ValueChanged<String?> onChosen;

  /// What lies over the end of the rail.
  final double foot;

  static const double width = 86;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: ListView.builder(
          padding: EdgeInsets.only(top: 4, bottom: foot),
          itemCount: departments.length + 1,
          itemBuilder: (BuildContext context, int index) {
            if (index == 0) {
              return DepartmentWidget(
                name: getTranslated('goods_of_all_categories', context)!,
                isChosen: chosen.isEmpty,
                onTap: () => onChosen(null),
              );
            }
            final CategoryModel department = departments[index - 1];
            final String number = '${department.id}';

            return DepartmentWidget(
              name: department.name ?? '',
              picture: department.picture ?? '',
              isChosen: chosen.contains(number),
              onTap: () => onChosen(number),
            );
          },
        ),
      );
}

/// One department. The one without a [picture] stands for all of them.
class DepartmentWidget extends StatelessWidget {
  const DepartmentWidget({
    super.key,
    required this.name,
    required this.isChosen,
    required this.onTap,
    this.picture,
    this.size = 54,
  });

  final String name;
  final String? picture;
  final bool isChosen;
  final VoidCallback onTap;
  final double size;

  static const double _ring = 3;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Duration duration = LavkooMotion.of(context).duration;

    return Semantics(
      selected: isChosen,
      child: LavkooPressWidget(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
          child: Column(children: <Widget>[
            AnimatedContainer(
              duration: duration,
              padding: const EdgeInsets.all(_ring),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(
                    top: Radius.circular(size / 2 + _ring),
                    bottom: const Radius.circular(14 + _ring)),
                border: Border.all(
                    color: isChosen ? palette.accent : palette.border,
                    width: isChosen ? 2 : 1),
              ),
              child: picture == null
                  ? SizedBox.square(
                      dimension: size,
                      child: Icon(Icons.grid_view_rounded,
                          size: 24,
                          color: isChosen ? palette.accent : palette.mutedText))
                  : LavkooPhotoWidget.arched(url: picture!, size: size),
            ),
            const SizedBox(height: 5),
            LavkooNameText(
              name,
              maxLines: 2,
              align: TextAlign.center,
              style: LavkooType.small.copyWith(
                  height: 1.3,
                  fontWeight: isChosen ? FontWeight.w800 : FontWeight.w600,
                  color: isChosen ? palette.text : palette.secondText),
            ),
          ]),
        ),
      ),
    );
  }
}
