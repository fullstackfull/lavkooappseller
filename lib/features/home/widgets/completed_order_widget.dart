import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_split_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/seller_analytics_controller.dart';
import 'package:syriacosmeticsmanger/features/home/widgets/order_type_button_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How the finished orders of the chosen period ended, as one bar and four lines.
class CompletedOrderWidget extends StatelessWidget {
  final Function? callback;
  const CompletedOrderWidget({super.key, this.callback});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<SellerAnalyticsController>(
      builder: (BuildContext context, SellerAnalyticsController analytics, _) {
        final data = analytics.businessAnalyticsFilterData;
        final int delivered = data?.delivered ?? 0;
        final int canceled = data?.canceled ?? 0;
        final int returned = data?.returned ?? 0;
        final int failed = data?.failed ?? 0;
        final int total = delivered + canceled + returned + failed;

        Widget line(String word, int index, int count, Color color) =>
            OrderTypeButtonWidget(
              color: color,
              text: getTranslated(word, context),
              index: index,
              numberOfOrder: count,
              percentage: total > 0 ? count / total : 0,
              callback: callback,
            );

        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooSectionTitleWidget(
                  title: getTranslated('completed_orders', context)!),
              if (data == null)
                const LavkooBonesWidget(
                    height: 196, padding: EdgeInsets.symmetric(horizontal: 16))
              else
                LavkooCardWidget(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.fromLTRB(8, 18, 8, 6),
                  child: Column(children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
                      child: LavkooSplitBarWidget(
                          height: 14,
                          parts: <(int, Color)>[
                            (delivered, palette.success),
                            (canceled, palette.error),
                            (returned, palette.warning),
                            (failed, palette.mutedText),
                          ]),
                    ),
                    line('delivered', 3, delivered, palette.success),
                    line('cancelled', 6, canceled, palette.error),
                    line('returned', 4, returned, palette.warning),
                    line('failed_title', 5, failed, palette.mutedText),
                  ]),
                ),
            ]);
      },
    );
  }
}
