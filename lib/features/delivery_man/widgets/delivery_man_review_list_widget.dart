import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stars_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_review_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_review_card_widget.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How customers judged a delivery man: the middle of all their stars, then their own words.
class DeliveryManReviewListWidget extends StatefulWidget {
  const DeliveryManReviewListWidget({super.key, this.deliveryMan});

  final DeliveryMan? deliveryMan;

  @override
  State<DeliveryManReviewListWidget> createState() =>
      _DeliveryManReviewListWidgetState();
}

class _DeliveryManReviewListWidgetState
    extends State<DeliveryManReviewListWidget> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _read(int page) => context
      .read<DeliveryManController>()
      .getDeliveryManReviewList(context, page, widget.deliveryMan!.id);

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();
    final DeliveryManReviewModel? judged = riders.judged;

    return RefreshIndicator(
      onRefresh: () => _read(1),
      child: SingleChildScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: judged == null
            ? LavkooUnreadWidget(
                why: riders.whyNotRead('reviews'),
                again: () => _read(1),
                waiting: const LavkooBonesWidget(
                    height: 110, count: 4, padding: EdgeInsets.zero),
              )
            : riders.deliveryManReviewList.isEmpty
                ? LavkooEmptyWidget(
                    scene: LavkooScene.star,
                    title: getTranslated('no_rider_review_yet', context)!,
                    note: getTranslated('no_rider_review_yet_note', context),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (double.tryParse('${judged.averageRating}')
                          case final double middle)
                        _middle(context, middle, judged.totalSize)
                            .animateSectionEntrance(index: 0),
                      const SizedBox(height: 24),
                      PaginatedListViewWidget(
                        scrollController: _scroll,
                        totalSize: judged.totalSize,
                        offset: int.tryParse('${judged.offset}'),
                        onPaginate: (int? page) => _read(page!),
                        itemView: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (final (int at, DeliveryManReview review)
                                in riders.deliveryManReviewList.indexed)
                              DeliveryManReviewCardWidget(reviewModel: review)
                                  .animateListEntrance(at),
                          ],
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _middle(BuildContext context, double middle, int? count) =>
      LavkooStageWidget(
        margin: EdgeInsets.zero,
        litBy: middle,
        child: Builder(
          builder: (BuildContext context) => Row(spacing: 20, children: <Widget>[
            LavkooCountWidget(plainNumber((middle * 10).round() / 10),
                size: 54),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: <Widget>[
                  LavkooStarsWidget(rating: middle, size: 24),
                  if (count != null)
                    Text('${getTranslated('reviews', context)}: $count',
                        style: LavkooType.note.copyWith(
                            color: LavkooPalette.of(context).secondText)),
                ],
              ),
            ),
          ]),
        ),
      );
}
