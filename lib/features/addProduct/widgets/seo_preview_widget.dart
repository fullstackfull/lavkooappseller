import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_picture_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How the product will be met outside the shop, as it is being written: among the answers of a search, and in a message in
/// which somebody passes it on.
class SeoPreviewWidget extends StatefulWidget {
  const SeoPreviewWidget({super.key, required this.draft});

  final ProductDraft draft;

  @override
  State<SeoPreviewWidget> createState() => _SeoPreviewWidgetState();
}

class _SeoPreviewWidgetState extends State<SeoPreviewWidget> {
  bool _isInAMessage = false;

  ProductDraft get _draft => widget.draft;

  /// Until a title is written, the name of the product stands there, as it does in the shop.
  String get _title =>
      _firstOf(_draft.seoTitle.text, _draft.nameFor(context), 'meta_title');
  String get _description => _firstOf(_draft.seoDescription.text,
      _draft.descriptionFor(context), 'meta_description_hint');

  String _firstOf(String own, String ofTheProduct, String otherwise) =>
      <String>[own.trim(), ofTheProduct, getTranslated(otherwise, context)!]
          .firstWhere((String words) => words.isNotEmpty);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooSegmentsWidget<bool>(
              segments: <bool, String>{
                false: getTranslated('in_a_search', context)!,
                true: getTranslated('in_a_message', context)!,
              },
              chosen: _isInAMessage,
              onChosen: (bool isInAMessage) =>
                  setState(() => _isInAMessage = isInAMessage),
            ),
            const SizedBox(height: 14),
            Semantics(
              container: true,
              label: getTranslated('as_others_see_it', context),
              child: LavkooGrowWidget(
                child: _isInAMessage ? _message(context) : _found(context),
              ),
            ),
          ],
        ),
      );

  /// Something a customer may write who is looking for such a product.
  String get _searched =>
      _draft.tags.firstOrNull ?? _draft.category?.name ?? '';

  bool get _isHidden => _draft.form.metaSeoInfo?.metaIndex == 'noindex';

  Widget _found(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaperWidget(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(children: <Widget>[
            Icon(Icons.search_rounded, size: 18, color: palette.mutedText),
            const SizedBox(width: 8),
            Expanded(
              child: LavkooNameText(_searched,
                  maxLines: 1,
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
            ),
          ]),
          const SizedBox(height: 14),
          if (_isHidden)
            Text(getTranslated('not_found_in_a_search', context)!,
                style: LavkooType.label
                    .copyWith(height: 1.5, color: palette.warning))
          else ...<Widget>[
            LavkooNameText(_title,
                maxLines: 2,
                style: LavkooType.words(18, FontWeight.w700, palette.primary)
                    .copyWith(height: 1.35)),
            const SizedBox(height: 5),
            LavkooNameText(_description,
                maxLines: 3,
                style: LavkooType.note
                    .copyWith(height: 1.5, color: palette.secondText)),
          ],
        ],
      ),
    );
  }

  Widget _message(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final PictureSource? picture = _draft.sharingPicture ?? _draft.mainPicture;

    return LavkooBubbleWidget(
      isMine: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (picture != null) ...<Widget>[
            ProductPictureWidget(picture,
                width: 236,
                height: 124,
                corners: BorderRadius.circular(LavkooShape.inner)),
            const SizedBox(height: 10),
          ],
          LavkooNameText(_title,
              maxLines: 2,
              style: LavkooType.words(15, FontWeight.w800, palette.text)
                  .copyWith(height: 1.35)),
          const SizedBox(height: 3),
          LavkooNameText(_description,
              maxLines: 3,
              style: LavkooType.note
                  .copyWith(height: 1.45, color: palette.secondText)),
        ],
      ),
    );
  }
}
