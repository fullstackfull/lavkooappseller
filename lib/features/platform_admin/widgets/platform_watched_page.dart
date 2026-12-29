import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_market_drilldown.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_selector.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A page of the platform that is pulled down to be read again: the doors of the markets, what stands above the answer whether it
/// is there or not, and then the answer itself, or what is said in its place.
class PlatformWatchedPage extends StatelessWidget {
  const PlatformWatchedPage({
    super.key,
    required this.controller,
    required this.load,
    required this.isRead,
    required this.children,
    this.failure,
    this.refusals = const <PlatformAdminFailure>[],
    this.above = const <Widget>[],
    this.chooseOneMarket,
  });

  final PlatformAdminController controller;
  final PlatformDrilldownLoad load;

  /// Whether an answer is held, be it an empty one.
  final bool isRead;

  /// Why the last reading came to nothing: said over the answer that is held, and in its place where none is.
  final PlatformAdminFailure? failure;

  /// What was refused of the acts of the page.
  final List<PlatformAdminFailure> refusals;
  final List<Widget> above;

  /// The sentence of a page that is only of one market, while every market is in view.
  final String? chooseOneMarket;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return RefreshIndicator(
      onRefresh: () => load(force: true),
      color: palette.onPrimary,
      backgroundColor: palette.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: <Widget>[
          PlatformMarketSelector(
              controller: controller, onChanged: () => load()),
          const SizedBox(height: 16),
          if (chooseOneMarket != null)
            PlatformAdminEmpty(scene: LavkooScene.door, text: chooseOneMarket!)
          else ...<Widget>[
            ...above,
            for (final PlatformAdminFailure refusal in <PlatformAdminFailure>[
              if (failure != null && isRead) failure!,
              ...refusals,
            ]) ...<Widget>[
              PlatformAdminFailureBanner(failure: refusal),
              const SizedBox(height: 14),
            ],
            if (isRead) ...children else _inItsPlace(),
          ],
        ],
      ),
    );
  }

  Widget _inItsPlace() => SizedBox(
        height: 340,
        child: failure == null
            ? const PlatformAdminLoader()
            : PlatformAdminFailureView(
                failure: failure!,
                onRetry: () => load(force: true),
                onBackToAllMarkets: () {
                  controller.selectMarket(PlatformMarketCode.all);
                  load();
                },
              ),
      );
}

/// The way to the rows after the last one read.
class PlatformMoreWidget extends StatelessWidget {
  const PlatformMoreWidget(
      {super.key, required this.isLoading, required this.onMore, this.words});

  final bool isLoading;
  final VoidCallback onMore;

  /// Instead of the usual word.
  final String? words;

  @override
  Widget build(BuildContext context) => Center(
        child: isLoading
            ? const Padding(
                padding: EdgeInsets.all(12), child: PlatformAdminLoader())
            : TextButton(
                style: platformActionStyle(context),
                onPressed: onMore,
                child: Text(words ??
                    getTranslated('platform_admin_load_more', context)!),
              ),
      );
}
