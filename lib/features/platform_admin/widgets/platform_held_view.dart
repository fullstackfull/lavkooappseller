import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_selector.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What a page says about an answer it is waiting for: that it is on its way, why it did not come, or the answer itself
/// with the reason the last asking for it failed above it.
class PlatformHeldView<T> extends StatelessWidget {
  const PlatformHeldView({
    super.key,
    required this.held,
    required this.onRetry,
    required this.builder,
    this.onBackToAllMarkets,
  });

  final PlatformAdminHeld<T> held;
  final VoidCallback onRetry;
  final VoidCallback? onBackToAllMarkets;
  final List<Widget> Function(BuildContext context, T value) builder;

  @override
  Widget build(BuildContext context) {
    final T? value = held.value;
    final PlatformAdminFailure? failure = held.failure;

    if (value == null) {
      return SizedBox(
        height: 340,
        child: failure == null
            ? const PlatformAdminLoader()
            : PlatformAdminFailureView(
                failure: failure,
                onRetry: onRetry,
                onBackToAllMarkets: onBackToAllMarkets),
      );
    }

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (failure != null) ...<Widget>[
            PlatformAdminFailureBanner(failure: failure),
            const SizedBox(height: 10),
          ],
          ...builder(context, value),
        ]);
  }
}

/// One market's list of something: the choice of the market, what can be done about the list, and its rows a page at a time.
class PlatformManagedListView<T> extends StatelessWidget {
  const PlatformManagedListView({
    super.key,
    required this.part,
    required this.held,
    required this.onLoad,
    required this.onLoadMore,
    required this.chooseOneMarket,
    required this.nothingHere,
    required this.tileOf,
    this.emptyScene = LavkooScene.shelf,
    this.above = const <Widget>[],
    this.onReadAgain,
    this.foot,
    this.gap = 10,
  });

  final PlatformAdminPartController part;
  final PlatformAdminHeld<PlatformManagedPage<T>> held;
  final Future<void> Function({bool force}) onLoad;
  final VoidCallback onLoadMore;
  final String chooseOneMarket;
  final String nothingHere;
  final Widget Function(T row) tileOf;

  /// What an empty list shows of the thing it is a list of.
  final LavkooScene emptyScene;

  /// Between the choice of the market and the rows, and only once a market is chosen.
  final List<Widget> above;

  final double gap;

  /// What begins something new, in reach of the thumb, once a market is chosen.
  final Widget? foot;

  /// Reads the rows again, where a write names the row as it was read.
  final VoidCallback? onReadAgain;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    final Widget list = RefreshIndicator(
      onRefresh: () => onLoad(force: true),
      color: palette.onPrimary,
      backgroundColor: palette.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
        children: <Widget>[
          PlatformMarketSelector(controller: part.session, onChanged: onLoad),
          const SizedBox(height: 16),
          if (part.needsOneMarket)
            PlatformAdminEmpty(scene: LavkooScene.door, text: chooseOneMarket)
          else ...<Widget>[
            PlatformRefusalView(part: part, onReadAgain: onReadAgain),
            ...above,
            PlatformHeldView<PlatformManagedPage<T>>(
              held: held,
              onRetry: () => onLoad(force: true),
              onBackToAllMarkets: () =>
                  part.session.selectMarket(PlatformMarketCode.all),
              builder: (BuildContext context, PlatformManagedPage<T> page) =>
                  <Widget>[
                if (page.rows.isEmpty)
                  PlatformAdminEmpty(scene: emptyScene, text: nothingHere),
                for (final T row in page.rows)
                  Padding(
                      padding: EdgeInsets.only(bottom: gap),
                      child: tileOf(row)),
                if (page.hasMore)
                  held.isLoading
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: PlatformAdminLoader())
                      : Center(
                          child: TextButton(
                              style: platformActionStyle(context),
                              onPressed: onLoadMore,
                              child: Text(getTranslated('see_more', context)!)),
                        ),
              ],
            ),
          ],
        ],
      ),
    );

    return foot == null || part.needsOneMarket
        ? list
        : Column(children: <Widget>[Expanded(child: list), foot!]);
  }
}
