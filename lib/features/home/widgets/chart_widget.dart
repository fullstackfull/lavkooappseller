import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/seller_analytics_controller.dart';
import 'package:syriacosmeticsmanger/features/home/widgets/transaction_chart_widget.dart';

class ChartWidget extends StatelessWidget {
  const ChartWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SellerAnalyticsController>(
      builder: (BuildContext context, SellerAnalyticsController analytics, _) {
        const EdgeInsets margin = EdgeInsets.fromLTRB(16, 20, 16, 0);
        if (analytics.userCommissions == null || analytics.userEarnings == null) {
          return const LavkooBonesWidget(height: 320, padding: margin);
        }

        return const LavkooCardWidget(
            margin: margin,
            padding: EdgeInsets.fromLTRB(0, 18, 0, 14),
            child: TransactionChart());
      },
    );
  }
}
