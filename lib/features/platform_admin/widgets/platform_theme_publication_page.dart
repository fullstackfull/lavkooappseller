import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_themes_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Keeping the draft of a market under a name, and putting it in front of customers (F-048). What customers see now is
/// shown beside what they are about to see, and what the server found in the draft stands before the button.
class PlatformThemePublicationPage extends StatefulWidget {
  final PlatformAdminThemesController part;
  final String market;
  final VoidCallback onBack;

  const PlatformThemePublicationPage(
      {super.key,
      required this.part,
      required this.market,
      required this.onBack});

  @override
  State<PlatformThemePublicationPage> createState() =>
      _PlatformThemePublicationPageState();
}

class _PlatformThemePublicationPageState
    extends State<PlatformThemePublicationPage> {
  static const int _longestName = 100;
  static const int _longestNote = 191;

  final TextEditingController _name = TextEditingController();
  final TextEditingController _note = TextEditingController();

  /// The surface to publish on alone, or null for both.
  String? _surface;

  PlatformAdminThemesController get _part => widget.part;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  String _market(BuildContext context) =>
      PlatformAdminTexts.marketName(context, widget.market);

  Future<void> _keep(PlatformThemePublication seen) async {
    final bool isDone = await carryOutPlatformAct(
      context,
      part: _part,
      title: getTranslated('platform_admin_keep_version', context)!,
      question:
          '${getTranslated('platform_admin_keep_version_question', context)!}\n${_name.text.trim()}\n${_market(context)}',
      act: () => _part.keepVersion(seen, _name.text),
      done: getTranslated('platform_admin_saved', context)!,
    );
    if (isDone && mounted) setState(_name.clear);
  }

  Future<void> _publish(PlatformThemePublication seen) async {
    final String nothing =
        getTranslated('platform_admin_nothing_published', context)!;
    final bool isDone = await carryOutPlatformAct(
      context,
      part: _part,
      title: getTranslated('platform_admin_publish_theme', context)!,
      question:
          '${getTranslated('platform_admin_publish_theme_question', context)!}\n${_marketsOf(context, seen)}',
      changes: <PlatformChange>[
        for (final (String surface, String name, PlatformThemeVersion? live)
            in _live(context, seen))
          if (_surface == null || _surface == surface)
            PlatformChange(
              name: name,
              before: live == null
                  ? nothing
                  : PlatformAdminTexts.themeVersion(context, live.label),
              after:
                  PlatformAdminTexts.themeVersion(context, seen.draft!.label),
              isFigure: false,
            ),
      ],
      act: () => _part.publish(seen, note: _note.text, surface: _surface),
      done: getTranslated('platform_admin_theme_is_published', context)!,
    );
    if (isDone) widget.onBack();
  }

  /// Everybody who sees the theme: a market without one of its own is served the default market's.
  String _marketsOf(BuildContext context, PlatformThemePublication seen) => seen
          .markets.isEmpty
      ? _market(context)
      : seen.markets
          .map((String code) => PlatformAdminTexts.marketName(context, code))
          .join(' · ');

  List<(String, String, PlatformThemeVersion?)> _live(
          BuildContext context, PlatformThemePublication seen) =>
      <(String, String, PlatformThemeVersion?)>[
        (
          PlatformThemePublication.website,
          getTranslated('platform_admin_on_the_website', context)!,
          seen.onWebsite
        ),
        (
          PlatformThemePublication.apps,
          getTranslated('platform_admin_in_the_apps', context)!,
          seen.inApps
        ),
      ];

  @override
  Widget build(BuildContext context) => PlatformInsidePage(
        title: getTranslated('platform_admin_publish_or_keep', context)!,
        note: _market(context),
        onBack: widget.onBack,
        onRefresh: _part.readPublicationAgain,
        children: <Widget>[
          ..._refusal(context),
          PlatformHeldView<PlatformThemePublication>(
            held: _part.publication,
            onRetry: () => _part.loadPublication(force: true),
            builder: (BuildContext context, PlatformThemePublication seen) =>
                <Widget>[
              _whatStands(context, seen),
              const SizedBox(height: 12),
              if (seen.draft != null) ...<Widget>[
                if (_part.may(PlatformCapability.themeVersions)) ...<Widget>[
                  _keeping(context, seen),
                  const SizedBox(height: 12),
                ],
                if (_part.may(PlatformCapability.themePublication))
                  _publishing(context, seen),
              ],
            ],
          ),
        ],
      );

  /// A draft that changed has a way on of its own, and here it is the same one.
  List<Widget> _refusal(BuildContext context) => <Widget>[
        PlatformRefusalView(
            part: _part, onReadAgain: _part.readPublicationAgain),
        if (_part.refusal?.kind == PlatformAdminFailureKind.themeDraftChanged)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: _part.readPublicationAgain,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(
                  getTranslated('platform_admin_read_draft_again', context)!),
            ),
          ),
      ];

  Widget _whatStands(BuildContext context, PlatformThemePublication seen) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformAdminPanel(
      child: PlatformAdminPanelHeading(
        title: getTranslated('platform_admin_what_customers_see', context)!,
        children: <Widget>[
          const SizedBox(height: 6),
          _line(
              context,
              getTranslated('platform_admin_theme_markets', context)!,
              _marketsOf(context, seen)),
          for (final (_, String name, PlatformThemeVersion? live)
              in _live(context, seen))
            _line(
                context,
                name,
                live == null
                    ? getTranslated(
                        'platform_admin_nothing_published', context)!
                    : PlatformAdminTexts.themeVersion(context, live.label)),
          _line(
              context,
              getTranslated('platform_admin_draft', context)!,
              seen.draft == null
                  ? getTranslated('platform_admin_theme_no_draft', context)!
                  : PlatformAdminTexts.themeVersion(
                      context, seen.draft!.label)),
          for (final (
                List<PlatformThemeProblem> found,
                IconData icon,
                Color color
              ) in <(List<PlatformThemeProblem>, IconData, Color)>[
            (seen.blocking, Icons.block_rounded, palette.error),
            (seen.warnings, Icons.warning_amber_rounded, palette.warning),
          ])
            for (final PlatformThemeProblem problem in found)
              _problem(context, problem, icon, color),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, String name, String value) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(name,
                style: robotoRegular.copyWith(
                    fontSize: 12.5, color: palette.mutedText)),
            Text(value,
                style:
                    robotoMedium.copyWith(fontSize: 14.5, color: palette.text)),
          ]),
    );
  }

  Widget _problem(BuildContext context, PlatformThemeProblem problem,
      IconData icon, Color color) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child:
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('${problem.section}: ${problem.reason}',
                    style: robotoMedium.copyWith(
                        fontSize: 13.5, color: palette.text)),
                if (problem.remedy.isNotEmpty)
                  Text(problem.remedy,
                      style: robotoRegular.copyWith(
                          fontSize: 13, height: 1.5, color: palette.mutedText)),
              ]),
        ),
      ]),
    );
  }

  Widget _keeping(BuildContext context, PlatformThemePublication seen) =>
      PlatformAdminPanel(
        child: PlatformAdminPanelHeading(
          title: getTranslated('platform_admin_keep_version', context)!,
          children: <Widget>[
            Text(getTranslated('platform_admin_keep_version_note', context)!,
                style: robotoRegular.copyWith(
                    fontSize: 13.5,
                    height: 1.5,
                    color: LavkooPalette.of(context).mutedText)),
            const SizedBox(height: 10),
            PlatformTextField(
              name: getTranslated('platform_admin_version_name', context)!,
              controller: _name,
              isRequired: true,
              most: _longestName,
              onChanged: (_) => setState(() {}),
            ),
            OutlinedButton(
              onPressed: _part.isWriting || _name.text.trim().isEmpty
                  ? null
                  : () => _keep(seen),
              child:
                  Text(getTranslated('platform_admin_keep_version', context)!),
            ),
          ],
        ),
      );

  Widget _publishing(BuildContext context, PlatformThemePublication seen) =>
      PlatformAdminPanel(
        child: PlatformAdminPanelHeading(
          title: getTranslated('platform_admin_publish_theme', context)!,
          children: <Widget>[
            const SizedBox(height: 8),
            if (!seen.canBePublished)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                    PlatformAdminTexts.notPossible(
                        context,
                        seen.isReady
                            ? 'theme_is_seen_in_markets_that_are_not_yours'
                            : 'theme_is_not_ready_to_publish'),
                    style: robotoRegular.copyWith(
                        fontSize: 13.5,
                        height: 1.5,
                        color: LavkooPalette.of(context).error)),
              ),
            if (seen.surfaces.isNotEmpty) ...<Widget>[
              PlatformChipRow<String?>(
                selected: _surface,
                options: <PlatformChipOption<String?>>[
                  PlatformChipOption<String?>(
                      value: null,
                      label: getTranslated(
                          'platform_admin_website_and_apps', context)!),
                  for (final (String surface, String name, _)
                      in _live(context, seen))
                    if (seen.surfaces.contains(surface))
                      PlatformChipOption<String?>(value: surface, label: name),
                ],
                onSelected: (String? surface) =>
                    setState(() => _surface = surface),
              ),
              const SizedBox(height: 14),
            ],
            PlatformTextField(
              name: getTranslated('note', context)!,
              controller: _note,
              most: _longestNote,
              onChanged: (_) => setState(() {}),
            ),
            FilledButton.icon(
              onPressed: seen.canBePublished && !_part.isWriting
                  ? () => _publish(seen)
                  : null,
              icon: const Icon(Icons.publish_rounded),
              label:
                  Text(getTranslated('platform_admin_publish_theme', context)!),
            ),
          ],
        ),
      );
}
