import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/image_full_url.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/image_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/product_image_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/services/add_product_service_interface.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What a picture of a product is for.
enum ProductPicture { main, sharing, ofAShade, further }

/// The pictures of a product: those the server has, and those chosen in the form and not yet sent.
class AddProductImageController extends ChangeNotifier
    with TellsWhatWasNotRead {
  AddProductImageController({required this.shopServiceInterface});

  final AddProductServiceInterface shopServiceInterface;

  ImageModel? _thumbnailImageModel;
  ImageModel? get thumbnailImageModel => _thumbnailImageModel;
  XFile? get selectedLogoFile => _thumbnailImageModel?.image;

  /// Shown where somebody shares the product. It is the main picture until it gets one of its own.
  ImageModel? _metaImageModel;
  ImageModel? get metaImageModel => _metaImageModel;
  XFile? get selectedMetaImageFile => _metaImageModel?.image;
  bool _isSharedWithItsOwn = false;

  /// One place for every shade, in the order of the shades.
  List<ImageModel> imagesWithColor = <ImageModel>[];

  /// Further pictures that are still to be sent, and those the server has.
  List<ImageModel> withoutColor = <ImageModel>[];
  List<ImageFullUrl> imagesWithoutColor = <ImageFullUrl>[];

  /// What the product is saved with: the names of all its pictures, and of those that belong to a shade.
  List<Map<String, dynamic>>? productReturnImageList = <Map<String, dynamic>>[];
  List<ColorImage> colorImageObject = <ColorImage>[];
  List<ColorImage> _keptOfAShade = <ColorImage>[];

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// How many pictures of this try the server has taken in.
  int totalUploaded = 0;
  final Set<String> _uploadedInThisTry = <String>{};

  /// The pictures the server has are those of another product, and stay with it whatever is done here.
  bool _areOfAnother = false;
  final List<ColorImage> _replaced = <ColorImage>[];

  static String _bare(String? colour) => (colour ?? '').replaceAll('#', '');

  Future<void> pickImage(ProductPicture picture, {int shade = 0}) async {
    if (picture == ProductPicture.further) return _pickFurther();

    final XFile? picked = await ImageValidationHelper.validateAndPickImage(
        source: ImageSource.gallery, context: Get.context!);
    if (picked == null) return;

    switch (picture) {
      case ProductPicture.main:
        _thumbnailImageModel =
            ImageModel(type: 'thumbnail', color: '', image: picked);
        if (!_isSharedWithItsOwn) {
          _metaImageModel = ImageModel(type: 'meta', color: '', image: picked);
        }
      case ProductPicture.sharing:
        _isSharedWithItsOwn = true;
        _metaImageModel = ImageModel(type: 'meta', color: '', image: picked);
      case ProductPicture.ofAShade:
        imagesWithColor[shade]
          ..image = picked
          ..type = 'product';
      case ProductPicture.further:
        break;
    }
    notifyListeners();
  }

  /// The further pictures of a product are chosen together, in the order they were touched.
  Future<void> _pickFurther() async {
    final List<XFile> picked =
        await ImageValidationHelper.validateAndPickMultipleImages();
    if (picked.isEmpty) return;

    withoutColor.addAll(<ImageModel>[
      for (final XFile image in picked)
        ImageModel(type: 'product', color: '', image: image),
    ]);
    notifyListeners();
  }

  /// Takes back a picture that was not sent yet.
  void removeImage(int index, bool fromColor) {
    if (fromColor) {
      imagesWithColor[index].image = null;
    } else {
      withoutColor.removeAt(index);
    }
    notifyListeners();
  }

  /// Sends one picture. The product, which is sent after its pictures, names them by what the server answers here.
  Future<bool> addProductImage(
      BuildContext context,
      ImageModel imageForUpload,
      void Function(bool isTaken, String? name, String? type, String? colour)
          callback) async {
    final bool isOfAShade =
        Provider.of<VariationController>(context, listen: false).hasColours;
    _isLoading = true;
    notifyListeners();

    final ApiResponse answer = await shopServiceInterface.addImage(
        context, imageForUpload, isOfAShade);
    _isLoading = false;

    final bool isTaken = answer.response?.statusCode == 200;
    if (isTaken) {
      final Map<String, dynamic> taken = jsonDecode(answer.response!.data);
      totalUploaded++;
      _takeIn(taken, isOfAShade: isOfAShade);
      callback(true, taken['image_name'], taken['type'],
          taken['color_image']?['color']);
    } else {
      ApiChecker.checkApi(answer,
          otherwise: getTranslated('image_upload_failed', Get.context!));
    }
    notifyListeners();

    return isTaken;
  }

  void _takeIn(Map<String, dynamic> taken, {required bool isOfAShade}) {
    final String? name = taken['image_name'];
    if (name == null || name == 'null') return;

    _uploadedInThisTry.add(name);
    if (taken['type'] != 'product') return;

    final String storage = taken['storage'] ?? 'public';
    productReturnImageList
        ?.add(<String, dynamic>{'image_name': name, 'storage': storage});
    if (isOfAShade) {
      _keepForItsShade(ColorImage(
          color: taken['color_image']?['color'],
          imageName: ImageFullUrl(key: name),
          storage: storage));
    }
  }

  void _keepForItsShade(ColorImage picture) {
    final int place = picture.color == null
        ? -1
        : colorImageObject
            .indexWhere((ColorImage known) => known.color == picture.color);
    if (place < 0) {
      colorImageObject.add(picture);
    } else {
      colorImageObject[place] = picture;
    }
  }

  /// A product the server refused is sent again with all its pictures: those that were taken in with the refused one are not its own.
  void forgetTheUploadsOfTheLastTry() {
    totalUploaded = 0;
    _replaced.clear();
    productReturnImageList?.removeWhere((Map<String, dynamic> image) =>
        _uploadedInThisTry.contains(image['image_name']));
    colorImageObject.removeWhere((ColorImage image) =>
        _uploadedInThisTry.contains(image.imageName?.key));
    for (final ColorImage kept in _keptOfAShade) {
      if (!colorImageObject.contains(kept)) _keepForItsShade(kept);
    }
    _uploadedInThisTry.clear();
  }

  /// The pictures the server has of a product. Read after its shades, so that each finds its own.
  Future<void> getProductImage(String id, {bool isForACopy = false}) async {
    _isLoading = true;
    _areOfAnother = isForACopy;
    readsAgain();
    final ApiResponse answer = await shopServiceInterface.getProductImage(id);
    _isLoading = false;
    if (answer.response?.statusCode == 200) {
      _keep(ProductImagesModel.fromJson(answer.response!.data));
    } else {
      wasNotRead(answer);
    }
    notifyListeners();
  }

  void _keep(ProductImagesModel atTheServer) {
    _keptOfAShade = <ColorImage>[...?atTheServer.colorImage];
    colorImageObject = <ColorImage>[..._keptOfAShade];

    final Set<String?> ofAShade = <String?>{};
    for (final ImageModel place in imagesWithColor) {
      place.colorImage = null;
      for (final ColorImage picture in _keptOfAShade) {
        if (picture.color == null || picture.color != _bare(place.color)) {
          continue;
        }
        place
          ..imageString = picture.imageName?.key
          ..colorImage = picture;
        ofAShade.add(picture.imageName?.key);
      }
    }

    final List<ImageFullUrl> pictures = <ImageFullUrl>[
      for (final ImageFullUrl picture
          in atTheServer.images ?? const <ImageFullUrl>[])
        if (picture.path?.isNotEmpty ?? false) picture,
    ];
    imagesWithoutColor = <ImageFullUrl>[
      for (final ImageFullUrl picture in pictures)
        if (!ofAShade.contains(picture.key)) picture,
    ];
    productReturnImageList = <Map<String, dynamic>>[
      for (final ImageFullUrl picture in pictures)
        <String, dynamic>{
          'image_name': picture.key,
          'storage': atTheServer.storageOf(picture.key) ?? 'public',
        },
    ];
  }

  /// Everything as for a product that has no picture yet.
  void removeProductImage({bool isUpdate = false}) {
    _thumbnailImageModel = null;
    _metaImageModel = null;
    _isSharedWithItsOwn = false;
    imagesWithColor = <ImageModel>[];
    withoutColor = <ImageModel>[];
    imagesWithoutColor = <ImageFullUrl>[];
    productReturnImageList = <Map<String, dynamic>>[];
    colorImageObject = <ColorImage>[];
    _keptOfAShade = <ColorImage>[];
    _areOfAnother = false;
    _uploadedInThisTry.clear();
    _replaced.clear();
    if (isUpdate) notifyListeners();
  }

  /// Takes away a picture the server has. It cannot be brought back; one of another product is only left out here.
  Future<bool> deleteProductImage(String id, String name, String? color) async {
    if (_areOfAnother) {
      _leaveOut(name);
      notifyListeners();
      return true;
    }
    final bool isGone = await _deleteAtTheServer(id, name, color);
    if (isGone) await getProductImage(id);

    return isGone;
  }

  void _leaveOut(String? name) {
    bool isIt(ColorImage picture) => picture.imageName?.key == name;

    imagesWithoutColor.removeWhere((ImageFullUrl kept) => kept.key == name);
    productReturnImageList?.removeWhere(
        (Map<String, dynamic> kept) => kept['image_name'] == name);
    colorImageObject.removeWhere(isIt);
    _keptOfAShade.removeWhere(isIt);
    for (final ImageModel place in imagesWithColor) {
      if (place.colorImage case final ColorImage picture when isIt(picture)) {
        place
          ..colorImage = null
          ..imageString = null;
      }
    }
  }

  Future<bool> _deleteAtTheServer(String id, String name, String? color) async {
    final ApiResponse answer =
        await shopServiceInterface.deleteProductImage(id, name, color);
    final bool isGone = answer.response?.statusCode == 200;
    if (!isGone) ApiChecker.checkApi(answer);

    return isGone;
  }

  void addWithColorImage(String? colorCode, {bool isUpdate = false}) {
    imagesWithColor.add(ImageModel(color: colorCode));
    if (isUpdate) notifyListeners();
  }

  void removeWithColorImage(int index) {
    imagesWithColor.removeAt(index);
    notifyListeners();
  }

  void emptyWithColorImage() {
    imagesWithColor = <ImageModel>[];
  }

  /// Sends the pictures of the shades that got a new one. Answers whether all of them were taken in.
  Future<bool> onUploadColorImages(BuildContext context) async {
    for (final ImageModel place in <ImageModel>[...imagesWithColor]) {
      if (place.image == null) continue;

      final ColorImage? before = place.colorImage;
      if (!context.mounted ||
          !await addProductImage(context, place, (_, __, ___, ____) {})) {
        return false;
      }
      if (before?.imageName?.key == null) continue;
      if (_areOfAnother) {
        _leaveOut(before!.imageName!.key);
      } else {
        _replaced.add(before!);
      }
    }

    return true;
  }

  /// The pictures that were replaced go once the product was saved without them.
  Future<void> onDeleteColorImages(Product product) async {
    for (final ColorImage picture in <ColorImage>[..._replaced]) {
      await _deleteAtTheServer('${product.id}', picture.imageName!.key!, null);
    }
    _replaced.clear();
  }
}
