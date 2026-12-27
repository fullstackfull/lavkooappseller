import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_themes_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/services/platform_admin_theme_service_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_inside_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_row_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_theme_fields.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_theme_parts_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_theme_picture_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_theme_publication_page.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_theme_starts_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The theme of each market, its first draft where it has none, and light work on a draft (F-037). What customers see
/// changes on one page only, the one a draft is published from (F-048). An earlier version comes back as a draft.
class PlatformAdminThemesScreen extends StatelessWidget {
  final PlatformAdminThemesController part;

  const PlatformAdminThemesScreen({super.key, required this.part});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[part, part.session]),
        builder: (BuildContext context, _) => part.market == null
            ? _MarketThemes(part: part)
            : part.isStarting
                ? PlatformThemeStartsPage(part: part, market: part.market!)
                : _MarketTheme(
                    key: ValueKey<String>(part.market!),
                    part: part,
                    market: part.market!),
      );
}

class _MarketThemes extends StatelessWidget {
  final PlatformAdminThemesController part;

  const _MarketThemes({required this.part});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return RefreshIndicator(
      onRefresh: () => part.load(force: true),
      color: palette.onPrimary,
      backgroundColor: palette.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: <Widget>[
          PlatformAdminNote(
              text: getTranslated('platform_admin_themes_note', context)!),
          const SizedBox(height: 12),
          PlatformHeldView<List<PlatformMarketTheme>>(
            held: part.themes,
            onRetry: () => part.load(force: true),
            builder: (BuildContext context, List<PlatformMarketTheme> themes) =>
                <Widget>[
              if (themes.isEmpty)
                PlatformAdminEmpty(
                    icon: Icons.palette_outlined,
                    text: getTranslated('platform_admin_no_themes', context)!),
              for (final PlatformMarketTheme theme in themes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ThemeTile(
                      theme: theme,
                      onOpen: theme.canBeEdited
                          ? () => part.openMarket(theme.market)
                          : null,
                      onStart: !theme.canBeEdited &&
                              !theme.isOwn &&
                              part.may(PlatformCapability.themeStarts)
                          ? () => part.openStarts(theme.market)
                          : null),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final PlatformMarketTheme theme;
  final VoidCallback? onOpen;
  final VoidCallback? onStart;

  const _ThemeTile(
      {required this.theme, required this.onOpen, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformRowWidget(
      icon: Icons.palette_outlined,
      title: PlatformAdminTexts.marketName(context, theme.market),
      tags: <Widget>[
        if (theme.draft != null)
          PlatformAdminTag(
              label: getTranslated('platform_admin_draft', context)!,
              color: palette.warning),
      ],
      facts: <String>[
        if (theme.name != null) theme.name!,
        if (!theme.isOwn)
          getTranslated('platform_admin_theme_is_shared', context)!,
        if (theme.published != null)
          '${getTranslated('platform_admin_theme_published', context)!}: ${PlatformAdminTexts.themeVersion(context, theme.published!.label)}',
        if (!theme.canBeEdited)
          getTranslated(
              onStart == null
                  ? 'platform_admin_theme_at_the_panel'
                  : 'platform_admin_theme_can_be_started',
              context)!,
      ],
      below: <Widget>[
        if (onOpen ?? onStart case final VoidCallback go)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              style: platformActionStyle(context),
              onPressed: go,
              child: Text(getTranslated(
                  onOpen == null
                      ? 'platform_admin_give_it_a_design'
                      : 'platform_admin_open_theme',
                  context)!),
            ),
          ),
      ],
    );
  }
}

enum _View { draft, look, versions, section, parts, publication }

/// One market's theme: its draft, the form of one section of it, its look and its versions, one at a time.
class _MarketTheme extends StatefulWidget {
  final PlatformAdminThemesController part;
  final String market;

  const _MarketTheme({super.key, required this.part, required this.market});

  @override
  State<_MarketTheme> createState() => _MarketThemeState();
}

class _MarketThemeState extends State<_MarketTheme> {
  _View _view = _View.draft;
  int? _sectionId;
  int? _cardId;

  PlatformAdminThemesController get _part => widget.part;

  void _go(_View view) {
    _part.forgetRefusal();
    setState(() => _view = view);
  }

  void _openSection(int sectionId) {
    _part.openSection(sectionId, force: true);
    _sectionId = sectionId;
    _cardId = null;
    _go(_View.section);
  }

  void _backToTheDraft() {
    _part.closeForm();
    _go(_View.draft);
  }

  void _openCard(int? cardId) {
    _part.forgetRefusal();
    setState(() => _cardId = cardId);
  }

  @override
  Widget build(BuildContext context) => switch (_view) {
        _View.draft => _DraftPage(
            part: _part,
            market: widget.market,
            onBack: _part.closeMarket,
            onOpenSection: _openSection,
            onOpenLook: () {
              _part.loadLook(force: true);
              _go(_View.look);
            },
            onOpenVersions: () {
              _part.loadVersions(force: true);
              _go(_View.versions);
            },
            onOpenParts: () {
              _part.loadParts(force: true);
              _go(_View.parts);
            },
            onOpenPublication: () {
              _part.loadPublication(force: true);
              _go(_View.publication);
            },
          ),
        _View.look => _LookPage(
            part: _part, market: widget.market, onBack: _backToTheDraft),
        _View.versions => _VersionsPage(
            part: _part, market: widget.market, onBack: _backToTheDraft),
        _View.parts => PlatformThemePartsPage(
            part: _part,
            pageTitle: _part.pageTitle,
            onBack: _backToTheDraft,
            onAdded: _openSection),
        _View.publication => PlatformThemePublicationPage(
            part: _part, market: widget.market, onBack: _backToTheDraft),
        _View.section => _SectionPage(
            key: ValueKey<String>('$_sectionId/$_cardId'),
            part: _part,
            sectionId: _sectionId!,
            cardId: _cardId,
            onOpenCard: _openCard,
            onBack: _cardId == null ? _backToTheDraft : () => _openCard(null),
          ),
      };
}

/// Why a change was refused, and, where somebody else changed the draft meanwhile, the way to go on.
List<Widget> _refusalOf(
        BuildContext context, PlatformAdminThemesController part,
        {VoidCallback? onReadAgain}) =>
    switch (part.refusal) {
      null => const <Widget>[],
      final PlatformAdminFailure refusal => <Widget>[
          PlatformAdminFailureBanner(failure: refusal),
          if (refusal.kind == PlatformAdminFailureKind.themeDraftChanged)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: onReadAgain ?? part.readDraftAgain,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(
                    getTranslated('platform_admin_read_draft_again', context)!),
              ),
            ),
          const SizedBox(height: 12),
        ],
    };

class _DraftPage extends StatefulWidget {
  final PlatformAdminThemesController part;
  final String market;
  final VoidCallback onBack;
  final ValueChanged<int> onOpenSection;
  final VoidCallback onOpenLook;
  final VoidCallback onOpenVersions;
  final VoidCallback onOpenParts;
  final VoidCallback onOpenPublication;

  const _DraftPage({
    required this.part,
    required this.market,
    required this.onBack,
    required this.onOpenSection,
    required this.onOpenLook,
    required this.onOpenVersions,
    required this.onOpenParts,
    required this.onOpenPublication,
  });

  @override
  State<_DraftPage> createState() => _DraftPageState();
}

class _DraftPageState extends State<_DraftPage> {
  /// The sections in the order they were just put in, until it is saved. It is of the draft it was made on, and of no later one.
  List<PlatformThemeSectionRow>? _order;
  String? _orderIsOf;

  PlatformAdminThemesController get _part => widget.part;

  List<PlatformThemeSectionRow> _sectionsOf(PlatformThemeDraft draft) =>
      _order != null && _orderIsOf == draft.stamp.stamp
          ? _order!
          : draft.sections;

  bool _isRearranged(PlatformThemeDraft draft) =>
      !identical(_sectionsOf(draft), draft.sections);

  void _move(PlatformThemeDraft draft, int from, int to) {
    final List<PlatformThemeSectionRow> order =
        List<PlatformThemeSectionRow>.of(_sectionsOf(draft));
    order.insert(to, order.removeAt(from));
    setState(() {
      _order = order;
      _orderIsOf = draft.stamp.stamp;
    });
  }

  Future<bool> _carryOut(
          String title, String question, Future<bool> Function() act,
          {String? about}) =>
      carryOutPlatformAct(
        context,
        part: _part,
        title: title,
        question: <String>[
          question,
          if (about != null) about,
          PlatformAdminTexts.marketName(context, widget.market)
        ].join('\n'),
        act: act,
        done: getTranslated('platform_admin_saved', context)!,
      );

  Future<void> _start() => _carryOut(
      getTranslated('platform_admin_start_draft', context)!,
      getTranslated('platform_admin_start_draft_question', context)!,
      _part.startDraft);

  Future<void> _step(PlatformThemeStep step) => _carryOut(
        getTranslated(
            step == PlatformThemeStep.undo
                ? 'platform_admin_undo_step'
                : 'platform_admin_redo_step',
            context)!,
        getTranslated(
            step == PlatformThemeStep.undo
                ? 'platform_admin_undo_question'
                : 'platform_admin_redo_question',
            context)!,
        () => _part.takeStep(step),
      );

  Future<void> _saveOrder(PlatformThemeDraft draft) async {
    final bool isDone = await _carryOut(
      getTranslated('platform_admin_save_order', context)!,
      getTranslated('platform_admin_save_order_question', context)!,
      () => _part.writeOrder(<int>[
        for (final PlatformThemeSectionRow section in _sectionsOf(draft))
          section.id
      ]),
    );
    if (isDone && mounted) setState(() => _order = null);
  }

  Future<void> _showOrHide(PlatformThemeSectionRow section) => _carryOut(
        getTranslated(
            section.isVisible
                ? 'platform_admin_hide_section'
                : 'platform_admin_show_section',
            context)!,
        getTranslated('platform_admin_draft_only', context)!,
        () => _part.showOrHideSection(section),
        about: section.label,
      );

  @override
  Widget build(BuildContext context) {
    final PlatformThemeDraft? draft = _part.draft.value;
    final bool isRearranged = draft != null && _isRearranged(draft);

    return PlatformInsidePage(
      title: PlatformAdminTexts.marketName(context, widget.market),
      note: _part.theme?.name,
      onBack: widget.onBack,
      hasUnsaved: isRearranged,
      onRefresh: isRearranged ? null : () => _part.loadDraft(force: true),
      foot: isRearranged
          ? PlatformFormFoot(
              text: getTranslated('platform_admin_save_order', context)!,
              isBusy: _part.isWriting,
              onPressed: () => _saveOrder(draft),
            )
          : null,
      children: <Widget>[
        ..._refusalOf(context, _part),
        if (_part.hasNoDraft)
          _noDraft(context)
        else
          PlatformHeldView<PlatformThemeDraft>(
            held: _part.draft,
            onRetry: () => _part.loadDraft(force: true),
            builder: (BuildContext context, PlatformThemeDraft draft) =>
                <Widget>[
              if (_part.started case final PlatformThemeStarted started
                  when !started.isWhole) ...<Widget>[
                PlatformAdminNote(text: _notBrought(context, started)),
                const SizedBox(height: 12),
              ],
              _whatCanBeDone(context, draft),
              const SizedBox(height: 14),
              PlatformChipRow<String>(
                selected: _part.page,
                options: <PlatformChipOption<String>>[
                  for (final PlatformThemePage page in draft.pages)
                    PlatformChipOption<String>(
                        value: page.slug, label: page.title),
                ],
                onSelected: _part.openPage,
              ),
              const SizedBox(height: 14),
              if (draft.page == _part.page) ...<Widget>[
                _sections(context, draft),
                if (_part.may(PlatformCapability.themeAdditions))
                  OutlinedButton.icon(
                    onPressed: _part.isWriting || _isRearranged(draft)
                        ? null
                        : widget.onOpenParts,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(
                        getTranslated('platform_admin_add_section', context)!),
                  ),
              ] else
                const PlatformAdminLoader(),
            ],
          ),
      ],
    );
  }

  String _notBrought(BuildContext context, PlatformThemeStarted started) =>
      <String>[
        getTranslated('platform_admin_design_not_whole', context)!,
        if (started.leftOut.isNotEmpty) started.leftOut.join(' \u00b7 '),
        for (final (String name, int count) in <(String, int)>[
          ('products', started.products),
          ('platform_admin_pictures', started.pictures),
          ('platform_admin_banners', started.banners),
        ])
          if (count > 0) '${getTranslated(name, context)!}: $count',
      ].join('\n');

  Widget _noDraft(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        PlatformAdminEmpty(
          icon: Icons.edit_note_rounded,
          text: getTranslated('platform_admin_theme_no_draft', context)!,
        ),
        if (_part.may(PlatformCapability.themeDrafts))
          FilledButton.icon(
            onPressed: _part.isWriting ? null : _start,
            icon: const Icon(Icons.add_rounded),
            label: Text(getTranslated('platform_admin_start_draft', context)!),
          ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: widget.onOpenVersions,
          icon: const Icon(Icons.history_rounded),
          label: Text(getTranslated('platform_admin_theme_versions', context)!),
        ),
      ]);

  Widget _whatCanBeDone(BuildContext context, PlatformThemeDraft draft) {
    final bool mayStep = _part.may(PlatformCapability.themeDrafts) &&
        !_part.isWriting &&
        !_isRearranged(draft);

    return PlatformAdminPanel(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(getTranslated('platform_admin_theme_draft_note', context)!,
                style: robotoRegular.copyWith(
                    fontSize: 13.5,
                    height: 1.55,
                    color: LavkooPalette.of(context).mutedText)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
              _Action(
                icon: Icons.visibility_outlined,
                text: getTranslated('platform_admin_look_at_draft', context)!,
                onPressed: _part.isWriting ? null : _part.openPreview,
              ),
              _Action(
                icon: Icons.palette_outlined,
                text: getTranslated('platform_admin_theme_look', context)!,
                onPressed: widget.onOpenLook,
              ),
              _Action(
                icon: Icons.history_rounded,
                text: getTranslated('platform_admin_theme_versions', context)!,
                onPressed: widget.onOpenVersions,
              ),
              if (_part.may(PlatformCapability.themePublication) ||
                  _part.may(PlatformCapability.themeVersions))
                _Action(
                  icon: Icons.publish_rounded,
                  text:
                      getTranslated('platform_admin_publish_or_keep', context)!,
                  onPressed: _part.isWriting || _isRearranged(draft)
                      ? null
                      : widget.onOpenPublication,
                ),
              if (_part.may(PlatformCapability.themeDrafts)) ...<Widget>[
                _Action(
                  icon: Icons.undo_rounded,
                  text: getTranslated('platform_admin_undo_step', context)!,
                  onPressed: mayStep && draft.stamp.undo > 0
                      ? () => _step(PlatformThemeStep.undo)
                      : null,
                ),
                _Action(
                  icon: Icons.redo_rounded,
                  text: getTranslated('platform_admin_redo_step', context)!,
                  onPressed: mayStep && draft.stamp.redo > 0
                      ? () => _step(PlatformThemeStep.redo)
                      : null,
                ),
              ],
            ]),
          ]),
    );
  }

  Widget _sections(BuildContext context, PlatformThemeDraft draft) {
    final List<PlatformThemeSectionRow> sections = _sectionsOf(draft);
    final bool mayArrange =
        _part.may(PlatformCapability.themeArrangement) && !_part.isWriting;
    if (sections.isEmpty) {
      return PlatformAdminEmpty(
          icon: Icons.view_agenda_outlined,
          text: getTranslated('platform_admin_page_has_no_sections', context)!);
    }

    return ReorderableListView.builder(
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: sections.length,
      onReorderItem: (int from, int to) => _move(draft, from, to),
      itemBuilder: (BuildContext context, int index) => Padding(
        key: ValueKey<int>(sections[index].id),
        padding: const EdgeInsets.only(bottom: 10),
        child: _SectionTile(
          section: sections[index],
          index: index,
          onOpen: () => widget.onOpenSection(sections[index].id),
          onUp: mayArrange && index > 0
              ? () => _move(draft, index, index - 1)
              : null,
          onDown: mayArrange && index < sections.length - 1
              ? () => _move(draft, index, index + 1)
              : null,
          onShowOrHide: mayArrange && !_isRearranged(draft)
              ? () => _showOrHide(sections[index])
              : null,
          mayArrange: mayArrange,
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onPressed;

  const _Action(
      {required this.icon, required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) => TextButton.icon(
        style: platformActionStyle(context),
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(text),
      );
}

class _SectionTile extends StatelessWidget {
  final PlatformThemeSectionRow section;
  final int index;
  final bool mayArrange;
  final VoidCallback onOpen;
  final VoidCallback? onUp;
  final VoidCallback? onDown;
  final VoidCallback? onShowOrHide;

  const _SectionTile({
    required this.section,
    required this.index,
    required this.mayArrange,
    required this.onOpen,
    required this.onUp,
    required this.onDown,
    required this.onShowOrHide,
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformAdminPanel(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            InkWell(
              onTap: onOpen,
              child: Row(children: <Widget>[
                PlatformPicture(address: section.picture, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(section.label,
                            style: robotoBold.copyWith(
                                fontSize: 15, color: palette.text)),
                        const SizedBox(height: 4),
                        Wrap(spacing: 8, runSpacing: 4, children: <Widget>[
                          PlatformAdminTag(
                            label: PlatformAdminTexts.shownOrHidden(context,
                                section.isVisible ? 'visible' : 'hidden'),
                            color: section.isVisible
                                ? palette.success
                                : palette.mutedText,
                          ),
                          if (section.isScheduled)
                            PlatformAdminTag(
                                label: getTranslated(
                                    'platform_admin_section_scheduled',
                                    context)!,
                                color: palette.warning),
                        ]),
                      ]),
                ),
                if (mayArrange)
                  ReorderableDragStartListener(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Icon(Icons.drag_indicator_rounded,
                          color: palette.mutedText,
                          semanticLabel: getTranslated(
                              'platform_admin_drag_section', context)),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 8),
            Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: <Widget>[
                  TextButton(
                    style: platformActionStyle(context),
                    onPressed: onOpen,
                    child: Text(
                        getTranslated('platform_admin_open_section', context)!),
                  ),
                  if (mayArrange) ...<Widget>[
                    IconButton(
                      tooltip: getTranslated('platform_admin_move_up', context),
                      onPressed: onUp,
                      icon: const Icon(Icons.arrow_upward_rounded),
                    ),
                    IconButton(
                      tooltip:
                          getTranslated('platform_admin_move_down', context),
                      onPressed: onDown,
                      icon: const Icon(Icons.arrow_downward_rounded),
                    ),
                    IconButton(
                      tooltip: getTranslated(
                          section.isVisible
                              ? 'platform_admin_hide_section'
                              : 'platform_admin_show_section',
                          context),
                      onPressed: onShowOrHide,
                      icon: Icon(section.isVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined),
                    ),
                  ],
                ]),
          ]),
    );
  }
}

/// The form of a section, or of one card of it.
class _SectionPage extends StatefulWidget {
  final PlatformAdminThemesController part;
  final int sectionId;
  final int? cardId;
  final ValueChanged<int> onOpenCard;
  final VoidCallback onBack;

  const _SectionPage({
    super.key,
    required this.part,
    required this.sectionId,
    required this.cardId,
    required this.onOpenCard,
    required this.onBack,
  });

  @override
  State<_SectionPage> createState() => _SectionPageState();
}

class _SectionPageState extends State<_SectionPage> {
  PlatformThemeEdits _edits = PlatformThemeEdits();

  PlatformAdminThemesController get _part => widget.part;

  @override
  void dispose() {
    _edits.dispose();
    super.dispose();
  }

  void _startOver() {
    final PlatformThemeEdits old = _edits;
    setState(() => _edits = PlatformThemeEdits());
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  Future<void> _readAgain() async {
    await _part.readDraftAgain();
    if (mounted) _startOver();
  }

  Future<void> _save(String label) async {
    final Map<String, Object?> changed = _edits.changed;
    final bool isDone = await carryOutPlatformAct(
      context,
      part: _part,
      title: getTranslated('platform_admin_save_to_draft', context)!,
      question:
          '${getTranslated('platform_admin_draft_only', context)!}\n$label',
      act: () => _part.writeWords(changed, cardId: widget.cardId),
      done: getTranslated('platform_admin_saved', context)!,
    );
    if (isDone && mounted) _startOver();
  }

  Future<void> _showOrHideCard(PlatformThemeCard card) => carryOutPlatformAct(
        context,
        part: _part,
        title: getTranslated(
            card.isVisible
                ? 'platform_admin_hide_card'
                : 'platform_admin_show_card',
            context)!,
        question:
            '${getTranslated('platform_admin_draft_only', context)!}\n${card.label}',
        act: () => _part.showOrHideCard(card),
        done: getTranslated('platform_admin_saved', context)!,
      );

  @override
  Widget build(BuildContext context) {
    final PlatformThemeSection? section =
        _part.section.value?.id == widget.sectionId
            ? _part.section.value
            : null;
    final PlatformThemeCard? card = section?.cards
        .where((PlatformThemeCard card) => card.id == widget.cardId)
        .firstOrNull;
    final bool mayWrite = _part.may(PlatformCapability.themeWords);
    final bool hasChanges = _edits.changed.isNotEmpty;
    final String label = card?.label ?? section?.label ?? '';

    return PlatformInsidePage(
      title: label.isEmpty
          ? getTranslated('platform_admin_open_section', context)!
          : label,
      note: PlatformAdminTexts.marketName(context, _part.market!),
      onBack: widget.onBack,
      hasUnsaved: hasChanges,
      foot: section == null || !mayWrite
          ? null
          : PlatformFormFoot(
              text: getTranslated('platform_admin_save_to_draft', context)!,
              isBusy: _part.isWriting,
              onPressed: hasChanges ? () => _save(label) : null,
            ),
      children: <Widget>[
        ..._refusalOf(context, _part, onReadAgain: _readAgain),
        PlatformHeldView<PlatformThemeSection>(
          held: _part.section,
          onRetry: () => _part.openSection(widget.sectionId, force: true),
          builder: (BuildContext context, PlatformThemeSection section) =>
              <Widget>[
            if (card?.isDrawnFromABanner ?? false) ...<Widget>[
              PlatformAdminNote(
                  text: getTranslated(
                      'platform_admin_card_of_a_banner', context)!),
              const SizedBox(height: 12),
            ],
            PlatformThemeFields(
              fields: card?.fields ?? section.fields,
              edits: _edits,
              isEnabled: mayWrite && !_part.isWriting,
              refused: _part.refusal?.fields ?? const <String>[],
              choosePicture: (PlatformThemeField field) =>
                  choosePlatformThemePicture(context, _part, fits: field.fits),
              onChanged: () => setState(() {}),
            ),
            if (widget.cardId == null) ...<Widget>[
              for (final PlatformThemeCard card in section.cards)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _CardTile(
                    card: card,
                    onOpen:
                        hasChanges ? null : () => widget.onOpenCard(card.id),
                    onShowOrHide:
                        _part.may(PlatformCapability.themeArrangement) &&
                                !_part.isWriting &&
                                !hasChanges
                            ? () => _showOrHideCard(card)
                            : null,
                  ),
                ),
              if (section.onlyOnTheWeb > 0)
                PlatformAdminNote(
                  text:
                      '${getTranslated('platform_admin_only_on_the_web', context)!}: ${section.onlyOnTheWeb}',
                ),
            ],
          ],
        ),
      ],
    );
  }
}

class _CardTile extends StatelessWidget {
  final PlatformThemeCard card;
  final VoidCallback? onOpen;
  final VoidCallback? onShowOrHide;

  const _CardTile(
      {required this.card, required this.onOpen, required this.onShowOrHide});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformAdminPanel(
      child: Row(children: <Widget>[
        PlatformPicture(address: card.picture, size: 48),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(card.label,
                    style: robotoBold.copyWith(
                        fontSize: 14.5, color: palette.text)),
                Text(
                    PlatformAdminTexts.shownOrHidden(
                        context, card.isVisible ? 'visible' : 'hidden'),
                    style: robotoRegular.copyWith(
                        fontSize: 13, color: palette.mutedText)),
              ]),
        ),
        IconButton(
          tooltip: getTranslated(
              card.isVisible
                  ? 'platform_admin_hide_card'
                  : 'platform_admin_show_card',
              context),
          onPressed: onShowOrHide,
          icon: Icon(card.isVisible
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined),
        ),
        IconButton(
          tooltip: getTranslated('platform_admin_open_card', context),
          onPressed: onOpen,
          icon: const Icon(Icons.edit_outlined),
        ),
      ]),
    );
  }
}

/// The colours of the brand in the light and in the dark, the glass and the motion.
class _LookPage extends StatefulWidget {
  final PlatformAdminThemesController part;
  final String market;
  final VoidCallback onBack;

  const _LookPage(
      {required this.part, required this.market, required this.onBack});

  @override
  State<_LookPage> createState() => _LookPageState();
}

class _LookPageState extends State<_LookPage> {
  Map<String, PlatformThemeEdits> _edits = <String, PlatformThemeEdits>{};
  String? _group;

  PlatformAdminThemesController get _part => widget.part;

  PlatformThemeEdits _editsOf(String group) =>
      _edits.putIfAbsent(group, PlatformThemeEdits.new);

  Map<String, Map<String, Object?>> get _changed =>
      <String, Map<String, Object?>>{
        for (final MapEntry<String, PlatformThemeEdits> group in _edits.entries)
          if (group.value.changed.isNotEmpty) group.key: group.value.changed,
      };

  @override
  void dispose() {
    _disposeOf(_edits);
    super.dispose();
  }

  static void _disposeOf(Map<String, PlatformThemeEdits> edits) {
    for (final PlatformThemeEdits group in edits.values) {
      group.dispose();
    }
  }

  void _startOver() {
    final Map<String, PlatformThemeEdits> old = _edits;
    setState(() => _edits = <String, PlatformThemeEdits>{});
    WidgetsBinding.instance.addPostFrameCallback((_) => _disposeOf(old));
  }

  Future<void> _readAgain() async {
    await _part.readDraftAgain();
    if (mounted) _startOver();
  }

  Future<void> _save() async {
    final Map<String, Map<String, Object?>> changed = _changed;
    final bool isDone = await carryOutPlatformAct(
      context,
      part: _part,
      title: getTranslated('platform_admin_save_to_draft', context)!,
      question:
          '${getTranslated('platform_admin_draft_only', context)!}\n${PlatformAdminTexts.marketName(context, widget.market)}',
      act: () => _part.writeLook(changed),
      done: getTranslated('platform_admin_saved', context)!,
    );
    if (isDone && mounted) _startOver();
  }

  static List<String> _brandOf(PlatformThemeLook look) => <String>{
        for (final PlatformThemeLookGroup group in look.groups)
          for (final PlatformThemeField field in group.fields)
            if (field.type == PlatformThemeFieldType.color)
              if (field.value case final String colour) colour.toUpperCase(),
      }.toList();

  @override
  Widget build(BuildContext context) {
    final bool mayWrite = _part.may(PlatformCapability.themeLook);
    final bool hasChanges = _changed.isNotEmpty;

    return PlatformInsidePage(
      title: getTranslated('platform_admin_theme_look', context)!,
      note: PlatformAdminTexts.marketName(context, widget.market),
      onBack: widget.onBack,
      hasUnsaved: hasChanges,
      foot: _part.look.value == null || !mayWrite
          ? null
          : PlatformFormFoot(
              text: getTranslated('platform_admin_save_to_draft', context)!,
              isBusy: _part.isWriting,
              onPressed: hasChanges ? _save : null,
            ),
      children: <Widget>[
        ..._refusalOf(context, _part, onReadAgain: _readAgain),
        PlatformHeldView<PlatformThemeLook>(
          held: _part.look,
          onRetry: () => _part.loadLook(force: true),
          builder: (BuildContext context, PlatformThemeLook look) {
            final PlatformThemeLookGroup? group = look.groups
                    .where((PlatformThemeLookGroup each) => each.key == _group)
                    .firstOrNull ??
                look.groups.firstOrNull;

            return <Widget>[
              if (look.unreadablePairs > 0) ...<Widget>[
                PlatformAdminNote(
                    icon: Icons.contrast_rounded,
                    text: getTranslated(
                        'platform_admin_colours_hard_to_read', context)!),
                const SizedBox(height: 12),
              ],
              PlatformChipRow<String>(
                selected: group?.key,
                options: <PlatformChipOption<String>>[
                  for (final PlatformThemeLookGroup each in look.groups)
                    PlatformChipOption<String>(
                        value: each.key, label: each.label),
                ],
                onSelected: (String key) => setState(() => _group = key),
              ),
              const SizedBox(height: 14),
              if (group != null)
                PlatformThemeFields(
                  key: ValueKey<String>(group.key),
                  fields: group.fields,
                  edits: _editsOf(group.key),
                  brand: _brandOf(look),
                  isEnabled: mayWrite && !_part.isWriting,
                  refused: <String>[
                    for (final String field
                        in _part.refusal?.fields ?? const <String>[])
                      field.split('.').last,
                  ],
                  onChanged: () => setState(() {}),
                ),
            ];
          },
        ),
      ],
    );
  }
}

/// The versions of the theme. One is looked at from here; bringing one back is the panel's.
class _VersionsPage extends StatelessWidget {
  final PlatformAdminThemesController part;
  final String market;
  final VoidCallback onBack;

  const _VersionsPage(
      {required this.part, required this.market, required this.onBack});

  /// Makes the version the draft of the market. Customers see nothing of it until the draft is published.
  Future<void> _restore(
      BuildContext context, PlatformThemeVersion version) async {
    final int? draftId = part.draftSeen;
    final bool isDone = await carryOutPlatformAct(
      context,
      part: part,
      title: getTranslated('platform_admin_restore_version', context)!,
      question:
          '${getTranslated('platform_admin_restore_version_question', context)!}\n${PlatformAdminTexts.marketName(context, market)}',
      changes: <PlatformChange>[
        PlatformChange(
          name: getTranslated('platform_admin_draft', context)!,
          before: PlatformAdminTexts.themeVersion(
              context,
              part.versions.value
                      ?.where((PlatformThemeVersion each) => each.id == draftId)
                      .firstOrNull
                      ?.label ??
                  ''),
          after: PlatformAdminTexts.themeVersion(context, version.label),
          isFigure: false,
        ),
      ],
      act: () => part.restore(version.id),
      done: getTranslated('platform_admin_version_is_restored', context)!,
    );
    if (isDone) onBack();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformInsidePage(
      title: getTranslated('platform_admin_theme_versions', context)!,
      note: PlatformAdminTexts.marketName(context, market),
      onBack: onBack,
      onRefresh: () => part.loadVersions(force: true),
      children: <Widget>[
        if (part.refusal?.kind == PlatformAdminFailureKind.changedMeanwhile)
          PlatformRefusalView(
              part: part,
              onReadAgain: () {
                part.readDraftAgain();
                part.loadVersions(force: true);
              })
        else
          ..._refusalOf(context, part),
        PlatformHeldView<List<PlatformThemeVersion>>(
          held: part.versions,
          onRetry: () => part.loadVersions(force: true),
          builder:
              (BuildContext context, List<PlatformThemeVersion> versions) =>
                  <Widget>[
            for (final PlatformThemeVersion version in versions)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PlatformRowWidget(
                  icon: Icons.layers_outlined,
                  title:
                      PlatformAdminTexts.themeVersion(context, version.label),
                  tags: <Widget>[
                    PlatformAdminTag(
                      label: PlatformAdminTexts.versionState(
                          context, version.state),
                      color: switch (version.state) {
                        PlatformThemeVersion.published => palette.success,
                        PlatformThemeVersion.draft => palette.warning,
                        _ => palette.mutedText,
                      },
                    ),
                  ],
                  facts: <String>[
                    if (version.publishedAt ?? version.createdAt
                        case final DateTime at)
                      PlatformAdminTexts.moment(at),
                  ],
                  below: <Widget>[
                    Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                      _Action(
                        icon: Icons.visibility_outlined,
                        text: getTranslated(
                            'platform_admin_look_at_version', context)!,
                        onPressed: part.isWriting
                            ? null
                            : () => part.openPreview(version: version.id),
                      ),
                      if (version.id != part.draftSeen &&
                          part.may(PlatformCapability.themeRestoration))
                        _Action(
                          icon: Icons.settings_backup_restore_rounded,
                          text: getTranslated(
                              'platform_admin_restore_version', context)!,
                          onPressed: part.isWriting
                              ? null
                              : () => _restore(context, version),
                        ),
                    ]),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
