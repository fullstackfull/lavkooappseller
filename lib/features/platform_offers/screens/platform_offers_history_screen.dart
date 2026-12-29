import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/models/platform_offer_models.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/line_of_the_book_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Every answer the shop gave about paying for the platform's discounts, written one under the other as in a guest book: the day in the
/// margin, what it was about and who gave it on the line, and the answer as a stamp. Nothing here is ever changed.
class PlatformOffersHistoryScreen extends StatefulWidget {
  const PlatformOffersHistoryScreen({super.key, required this.controller});

  final PlatformOffersController controller;

  @override
  State<PlatformOffersHistoryScreen> createState() =>
      _PlatformOffersHistoryScreenState();
}

class _PlatformOffersHistoryScreenState
    extends State<PlatformOffersHistoryScreen> {
  PlatformOffersController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _controller.loadHistory());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated('history_of_your_answers', context)),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (BuildContext context, _) {
          final List<OfferDecisionModel>? history = _controller.history;
          if (history == null) return _notReadYet();
          if (history.isEmpty) {
            return LavkooEmptyWidget(
                scene: LavkooScene.hourglass,
                title: getTranslated('your_shop_gave_no_answer_yet', context) ??
                    '');
          }

          return RefreshIndicator(
              onRefresh: _controller.loadHistory, child: _book(history));
        },
      ),
    );
  }

  Widget _notReadYet() {
    final String? why =
        _controller.isHistoryLoading ? null : _controller.whyHistoryNotRead;

    return LavkooUnreadWidget(
      why: why == null ? null : getTranslated(why, context),
      again: _controller.loadHistory,
      waiting: const LavkooBonesWidget(
          height: 120, count: 5, padding: EdgeInsets.fromLTRB(16, 8, 16, 16)),
    );
  }

  Widget _book(List<OfferDecisionModel> history) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          LavkooPaneWidget(
            padding: EdgeInsets.zero,
            isClipped: true,
            child: Column(children: <Widget>[
              for (final (int at, OfferDecisionModel decision)
                  in history.indexed)
                LineOfTheBookWidget(decision: decision, isFirst: at == 0),
            ]),
          ),
          if (_controller.hasOlderDecisions)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: OutlinedButton(
                onPressed: _controller.isHistoryLoading
                    ? null
                    : () => _controller.loadHistory(isFromTheStart: false),
                child: Text(getTranslated('show_older_answers', context) ?? ''),
              ),
            ),
        ],
      );
}
