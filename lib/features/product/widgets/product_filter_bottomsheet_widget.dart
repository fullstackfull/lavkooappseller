import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_filter_part_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tick_tiles_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/brand_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/category_model.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/filter_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How the shelves of the shop are laid: in which order, and what is to stand on them. What is chosen here is kept in the
/// sheet until it is asked for.
class ProductFilterBottomSheet extends StatefulWidget {
  const ProductFilterBottomSheet({super.key});

  @override
  State<ProductFilterBottomSheet> createState() =>
      _ProductFilterBottomSheetState();
}

class _ProductFilterBottomSheetState extends State<ProductFilterBottomSheet> {
  late String _order;
  late final Set<String> _types;
  late final Set<String> _statuses;
  late final Set<int> _brands;
  late final Set<int> _publishers;
  late final Set<int> _authors;
  late final Set<int> _categories;
  late final Set<int> _insideThem;
  late final Set<int> _insideThose;

  /// The parts of which all is to be seen, by their name.
  final Set<String> _open = <String>{};

  /// Each order in the word of the server, with its picture and its name.
  static const List<(String, IconData, String)> _orders =
      <(String, IconData, String)>[
    (FilterModel.newestFirst, Icons.schedule_rounded, 'latest_first'),
    ('oldest', Icons.history_rounded, 'oldest_first'),
    ('best-selling', Icons.trending_up_rounded, 'top_selling_products'),
    ('most-favorite', Icons.rate_review_outlined, 'most_reviewed_products'),
  ];

  @override
  void initState() {
    super.initState();
    final FilterModel now = context.read<ProductController>().filterModel;
    _order = now.sorting ?? FilterModel.newestFirst;
    _types = <String>{...?now.productType};
    _statuses = <String>{...?now.status};
    _brands = <int>{...?now.brandIds};
    _publishers = <int>{...?now.publishingHouseIds};
    _authors = <int>{...?now.authorIds};
    _categories = <int>{...?now.categoryIds};
    _insideThem = <int>{...?now.filterSubCategoryIds};
    _insideThose = <int>{...?now.filterSubSubCategoryIds};
  }

  bool get _isOfFiles => _types.contains('digital');
  bool get _isOfThings => _types.contains('physical');

  void _show() {
    final ProductController products = context.read<ProductController>();
    products.showProducts(
      context,
      filter: FilterModel(
        isApproved: products.filterModel.isApproved,
        sorting: _order == FilterModel.newestFirst ? null : _order,
        productType: _types.toList(),
        status: _statuses.toList(),
        brandIds: _brands.toList(),
        publishingHouseIds: _publishers.toList(),
        authorIds: _authors.toList(),
        categoryIds: _categories.toList(),
        filterSubCategoryIds: _insideThem.toList(),
        filterSubSubCategoryIds: _insideThose.toList(),
      ),
    );
    Navigator.pop(context);
  }

  void _clear() {
    final ProductController products = context.read<ProductController>();
    if (products.filterModel.count > 0) {
      products.showProducts(context,
          filter: FilterModel(isApproved: products.filterModel.isApproved));
    }
    Navigator.pop(context);
  }

  void _toggle<T>(Set<T> chosen, T one) => setState(
      () => chosen.contains(one) ? chosen.remove(one) : chosen.add(one));

  /// Things have brands and files have a publisher and an author, so what no longer fits the kind is let go.
  void _toggleType(String type) => setState(() {
        _types.contains(type) ? _types.remove(type) : _types.add(type);
        if (_isOfFiles) _brands.clear();
        if (_isOfThings) {
          _publishers.clear();
          _authors.clear();
        }
      });

  void _toggleCategory(CategoryModel category) => setState(() {
        if (_categories.add(category.id!)) return;
        _categories.remove(category.id);
        for (final SubCategory inside
            in category.subCategories ?? const <SubCategory>[]) {
          _letGo(inside);
        }
      });

  void _toggleInside(SubCategory inside) => setState(() =>
      _insideThem.contains(inside.id)
          ? _letGo(inside)
          : _insideThem.add(inside.id!));

  void _letGo(SubCategory inside) {
    _insideThem.remove(inside.id);
    for (final SubSubCategory last
        in inside.subSubCategories ?? const <SubSubCategory>[]) {
      _insideThose.remove(last.id);
    }
  }

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: getTranslated('filter_data', context)!,
        actions: <Widget>[
          OutlinedButton(
              onPressed: _clear,
              child: Text(getTranslated('clear_filter', context)!)),
          FilledButton(
              onPressed: _show, child: Text(getTranslated('filter', context)!)),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _Tiles(
              title: getTranslated('sorting', context)!,
              isFirst: true,
              ticks: <LavkooTick>[
                for (final (String order, IconData icon, String name)
                    in _orders)
                  LavkooTick(
                    icon: icon,
                    name: getTranslated(name, context)!,
                    isOn: _order == order,
                    onChanged: (_) => setState(() => _order = order),
                  ),
              ],
            ),
            _Tiles(
              title: getTranslated('product_type', context)!,
              ticks: <LavkooTick>[
                for (final (String type, IconData icon)
                    in const <(String, IconData)>[
                  ('physical', Icons.inventory_2_outlined),
                  ('digital', Icons.file_download_outlined),
                ])
                  LavkooTick(
                    icon: icon,
                    name: getTranslated(type, context)!,
                    isOn: _types.contains(type),
                    onChanged: (_) => _toggleType(type),
                  ),
              ],
            ),
            _Tiles(
              title: getTranslated('product_status', context)!,
              ticks: <LavkooTick>[
                for (final (String status, IconData icon)
                    in const <(String, IconData)>[
                  ('active', Icons.visibility_outlined),
                  ('inactive', Icons.visibility_off_outlined),
                ])
                  LavkooTick(
                    icon: icon,
                    name: getTranslated(status, context)!,
                    isOn: _statuses.contains(status),
                    onChanged: (_) => _toggle(_statuses, status),
                  ),
              ],
            ),
            if (!_isOfFiles) _brandsPart(),
            if (!_isOfThings) ..._makersOfFiles(),
            _categoriesPart(),
          ],
        ),
      );

  Widget _brandsPart() {
    final List<BrandModel> all =
        context.watch<ProductController>().brandList ?? const <BrandModel>[];

    return _part('brand', <Widget>[
      _chip(getTranslated('all', context), _brands.isEmpty,
          () => setState(_brands.clear)),
      for (final BrandModel brand in all)
        if (brand.id != null)
          _chip(brand.name, _brands.contains(brand.id),
              () => _toggle(_brands, brand.id!)),
    ]);
  }

  /// Both lists come with names and numbers and mean who made a file.
  List<Widget> _makersOfFiles() {
    final DigitalProductController files =
        context.watch<DigitalProductController>();

    return <Widget>[
      if (files.publishingHouseList?.isNotEmpty ?? false)
        _part('publisher', <Widget>[
          for (final house in files.publishingHouseList!)
            if (house.id != null)
              _chip(house.name, _publishers.contains(house.id),
                  () => _toggle(_publishers, house.id!)),
        ]),
      if (files.authorsList?.isNotEmpty ?? false)
        _part('author', <Widget>[
          for (final author in files.authorsList!)
            if (author.id != null)
              _chip(author.name, _authors.contains(author.id),
                  () => _toggle(_authors, author.id!)),
        ]),
    ];
  }

  Widget _categoriesPart() {
    final List<CategoryModel> all =
        context.watch<CategoryController>().categoryList ??
            const <CategoryModel>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (all.isNotEmpty)
          _part('category', <Widget>[
            for (final CategoryModel category in all)
              if (category.id != null)
                _chip(category.name, _categories.contains(category.id),
                    () => _toggleCategory(category)),
          ]),
        for (final CategoryModel category in all)
          LavkooGrowWidget(
            child: _categories.contains(category.id) &&
                    (category.subCategories?.isNotEmpty ?? false)
                ? _Inside(
                    name: category.name ?? '',
                    children: _whatIsInside(category.subCategories!))
                : const SizedBox(width: double.infinity),
          ),
      ],
    );
  }

  List<Widget> _whatIsInside(List<SubCategory> all) => <Widget>[
        Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
          for (final SubCategory inside in all)
            if (inside.id != null)
              _chip(inside.name, _insideThem.contains(inside.id),
                  () => _toggleInside(inside)),
        ]),
        for (final SubCategory inside in all)
          if (_insideThem.contains(inside.id) &&
              (inside.subSubCategories?.isNotEmpty ?? false))
            _Inside(name: inside.name ?? '', children: <Widget>[
              Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                for (final SubSubCategory last in inside.subSubCategories!)
                  if (last.id != null)
                    _chip(last.name, _insideThose.contains(last.id),
                        () => _toggle(_insideThose, last.id!)),
              ]),
            ]),
      ];

  Widget _part(String name, List<Widget> choices) => LavkooFilterPartWidget(
        title: getTranslated(name, context)!,
        isOpen: _open.contains(name),
        onMore: () => _toggle(_open, name),
        children: choices,
      );

  Widget _chip(String? name, bool isChosen, VoidCallback onTap) => FilterChip(
        label: Text(name ?? ''),
        selected: isChosen,
        onSelected: (_) {
          LavkooHaptics.selection();
          onTap();
        },
      );
}

class _Tiles extends StatelessWidget {
  const _Tiles(
      {required this.title, required this.ticks, this.isFirst = false});

  final String title;
  final List<LavkooTick> ticks;
  final bool isFirst;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: isFirst ? 0 : 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(title,
                  style: LavkooType.label.copyWith(
                      fontWeight: FontWeight.w800,
                      color: LavkooPalette.of(context).text)),
            ),
            const SizedBox(height: 10),
            LavkooTickTilesWidget(ticks: ticks),
          ],
        ),
      );
}

/// What lies inside a category that was chosen: a branch that grows out of it.
class _Inside extends StatelessWidget {
  const _Inside({required this.name, required this.children});

  final String name;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      margin: const EdgeInsetsDirectional.only(top: 14, start: 6),
      padding: const EdgeInsetsDirectional.only(start: 14, bottom: 2),
      decoration: BoxDecoration(
        border: BorderDirectional(
            start: BorderSide(color: palette.accent, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: <Widget>[
          Text(name,
              style: LavkooType.small.copyWith(color: palette.secondText)),
          ...children,
        ],
      ),
    );
  }
}
