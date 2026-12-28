import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/market_flag_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_themes_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_small_page.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What a market without a design of its own can start from: the ready-made shops, each seen whole on a telephone, and the ones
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
          const SizedBox(height: 24),
          PlatformHeldView<PlatformThemeStarts>(
            held: part.starts,
            onRetry: () => part.loadStarts(force: true),
            builder: (BuildContext context, PlatformThemeStarts starts) =>
                <Widget>[
              if (starts.others.isNotEmpty) ...<Widget>[
                LavkooSectionTitleWidget(
                    padding: EdgeInsets.zero,
                    title: getTranslated(
                        'platform_admin_designs_of_your_markets', context)!),
                const SizedBox(height: 14),
                for (final PlatformThemeOfAnother theme in starts.others)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: _ShopOfAnother(
                      theme: theme,
                      onStart: part.isWriting
                          ? null
                          : () => _begin(context, theme.name,
                              fromMarket: theme.market),
                    ),
                  ),
                const SizedBox(height: 14),
              ],
              LavkooSectionTitleWidget(
                  padding: EdgeInsets.zero,
                  title: getTranslated('platform_admin_ready_designs', context)!),
              const SizedBox(height: 14),
              for (final (int index, PlatformReadyTheme theme)
                  in starts.readyMade.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 34),
                  child: _ReadyShop(
                    theme: theme,
                    isTurned: index.isOdd,
                    onStart: part.isWriting
                        ? null
                        : () => _begin(context, theme.name, starter: theme.key),
                  ),
                ),
            ],
          ),
        ],
      );
}

class _Start extends StatelessWidget {
  final VoidCallback? onPressed;

  const _Start({required this.onPressed});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            style: platformActionStyle(context),
            onPressed: onPressed,
            child: Text(
                getTranslated('platform_admin_start_with_design', context)!),
          ),
        ),
      );
}

/// The shop of another market of the operator, under that market's flag.
class _ShopOfAnother extends StatelessWidget {
  final PlatformThemeOfAnother theme;
  final VoidCallback? onStart;

  const _ShopOfAnother({required this.theme, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle small =
        LavkooType.note.copyWith(height: 1.5, color: palette.mutedText);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      PlatformSmallPhone(
          height: 104,
          isLit: true,
          child: Center(child: MarketFlagWidget(code: theme.market, width: 30))),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(PlatformAdminTexts.marketName(context, theme.market),
                  style: LavkooType.title.copyWith(color: palette.text)),
              LavkooNameText(theme.name, style: small),
              Text(
                  '${getTranslated('platform_admin_theme_published', context)!}: ${PlatformAdminTexts.themeVersion(context, theme.version)}',
                  style: small),
              Text(
                  '${getTranslated('platform_admin_sections', context)!}: ${theme.sections}',
                  style: small),
              _Start(onPressed: onStart),
            ]),
      ),
    ]);
  }
}

/// A ready-made shop, seen whole. Every second one stands on the other side of the page.
class _ReadyShop extends StatelessWidget {
  final PlatformReadyTheme theme;
  final bool isTurned;
  final VoidCallback? onStart;

  const _ReadyShop(
      {required this.theme, required this.isTurned, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle small =
        LavkooType.note.copyWith(height: 1.55, color: palette.mutedText);
    final Widget picture = Container(
      height: 230,
      width: 142,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.accent, width: 3),
        boxShadow: LavkooLight.of(context).paneShadow,
      ),
      child: PlatformPicture(
          address: theme.picture,
          size: 230,
          width: double.infinity,
          isBare: true),
    );
    final Widget words = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          LavkooNameText(theme.name,
              style: LavkooType.title
                  .copyWith(height: 1.35, color: palette.text)),
          const SizedBox(height: 4),
          Text(theme.about, style: small),
          const SizedBox(height: 10),
          Text(
              listed(context, <String>[
                '${getTranslated('platform_admin_pages', context)!}: ${theme.pages.length}',
                '${getTranslated('platform_admin_sections', context)!}: ${theme.sections}',
              ]),
              style: LavkooType.label.copyWith(color: palette.text)),
          _Start(onPressed: onStart),
        ]);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints room) =>
                room.maxWidth < MediaQuery.textScalerOf(context).scale(290)
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 14,
                        children: <Widget>[picture, words])
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 18,
                        children: <Widget>[
                            if (!isTurned) picture,
                            Expanded(child: words),
                            if (isTurned) picture,
                          ]),
          ),
          const SizedBox(height: 12),
          Text(listed(context, theme.pages), style: small),
          if (theme.leftOut.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
                '${getTranslated('platform_admin_design_leaves_out', context)!}: ${listed(context, theme.leftOut)}',
                style: small),
          ],
        ]);
  }
}
