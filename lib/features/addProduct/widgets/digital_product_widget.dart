import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/add_product_section_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_file_tile_widget.dart';

/// What kind of thing is sold and, in the second step, the file of a digital one.
class DigitalProductWidget extends StatefulWidget {
  final AddProductController? resProvider;
  final Product? product;
  final bool fromAddProductNextScreen;
  const DigitalProductWidget(
      {super.key,
      this.resProvider,
      this.product,
      this.fromAddProductNextScreen = false});

  @override
  State<DigitalProductWidget> createState() => _DigitalProductWidgetState();
}

class _DigitalProductWidgetState extends State<DigitalProductWidget> {
  PlatformFile? fileNamed;
  File? file;
  int? fileSize;

  bool get _hasFile =>
      fileNamed != null || widget.product?.digitalFileReady != null;

  Future<void> _pick(DigitalProductController digitalProductController) async {
    final List<String> disallowedExtensions = <String>[
      ...AppConstants.disallowedExtensions,
      if (_hasFile != AppConstants.demo) 'zip',
    ];

    FilePickerResult? result =
        await FilePicker.platform.pickFiles(type: FileType.custom);
    if (result == null) return;

    if (disallowedExtensions
        .contains(result.files.first.extension?.toLowerCase())) {
      showCustomSnackBarWidget(
          '${getTranslated('invalid_file_type', Get.context!)} ', Get.context!,
          sanckBarType: SnackBarType.error);
      return;
    }

    final double size = ImageValidationHelper.getFileSizeFromFile(
        File(result.files.single.path!));
    final ConfigModel? configModel =
        Provider.of<SplashController>(Get.context!, listen: false).configModel;
    final num limit = configModel?.systemGeneralFileUploadMaxSize ??
        AppConstants.fileImageMaxLimit;
    if (size > limit) {
      showCustomSnackBarWidget(
          '${getTranslated('maximum_image_size', Get.context!)} ${limit}MB',
          Get.context!,
          sanckBarType: SnackBarType.warning);
      return;
    }

    file = File(result.files.single.path!);
    fileSize = await file!.length();
    fileNamed = result.files.first;
    digitalProductController.setSelectedFileName(file);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.fromAddProductNextScreen) {
      return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(getTranslated('product_type', context)!,
                style: robotoMedium.copyWith(
                    fontSize: 13.5,
                    color: LavkooPalette.of(context).mutedText)),
            const SizedBox(height: 8),
            LavkooChoicesWidget<int>(
              padding: EdgeInsets.zero,
              choices: <int, String>{
                0: getTranslated('physical', context)!,
                1: getTranslated('digital', context)!,
              },
              chosen: widget.resProvider!.productTypeIndex == 0 ? 0 : 1,
              onChosen: (int type) =>
                  widget.resProvider!.setProductTypeIndex(type, true),
            ),
            const SizedBox(height: 18),
          ]);
    }

    return Consumer<DigitalProductController>(
      builder: (BuildContext context,
          DigitalProductController digitalProductController, _) {
        if (widget.resProvider!.productTypeIndex != 1 ||
            digitalProductController.digitalProductTypeIndex != 1) {
          return const SizedBox();
        }

        return AddProductSectionWidget(
          title: getTranslated('upload_file', context)!,
          media: 'digital_product',
          childrens: <Widget>[
            ProductFileTileWidget(
              label: getTranslated('click_to_add', context)!,
              fileName: _hasFile
                  ? fileNamed?.name ?? '${widget.product?.digitalFileReady}'
                  : null,
              onPick: () => _pick(digitalProductController),
            ),
          ],
        );
      },
    );
  }
}
