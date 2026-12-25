import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_earning_model.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_divider_widget.dart';

class EarningCardWidget extends StatelessWidget {
  final Earning earning;
  final int? index;
  const EarningCardWidget({super.key, required this.earning, this.index});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration:
              BoxDecoration(color: Theme.of(context).cardColor, boxShadow: [
            BoxShadow(
                color: Theme.of(context).primaryColor.withValues(alpha: .09),
                blurRadius: 5,
                spreadRadius: 1,
                offset: const Offset(1, 2))
          ]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: Dimensions.paddingSizeMedium,
                    horizontal: Dimensions.paddingSizeMedium),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${getTranslated('order_no', context)}# ',
                          style: titilliumSemiBold.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              color:
                                  Theme.of(context).textTheme.bodyLarge?.color),
                        ),
                        Text(
                          '${earning.id}',
                          style: robotoBold.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              color:
                                  Theme.of(context).textTheme.bodyLarge?.color),
                        ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(
                          color: LavkooPalette.of(context).success.withValues(alpha: .125),
                          borderRadius: BorderRadius.circular(100)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.paddingSizeSmall,
                            vertical: Dimensions.paddingEye),
                        child: Text(
                          RiderMoney.ofRow(context, earning.deliverymanCharge,
                              earning.currencyCode),
                          style: robotoMedium.copyWith(color: LavkooPalette.of(context).success),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeMedium),
                child: Text(
                    DateConverter.localDateToIsoStringAMPM(
                        DateTime.parse(earning.updatedAt!)),
                    style: titilliumRegular.copyWith(
                        color: Theme.of(context).hintColor)),
              ),
              Container(
                decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: const BorderRadius.only(
                        bottomLeft:
                            Radius.circular(Dimensions.paddingSizeSmall),
                        bottomRight:
                            Radius.circular(Dimensions.paddingSizeSmall))),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: Dimensions.paddingSizeSmall,
                      horizontal: Dimensions.paddingSizeMedium),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: Dimensions.iconSizeSmall,
                            width: Dimensions.iconSizeSmall,
                            child: Image.asset(Images.orderPendingIcon),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                                getTranslated(earning.orderStatus, context)!,
                                style: robotoRegular.copyWith(
                                    color: Theme.of(context).primaryColor)),
                          ),
                        ],
                      ),
                      const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
        const Padding(
          padding:
              EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeMedium),
          child: CustomDividerWidget(
            height: .5,
          ),
        )
      ],
    );
  }
}
