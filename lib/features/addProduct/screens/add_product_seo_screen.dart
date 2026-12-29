import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_field_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/chapter_part_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapter_frame_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_names_field_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/search_rules_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/seo_preview_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/models/ai_meta_seo_model.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/helper_pen_widget.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The last chapter: how the product is found. What others will see of it stands over the words that make it.
class AddProductSeoScreen extends StatelessWidget {
  const AddProductSeoScreen({super.key, required this.draft});

  final ProductDraft draft;

  @override
  Widget build(BuildContext context) => ProductChapterFrameWidget(
        draft: draft,
        chapter: ProductChapter.search,
        builder: (BuildContext context, PlaceOfPart at) => <Widget>[
          SeoPreviewWidget(draft: draft),
          ChapterPartWidget(
            title: getTranslated('product_seo', context)!,
            note: getTranslated(
                'add_meta_titles_descriptions_and_images_for_products',
                context),
            pen: (Widget name) => _pen(context, name),
            children: _words(context),
          ),
          ChapterPartWidget(
            title: getTranslated('tags', context)!,
            children: <Widget>[
              ProductNamesFieldWidget(
                label: getTranslated('tag_add', context)!,
                note: getTranslated('tags_note', context),
                names: draft.tags,
                onAdded: draft.addTag,
                onRemoved: draft.removeTag,
                isEndedByAComma: true,
                margin: EdgeInsets.zero,
              ),
            ],
          ),
          ChapterPartWidget(
            title: getTranslated('product_seo_settings', context)!,
            note:
                getTranslated('setup_how_to_indexing_snippet_preview', context),
            children: <Widget>[SearchRulesWidget(form: draft.form)],
          ),
        ],
      );

  List<Widget> _words(BuildContext context) => <Widget>[
        TextField(
          controller: draft.seoTitle,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
              labelText: getTranslated('meta_title', context)),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: draft.seoDescription,
          minLines: 3,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
              alignLabelWithHint: true,
              labelText: getTranslated('meta_description_hint', context)),
        ),
        const SizedBox(height: 18),
        _sharingPicture(context),
      ];

  Widget _sharingPicture(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        LavkooPhotoFieldWidget(
          width: 116,
          height: 96,
          path: draft.sharingPicture?.path,
          address: draft.sharingPicture?.address,
          onPick: () => draft.pictures.pickImage(ProductPicture.sharing),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(getTranslated('meta_image', context)!,
                  style: LavkooType.label.copyWith(color: palette.text)),
              const SizedBox(height: 4),
              MediaGuidanceWidget(
                of: 'social_sharing',
                otherwise:
                    '${getTranslated('jpg_png_less_then_1_mb', context)} ${getTranslated('ratio_1_1', context)}',
                style: LavkooType.note
                    .copyWith(height: 1.45, color: palette.mutedText),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pen(BuildContext context, Widget name) =>
      HelperPenWidget<AiMetaSEOModel>(
        head: name,
        about: getTranslated('product_seo', context)!,
        whyNot: draft.whyTheHelperCannotBegin(context),
        asksAtOnce: draft.chaptersAskTheHelper && draft.seoTitle.text.isEmpty,
        ask: () => draft.helper.generateMetaSeoSetup(
            title: draft.nameFor(context),
            description: draft.descriptionFor(context)),
        facts: (AiMetaSEOModel suggestion) => <SuggestedFact>[
          if (suggestion.data?.metaTitle case final String title)
            (name: getTranslated('meta_title', context), words: title),
          if (suggestion.data?.metaDescription case final String description)
            (
              name: getTranslated('meta_description_hint', context),
              words: description
            ),
          if (suggestion.data?.metaIndex case final String rule)
            (
              name: getTranslated('product_seo_settings', context),
              words: getTranslated(
                  rule == 'noindex' ? 'no_index' : 'index', context)!
            ),
        ],
        onTake: (AiMetaSEOModel suggestion) {
          if (suggestion.data?.metaTitle case final String title) {
            draft.seoTitle.text = title;
          }
          if (suggestion.data?.metaDescription case final String description) {
            draft.seoDescription.text = description;
          }
          draft.form.updateMetaSeoInfo(suggestion);
        },
      );
}
