import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_themes_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The ready-made sections that can stand on the page of the draft that is open. The one chosen is put last on it and its
/// form is opened, for its words and its picture.
class PlatformThemePartsPage extends StatelessWidget {
  final PlatformAdminThemesController part;
  final String pageTitle;
  final VoidCallback onBack;
  final ValueChanged<int> onAdded;

  const PlatformThemePartsPage({
    super.key,
    required this.part,
    required this.pageTitle,
    required this.onBack,
    required this.onAdded,
  });

  Future<void> _add(BuildContext context, PlatformThemePart ready) async {
    int? added;
    await carryOutPlatformAct(
      context,
      part: part,
      title: getTranslated('platform_admin_add_section', context)!,
      question:
          '${ready.name}\n${getTranslated('platform_admin_add_section_question', context)!}',
      act: () async {
        added = await part.addPart(ready.key);
        return added != null;
      },
      done: getTranslated('platform_admin_saved', context)!,
    );
    if (added != null) onAdded(added!);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformInsidePage(
      title: getTranslated('platform_admin_add_section', context)!,
      note: pageTitle,
      onBack: onBack,
      children: <Widget>[
        if (part.refusal case final PlatformAdminFailure refusal) ...<Widget>[
          PlatformAdminFailureBanner(failure: refusal),
          const SizedBox(height: 12),
        ],
        PlatformHeldView<List<PlatformThemePart>>(
          held: part.parts,
          onRetry: () => part.loadParts(force: true),
          builder: (BuildContext context, List<PlatformThemePart> parts) =>
              <Widget>[
            if (parts.isEmpty)
              PlatformAdminEmpty(
                  icon: Icons.view_agenda_outlined,
                  text: getTranslated(
                      'platform_admin_no_sections_to_add', context)!),
            for (final PlatformThemePart ready in parts)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PlatformAdminPanel(
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        PlatformPicture(address: ready.picture, size: 84),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(ready.name,
                                    style: robotoBold.copyWith(
                                        fontSize: 15, color: palette.text)),
                                Text(ready.about,
                                    style: robotoRegular.copyWith(
                                        fontSize: 13,
                                        height: 1.5,
                                        color: palette.mutedText)),
                                const SizedBox(height: 8),
                                TextButton(
                                  style: platformActionStyle(context),
                                  onPressed: part.isWriting
                                      ? null
                                      : () => _add(context, ready),
                                  child: Text(getTranslated(
                                      'platform_admin_add_to_draft', context)!),
                                ),
                              ]),
                        ),
                      ]),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
