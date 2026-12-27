import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/ai_fill_button_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What a product is called and what is said about it, in one of the languages of the shop.
class TitleAndDescriptionWidget extends StatefulWidget {
  final AddProductController resProvider;
  final int index;
  final String langCode;
  const TitleAndDescriptionWidget(
      {super.key,
      required this.resProvider,
      required this.index,
      required this.langCode});

  @override
  State<TitleAndDescriptionWidget> createState() =>
      _TitleAndDescriptionWidgetState();
}

class _TitleAndDescriptionWidgetState extends State<TitleAndDescriptionWidget> {
  TextEditingController get _title =>
      widget.resProvider.titleControllerList[widget.index];
  TextEditingController get _description =>
      widget.resProvider.descriptionControllerList[widget.index];

  bool _isNamed() {
    if (_title.text.isNotEmpty) return true;
    showCustomSnackBarWidget(
        '${getTranslated('product_name_required', context)}', context);
    return false;
  }

  Future<void> _writeTitle(AiController assistant) async {
    if (!_isNamed()) return;
    await assistant.generateTitle(
        title: _title.text.trim(), langCode: widget.langCode);
    if (assistant.titleModel == null) return;
    _title.text = assistant.titleModel?.data ?? '';
    if (mounted) setState(() {});
  }

  Future<void> _writeDescription(AiController assistant) async {
    if (!_isNamed()) return;
    await assistant.generateDescription(
        title: _title.text.trim(), langCode: widget.langCode);
    if (assistant.description?.data?.isEmpty ?? true) return;
    _description.text = assistant.description?.data ?? '';
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // A saved form empties its languages while its page is still leaving.
    if (widget.index >= widget.resProvider.titleControllerList.length) return const SizedBox.shrink();

    final String name = getTranslated('product_name', context)!;
    final String description = getTranslated('product_description', context)!;

    return Consumer<AiController>(
      builder: (BuildContext context, AiController assistant, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            CustomTextFieldWidget(
              formProduct: true,
              textInputAction: TextInputAction.next,
              controller: TextEditingController(text: _title.text),
              textInputType: TextInputType.name,
              required: true,
              hintText: name,
              border: true,
              onChanged: (String text) =>
                  widget.resProvider.setTitle(widget.index, text),
            ),
            _fill(name, assistant.titleLoading, () => _writeTitle(assistant)),
            const SizedBox(height: 14),
            CustomTextFieldWidget(
              formProduct: true,
              required: true,
              isDescription: true,
              controller: TextEditingController(text: _description.text),
              onChanged: (String text) =>
                  widget.resProvider.setDescription(widget.index, text),
              textInputType: TextInputType.multiline,
              maxLine: 5,
              border: true,
              hintText: description,
            ),
            _fill(description, assistant.descLoading,
                () => _writeDescription(assistant)),
          ]),
    );
  }

  Widget _fill(String about, bool isBusy, VoidCallback onTap) =>
      AiFillButtonWidget.isOffered(context)
          ? Padding(
              padding: const EdgeInsets.only(top: 6),
              child:
                  AiFillButtonWidget(isBusy: isBusy, onTap: onTap, about: about),
            )
          : const SizedBox();
}
