import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_themes_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_opening_stage.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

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
      : listed(
          context,
          seen.markets.map(
              (String code) => PlatformAdminTexts.marketName(context, code)));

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
  Widget build(BuildContext context) {
    final PlatformThemePublication? seen = _part.publication.value;
    final bool mayPublish =
        seen?.draft != null && _part.may(PlatformCapability.themePublication);

    return PlatformInsidePage(
      title: getTranslated('platform_admin_publish_or_keep', context)!,
      note: _market(context),
      onBack: widget.onBack,
      onRefresh: _part.readPublicationAgain,
      foot: mayPublish
          ? PlatformFormFoot(
              text: getTranslated('platform_admin_publish_theme', context)!,
              icon: Icons.publish_rounded,
              isBusy: _part.isWriting,
              onPressed: seen!.canBePublished ? () => _publish(seen) : null,
            )
          : null,
      children: <Widget>[
        ..._refusal(context),
        PlatformHeldView<PlatformThemePublication>(
          held: _part.publication,
          onRetry: () => _part.loadPublication(force: true),
          builder: (BuildContext context, PlatformThemePublication seen) =>
              <Widget>[
            PlatformOpeningStage(
              markets: _marketsOf(context, seen),
              places: <PlatformOpeningPlace>[
                for (final (
                      String surface,
                      String name,
                      PlatformThemeVersion? live
                    ) in _live(context, seen))
                  (
                    isTelephone: surface == PlatformThemePublication.apps,
                    name: name,
                    now: live == null
                        ? getTranslated(
                            'platform_admin_nothing_published', context)!
                        : PlatformAdminTexts.themeVersion(context, live.label),
                    changes: seen.draft != null &&
                        (_surface == null || _surface == surface),
                  ),
              ],
              draft: seen.draft == null
                  ? null
                  : PlatformAdminTexts.themeVersion(context, seen.draft!.label),
            ),
            const SizedBox(height: 20),
            if (seen.draft == null)
              Text(getTranslated('platform_admin_theme_no_draft', context)!,
                  style: LavkooType.note.copyWith(
                      height: 1.55, color: LavkooPalette.of(context).text)),
            for (final PlatformThemeProblem problem in seen.blocking)
              _Problem(problem: problem, isInTheWay: true),
            for (final PlatformThemeProblem problem in seen.warnings)
              _Problem(problem: problem, isInTheWay: false),
            if (mayPublish) ..._publishing(context, seen),
            if (seen.draft != null &&
                _part.may(PlatformCapability.themeVersions))
              _keeping(context, seen),
          ],
        ),
      ],
    );
  }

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

  List<Widget> _publishing(
          BuildContext context, PlatformThemePublication seen) =>
      <Widget>[
        const SizedBox(height: 12),
        if (!seen.canBePublished)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(
                PlatformAdminTexts.notPossible(
                    context,
                    seen.isReady
                        ? 'theme_is_seen_in_markets_that_are_not_yours'
                        : 'theme_is_not_ready_to_publish'),
                style: LavkooType.label.copyWith(
                    height: 1.5, color: LavkooPalette.of(context).error)),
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
            onSelected: (String? surface) => setState(() => _surface = surface),
          ),
          const SizedBox(height: 18),
        ],
        PlatformTextField(
          name: getTranslated('note', context)!,
          controller: _note,
          most: _longestNote,
          onChanged: (_) => setState(() {}),
        ),
      ];

  /// The draft in a drawer of its own, under a name that is written on its label.
  Widget _keeping(BuildContext context, PlatformThemePublication seen) =>
      Padding(
        padding: const EdgeInsets.only(top: 18),
        child: LavkooPaperWidget(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(18),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(children: <Widget>[
                  Icon(Icons.archive_outlined,
                      size: 24, color: LavkooPalette.of(context).accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                        getTranslated('platform_admin_keep_version', context)!,
                        style: LavkooType.title
                            .copyWith(color: LavkooPalette.of(context).text)),
                  ),
                ]),
                const SizedBox(height: 6),
                Text(
                    getTranslated('platform_admin_keep_version_note', context)!,
                    style: LavkooType.note.copyWith(
                        height: 1.55,
                        color: LavkooPalette.of(context).mutedText)),
                const SizedBox(height: 16),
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
                  child: Text(
                      getTranslated('platform_admin_keep_version', context)!),
                ),
              ]),
        ),
      );
}

/// Something the server found in the draft: what stands in the way of publishing, or what is good to know before.
class _Problem extends StatelessWidget {
  const _Problem({required this.problem, required this.isInTheWay});

  final PlatformThemeProblem problem;
  final bool isInTheWay;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color colour = isInTheWay ? palette.error : palette.warning;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child:
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Icon(isInTheWay ? Icons.block_rounded : Icons.warning_amber_rounded,
            size: 22, color: colour),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('${problem.section}: ${problem.reason}',
                    style: LavkooType.label
                        .copyWith(height: 1.5, color: palette.text)),
                if (problem.remedy.isNotEmpty)
                  Text(problem.remedy,
                      style: LavkooType.note
                          .copyWith(height: 1.55, color: palette.mutedText)),
              ]),
        ),
      ]),
    );
  }
}
