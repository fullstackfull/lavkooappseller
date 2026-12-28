import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stars_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lazy_paginated_list_view.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_review_item_widget.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/features/review/domain/models/product_review_model.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What buyers say about one product: how they judge it on the whole, then one voice after the other.
class ProductReviewWidget extends StatelessWidget {
  const ProductReviewWidget({super.key, this.productModel});

  final Product? productModel;

  Future<void> _read(BuildContext context, int page) => context
      .read<ProductReviewController>()
      .getProductWiseReviewList(context, page, productModel?.id);

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        onRefresh: () => _read(context, 1),
        child: Consumer<ProductReviewController>(
          builder: (BuildContext context, ProductReviewController reviews, _) {
            final ProductReviewModel? read = reviews.productReviewModel;
            if (read == null) {
              return const LavkooBonesWidget(height: 150, count: 4);
            }
            if ((read.totalSize ?? 0) == 0) {
              return ListView(children: const <Widget>[
                NoDataScreen(
                    title: 'no_reviews_found', scene: LavkooScene.star),
              ]);
            }

            return LazyPaginatedListView(
              padding: const EdgeInsets.only(bottom: 24),
              header: _Verdict(reviews: read),
              totalSize: read.totalSize,
              offset: int.tryParse('${read.offset}') ?? 1,
              pageSize: int.tryParse('${read.limit}') ?? 10,
              onPaginate: (int page) => _read(context, page),
              itemCount: reviews.productReviewList.length,
              itemBuilder: (_, int index) => ProductReviewItemWidget(
                reviewModel: reviews.productReviewList[index],
                index: index,
                productId: productModel!.id!,
              ),
            );
          },
        ),
      );
}

/// The average large in the light, and beside it five arches, filled as high as the part of the buyers who gave so many
/// stars.
class _Verdict extends StatelessWidget {
  const _Verdict({required this.reviews});

  final ProductReviewModel reviews;

  static const Map<int, String> _names = <int, String>{
    1: 'poor',
    2: 'below_average',
    3: 'average',
    4: 'good',
    5: 'excellent',
  };

  @override
  Widget build(BuildContext context) {
    final double average = double.tryParse('${reviews.averageRating}') ?? 0;
    final Map<int, double> shares =
        GroupWiseRating.sharesOf(reviews.groupWiseRating);
    final Map<int, int> counts = <int, int>{
      for (final GroupWiseRating one
          in reviews.groupWiseRating ?? const <GroupWiseRating>[])
        one.rating ?? 0: one.total ?? 0,
    };

    return LavkooStageWidget(
      margin: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
      child: Builder(
        builder: (BuildContext context) {
          final LavkooPalette palette = LavkooPalette.of(context);

          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    LavkooCountWidget(average.toStringAsFixed(1), size: 58),
                    const SizedBox(height: 6),
                    LavkooStarsWidget(rating: average, size: 16),
                    const SizedBox(height: 8),
                    Text(Counted.reviews.inWords(context, reviews.totalSize!),
                        style: LavkooType.note
                            .copyWith(color: palette.secondText)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              for (int stars = 5; stars >= 1; stars--)
                _Arch(
                  stars: stars,
                  name: getTranslated(_names[stars], context)!,
                  count: counts[stars] ?? 0,
                  share: shares[stars] ?? 0,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Arch extends StatelessWidget {
  const _Arch({
    required this.stars,
    required this.name,
    required this.count,
    required this.share,
  });

  final int stars;
  final String name;
  final int count;
  final double share;

  static const double _height = 84;
  static const double _width = 28;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      label: '$name: $count',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 7),
        child: Column(children: <Widget>[
          Text('$count',
              style: LavkooType.figure(15,
                  weight: 600,
                  color: count == 0 ? palette.mutedText : palette.text)),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(_width / 2), bottom: Radius.circular(6)),
            child: ColoredBox(
              color: palette.strongFill,
              child: SizedBox(
                width: _width,
                height: _height,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: share),
                  duration: LavkooMotion.isReducedByDevice(context)
                      ? Duration.zero
                      : LavkooMotion.grow,
                  curve: LavkooMotion.open,
                  builder: (_, double filled, __) => Align(
                    alignment: Alignment.bottomCenter,
                    child: SizedBox(
                      height: _height * filled,
                      width: _width,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              palette.accentBright,
                              palette.accent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
            Text('$stars',
                style: LavkooType.figure(13,
                    weight: 600, color: palette.secondText)),
            Icon(Icons.star_rounded, size: 13, color: palette.accent),
          ]),
        ]),
      ),
    );
  }
}
