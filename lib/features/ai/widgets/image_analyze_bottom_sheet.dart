import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_photo_tile_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/ai_fill_button_widget.dart';

class ImageAnalyzeBottomSheet extends StatefulWidget {
  final List<Language>? languageList;
  final TabController? tabController;
  final List<TextEditingController>? nameControllerList;
  final List<TextEditingController>? descriptionControllerList;
  const ImageAnalyzeBottomSheet({super.key, this.languageList, this.tabController, this.nameControllerList, this.descriptionControllerList});

  @override
  State<ImageAnalyzeBottomSheet> createState() => _ImageAnalyzeBottomSheetState();
}

class _ImageAnalyzeBottomSheetState extends State<ImageAnalyzeBottomSheet> {

  @override
  void initState() {
    super.initState();
    Provider.of<AiController>(context,listen: false).setRequestType(false, willUpdate: false);
    Provider.of<AiController>(context,listen: false).removeImage();
  }

  void _write(AiController aiController) {
    if (aiController.pickedLogo == null) {
      showCustomSnackBarWidget(getTranslated('please_upload_an_image', context) ?? '', context);
      return;
    }
    aiController.generateAndSetDataFromImage(
      image: aiController.pickedLogo!,
      tabController: widget.tabController,
      nameControllerList: widget.nameControllerList,
      languageList: widget.languageList,
    )?.then((data) async {
      await Future.delayed(const Duration(milliseconds: 500));

      if (data?.data != null) {
        aiController.generateAddProductPageSetup(
          data?.data ?? '',
          widget.tabController,
          widget.languageList,
          widget.descriptionControllerList,
        );
      }

      if (data?.data != null) {
        Navigator.of(Get.context!).pop();
        Navigator.of(Get.context!).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    String words(String key) => getTranslated(key, context) ?? '';
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle note = robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText);

    return Consumer<AiController>(
      builder: (context, aiController, _) => LavkooSheetWidget(
        title: words('upload_image'),
        actions: [
          LavkooBusyButtonWidget(
            text: words('analyze_and_generate_content'),
            icon: Icons.auto_awesome_rounded,
            isBusy: aiController.imageLoading,
            onPressed: () => _write(aiController),
          ),
        ],
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(words('please_give_proper_image_to_generate_full_data_for_your_food'), style: note.copyWith(color: palette.text)),
          const SizedBox(height: 4),
          Text('• ${words('try_to_use_a_clean_and_avoid_blur_image')}', style: note),
          Text('• ${words('use_as_close_as_your_product_image')}', style: note),
          const SizedBox(height: 18),
          Center(
            child: SizedBox(
              width: 190,
              child: ProductPhotoTileWidget(
                label: words('upload_image'),
                picture: aiController.pickedLogo == null ? null : Image.file(File(aiController.pickedLogo!.path), fit: BoxFit.cover),
                onPick: () => aiController.pickImage(true, false),
              ),
            ),
          ),
          if (aiController.imageLoading)
            Padding(padding: EdgeInsets.only(top: 16), child: Center(child: AiAtWorkWidget())),
        ]),
      ),
    );
  }
}
