import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_note_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_notebook.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_watched_page.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// ONE market's operational log, and the writing of a note on it (GCC-20 level 2, L2-4).
///
/// **A note changes nothing anybody acts on.** The screen says so in as many words,
/// because an operator reading "write a note" on a platform console could reasonably
/// wonder whether it reaches the market's shop front. It does not: no figure, no
/// gate, no notification, and the storefront cannot see it.
///
/// The log is append-only, so there is no edit and no delete here -- there is none in
/// the API either.
class PlatformAdminMarketNotesScreen extends StatefulWidget {
  const PlatformAdminMarketNotesScreen({super.key});

  @override
  State<PlatformAdminMarketNotesScreen> createState() =>
      _PlatformAdminMarketNotesScreenState();
}

class _PlatformAdminMarketNotesScreenState
    extends State<PlatformAdminMarketNotesScreen> {
  final TextEditingController _note = TextEditingController();

  static const int _longest = 2000;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Consumer<PlatformAdminController>(
        builder: (BuildContext context, PlatformAdminController controller, _) {
          final List<PlatformMarketNoteModel>? notes = controller.marketNotes;

          return PlatformWatchedPage(
            controller: controller,
            load: controller.loadMarketNotes,
            isRead: notes != null,
            failure: controller.marketNotesFailure,
            refusals: <PlatformAdminFailure>[
              if (controller.writeNoteFailure != null)
                controller.writeNoteFailure!,
            ],
            chooseOneMarket: controller.marketNotesNeedOneMarket
                ? getTranslated(
                    'platform_admin_market_notes_choose_market', context)
                : null,
            above: <Widget>[
              if (controller.canWriteMarketNotes) _writer(context, controller),
              Text(
                  getTranslated(
                      'platform_admin_market_notes_explainer', context)!,
                  style: LavkooType.note.copyWith(
                      height: 1.6,
                      color: LavkooPalette.of(context).secondText)),
              const SizedBox(height: 22),
            ],
            children: <Widget>[
              if (notes != null && notes.isEmpty)
                PlatformAdminEmpty(
                    text: getTranslated(
                        'platform_admin_no_market_notes', context)!)
              else if (notes != null)
                PlatformNotebookLeaf(
                  child: Column(children: <Widget>[
                    for (final PlatformMarketNoteModel note in notes)
                      _Written(note),
                  ]),
                ),
              if (controller.marketNotesHaveMore)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: PlatformMoreWidget(
                      isLoading: controller.isLoadingMoreMarketNotes,
                      onMore: controller.loadMoreMarketNotes),
                ),
            ],
          );
        },
      );

  /// The next lines of the book, still empty.
  Widget _writer(BuildContext context, PlatformAdminController controller) {
    final String name = getTranslated('platform_admin_market_note', context)!;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _blankLeaf(context, name),
            const SizedBox(height: 10),
                LavkooBusyButtonWidget(
                  icon: Icons.edit_outlined,
                  text:
                      getTranslated('platform_admin_write_market_note', context)!,
                  isBusy: controller.isWritingMarketNote,
                  onPressed: _note.text.trim().isEmpty
                      ? null
                      : () => _write(context, controller),
                ),
          ]),
    );
  }

  Widget _blankLeaf(BuildContext context, String name) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PlatformNotebookLeaf(
        hasMargin: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              18, PlatformNotebookLeaf.rowOf(context) * .5, 18, 14),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ExcludeSemantics(
                  child: SizedBox(
                    height: PlatformNotebookLeaf.rowOf(context) * .5 + 1,
                    child: OverflowBox(
                      maxHeight: double.infinity,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(name,
                          style:
                              LavkooType.label.copyWith(color: palette.accent)),
                    ),
                  ),
                ),
                TextField(
                  controller: _note,
                  minLines: 3,
                  maxLines: 8,
                  maxLength: _longest,
                  textInputAction: TextInputAction.newline,
                  onChanged: (_) => setState(() {}),
                  cursorColor: palette.accent,
                  style: PlatformNotebookLeaf.handOf(context),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    semanticCounterText: '',
                    hintText: getTranslated(
                        'platform_admin_market_note_hint', context),
                    hintStyle: PlatformNotebookLeaf.handOf(context)
                        .copyWith(color: palette.mutedText),
                  ),
                ),
              ]),
        ),
      );
  }

  Future<void> _write(
      BuildContext context, PlatformAdminController controller) async {
    final PlatformAdminFailure? failure = await withAFreshProof(
        context,
        controller,
        () => controller.writeMarketNote(note: _note.text.trim()),
        title: getTranslated('platform_admin_write_market_note', context));

    if (!context.mounted || failure != null) return;

    LavkooHaptics.success();
    _note.clear();
    setState(() {});
  }
}

/// A note as it stands in the book: its day in the margin, the words on the lines, and whose hand it is.
class _Written extends StatelessWidget {
  const _Written(this.note);

  final PlatformMarketNoteModel note;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime? at = note.writtenAt?.toLocal();

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      SizedBox(
        width: PlatformNotebookLeaf.margin,
        child: Padding(
          padding: const EdgeInsets.only(top: 14),
          child: at == null
              ? const SizedBox.shrink()
              : Column(children: <Widget>[
                  LavkooFigureText('${at.day}', size: 27, weight: 300),
                  Text(DateFormat('MMM\ny', LavkooType.languageCode).format(at),
                      textAlign: TextAlign.center,
                      style: LavkooType.small
                          .copyWith(height: 1.2, color: palette.accent)),
                  Text(DayNames.hour(context, at),
                      style: LavkooType.small.copyWith(
                          fontWeight: FontWeight.w500,
                          color: palette.mutedText)),
                ]),
        ),
      ),
      Expanded(
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
              14, PlatformNotebookLeaf.rowOf(context) * .72, 16, 14),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                LavkooNameText(note.note,
                    style: PlatformNotebookLeaf.handOf(context)),
                Text(
                    '${getTranslated('platform_admin_written_by', context)!} #${note.writtenBy}',
                    style: LavkooType.small.copyWith(
                        fontWeight: FontWeight.w500,
                        color: palette.mutedText)),
              ]),
        ),
      ),
    ]);
  }
}
