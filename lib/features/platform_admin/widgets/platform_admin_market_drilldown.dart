import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_selector.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_watched_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Reads one more page of a drill-down.
typedef PlatformDrilldownLoad = Future<void> Function({bool force});

/// ONE market's rows as a list: what every drill-down under a market card looks
/// like, with only its rows and its sentences differing.
///
/// Each of these answers is of one market and the server refuses every market
/// with a 422, so while every market is in view the screen asks for nothing and
/// says which choice it needs. The market is the market of the whole shell,
/// chosen with the same selector as on the overview, and the window -- where the
/// answer has one -- is the shell's too, chosen on the overview: a drill-down
/// says which days it is showing rather than offering a second place to change
/// them.
///
/// Nothing here opens. These parts of the API list rows and answer nothing about
/// one of them, so the rows are to be read and not followed.
///
/// An alert leads to a list and leaves it narrowed to what the alert counted. The
/// screen then says so above the rows, with the way back to all of them: rows that
/// are a part must never be read as the whole.
class PlatformAdminMarketDrilldown extends StatelessWidget {
  final PlatformAdminController controller;

  /// The failure sitting on this drill-down, if any. Shown as a banner over a
  /// list that is already held, and in place of one that is not.
  final PlatformAdminFailure? failure;

  /// Whether an answer for this market and window is held at all. A list that is
  /// held and empty is not the same as one that has never been read.
  final bool hasList;

  /// Whether every market is in view, in which case nothing is asked for.
  final bool needOneMarket;

  /// Asks for the first page again.
  final PlatformDrilldownLoad onLoad;

  /// Asks for the page after the last one read. Null for an answer that has no
  /// pages at all.
  final VoidCallback? onLoadMore;

  final bool haveMore;
  final bool loadingMore;

  /// The window the rows cover, as the server resolved it; `null` for an answer
  /// that carries none, such as a market's stock.
  final PlatformWindowModel? window;
  final DateTime? generatedAt;

  /// What to say while every market is in view. The sentence itself, in the
  /// reader's language, and not the key of one: the screen that owns the words
  /// looks them up, so every key of the shell stays where a reader -- and the
  /// guard over these words -- can see it.
  final String chooseOneMarket;

  /// What to say for a market whose answer holds no rows, in the reader's
  /// language, for the same reason. Null for a drill-down that is not a list:
  /// one market's STATE has no empty reading, and a sentence about holding
  /// nothing would be shown over an answer that is complete.
  final String? nothingHere;

  /// Small print above the rows: what this answer does not report at all, in the
  /// reader's language. Null where there is nothing to say, which is every
  /// drill-down whose answer reports all of itself.
  final String? note;

  /// Figures that belong to the whole answer rather than to a row, built by the
  /// screen that owns them and shown above the rows. Null for a drill-down whose
  /// answer is rows and nothing else.
  final Widget? header;

  /// Which list of the shell this is, for the ones an alert may lead to. Null for
  /// a drill-down that is not a list.
  final PlatformAlertPlace? place;

  /// What an empty list shows of the thing it is a list of.
  final LavkooScene emptyScene;

  /// The rows themselves, each already built by the screen that owns them.
  final List<Widget> rows;

  const PlatformAdminMarketDrilldown({
    super.key,
    required this.controller,
    required this.failure,
    required this.hasList,
    required this.needOneMarket,
    required this.onLoad,
    required this.chooseOneMarket,
    required this.rows,
    this.onLoadMore,
    this.haveMore = false,
    this.loadingMore = false,
    this.nothingHere,
    this.note,
    this.header,
    this.place,
    this.window,
    this.generatedAt,
    this.emptyScene = LavkooScene.shelf,
  });

  PlatformListNarrowing? get _narrowing =>
      place == null ? null : controller.narrowingOf(place!);

  @override
  Widget build(BuildContext context) {
    final PlatformAdminFailure? failure = this.failure;
    final PlatformListNarrowing? narrowing = _narrowing;
    final LavkooPalette palette = LavkooPalette.of(context);

    return RefreshIndicator(
      onRefresh: () => onLoad(force: true),
      color: palette.onPrimary,
      backgroundColor: palette.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
        children: <Widget>[
          PlatformMarketSelector(
              controller: controller, onChanged: () => onLoad()),
          const SizedBox(height: 16),
          if (narrowing != null) ...<Widget>[
            _OnlyWhatTheAlertCounted(
              words: PlatformAdminTexts.narrowing(context, narrowing),
              onShowAll: () {
                controller.showAll(place!);
                onLoad();
              },
            ),
            const SizedBox(height: 14),
          ],
          if (failure != null && hasList) ...<Widget>[
            PlatformAdminFailureBanner(failure: failure),
            const SizedBox(height: 14),
          ],
          ..._body(context, failure),
        ],
      ),
    );
  }

  List<Widget> _body(BuildContext context, PlatformAdminFailure? failure) {
    if (needOneMarket) {
      return <Widget>[
        PlatformAdminEmpty(scene: LavkooScene.door, text: chooseOneMarket)
      ];
    }
    if (!hasList) return <Widget>[_notHere(failure)];

    final String? nothingHere = _narrowing == null
        ? this.nothingHere
        : getTranslated('platform_admin_nothing_behind_the_alert', context);

    return <Widget>[
      if (header != null) ...<Widget>[header!, const SizedBox(height: 16)],
      _Provenance(window: window, generatedAt: generatedAt),
      if (note != null) ...<Widget>[
        const SizedBox(height: 4),
        PlatformFigureNote(text: note!),
      ],
      const SizedBox(height: 14),
      if (rows.isEmpty && nothingHere != null)
        PlatformAdminEmpty(scene: emptyScene, text: nothingHere),
      ...rows,
      if (haveMore && onLoadMore != null)
        PlatformMoreWidget(isLoading: loadingMore, onMore: onLoadMore!),
      const SizedBox(height: 20),
    ];
  }

  Widget _notHere(PlatformAdminFailure? failure) => SizedBox(
        height: 340,
        child: failure == null
            ? const PlatformAdminLoader()
            : PlatformAdminFailureView(
                failure: failure,
                onRetry: () => onLoad(force: true),
                onBackToAllMarkets: () {
                  controller.selectMarket(PlatformMarketCode.all);
                  onLoad();
                },
              ),
      );
}

/// Says over a list that it shows only what an alert counted, and opens the rest of it.
class _OnlyWhatTheAlertCounted extends StatelessWidget {
  const _OnlyWhatTheAlertCounted(
      {required this.words, required this.onShowAll});

  final String words;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) => LavkooNoticeWidget(
        icon: Icons.filter_alt_outlined,
        color: LavkooPalette.of(context).warning,
        margin: EdgeInsets.zero,
        action: TextButton(
          onPressed: onShowAll,
          child: Text(getTranslated('show_all', context)!),
        ),
        child: Text(words),
      );
}

/// Which days the list covers, and how old it is.
///
/// There is no lamp here as there is on the overview: these answers carry no freshness of their own, so the screen says only
/// what it was told. An answer with no window of its own says nothing about days.
class _Provenance extends StatelessWidget {
  final PlatformWindowModel? window;
  final DateTime? generatedAt;

  const _Provenance({required this.window, required this.generatedAt});

  @override
  Widget build(BuildContext context) {
    final PlatformWindowModel? window = this.window;
    final TextStyle style = LavkooType.note
        .copyWith(height: 1.5, color: LavkooPalette.of(context).mutedText);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (window != null)
            Text(PlatformAdminTexts.windowSummary(context, window),
                style: style),
          if (window != null && window.clamped)
            Text(getTranslated('platform_admin_window_cut', context)!,
                style: style),
          if (generatedAt != null) PlatformAgeWidget(at: generatedAt),
        ]);
  }
}
