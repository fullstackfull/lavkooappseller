import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/author_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/brand_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/category_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/chapter_part_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapter_frame_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_label_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_names_field_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/models/genara_setup_model.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/helper_pen_widget.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The first chapter: what the product is. Its label, whether it is a thing or a file, and the shelf it stands on.
class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key, required this.draft});

  final ProductDraft draft;

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  late int _language = _draft.languageOf(context);

  ProductDraft get _draft => widget.draft;
  CategoryController get _categories => _draft.categories;

  String _words(String key) => getTranslated(key, context)!;

  @override
  Widget build(BuildContext context) => ProductChapterFrameWidget(
        draft: _draft,
        chapter: ProductChapter.basics,
        builder: (BuildContext context, PlaceOfPart at) => <Widget>[
          ProductLabelWidget(
            draft: _draft,
            language: _language,
            onLanguage: (int language) => setState(() => _language = language),
            at: at,
          ),
          if (_draft.mayBeDigital) _sort(),
          ChapterPartWidget(
            title: _words('its_place_in_the_shop'),
            pen: _pen,
            children: <Widget>[
              at(ProductPart.category, _shelf()),
              if (_draft.hasBrands) _brand(),
              if (_draft.isPhysical) at(ProductPart.unit, _unit()),
            ],
          ),
          if (!_draft.isPhysical) _file(),
        ],
      );

  /// A thing that is sent, or a file: two niches, one of them lit.
  Widget _sort() => ChapterPartWidget(
        title: _words('product_type'),
        children: <Widget>[
          Row(spacing: 14, children: <Widget>[
            for (final (int type, String name, IconData icon)
                in const <(int, String, IconData)>[
              (0, 'physical', Icons.inventory_2_outlined),
              (1, 'digital', Icons.insert_drive_file_outlined),
            ])
              Expanded(child: _sortNiche(type, _words(name), icon)),
          ]),
        ],
      );

  Widget _sortNiche(int type, String name, IconData icon) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isChosen = _draft.form.productTypeIndex == type;

    return Semantics(
      selected: isChosen,
      child: LavkooPressWidget(
        onTap: () {
          LavkooHaptics.selection();
          _draft.form.setProductTypeIndex(type, true);
        },
        child: Column(children: <Widget>[
          LavkooNicheWidget(
            height: 104,
            isChosen: isChosen,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Icon(icon,
                  size: 36,
                  color: isChosen ? palette.accent : palette.mutedText),
            ),
          ),
          const SizedBox(height: 8),
          Text(name,
              textAlign: TextAlign.center,
              style: LavkooType.label.copyWith(
                  color: isChosen ? palette.text : palette.secondText)),
        ]),
      ),
    );
  }

  /// The category, and under it the two finer ones, each a step further in and only there where it leads somewhere.
  Widget _shelf() => LavkooGrowWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _rung<CategoryModel>(
              step: 0,
              label: 'category',
              placeholder: 'select_category',
              isRequired: true,
              fault: _draft.fault(ProductPart.category, context),
              all: _categories.categoryList ?? <CategoryModel>[],
              nameOf: (CategoryModel category) => category.name,
              pictureOf: (CategoryModel category) => category.picture,
              chosen: _categories.categoryIndex,
              onChosen: (int place) {
                _categories
                  ..setCategoryIndex(place, true)
                  ..getSubCategoryList(context, place, true, null);
              },
            ),
            _rung<SubCategory>(
              step: 1,
              label: 'sub_category',
              placeholder: 'may_be_left_open',
              all: _categories.subCategoryList ?? <SubCategory>[],
              nameOf: (SubCategory category) => category.name,
              chosen: _categories.subCategoryIndex,
              onChosen: (int place) {
                _categories
                  ..setSubCategoryIndex(place, true)
                  ..getSubSubCategoryList(place, true);
              },
            ),
            _rung<SubSubCategory>(
              step: 2,
              label: 'sub_sub_category',
              placeholder: 'may_be_left_open',
              all: _categories.subSubCategoryList ?? <SubSubCategory>[],
              nameOf: (SubSubCategory category) => category.name,
              chosen: _categories.subSubCategoryIndex,
              onChosen: (int place) =>
                  _categories.setSubSubCategoryIndex(place, true),
            ),
          ],
        ),
      );

  Widget _rung<T>({
    required int step,
    required String label,
    required String placeholder,
    required List<T> all,
    required String? Function(T) nameOf,
    String? Function(T)? pictureOf,
    required int? chosen,
    required ValueChanged<int> onChosen,
    bool isRequired = false,
    String? fault,
  }) {
    if (all.isEmpty && !isRequired) {
      return const SizedBox(width: double.infinity);
    }

    return Padding(
      padding: EdgeInsetsDirectional.only(start: 18.0 * step),
      child: LavkooSelectWidget<int>(
        label: _words(label),
        placeholder: _words(placeholder),
        isNamedAbove: true,
        isRequired: isRequired,
        fault: fault,
        options: <int, String>{
          for (final (int place, T category) in all.indexed)
            place + 1: nameOf(category) ?? '',
        },
        leadingOf: pictureOf == null
            ? null
            : (int place) => LavkooPhotoWidget.arched(
                url: pictureOf(all[place - 1]) ?? '', size: 36),
        chosen: (chosen ?? 0) < 1 ? null : chosen,
        onChosen: onChosen,
      ),
    );
  }

  static const int _noBrand = 1;
  static const int _brandsBegin = 2;

  Widget _brand() {
    final List<BrandModel> brands =
        _draft.brands?.brandList ?? <BrandModel>[];

    return LavkooSelectWidget<int>(
      label: _words('brand'),
      placeholder: _words('select_brand'),
      isNamedAbove: true,
      options: <int, String>{
        _noBrand: _words('no_brand'),
        for (final (int place, BrandModel brand) in brands.indexed)
          place + _brandsBegin: brand.name ?? '',
      },
      chosen: _draft.brands?.brandIndex == 0 ? null : _draft.brands?.brandIndex,
      onChosen: (int place) => _draft.brands?.setBrandIndex(place, true),
    );
  }

  Widget _unit() => LavkooFieldWidget(
        name: _words('sold_by'),
        isRequired: true,
        fault: _draft.fault(ProductPart.unit, context),
        child: LavkooChoicesWidget<String>(
          padding: EdgeInsets.zero,
          choices: <String, String>{
            for (final String unit in _draft.platform?.unit ?? <String>[])
              unit: ServedWords.ofUnit(unit, context),
          },
          chosen: _draft.form.unitValue,
          onChosen: (String unit) =>
              _draft.form.setValueForUnit(unit, notify: true),
        ),
      );

  /// When a file is handed over, and who made it.
  Widget _file() {
    final DigitalProductController files = _draft.files;

    return ChapterPartWidget(
      title: _words('about_the_file'),
      children: <Widget>[
        LavkooFieldWidget(
          name: _words('when_the_file_is_given'),
          note: _words(files.digitalProductTypeIndex == 0
              ? 'ready_after_sell_note'
              : 'ready_product_note'),
          child: LavkooSegmentsWidget<int>(
            segments: <int, String>{
              0: _words('ready_after_sell'),
              1: _words('ready_product'),
            },
            chosen: files.digitalProductTypeIndex,
            onChosen: (int type) => files.setDigitalProductTypeIndex(type, true),
          ),
        ),
        ProductNamesFieldWidget(
          label: _words('author_creator_artist'),
          known: _namesOf(files.authorsList),
          names: files.selectedAuthors,
          onAdded: files.addAuthor,
          onRemoved: files.removeAuthor,
        ),
        ProductNamesFieldWidget(
          label: _words('publishing_house'),
          known: _namesOf(files.publishingHouseList),
          names: files.selectedPublishingHouse,
          onAdded: files.addPublishingHouse,
          onRemoved: files.removePublishingHouse,
        ),
      ],
    );
  }

  static List<String> _namesOf(List<AuthorModel> known) => <String>[
        for (final AuthorModel one in known)
          if (one.name case final String name) name,
      ];

  // What the helper suggests for the place in the shop.

  Widget _pen(Widget name) => HelperPenWidget<GeneralSetupModel>(
        head: name,
        about: _words('its_place_in_the_shop'),
        whyNot: _draft.whyTheHelperCannotBegin(context),
        asksAtOnce: _draft.chaptersAskTheHelper && _draft.category == null,
        ask: () => _draft.helper.generateGeneralSetup(
            title: _draft.nameFor(context),
            description: _draft.descriptionFor(context),
            langCode: _draft.languages[_language].code ?? ''),
        facts: (GeneralSetupModel suggestion) => _factsOf(suggestion.data!),
        onTake: (GeneralSetupModel suggestion) => _take(suggestion.data!),
      );

  List<SuggestedFact> _factsOf(Data suggestion) => <SuggestedFact>[
        for (final (String name, String? words) in <(String, String?)>[
          (
            'category',
            listed(context, <String?>[
              suggestion.categoryName,
              suggestion.subCategoryName,
              suggestion.subSubCategoryName,
            ])
          ),
          ('brand', _draft.hasBrands ? suggestion.brandName : null),
          (
            'sold_by',
            suggestion.unitName == null
                ? null
                : ServedWords.ofUnit(suggestion.unitName!, context)
          ),
          (
            'product_type',
            _draft.mayBeDigital && suggestion.productType != null
                ? getTranslated(suggestion.productType, context)
                : null
          ),
          ('tags', listed(context, suggestion.searchTags ?? <String>[])),
        ])
          if (words != null && words.isNotEmpty)
            (name: _words(name), words: words),
      ];

  void _take(Data suggestion) {
    _categories.setAiCategoryIndex(suggestion.categoryId,
        suggestion.subCategoryId, suggestion.subSubCategoryId);
    _draft.brands?.setAiBrandIndex(suggestion.brandId);
    if (_draft.platform?.unit?.contains(suggestion.unitName) ?? false) {
      _draft.form.setValueForUnit(suggestion.unitName);
    }
    if (_draft.mayBeDigital && suggestion.productType != null) {
      _draft.form.setProductTypeIndex(
          suggestion.productType == 'digital' ? 1 : 0, false);
    }
    if (suggestion.deliveryType != null) {
      _draft.files.setDigitalProductTypeIndex(
          suggestion.deliveryType == 'ready_product' ? 1 : 0, false);
    }
    (suggestion.searchTags ?? <String>[]).forEach(_draft.addTag);
    _draft.form.updateState();
  }
}
