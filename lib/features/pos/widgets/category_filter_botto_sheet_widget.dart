import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/category_model.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/department_rail_widget.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The departments of the counter laid out at once, to show the goods of several of them together.
class CategoryFilterBottomSheetWidget extends StatefulWidget {
  const CategoryFilterBottomSheetWidget({super.key});

  @override
  State<CategoryFilterBottomSheetWidget> createState() =>
      _CategoryFilterBottomSheetWidgetState();
}

class _CategoryFilterBottomSheetWidgetState
    extends State<CategoryFilterBottomSheetWidget> {
  late final ProductController _goods =
      Provider.of<ProductController>(context, listen: false);
  late final Set<String> _chosen = <String>{..._goods.posSelectedCategoryIds};

  static const double _place = 84;

  void _show(Iterable<String> departments) {
    Navigator.pop(context);
    _goods.getPosProductList(1, context, departments.toList());
  }

  @override
  Widget build(BuildContext context) {
    final List<CategoryModel> departments =
        context.watch<CategoryController>().categoryList ??
            const <CategoryModel>[];

    return LavkooSheetWidget(
      title: getTranslated('category_wise_filter', context)!,
      actions: <Widget>[
        if (_goods.posSelectedCategoryIds.isNotEmpty)
          OutlinedButton(
            onPressed: () => _show(const <String>[]),
            child: Text(getTranslated('reset', context)!),
          ),
        FilledButton(
          onPressed: _chosen.isEmpty ? null : () => _show(_chosen),
          child: Text(getTranslated('show_the_products', context)!),
        ),
      ],
      child: departments.isEmpty
          ? const LavkooBonesWidget(
              count: 2, height: 90, padding: EdgeInsets.zero)
          : LayoutBuilder(
              builder: (BuildContext context, BoxConstraints room) {
              final int abreast = (room.maxWidth / _place).floor();

              return Wrap(children: <Widget>[
                for (final CategoryModel department in departments)
                  SizedBox(
                    width: room.maxWidth / abreast,
                    child: DepartmentWidget(
                      name: department.name ?? '',
                      picture: department.picture ?? '',
                      isChosen: _chosen.contains('${department.id}'),
                      size: 60,
                      onTap: () => setState(() =>
                          _chosen.remove('${department.id}') ||
                          _chosen.add('${department.id}')),
                    ),
                  ),
              ]);
            }),
    );
  }
}
