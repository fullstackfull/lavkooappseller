import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/data/model/image_full_url.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/image_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/chapter_part_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/film_strip_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapter_frame_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_picture_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The second chapter: the pictures. The main one stands on the stage, the further ones hang on an uneven wall, and a film
/// is wound on its strip.
class ProductPicturesScreen extends StatelessWidget {
  const ProductPicturesScreen({super.key, required this.draft});

  final ProductDraft draft;

  AddProductImageController get _pictures => draft.pictures;

  @override
  Widget build(BuildContext context) => ProductChapterFrameWidget(
        draft: draft,
        chapter: ProductChapter.pictures,
        builder: (BuildContext context, PlaceOfPart at) => <Widget>[
          at(ProductPart.mainPicture, _main(context)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: MediaGuidanceWidget(
              of: 'product',
              textAlign: TextAlign.center,
              style: LavkooType.note
                  .copyWith(color: LavkooPalette.of(context).mutedText),
            ),
          ),
          at(ProductPart.furtherPictures, _wall(context)),
          at(ProductPart.film, _film(context)),
        ],
      );

  static const double _wide = 188;
  static const double _tall = 232;
  static const BorderRadius _arch = BorderRadius.vertical(
      top: Radius.circular(_wide / 2), bottom: Radius.circular(18));

  Widget _main(BuildContext context) {
    final PictureSource? picture = draft.mainPicture;
    final String? fault = draft.fault(ProductPart.mainPicture, context);
    void pick() => _pictures.pickImage(ProductPicture.main);

    return LavkooStageWidget(
      buttons: <Widget>[
        LavkooRoundButtonWidget(
          icon: Icons.photo_camera_outlined,
          label: getTranslated('upload_thumbnail', context)!,
          look: LavkooRoundLook.dark,
          size: 48,
          onTap: pick,
        ),
      ],
      child: Builder(
        builder: (BuildContext context) => Column(children: <Widget>[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: LavkooStageNameWidget(
                getTranslated('upload_thumbnail', context)!),
          ),
          const SizedBox(height: 6),
          LavkooPressWidget(
            onTap: pick,
            label: getTranslated('upload_thumbnail', context),
            child: AnimatedSwitcher(
              duration: LavkooMotion.of(context).duration,
              child: picture == null
                  ? _emptyArch(context)
                  : ProductPictureWidget(picture,
                      key: ValueKey<PictureSource>(picture),
                      width: _wide,
                      height: _tall,
                      corners: _arch),
            ),
          ),
          if (fault != null)
            LavkooFaultWidget(fault)
          else ...<Widget>[
            const SizedBox(height: 12),
            Text(getTranslated('it_is_seen_first_everywhere', context)!,
                textAlign: TextAlign.center,
                style: LavkooType.note.copyWith(
                    height: 1.45, color: LavkooPalette.of(context).secondText)),
          ],
        ]),
      ),
    );
  }

  Widget _emptyArch(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooNicheWidget(
      width: _wide,
      height: _tall,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 62),
        child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Icon(Icons.add_photo_alternate_outlined,
              size: 46, color: palette.accent),
          const SizedBox(height: 12),
          Text(getTranslated('choose_the_main_picture', context)!,
              textAlign: TextAlign.center,
              style: LavkooType.label.copyWith(color: palette.text)),
        ]),
      ),
    );
  }

  /// Two columns whose pictures are not equally high, begun by the way to add one.
  Widget _wall(BuildContext context) {
    const List<double> heights = <double>[196, 150, 168, 210];
    final List<Widget> tiles = <Widget>[
      _adds(context),
      for (final (int place, ImageFullUrl kept)
          in _pictures.imagesWithoutColor.indexed)
        _hanging(
          context,
          (path: null, address: kept.path),
          height: heights[place % heights.length],
          onRemove: () => _askToDelete(context, kept),
        ),
      for (final (int place, ImageModel picked)
          in _pictures.withoutColor.indexed)
        _hanging(
          context,
          (path: picked.image?.path, address: null),
          height: heights[
              (place + _pictures.imagesWithoutColor.length) % heights.length],
          onRemove: () => _pictures.removeImage(place, false),
        ),
    ];

    return ChapterPartWidget(
      title: getTranslated('additional_product_images', context)!,
      note: getTranslated('upload_any_additional_images_for', context),
      children: <Widget>[
        if (draft.fault(ProductPart.furtherPictures, context)
            case final String fault)
          Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LavkooFaultWidget(fault)),
        LavkooGrowWidget(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: <Widget>[
              for (final int column in const <int>[0, 1])
                Expanded(
                  child: Column(spacing: 12, children: <Widget>[
                    for (int place = column; place < tiles.length; place += 2)
                      tiles[place],
                  ]),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _adds(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Material(
      color: palette.surfaceOver,
      clipBehavior: Clip.antiAlias,
      shape: LavkooShape.field(palette.strongBorder),
      child: InkWell(
        onTap: () => _pictures.pickImage(ProductPicture.further),
        child: SizedBox(
          width: double.infinity,
          height: 128,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(Icons.add_photo_alternate_outlined,
                  size: 30, color: palette.primary),
              const SizedBox(height: 8),
              Text(getTranslated('add_a_picture', context)!,
                  textAlign: TextAlign.center,
                  style: LavkooType.label.copyWith(color: palette.primary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hanging(BuildContext context, PictureSource picture,
          {required double height, required VoidCallback onRemove}) =>
      Stack(children: <Widget>[
        ProductPictureWidget(picture, width: double.infinity, height: height),
        PositionedDirectional(
          top: 4,
          end: 4,
          child: LavkooRoundButtonWidget(
            icon: Icons.close_rounded,
            label: getTranslated('delete', context)!,
            look: LavkooRoundLook.dark,
            size: 44,
            onTap: onRemove,
          ),
        ),
      ]);

  /// The server has it, and it is gone there with the touch: not when the product is saved. Left out of a new product, it
  /// stays with the one it came from, and there is nothing to ask.
  void _askToDelete(BuildContext context, ImageFullUrl picture) {
    void delete() => _pictures.deleteProductImage(
        '${draft.original!.id}', picture.key ?? '', null);
    if (draft.isNew) return delete();

    LavkooAskWidget.show(
      context,
      title: getTranslated('delete_this_picture', context)!,
      note: getTranslated('delete_this_picture_note', context)!,
      action: getTranslated('delete', context)!,
      onYes: delete,
    );
  }

  Widget _film(BuildContext context) {
    final String? fault = draft.fault(ProductPart.film, context);

    return ChapterPartWidget(
      title: getTranslated('product_video_link', context)!,
      note: getTranslated('add_the_youtube_video_link_here', context),
      children: <Widget>[
        FilmStripWidget(isWound: draft.hasAFilm),
        const SizedBox(height: 12),
        TextField(
          controller: draft.form.youtubeLinkController,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.left,
          style: LavkooType.words(
              15, FontWeight.w600, LavkooPalette.of(context).text),
          decoration: InputDecoration(
            isDense: true,
            labelText: getTranslated('youtube_video_link', context),
            hintText: 'https://www.youtube.com/embed/…',
            hintStyle: LavkooType.words(
                15, FontWeight.w500, LavkooPalette.of(context).mutedText),
            hintTextDirection: TextDirection.ltr,
            errorText: fault,
            errorMaxLines: 3,
          ),
        ),
      ],
    );
  }
}
