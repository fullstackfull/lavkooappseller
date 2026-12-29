import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/delivery_man_earning_list_view_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The whole statement of what a delivery man earned, day by day.
class DeliveryManEarningViewAllScreen extends StatefulWidget {
  const DeliveryManEarningViewAllScreen({super.key, this.deliveryMan});

  final DeliveryMan? deliveryMan;

  @override
  State<DeliveryManEarningViewAllScreen> createState() =>
      _DeliveryManEarningViewAllScreenState();
}

class _DeliveryManEarningViewAllScreenState
    extends State<DeliveryManEarningViewAllScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: CustomAppBarWidget(
            title: getTranslated('earning_statement', context)),
        body: RefreshIndicator(
          onRefresh: () => context
              .read<DeliveryManController>()
              .getDeliveryManEarningList(context, 1, widget.deliveryMan!.id,
                  reload: false),
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
                  child: LavkooNameText(widget.deliveryMan?.fullName ?? '',
                      style: LavkooType.pageTitle
                          .copyWith(color: LavkooPalette.of(context).text)),
                ),
                DeliverymanEarningListViewWidget(
                    deliveryMan: widget.deliveryMan,
                    scrollController: _scrollController),
              ],
            ),
          ),
        ),
      );
}
