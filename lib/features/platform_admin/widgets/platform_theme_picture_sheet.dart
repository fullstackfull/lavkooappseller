import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/media_fits/media_fits_text_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/media_fits/media_specification.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_themes_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Chooses a picture out of the ones kept for the theme of the market, or adds one of the phone to them first. Answers its address.
Future<String?> choosePlatformThemePicture(
    BuildContext context, PlatformAdminThemesController part,
    {MediaSpecification? fits}) {
  part.loadPictures();
  return showLavkooSheet<String>(
      context, (_) => _Pictures(part: part, fits: fits));
}

class _Pictures extends StatelessWidget {
  final PlatformAdminThemesController part;

  final MediaSpecification? fits;

  const _Pictures({required this.part, this.fits});

  Future<void> _addOne(BuildContext context) async {
    final PlatformPickedPicture? picked = await part.service.pickPicture();
    if (picked == null || !context.mounted) return;

    PlatformThemePicture? kept;
    await carryOutPlatformAct(
      context,
      part: part,
      title: getTranslated('platform_admin_keep_picture', context)!,
      question: getTranslated('platform_admin_keep_picture_question', context)!,
      act: () async {
        kept = await part.keepPicture(picked, label: '');
        return kept != null;
      },
      done: getTranslated('platform_admin_saved', context)!,
    );
    if (kept != null && context.mounted) Navigator.pop(context, kept!.url);
  }

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: getTranslated('platform_admin_choose_picture', context)!,
        child: ListenableBuilder(
          listenable: part,
          builder: (BuildContext context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (part.refusal
                    case final PlatformAdminFailure refusal) ...<Widget>[
                  PlatformAdminFailureBanner(failure: refusal),
                  const SizedBox(height: 10),
                ],
                OutlinedButton.icon(
                  onPressed: part.isWriting ? null : () => _addOne(context),
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(getTranslated(
                      'platform_admin_picture_from_phone', context)!),
                ),
                if (fits != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: MediaFitsTextWidget(fits!),
                  ),
                const SizedBox(height: 12),
                PlatformHeldView<PlatformThemePictures>(
                  held: part.pictures,
                  onRetry: () => part.loadPictures(force: true),
                  builder:
                      (BuildContext context, PlatformThemePictures pictures) =>
                          <Widget>[
                    if (pictures.items.isEmpty)
                      PlatformAdminEmpty(
                          icon: Icons.image_outlined,
                          text: getTranslated(
                              'platform_admin_no_theme_pictures', context)!),
                    Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                      for (final PlatformThemePicture picture in pictures.items)
                        Semantics(
                          button: true,
                          label: picture.label,
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(LavkooShape.inner),
                            onTap: () => Navigator.pop(context, picture.url),
                            child:
                                PlatformPicture(address: picture.url, size: 96),
                          ),
                        ),
                    ]),
                    if (pictures.hasMore)
                      Center(
                        child: TextButton(
                          onPressed: part.pictures.isLoading
                              ? null
                              : part.loadMorePictures,
                          child: Text(getTranslated('see_more', context)!),
                        ),
                      ),
                  ],
                ),
              ]),
        ),
      );
}
