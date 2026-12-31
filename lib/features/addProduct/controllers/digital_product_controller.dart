import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/add_product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/author_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/edt_product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/file_upload_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/services/add_product_service_interface.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// What a product is that is not sent in a parcel: its files, the kinds they come in, and who wrote and published it.
class DigitalProductController extends ChangeNotifier {
  DigitalProductController({required this.addProductServiceInterface});

  final AddProductServiceInterface addProductServiceInterface;

  /// 0 is written after the sale, 1 is a file that is ready.
  int _digitalProductTypeIndex = 0;
  int get digitalProductTypeIndex => _digitalProductTypeIndex;

  List<AuthorModel> _authorsList = <AuthorModel>[];
  List<AuthorModel> get authorsList => _authorsList;

  List<AuthorModel> _publishingHouseList = <AuthorModel>[];
  List<AuthorModel> get publishingHouseList => _publishingHouseList;

  List<String> _selectedAuthors = <String>[];
  List<String> get selectedAuthors => _selectedAuthors;

  List<String> _selectedPublishingHouse = <String>[];
  List<String> get selectedPublishingHouse => _selectedPublishingHouse;

  /// The sorts of file it comes as, the extensions of each, and beside every extension its price, code and file.
  List<String> _selectedDigitalVariation = <String>[];
  List<String> get selectedDigitalVariation => _selectedDigitalVariation;

  List<List<String>> _digitalVariationExtension = <List<String>>[];
  List<List<String>> get digitalVariationExtantion =>
      _digitalVariationExtension;

  List<List<FileUploadModel>> _variationFileList = <List<FileUploadModel>>[];
  List<List<FileUploadModel>> get variationFileList => _variationFileList;

  List<TextEditingController> extentionControllerList =
      <TextEditingController>[];

  /// The file that is being taken away at the server.
  FileUploadModel? _onItsWayOut;
  bool isOnItsWayOut(FileUploadModel file) => _onItsWayOut == file;

  File? _selectedDigitalProductFile;
  File? get selectedFileForImport => _selectedDigitalProductFile;

  /// What the server called the file it took in.
  String? _digitalProductFileName;
  String? get digitalProductFileName => _digitalProductFileName;

  XFile? _digitalProductPreview;
  XFile? get digitalProductPreview => _digitalProductPreview;

  bool _isPreviewLoading = false;
  bool get isPreviewLoading => _isPreviewLoading;

  bool isPreviewNull = true;

  void setDigitalProductTypeIndex(int index, bool notify) {
    _digitalProductTypeIndex = index;
    if (notify) notifyListeners();
  }

  Future<void> getDigitalAuthor() async => _authorsList =
      await _namesOf(addProductServiceInterface.getDigitalAuthor()) ??
          _authorsList;

  Future<void> getPublishingHouse() async => _publishingHouseList =
      await _namesOf(addProductServiceInterface.getPublishingHouse()) ??
          _publishingHouseList;

  Future<List<AuthorModel>?> _namesOf(Future<dynamic> request) async {
    final ApiResponse answer = await request;
    if (answer.response?.statusCode != 200) {
      ApiChecker.checkApi(answer);
      return null;
    }
    Future<void>.microtask(notifyListeners);

    return <AuthorModel>[
      for (final dynamic name in answer.response!.data)
        AuthorModel.fromJson(name),
    ];
  }

  void addAuthor(String authorName) => _name(_selectedAuthors, authorName);

  void addPublishingHouse(String publishingHouse) =>
      _name(_selectedPublishingHouse, publishingHouse);

  void _name(List<String> names, String name) {
    if (!names.contains(name)) names.add(name);
    notifyListeners();
  }

  void removeAuthor(int index) {
    _selectedAuthors.removeAt(index);
    notifyListeners();
  }

  void removePublishingHouse(int index) {
    _selectedPublishingHouse.removeAt(index);
    notifyListeners();
  }

  void setAuthorPublishingData(Product product) {
    _selectedAuthors = _given(product.authors);
    _selectedPublishingHouse = _given(product.publishingHouse);
  }

  static List<String> _given(List<String?>? names) => <String>[
        for (final String? name in names ?? const <String?>[])
          if (name != null) name,
      ];

  void emptyDigitalProductData() {
    _selectedDigitalProductFile = null;
    _digitalProductFileName = null;
    _digitalProductPreview = null;
    _selectedPublishingHouse = <String>[];
    _selectedAuthors = <String>[];
    _emptyTheFiles();
  }

  /// It is one file only.
  void takeAllKindsAway() {
    _emptyTheFiles();
    notifyListeners();
  }

  void _emptyTheFiles() {
    _selectedDigitalVariation = <String>[];
    _digitalVariationExtension = <List<String>>[];
    _variationFileList = <List<FileUploadModel>>[];
    extentionControllerList = <TextEditingController>[];
  }

  /// The files [editProduct] has, each beside its extension. One the server has no row for still has its place, so that no
  /// other file moves into it. A new product made after it has the same kinds, and waits for files of its own.
  void initDigitalProductVariation(EditProductModel editProduct,
      {bool isForACopy = false, bool keepsItsFigures = true}) {
    _emptyTheFiles();
    for (final String sort
        in editProduct.digitalProductFileTypes ?? const <String>[]) {
      final List<String> extensions = <String>[
        for (final MapEntry<String, dynamic> kept
            in (editProduct.digitalProductExtensions ??
                    const <String, dynamic>{})
                .entries)
          if (kept.key.toLowerCase() == sort.toLowerCase())
            for (final dynamic extension in kept.value) '$extension',
      ];

      _selectedDigitalVariation.add(ProductHelper.capitalizeFirstLetter(sort));
      _digitalVariationExtension.add(extensions);
      extentionControllerList.add(TextEditingController());
      _variationFileList.add(<FileUploadModel>[
        for (final String extension in extensions)
          switch (_asTheServerHasIt(editProduct,
              '${sort.toLowerCase()}-${ProductHelper.removeSpacesAndLowercase(extension)}')) {
            final FileUploadModel kept when isForACopy => _newFile(
                price: keepsItsFigures ? kept.priceController!.text : ''),
            final FileUploadModel kept => kept,
          },
      ]);
    }
  }

  FileUploadModel _asTheServerHasIt(EditProductModel product, String key) {
    for (int j = 0; j < (product.digitalVariation?.length ?? 0); j++) {
      if (product.digitalVariation![j].variantKey == key) {
        return FileUploadModel(
          priceController: TextEditingController(
              text: product.digitalVariation![j].price.toString()),
          skuController: TextEditingController(
              text: product.digitalVariation![j].sku ?? ''),
          fileName: product.digitalVariation![j].file?.toString(),
          keyAtTheServer: key,
        );
      }
    }

    return _newFile();
  }

  static FileUploadModel _newFile({String price = ''}) => FileUploadModel(
        priceController: TextEditingController(text: price),
        skuController: TextEditingController(text: ProductHelper.generateSKU()),
      );

  /// The kinds and their files in the keys the server reads them by.
  DigitalVariationModel getDigitalVariationModel() {
    final DigitalVariationModel model = DigitalVariationModel()
      ..variationType = ProductHelper.processList(_selectedDigitalVariation)
      ..variationKeys = _digitalVariationExtension
      ..digitalVariantKey = <String>[]
      ..digitalVariantFiles = <String, dynamic>{}
      ..digitalVariantSku = <String, dynamic>{}
      ..digitalVariantPrice = <String, dynamic>{}
      ..digitalVariantKeyMap = <String, dynamic>{}
      ..digitalProductPreview = _digitalProductPreview
      ..authors = <String>[..._selectedAuthors]
      ..publishingHouse = <String>[..._selectedPublishingHouse];

    for (int i = 0; i < _selectedDigitalVariation.length; i++) {
      for (int j = 0; j < _digitalVariationExtension[i].length; j++) {
        final FileUploadModel file = _variationFileList[i][j];
        final String key =
            '${model.variationType![i]}_${ProductHelper.removeSpacesAndLowercase(_digitalVariationExtension[i][j])}';

        model.digitalVariantKey!.add(key);
        model.digitalVariantFiles![key] = file.file;
        model.digitalVariantSku![key] = file.skuController!.text;
        model.digitalVariantPrice![key] = file.priceController!.text;
        model.digitalVariantKeyMap![key] =
            ProductHelper.replaceUnderscoreWithHyphen(key);
      }
    }

    return model;
  }

  /// Takes a file away that the server has already.
  Future<void> deleteDigitalVariationFile(
      int productId, FileUploadModel file) async {
    _onItsWayOut = file;
    notifyListeners();

    final ApiResponse answer = await addProductServiceInterface
        .deleteDigitalVariationFile(productId, file.keyAtTheServer!);
    if (answer.response?.statusCode == 200) {
      file.fileName = null;
      showCustomSnackBarWidget(
          getTranslated('digital_product_deleted_successfully', Get.context!),
          Get.context!,
          sanckBarType: SnackBarType.success);
    } else {
      ApiChecker.checkApi(answer);
    }
    _onItsWayOut = null;
    notifyListeners();
  }

  void addDigitalProductVariation(String value) {
    _selectedDigitalVariation.add(value);
    _digitalVariationExtension.add(<String>[]);
    _variationFileList.add(<FileUploadModel>[]);
    extentionControllerList.add(TextEditingController());
    notifyListeners();
  }

  void removeDigitalVariant(int index) {
    _selectedDigitalVariation.removeAt(index);
    _digitalVariationExtension.removeAt(index);
    _variationFileList.removeAt(index);
    extentionControllerList.removeAt(index);
    notifyListeners();
  }

  void addExtension(int index, String text) {
    _digitalVariationExtension[index].add(text);
    _variationFileList[index].add(_newFile());
    extentionControllerList[index].clear();
    notifyListeners();
  }

  void removeExtension(int index, int subIndex) {
    _digitalVariationExtension[index].removeAt(subIndex);
    _variationFileList[index].removeAt(subIndex);
    notifyListeners();
  }

  Future<void> pickFileForDigitalProduct(FileUploadModel file) async {
    final PlatformFile? picked = await _pickAFile();
    if (picked == null) return;

    file
      ..file = XFile(picked.path!)
      ..fileName = picked.name;
    notifyListeners();
  }

  void removeFileForDigitalProduct(FileUploadModel file) {
    file
      ..file = null
      ..fileName = null;
    notifyListeners();
  }

  Future<void> pickFileDigitalProductPreview() async {
    final PlatformFile? picked = await _pickAFile();
    if (picked == null) return;

    _digitalProductPreview = XFile(picked.path!);
    notifyListeners();
  }

  /// The file of a product that comes in one kind only.
  Future<void> pickTheFile() async {
    final PlatformFile? picked = await _pickAFile();
    if (picked != null) setSelectedFileName(File(picked.path!));
  }

  void setSelectedFileName(File? file) {
    _selectedDigitalProductFile = file;
    notifyListeners();
  }

  /// Nothing when none was chosen, or when the one that was chosen cannot be sent, which is then said.
  Future<PlatformFile?> _pickAFile() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles();
    final PlatformFile? picked = result?.files.firstOrNull;
    if (picked?.path == null) return null;

    final String extension = picked!.extension?.toLowerCase() ?? '';
    if (AppConstants.disallowedExtensions.contains(extension) ||
        (AppConstants.demo && extension == 'zip')) {
      _refuse(getTranslated('invalid_file_type', Get.context!)!);
      return null;
    }

    final ConfigModel? config =
        Provider.of<SplashController>(Get.context!, listen: false).configModel;
    final int most = config?.systemGeneralFileUploadMaxSize ??
        AppConstants.fileImageMaxLimit;
    if (ImageValidationHelper.getFileSizeFromFile(File(picked.path!)) > most) {
      _refuse(
          '${getTranslated('the_file_is_larger_than', Get.context!)}: $most ${getTranslated('mb', Get.context!)}');
      return null;
    }

    return picked;
  }

  void _refuse(String why) => showCustomSnackBarWidget(why, Get.context!,
      sanckBarType: SnackBarType.warning);

  /// Takes the look inside away: at the server, where [id] has one there.
  Future<void> deleteDigitalPreviewFile(int? id) async {
    if (_digitalProductPreview != null) {
      _digitalProductPreview = null;
    } else if (id != null) {
      _isPreviewLoading = true;
      notifyListeners();
      final ApiResponse answer =
          await addProductServiceInterface.deleteProductPreview(id);
      _isPreviewLoading = false;
      if (answer.response?.statusCode == 200) {
        isPreviewNull = true;
      } else {
        ApiChecker.checkApi(answer);
      }
    }
    notifyListeners();
  }

  void setPreviewData(bool isNull) {
    isPreviewNull = isNull;
  }

  /// Sends the file ahead of the product, which then names it. Answers whether it was taken in, and says why where it was
  /// not: a product may not go on sale without its file.
  Future<bool> uploadDigitalProduct(String token) async {
    final ApiResponse answer = await addProductServiceInterface
        .uploadDigitalProduct(_selectedDigitalProductFile, token);
    final Object? body = answer.response?.statusCode == 200
        ? jsonDecode('${answer.response!.data}')
        : null;
    final Object? name =
        body is Map<String, dynamic> ? body['digital_file_ready_name'] : null;

    if (name is String) {
      _digitalProductFileName = name;
    } else if (body is Map<String, dynamic>) {
      _refuse(_whyIn(body));
    } else {
      ApiChecker.checkApi(answer,
          otherwise: getTranslated('the_file_was_not_taken', Get.context!));
    }

    return name is String;
  }

  /// A file of the wrong sort is refused inside an answer that looks like a yes.
  static String _whyIn(Map<String, dynamic> body) => <String>[
        getTranslated('the_file_was_not_taken', Get.context!)!,
        for (final dynamic error in body['errors'] ?? const <dynamic>[])
          '${error['message']}',
      ].join('\n');
}
