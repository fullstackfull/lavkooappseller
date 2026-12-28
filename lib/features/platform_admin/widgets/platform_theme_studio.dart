import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/market_flag_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_small_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Something to do with the draft that is open. It cannot be pressed while it does not apply.
typedef PlatformThemeTool = ({
  IconData icon,
  String name,
  VoidCallback? onPressed
});

/// The desk the draft lies on: its page on a small telephone, which follows every section that is moved below, the tools
/// beside it, and under it the steps back and forth.
class PlatformThemeStudio extends StatelessWidget {
  const PlatformThemeStudio(
      {super.key,
      required this.sections,
      required this.tools,
      required this.steps});

  final List<PlatformThemeSectionRow> sections;
  final List<PlatformThemeTool> tools;
  final List<PlatformThemeTool> steps;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Widget telephone = PlatformShopInSmall(sections: sections);
    final Widget keys = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: <Widget>[
          for (final PlatformThemeTool tool in tools) _Tool(tool: tool),
        ]);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(getTranslated('platform_admin_theme_draft_note', context)!,
              style: LavkooType.note
                  .copyWith(height: 1.55, color: palette.mutedText)),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints room) =>
                room.maxWidth < MediaQuery.textScalerOf(context).scale(300)
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                            Center(child: telephone),
                            const SizedBox(height: 18),
                            keys
                          ])
                    : Row(children: <Widget>[
                        telephone,
                        const SizedBox(width: 18),
                        Expanded(child: keys),
                      ]),
          ),
          if (steps.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
              for (final PlatformThemeTool step in steps)
                TextButton.icon(
                  style: platformActionStyle(context),
                  onPressed: step.onPressed,
                  icon: Icon(step.icon, size: 18),
                  label: Text(step.name),
                ),
            ]),
          ],
        ]);
  }
}

class _Tool extends StatelessWidget {
  const _Tool({required this.tool});

  final PlatformThemeTool tool;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        alignment: AlignmentDirectional.centerStart,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        backgroundColor: palette.surface,
        foregroundColor: palette.text,
        side: BorderSide(color: palette.border),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LavkooShape.inner)),
      ),
      onPressed: tool.onPressed,
      child: Row(children: <Widget>[
        Icon(tool.icon, size: 22, color: palette.accent),
        const SizedBox(width: 12),
        Expanded(
          child: Text(tool.name,
              style:
                  LavkooType.words(14, FontWeight.w700).copyWith(height: 1.35)),
        ),
      ]),
    );
  }
}

/// One section of the page as a sheet of the stack: it is opened by a touch, moved by its handle or its two arrows, and taken
/// off the page by the eye. A hidden one lies in the shade.
class PlatformSectionSheet extends StatelessWidget {
  const PlatformSectionSheet({
    super.key,
    required this.section,
    required this.index,
    required this.mayArrange,
    required this.onOpen,
    required this.onUp,
    required this.onDown,
    required this.onShowOrHide,
  });

  final PlatformThemeSectionRow section;
  final int index;
  final bool mayArrange;
  final VoidCallback onOpen;
  final VoidCallback? onUp;
  final VoidCallback? onDown;
  final VoidCallback? onShowOrHide;

  @override
  Widget build(BuildContext context) => LavkooPaperWidget(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              InkWell(onTap: onOpen, child: _what(context)),
              const SizedBox(height: 4),
              Row(children: <Widget>[
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      style: platformActionStyle(context),
                      onPressed: onOpen,
                      child: Text(getTranslated(
                          'platform_admin_open_section', context)!),
                    ),
                  ),
                ),
                if (mayArrange) ..._arranging(context),
              ]),
            ]),
      );

  Widget _what(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(children: <Widget>[
      Opacity(
        opacity: section.isVisible ? 1 : .45,
        child: Container(
          width: 92,
          height: 58,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: palette.surfaceAlt,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.border),
          ),
          child: section.picture == null
              ? Icon(Icons.view_agenda_outlined,
                  size: 24, color: palette.mutedText)
              : PlatformPicture(
                  address: section.picture, size: 58, width: 92, isBare: true),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(section.label,
                  style: LavkooType.words(15, FontWeight.w700,
                          section.isVisible ? palette.text : palette.mutedText)
                      .copyWith(height: 1.35)),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 4, children: <Widget>[
                PlatformAdminTag(
                  label: PlatformAdminTexts.shownOrHidden(
                      context, section.isVisible ? 'visible' : 'hidden'),
                  color:
                      section.isVisible ? palette.success : palette.mutedText,
                ),
                if (section.isScheduled)
                  PlatformAdminTag(
                      label: getTranslated(
                          'platform_admin_section_scheduled', context)!,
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
                semanticLabel:
                    getTranslated('platform_admin_drag_section', context)),
          ),
        ),
    ]);
  }

  List<Widget> _arranging(BuildContext context) => <Widget>[
        for (final (IconData icon, String name, VoidCallback? act)
            in <(IconData, String, VoidCallback?)>[
          (
            Icons.arrow_upward_rounded,
            getTranslated('platform_admin_move_up', context)!,
            onUp
          ),
          (
            Icons.arrow_downward_rounded,
            getTranslated('platform_admin_move_down', context)!,
            onDown
          ),
          section.isVisible
              ? (
                  Icons.visibility_off_outlined,
                  getTranslated('platform_admin_hide_section', context)!,
                  onShowOrHide
                )
              : (
                  Icons.visibility_outlined,
                  getTranslated('platform_admin_show_section', context)!,
                  onShowOrHide
                ),
        ])
          IconButton(tooltip: name, onPressed: act, icon: Icon(icon, size: 22)),
      ];
}

/// The cards of a section, such as the pictures of a slider, as the frames of a film one moves along with the finger.
class PlatformCardFilm extends StatelessWidget {
  const PlatformCardFilm(
      {super.key,
      required this.cards,
      required this.onOpen,
      required this.onShowOrHide});

  final List<PlatformThemeCard> cards;
  final ValueChanged<PlatformThemeCard>? onOpen;
  final ValueChanged<PlatformThemeCard>? onShowOrHide;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: <Widget>[
              for (final PlatformThemeCard card in cards) _frame(context, card),
            ]),
      );

  Widget _frame(BuildContext context, PlatformThemeCard card) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return SizedBox(
      width: 196,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CustomPaint(
              painter: _Film(
                  film: LavkooLight.day.stage.first, hole: palette.surface),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 15),
                child: Opacity(
                  opacity: card.isVisible ? 1 : .35,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(
                      height: 104,
                      child: card.picture == null
                          ? ColoredBox(
                              color: LavkooPalette.dark.surfaceAlt,
                              child: const Center(
                                  child: Icon(Icons.image_outlined,
                                      size: 30, color: Color(0xFFB9C9BF))))
                          : PlatformPicture(
                              address: card.picture,
                              size: 104,
                              width: double.infinity,
                              isBare: true),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: <Widget>[
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      LavkooNameText(card.label,
                          maxLines: 2,
                          style: LavkooType.label
                              .copyWith(height: 1.35, color: palette.text)),
                      Text(
                          PlatformAdminTexts.shownOrHidden(
                              context, card.isVisible ? 'visible' : 'hidden'),
                          style: LavkooType.words(
                              13, FontWeight.w500, palette.mutedText)),
                    ]),
              ),
              IconButton(
                tooltip: getTranslated(
                    card.isVisible
                        ? 'platform_admin_hide_card'
                        : 'platform_admin_show_card',
                    context),
                onPressed:
                    onShowOrHide == null ? null : () => onShowOrHide!(card),
                icon: Icon(card.isVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined),
              ),
              IconButton(
                tooltip: getTranslated('platform_admin_open_card', context),
                onPressed: onOpen == null ? null : () => onOpen!(card),
                icon: const Icon(Icons.edit_outlined),
              ),
            ]),
          ]),
    );
  }
}

class _Film extends CustomPainter {
  const _Film({required this.film, required this.hole});

  final Color film;
  final Color hole;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = film);
    const double every = 14;
    final Paint light = Paint()..color = hole;
    for (double x = 4; x + 6 < size.width; x += every) {
      for (final double y in <double>[4.5, size.height - 10.5]) {
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(x, y, 7, 6), const Radius.circular(1.5)),
            light);
      }
    }
  }

  @override
  bool shouldRepaint(_Film old) => old.film != film || old.hole != hole;
}

/// One version on the road the design has come: the lit one is what customers see, the open one is the draft.
class PlatformVersionStop extends StatelessWidget {
  const PlatformVersionStop({
    super.key,
    required this.version,
    required this.isLast,
    required this.mayRestore,
    required this.onLook,
    required this.onRestore,
  });

  final PlatformThemeVersion version;
  final bool isLast;
  final bool mayRestore;
  final VoidCallback? onLook;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isDraft = version.state == PlatformThemeVersion.draft;
    final bool isLive = version.state == PlatformThemeVersion.published;

    return LavkooWaysideWidget(
      markSize: 40,
      on: isLast
          ? LavkooRoadOn.ends
          : isDraft
              ? LavkooRoadOn.ahead
              : LavkooRoadOn.travelled,
      mark: _mark(palette, isDraft: isDraft, isLive: isLive),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                        PlatformAdminTexts.themeVersion(context, version.label),
                        style: LavkooType.title
                            .copyWith(height: 1.35, color: palette.text)),
                    PlatformAdminTag(
                      label: PlatformAdminTexts.versionState(
                          context, version.state),
                      color: isLive
                          ? palette.success
                          : isDraft
                              ? palette.warning
                              : palette.mutedText,
                    ),
                  ]),
              if (version.publishedAt ?? version.createdAt
                  case final DateTime at)
                Text(PlatformAdminTexts.moment(at),
                    style: LavkooType.note.copyWith(color: palette.mutedText)),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                TextButton.icon(
                  style: platformActionStyle(context),
                  onPressed: onLook,
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: Text(getTranslated(
                      'platform_admin_look_at_version', context)!),
                ),
                if (mayRestore)
                  TextButton.icon(
                    style: platformActionStyle(context),
                    onPressed: onRestore,
                    icon: const Icon(Icons.settings_backup_restore_rounded,
                        size: 18),
                    label: Text(getTranslated(
                        'platform_admin_restore_version', context)!),
                  ),
              ]),
            ]),
      ),
    );
  }

  Widget _mark(LavkooPalette palette,
          {required bool isDraft, required bool isLive}) =>
      Container(
        width: isLive || isDraft ? 40 : 18,
        height: isLive || isDraft ? 40 : 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isLive
              ? null
              : isDraft
                  ? palette.surface
                  : palette.strongBorder,
          gradient: isLive ? LavkooLight.lampOf(LavkooLight.sandLamp) : null,
          border:
              isDraft ? Border.all(color: palette.accent, width: 1.6) : null,
        ),
        child: isLive
            ? const Icon(Icons.storefront_outlined,
                size: 20, color: LavkooLight.onSandLamp)
            : isDraft
                ? Icon(Icons.edit_outlined, size: 19, color: palette.accent)
                : null,
      );
}

/// The design of one market: what its customers see on a lit telephone under the market's flag, and the draft as a second one
/// behind it. A market without a design of its own has an empty outline.
class PlatformThemeOfAMarket extends StatelessWidget {
  const PlatformThemeOfAMarket(
      {super.key,
      required this.theme,
      required this.onOpen,
      required this.onStart});

  final PlatformMarketTheme theme;
  final VoidCallback? onOpen;
  final VoidCallback? onStart;

  static const double _tall = 148;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle small =
        LavkooType.note.copyWith(height: 1.5, color: palette.mutedText);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      ExcludeSemantics(child: _telephones(palette)),
      const SizedBox(width: 18),
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(PlatformAdminTexts.marketName(context, theme.market),
                        style: LavkooType.title.copyWith(color: palette.text)),
                    if (theme.draft != null)
                      PlatformAdminTag(
                          label:
                              getTranslated('platform_admin_draft', context)!,
                          color: palette.warning),
                  ]),
              const SizedBox(height: 2),
              if (theme.name != null) LavkooNameText(theme.name!, style: small),
              if (!theme.isOwn)
                Text(getTranslated('platform_admin_theme_is_shared', context)!,
                    style: small),
              if (theme.published != null)
                Text(
                    '${getTranslated('platform_admin_theme_published', context)!}: ${PlatformAdminTexts.themeVersion(context, theme.published!.label)}',
                    style: small),
              if (!theme.canBeEdited)
                Text(
                    getTranslated(
                        onStart == null
                            ? 'platform_admin_theme_at_the_panel'
                            : 'platform_admin_theme_can_be_started',
                        context)!,
                    style: small),
              if (onOpen ?? onStart case final VoidCallback go) ...<Widget>[
                const SizedBox(height: 10),
                TextButton(
                  style: platformActionStyle(context),
                  onPressed: go,
                  child: Text(getTranslated(
                      onOpen == null
                          ? 'platform_admin_give_it_a_design'
                          : 'platform_admin_open_theme',
                      context)!),
                ),
              ],
            ]),
      ),
    ]);
  }

  Widget _telephones(LavkooPalette palette) => SizedBox(
        width: 104,
        height: _tall,
        child: Stack(children: <Widget>[
          if (theme.draft != null)
            PositionedDirectional(
              end: 0,
              top: 0,
              child: PlatformSmallPhone(
                height: _tall * .86,
                isEmpty: true,
                child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Icon(Icons.edit_outlined,
                          size: 15, color: palette.accent),
                    )),
              ),
            ),
          PositionedDirectional(
            start: 0,
            bottom: 0,
            child: PlatformSmallPhone(
              height: _tall * (theme.draft == null ? 1 : .88),
              isLit: theme.isOwn && theme.published != null,
              isEmpty: theme.published == null,
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 6,
                  children: <Widget>[
                    MarketFlagWidget(code: theme.market, width: 30),
                    if (theme.published != null)
                      for (final double part in <double>[.8, .55])
                        FractionallySizedBox(
                          widthFactor: part,
                          child: Container(
                              height: 4,
                              decoration: BoxDecoration(
                                  color: palette.border,
                                  borderRadius: BorderRadius.circular(2))),
                        ),
                  ]),
            ),
          ),
        ]),
      );
}
