import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/image_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/add_product_section_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_photo_tile_widget.dart';

/// A picture for each colour the product comes in.
class ColorVariationImageWidget extends StatelessWidget {
  final Product? product;
  const ColorVariationImageWidget({super.key, this.product});

  static Color _colorOf(String? code) => Color(int.parse(
      code == null ? '0xff000000' : '0xff${code.substring(1, 7)}'));

  @override
  Widget build(BuildContext context) {
    final bool update = product != null;

    return Consumer<AddProductImageController>(
      builder: (BuildContext context,
          AddProductImageController addProductImageController, _) {
        final List<ImageModel> images =
            addProductImageController.imagesWithColor;

        return AddProductSectionWidget(
          title: getTranslated('colour_wise_images', context)!,
          media: 'product_color',
          subTitle:
              '${getTranslated('jpg_png_less_then_1_mb', context) ?? ''} ${getTranslated('ratio_1_1', context) ?? ''}',
          childrens: <Widget>[
            ProductPhotosWidget(children: <Widget>[
              for (int index = 0; index < images.length; index++)
                _tile(context, addProductImageController, images[index], index,
                    update),
            ]),
          ],
        );
      },
    );
  }

  Widget _tile(BuildContext context, AddProductImageController controller,
      ImageModel image, int index, bool update) {
    final String? kept =
        update ? image.colorImage?.imageName?.path : null;
    final bool isKept = kept != null && kept != '';
    final bool isEmptyOfAColor = image.color != null && image.image == null;

    return ProductPhotoTileWidget(
      label: getTranslated('click_to_add', context)!,
      dot: _colorOf(image.color),
      picture: image.image != null
          ? Image.file(File(image.image!.path), fit: BoxFit.cover)
          : isKept
              ? CustomImageWidget(
                  placeholder: Images.placeholderImage,
                  image: kept,
                  fit: BoxFit.cover)
              : null,
      onPick: () => isEmptyOfAColor && !isKept
          ? controller.pickImage(false, false, false, index, update: update)
          : controller.pickImage(false, false, false, index),
    );
  }
}
