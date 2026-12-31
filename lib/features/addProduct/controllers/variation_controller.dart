import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/add_product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/attr.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/attribute_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/variant_type_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/services/add_product_service_interface.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/models/ai_variation_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';

/// The key the server knows a kind by, and its options as they were written.
typedef _Kind = MapEntry<String, List<String>>;

/// The shades, the sizes and every kind of a product that comes of them, each with a price and a stock of its own.
class VariationController extends ChangeNotifier with TellsWhatWasNotRead {
  VariationController({required this.addProductServiceInterface});

  final AddProductServiceInterface addProductServiceInterface;

  /// The first one is the colour, whose id at the server is none.
  static const int _colour = 0;

  List<AttributeModel>? _attributeList = <AttributeModel>[];
  List<AttributeModel>? get attributeList => _attributeList;

  List<VariantTypeModel> _variantTypeList = <VariantTypeModel>[];
  List<VariantTypeModel> get variantTypeList => _variantTypeList;

  final TextEditingController _totalQuantityController =
      TextEditingController(text: '1');
  TextEditingController get totalQuantityController => _totalQuantityController;

  bool _isCopy = false;
  bool _keepsItsFigures = true;

  List<String?> _colorCodeList = <String?>[];
  List<String?> get colorCodeList => _colorCodeList;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  AddProductImageController get _pictures =>
      Provider.of<AddProductImageController>(Get.context!, listen: false);

  /// Reads what products can differ in, and what [product] differs in already. Its kinds are not touched by anything else
  /// until they were read: a product saved without them would lose them.
  ///
  /// The kinds of a new product made after [product] get codes of their own, and its amounts only where they hold here.
  Future<void> getAttributeList(
      BuildContext context, Product? product, String language,
      {bool isCopy = false, bool keepsItsFigures = true}) async {
    _isCopy = isCopy;
    _keepsItsFigures = keepsItsFigures;
    _attributeList = null;
    _variantTypeList = <VariantTypeModel>[];
    _isLoading = true;
    readsAgain();

    final ApiResponse answer =
        await addProductServiceInterface.getAttributeList(language);

    _attributeList = <AttributeModel>[
      _attribute(Attr(id: _colour, name: 'Color'))
    ];
    initColorCode();
    if (answer.response?.statusCode == 200) {
      final List<Map<String, dynamic>> attributes = <Map<String, dynamic>>[
        ...answer.response!.data
      ]..sort((Map<String, dynamic> a, Map<String, dynamic> b) =>
          '${b['name']}'.compareTo('${a['name']}'));

      for (final Map<String, dynamic> attribute in attributes) {
        final Attr written = Attr.fromJson(attribute);
        _attributeList!
            .add(_attribute(written, options: _optionsOf(product, written)));
      }
      _takeTheColoursOf(product);
      if (product != null) generateVariantTypes(Get.context!, product);
    } else {
      wasNotRead(answer);
    }
    _isLoading = false;
    notifyListeners();
  }

  AttributeModel _attribute(Attr attribute, {List<String>? options}) =>
      AttributeModel(
        attribute: attribute,
        active: options != null,
        controller: TextEditingController(),
        variants: <String?>[...?options],
      );

  /// Nothing where [product] does not differ in [attribute].
  List<String>? _optionsOf(Product? product, Attr attribute) {
    final int place = product?.attributes?.indexOf(attribute.id) ?? -1;
    if (place < 0) return null;

    return product!.choiceOptions?.elementAtOrNull(place)?.options ??
        <String>[];
  }

  void _takeTheColoursOf(Product? product) {
    if (product?.colors?.isEmpty ?? true) return;

    _attributeList!.first.active = true;
    for (final ProductColors colour in product!.colors!) {
      _attributeList!.first.variants.add(colour.name);
      _colorCodeList.add(colour.code);
      _pictures.addWithColorImage(colour.code);
    }
  }

  /// The stock of a product with kinds is the sum of theirs.
  void calculateVariationQuantity() {
    if (_variantTypeList.isNotEmpty) {
      _totalQuantityController.text =
          '${_variantTypeList.fold<int>(0, (int sum, VariantTypeModel kind) => sum + _piecesOf(kind))}';
    }
    notifyListeners();
  }

  static int _piecesOf(VariantTypeModel kind) =>
      int.tryParse(kind.qtyController.text) ?? 0;

  void setCurrentStock(String stock) {
    _totalQuantityController.text = stock;
  }

  void toggleAttribute(BuildContext context, int index, Product? product) {
    _attributeList![index].active = !_attributeList![index].active;
    generateVariantTypes(context, product);
    calculateVariationQuantity();
  }

  void addVariant(BuildContext context, int index, String? variant,
      Product? product, bool notify,
      {List<GenereateVariation>? genereateVariation}) {
    _attributeList![index].variants.add(variant);
    generateVariantTypes(context, product,
        genereateVariation: genereateVariation);
    if (notify) calculateVariationQuantity();
  }

  void removeVariant(
      BuildContext context, int mainIndex, int index, Product? product) {
    _attributeList![mainIndex].variants.removeAt(index);
    generateVariantTypes(context, product);
    calculateVariationQuantity();
  }

  /// It comes in one kind only.
  void takeAllKindsAway() {
    for (final AttributeModel attribute
        in _attributeList ?? const <AttributeModel>[]) {
      attribute.active = false;
    }
    _variantTypeList = <VariantTypeModel>[];
    notifyListeners();
  }

  /// Whether the product comes in shades, so that its pictures can belong to one of them.
  bool get hasColours => _attributeList?.firstOrNull?.active ?? false;

  /// The server writes an option without its spaces ("75 ml" is the variant 75ml) and a colour with the name it has.
  String _asTheServerNames(String option, {required bool isColour}) =>
      isColour ? option.trim() : _withoutSpaces(option);

  String _withoutSpaces(String words) => words.replaceAll(' ', '');

  /// Every option of one attribute with every option of the others. What was typed for a kind stays with it, whatever is
  /// added or taken away beside it.
  void generateVariantTypes(BuildContext context, Product? product,
      {List<GenereateVariation>? genereateVariation}) {
    final Map<String, VariantTypeModel> typed = <String, VariantTypeModel>{
      for (final VariantTypeModel kind in _variantTypeList)
        kind.variantType: kind,
    };

    _variantTypeList = <VariantTypeModel>[
      for (final _Kind kind in _kindsOfTheOptions().entries)
        _suggestedFor(kind, genereateVariation) ??
            typed[kind.key] ??
            _kindOf(context, kind, product),
    ];
  }

  Map<String, List<String>> _kindsOfTheOptions() {
    final List<AttributeModel> active = <AttributeModel>[
      for (final AttributeModel attribute in _attributeList!)
        if (attribute.active) attribute,
    ];
    if (active.isEmpty) return const <String, List<String>>{};

    Map<String, List<String>> kinds = const <String, List<String>>{
      '': <String>[]
    };
    for (final AttributeModel attribute in active) {
      final bool isColour = attribute.attribute.id == _colour;
      kinds = <String, List<String>>{
        for (final _Kind kind in kinds.entries)
          for (final String option in attribute.variants.nonNulls)
            '${kind.key}${kind.key.isEmpty ? '' : '-'}${_asTheServerNames(option, isColour: isColour)}':
                <String>[...kind.value, option],
      };
    }

    return kinds;
  }

  VariantTypeModel? _suggestedFor(
      _Kind kind, List<GenereateVariation>? suggestions) {
    for (final GenereateVariation suggestion
        in suggestions ?? const <GenereateVariation>[]) {
      if (_withoutSpaces(kind.key) == _withoutSpaces(suggestion.option ?? '')) {
        return _kind(kind,
            price: '${suggestion.price ?? ''}',
            pieces: '${suggestion.stock ?? 1}');
      }
    }

    return null;
  }

  /// As the product has it already; a kind of its own begins with the price of the whole product.
  VariantTypeModel _kindOf(BuildContext context, _Kind kind, Product? product) {
    for (final Variation known in product?.variation ?? const <Variation>[]) {
      if (known.type == kind.key) {
        return _kind(kind,
            price: (known.price ?? 0) > 0 && _keepsItsFigures
                ? PriceConverter.convertPriceWithoutSymbol(context, known.price,
                    money: _isCopy ? null : product!.money)
                : '',
            pieces: '${_keepsItsFigures ? known.qty ?? 0 : 0}',
            sku: _isCopy ? null : known.sku);
      }
    }

    return _kind(kind,
        price: Provider.of<AddProductController>(context, listen: false)
            .unitPriceController
            .text,
        pieces: product == null ? '1' : '0');
  }

  static VariantTypeModel _kind(_Kind kind,
          {required String price, required String pieces, String? sku}) =>
      VariantTypeModel(
        variantType: kind.key,
        options: kind.value,
        controller: TextEditingController(text: price),
        node: FocusNode(),
        qtyController: TextEditingController(text: pieces),
        qtyNode: FocusNode(),
        sku: sku,
      );

  void addColorCode(String? colorCode) {
    _colorCodeList.add(colorCode);
    _pictures.addWithColorImage(colorCode, isUpdate: true);
    notifyListeners();
  }

  void removeColorCode(int index) {
    _colorCodeList.removeAt(index);
    _pictures.removeWithColorImage(index);
    notifyListeners();
  }

  void initColorCode() {
    _colorCodeList = <String?>[];
    _pictures.emptyWithColorImage();
  }

  /// The kinds in the keys the server reads them by.
  Map<String, dynamic> processVariantData(BuildContext context) {
    if (_variantTypeList.isEmpty) return <String, dynamic>{};

    final List<AttributeModel> active = <AttributeModel>[
      for (final AttributeModel attribute in _attributeList!)
        if (attribute.active) attribute,
    ];
    final List<Attr> named = <Attr>[
      for (final AttributeModel attribute in active)
        if (attribute.attribute.id != _colour) attribute.attribute,
    ];
    final String ids =
        jsonEncode(<int?>[for (final Attr attribute in named) attribute.id]);

    return <String, dynamic>{
      for (final AttributeModel attribute in active)
        'choice_options_${attribute.attribute.id}': <String?>[
          ...attribute.variants
        ],
      'choice_attributes': ids,
      'choice_no': ids,
      'choice': jsonEncode(
          <String?>[for (final Attr attribute in named) attribute.name]),
      for (final VariantTypeModel kind
          in _variantTypeList) ...<String, dynamic>{
        'price_${_keyOf(kind)}': PriceConverter.systemCurrencyToDefaultCurrency(
            double.tryParse(kind.controller.text) ?? 0, context),
        'qty_${_keyOf(kind)}': _piecesOf(kind),
        'sku_${_keyOf(kind)}': kind.sku ?? 'sku_${kind.variantType}',
      },
    };
  }

  static String _keyOf(VariantTypeModel kind) =>
      kind.variantType.replaceAll('.', '_');

  void onClearColorVariations(AddProductModel addProduct) {
    if (!hasColours) addProduct.colorCodeList = <String?>[];
  }

  /// Takes over the sizes the helper suggests, with the price and the stock it gives each kind.
  void addAiAttribute(List<ChoiceAttributes>? choiceAttribute, Product? product,
      List<GenereateVariation>? genereateVariation) {
    for (final ChoiceAttributes suggested
        in choiceAttribute ?? const <ChoiceAttributes>[]) {
      final AttributeModel? attribute = _attributeList
          ?.where((AttributeModel known) => known.attribute.id == suggested.id)
          .firstOrNull;
      if (attribute == null) continue;

      attribute.active = true;
      for (final String option in suggested.values ?? const <String>[]) {
        if (!attribute.variants.contains(option)) {
          attribute.variants.add(option);
        }
      }
    }
    generateVariantTypes(Get.context!, product,
        genereateVariation: genereateVariation);
    calculateVariationQuantity();
  }

  void addAiColorVariation(
      int? isColorActive, List<AiColors> aiColors, Product? product) {
    _attributeList!.first.active = isColorActive != 0;
    for (final AiColors colour in aiColors) {
      if (!_attributeList!.first.variants.contains(colour.name)) {
        _attributeList!.first.variants.add(colour.name);
        addColorCode(colour.code);
      }
    }
    generateVariantTypes(Get.context!, product);
    calculateVariationQuantity();
  }
}
