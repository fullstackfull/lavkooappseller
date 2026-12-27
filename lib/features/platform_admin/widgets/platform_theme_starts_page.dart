import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_themes_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What a market without a design of its own can start from: the ready-made designs, each with its picture, and the ones
/// customers of this operator's other markets see. What is made is a draft.
class PlatformThemeStartsPage extends StatelessWidget {
  final PlatformAdminThemesController part;
  final String market;

  const PlatformThemeStartsPage(
      {super.key, required this.part, required this.market});

  Future<void> _begin(BuildContext context, String name,
          {String? starter, String? fromMarket}) =>
      carryOutPlatformAct(
        context,
        part: part,
        title: getTranslated('platform_admin_start_with_design', context)!,
        question: <String>[
          name,
          PlatformAdminTexts.marketName(context, market),
          getTranslated('platform_admin_start_design_question', context)!,
        ].join('\n'),
        act: () => part.begin(starter: starter, fromMarket: fromMarket),
        done: getTranslated('platform_admin_draft_saved', context)!,
      );

  @override
  Widget build(BuildContext context) => PlatformInsidePage(
        title: getTranslated('platform_admin_design_of_its_own', context)!,
        note: PlatformAdminTexts.marketName(context, market),
        onBack: part.closeMarket,
        onRefresh: () => part.loadStarts(force: true),
        children: <Widget>[
          if (part.refusal case final PlatformAdminFailure refusal) ...<Widget>[
            PlatformAdminFailureBanner(failure: refusal),
            const SizedBox(height: 12),
          ],
          PlatformAdminNote(
              text:
                  getTranslated('platform_admin_start_design_note', context)!),
          const SizedBox(height: 16),
          PlatformHeldView<PlatformThemeStarts>(
            held: part.starts,
            onRetry: () => part.loadStarts(force: true),
            builder: (BuildContext context, PlatformThemeStarts starts) =>
                <Widget>[
              if (starts.others.isNotEmpty) ...<Widget>[
                _Heading(getTranslated(
                    'platform_admin_designs_of_your_markets', context)!),
                for (final PlatformThemeOfAnother theme in starts.others)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: PlatformRowWidget(
                      icon: Icons.palette_outlined,
                      title:
                          PlatformAdminTexts.marketName(context, theme.market),
                      facts: <String>[
                        theme.name,
                        '${getTranslated('platform_admin_theme_published', context)!}: ${PlatformAdminTexts.themeVersion(context, theme.version)}',
                        '${getTranslated('platform_admin_sections', context)!}: ${theme.sections}',
                      ],
                      below: <Widget>[
                        _Start(
                          part: part,
                          onPressed: () => _begin(context, theme.name,
                              fromMarket: theme.market),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
              ],
              _Heading(getTranslated('platform_admin_ready_designs', context)!),
              for (final PlatformReadyTheme theme in starts.readyMade)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _ReadyTheme(
                    theme: theme,
                    start: _Start(
                      part: part,
                      onPressed: () =>
                          _begin(context, theme.name, starter: theme.key),
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
}

class _Heading extends StatelessWidget {
  final String text;

  const _Heading(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Semantics(
          header: true,
          child: Text(text,
              style: robotoBold.copyWith(
                  fontSize: 16, color: LavkooPalette.of(context).text)),
        ),
      );
}

class _Start extends StatelessWidget {
  final PlatformAdminThemesController part;
  final VoidCallback onPressed;

  const _Start({required this.part, required this.onPressed});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            style: platformActionStyle(context),
            onPressed: part.isWriting ? null : onPressed,
            child: Text(
                getTranslated('platform_admin_start_with_design', context)!),
          ),
        ),
      );
}

class _ReadyTheme extends StatelessWidget {
  final PlatformReadyTheme theme;
  final Widget start;

  const _ReadyTheme({required this.theme, required this.start});

  @override
  Widget build(BuildContext context) {
    final TextStyle small = robotoRegular.copyWith(
        fontSize: 13, height: 1.55, color: LavkooPalette.of(context).mutedText);

    return PlatformAdminPanel(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            PlatformPicture(
                address: theme.picture, size: 220, width: double.infinity),
            const SizedBox(height: 12),
            Text(theme.name,
                style: robotoBold.copyWith(
                    fontSize: 15.5, color: LavkooPalette.of(context).text)),
            Text(theme.about, style: small),
            const SizedBox(height: 8),
            Text(
                '${getTranslated('platform_admin_pages', context)!}: ${theme.pages.length} \u00b7 ${getTranslated('platform_admin_sections', context)!}: ${theme.sections}',
                style: robotoMedium.copyWith(
                    fontSize: 13, color: LavkooPalette.of(context).text)),
            Text(theme.pages.join(' \u00b7 '), style: small),
            if (theme.leftOut.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                  '${getTranslated('platform_admin_design_leaves_out', context)!}: ${theme.leftOut.join(' \u00b7 ')}',
                  style: small),
            ],
            start,
          ]),
    );
  }
}
