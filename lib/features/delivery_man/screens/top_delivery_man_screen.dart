import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/top_delivery_man_view_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Everybody who delivers for the shop, by how many orders he brought to their customers.
class TopDeliveryMAnScreen extends StatelessWidget {
  const TopDeliveryMAnScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: CustomAppBarWidget(
            title: getTranslated('top_delivery_man_list', context)),
        body: RefreshIndicator(
          onRefresh: () => context
              .read<DeliveryManController>()
              .getTopDeliveryManList(context, reload: false),
          child: const SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(bottom: 28),
            child: TopDeliveryManViewWidget(),
          ),
        ),
      );
}
