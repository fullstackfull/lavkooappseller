import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_split_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/seller_analytics_controller.dart';
import 'package:syriacosmeticsmanger/features/home/widgets/order_type_button_head_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

/// The orders on their way, in the order they travel: pending, confirmed, packed, out for delivery.
/// The period chosen here also decides what the finished orders under it count.
class OngoingOrderWidget extends StatelessWidget {
  final Function? callback;
  const OngoingOrderWidget({super.key, this.callback});

  static const List<String> _periods = <String>[
    'overall',
    'today',
    'this_week',
    'this_month',
    'this_year'
  ];

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<SellerAnalyticsController>(
      builder: (BuildContext context, SellerAnalyticsController analytics, _) {
        final data = analytics.businessAnalyticsFilterData;
        final int pending = data?.pending ?? 0;
        final int confirmed = data?.confirmed ?? 0;
        final int processing = data?.processing ?? 0;
        final int outForDelivery = data?.outForDelivery ?? 0;

        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooSectionTitleWidget(
                  title: getTranslated('business_analytics', context)!),
              LavkooChoicesWidget<String>(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                choices: <String, String>{
                  for (final String period in _periods)
                    period: getTranslated(period, context) ?? period,
                },
                chosen: _periods[analytics.analyticsIndex],
                onChosen: (String period) {
                  analytics.setAnalyticsFilterName(period);
                  analytics.setAnalyticsFilterType(_periods.indexOf(period));
                },
              ),
              const SizedBox(height: 12),
              if (data == null)
                const LavkooBonesWidget(
                    height: 172, padding: EdgeInsets.symmetric(horizontal: 16))
              else
                LavkooCardWidget(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.fromLTRB(6, 14, 6, 16),
                  child: Column(children: <Widget>[
                    IntrinsicHeight(
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            OrderTypeButtonHeadWidget(
                              image: Images.pendingOrderCardIcon,
                              text: getTranslated('pending', context),
                              index: 1,
                              numberOfOrder: pending,
                              color: palette.accent,
                              callback: callback,
                            ),
                            OrderTypeButtonHeadWidget(
                              image: Images.confirmOrderCardIcon,
                              text: getTranslated('confirmed', context),
                              index: 7,
                              numberOfOrder: confirmed,
                              color: palette.mutedText,
                              callback: callback,
                            ),
                            OrderTypeButtonHeadWidget(
                              image: Images.packagingOrdersCardIcon,
                              text: getTranslated('processing', context),
                              index: 2,
                              numberOfOrder: processing,
                              color: palette.success,
                              callback: callback,
                            ),
                            OrderTypeButtonHeadWidget(
                              image: Images.outForDeliveryCardIcon,
                              text: getTranslated('out_for_delivery', context),
                              index: 8,
                              numberOfOrder: outForDelivery,
                              color: palette.primary,
                              callback: callback,
                            ),
                          ]),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: LavkooSplitBarWidget(parts: <(int, Color)>[
                        (pending, palette.accent),
                        (confirmed, palette.mutedText),
                        (processing, palette.success),
                        (outForDelivery, palette.primary),
                      ]),
                    ),
                  ]),
                ),
            ]);
      },
    );
  }
}
