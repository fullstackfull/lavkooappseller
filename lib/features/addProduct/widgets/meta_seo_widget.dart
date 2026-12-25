import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Whether search engines may show the product, and how much of it.
class MetaSeoWidget extends StatelessWidget {
  const MetaSeoWidget({super.key});

  void _allow(AddProductController product, bool isAllowed) {
    final info = product.metaSeoInfo!;
    final String refused = isAllowed ? '0' : '1';

    info.metaIndex = isAllowed ? 'index' : 'noindex';
    info.metaNoFollow = isAllowed ? 'follow' : 'nofollow';
    info.metaNoImageIndex = refused;
    info.metaNoArchive = refused;
    info.metaNoSnippet = refused;
    product.updateState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AddProductController>(
      builder: (BuildContext context, AddProductController product, _) {
        final info = product.metaSeoInfo;
        String words(String key) => getTranslated(key, context) ?? '';

        void change(void Function() how) {
          how();
          product.updateState();
        }

        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooChoicesWidget<bool>(
                padding: EdgeInsets.zero,
                choices: <bool, String>{
                  true: words('index'),
                  false: words('no_index'),
                },
                chosen: info?.metaIndex != 'noindex',
                onChosen: (bool isAllowed) => _allow(product, isAllowed),
              ),
              const SizedBox(height: 12),
              LavkooSwitchFieldWidget(
                title: words('no_follow'),
                value: info?.metaNoFollow == 'nofollow',
                onChanged: (bool isOn) => change(
                    () => info!.metaNoFollow = isOn ? 'nofollow' : '0'),
              ),
              LavkooSwitchFieldWidget(
                title: words('no_archive'),
                value: info?.metaNoArchive == '1',
                onChanged: (bool isOn) =>
                    change(() => info!.metaNoArchive = isOn ? '1' : '0'),
              ),
              LavkooSwitchFieldWidget(
                title: words('no_image_index'),
                value: info?.metaNoImageIndex == '1',
                onChanged: (bool isOn) =>
                    change(() => info!.metaNoImageIndex = isOn ? '1' : '0'),
              ),
              LavkooSwitchFieldWidget(
                title: words('no_snippet'),
                value: info?.metaNoSnippet == '1',
                onChanged: (bool isOn) =>
                    change(() => info!.metaNoSnippet = isOn ? '1' : '0'),
              ),
              const Divider(height: 28),
              LavkooSwitchFieldWidget(
                title: words('max_snippet'),
                note: words('maximum_characters_for'),
                value: info?.metaMaxSnippet == '1',
                onChanged: (bool isOn) =>
                    change(() => info!.metaMaxSnippet = isOn ? '1' : '0'),
              ),
              if (info?.metaMaxSnippet == '1')
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 14),
                  child: CustomTextFieldWidget(
                    textInputType: TextInputType.number,
                    controller: product.maxSnippetController,
                    border: true,
                    hintText: words('input_snippet_value'),
                    onChanged: (value) =>
                        change(() => info?.metaMaxSnippetValue = value),
                  ),
                ),
              const SizedBox(height: 8),
              LavkooSwitchFieldWidget(
                title: words('max_video_preview'),
                note: words('maximum_seconds_for_the_video'),
                value: info?.metaMaxVideoPreview == '1',
                onChanged: (bool isOn) =>
                    change(() => info!.metaMaxVideoPreview = isOn ? '1' : '0'),
              ),
              if (info?.metaMaxVideoPreview == '1')
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 14),
                  child: CustomTextFieldWidget(
                    textInputType: TextInputType.number,
                    controller: product.maxImagePreviewController,
                    border: true,
                    hintText: words('input_max_video_preview_value'),
                    onChanged: (value) =>
                        change(() => info?.metaMaxVideoPreviewValue = value),
                  ),
                ),
              const SizedBox(height: 8),
              LavkooSwitchFieldWidget(
                title: words('max_image_preview'),
                note: words('determine_the_maximum_size_or'),
                value: info?.metaMaxImagePreview == '1',
                onChanged: (bool isOn) =>
                    change(() => info!.metaMaxImagePreview = isOn ? '1' : '0'),
              ),
              if (info?.metaMaxImagePreview == '1')
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: LavkooSelectWidget<String>(
                    label: words('max_image_preview'),
                    options: <String, String>{
                      for (final String size in product.imagePreviewType)
                        size: getTranslated(size, context) ?? size,
                    },
                    chosen: product.imagePreviewSelectedType,
                    onChosen: (String size) =>
                        product.setImagePreviewType(size, true),
                  ),
                ),
            ]);
      },
    );
  }
}
