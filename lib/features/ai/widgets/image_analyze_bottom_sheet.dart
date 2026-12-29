import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The helper looks at a picture of the product and says what it sees. Taken over, that is the name of the product, and
/// every chapter opened from then on has a suggestion waiting in it.
class ImageAnalyzeBottomSheet extends StatefulWidget {
  const ImageAnalyzeBottomSheet(
      {super.key, required this.draft, required this.language});

  final ProductDraft draft;
  final int language;

  @override
  State<ImageAnalyzeBottomSheet> createState() =>
      _ImageAnalyzeBottomSheetState();
}

class _ImageAnalyzeBottomSheetState extends State<ImageAnalyzeBottomSheet> {
  bool _isLooking = false;
  String? _name;
  String? _whyNot;

  AiController get _helper => widget.draft.helper;

  @override
  void initState() {
    super.initState();
    _helper.removeImage();
  }

  Future<void> _look() async {
    if (_helper.pickedImage == null) {
      setState(
          () => _whyNot = getTranslated('please_upload_an_image', context));
      return;
    }

    setState(() {
      _isLooking = true;
      _whyNot = null;
    });
    final HelpersAnswer<String> answer = await _helper.generateFromImage();
    if (!mounted) return;

    setState(() {
      _isLooking = false;
      _name = answer.suggestion;
      _whyNot = answer.why;
    });
  }

  void _use() {
    _helper.setRequestType(true);
    widget.draft.form.setTitle(widget.language, _name!, isUpdate: true);
    Navigator.pop(context, true);
  }

  Future<void> _pick() async {
    await _helper.pickImage();
    if (mounted) {
      setState(() {
        _name = null;
        _whyNot = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    String words(String key) => getTranslated(key, context)!;
    final String? picture = context.select<AiController, String?>(
        (AiController helper) => helper.pickedImage?.path);

    return LavkooSheetWidget(
      title: words('from_a_picture'),
      actions: <Widget>[
        LavkooBusyButtonWidget(
          text: words(_name == null
              ? 'analyze_and_generate_content'
              : 'take_it_over'),
          icon: _name == null ? Icons.auto_awesome_rounded : null,
          isBusy: _isLooking,
          onPressed: _name == null ? _look : _use,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(child: _arch(context, picture)),
          const SizedBox(height: 16),
          if (_whyNot != null)
            LavkooFaultWidget(_whyNot!)
          else if (_name == null)
            Text(
                <String>[
                  'please_give_proper_image_to_generate_full_data_for_your_food',
                  'use_as_close_as_your_product_image',
                  'try_to_use_a_clean_and_avoid_blur_image',
                ].map(words).join(' '),
                textAlign: TextAlign.center,
                style: LavkooType.note
                    .copyWith(height: 1.55, color: palette.secondText)),
          LavkooGrowWidget(
            child: _name == null
                ? const SizedBox(width: double.infinity)
                : Column(children: <Widget>[
                    Text(words('the_helper_sees'),
                        style: LavkooType.note
                            .copyWith(color: palette.mutedText)),
                    const SizedBox(height: 4),
                    LavkooNameText(_name!,
                        align: TextAlign.center,
                        style: LavkooType.words(
                            19, FontWeight.w800, palette.text)),
                    const SizedBox(height: 8),
                    Text(words('every_chapter_gets_a_suggestion'),
                        textAlign: TextAlign.center,
                        style: LavkooType.note.copyWith(
                            height: 1.5, color: palette.secondText)),
                  ]),
          ),
        ],
      ),
    );
  }

  Widget _arch(BuildContext context, String? picture) {
    const double width = 168;
    const double height = 196;
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: _isLooking ? null : _pick,
      label: getTranslated('upload_image', context),
      child: LavkooNicheWidget(
        width: width,
        height: height,
        child: picture != null
            ? Image.file(File(picture),
                width: width, height: height, fit: BoxFit.cover)
            : Padding(
                padding: const EdgeInsets.only(bottom: 54),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.add_photo_alternate_outlined,
                        size: 40, color: palette.accent),
                    const SizedBox(height: 10),
                    Text(getTranslated('upload_image', context)!,
                        style:
                            LavkooType.label.copyWith(color: palette.primary)),
                  ],
                ),
              ),
      ),
    );
  }
}
