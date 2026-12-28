import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_screen.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class PaymentStatusWidget extends StatefulWidget {
  final Order? orderModel;
  final OrderController? order;
  final OrderDetailsModel? orderDetailsModel;
  const PaymentStatusWidget({super.key, this.orderModel, this.order, this.orderDetailsModel});

  @override
  State<PaymentStatusWidget> createState() => _PaymentStatusWidgetState();
}

class _PaymentStatusWidgetState extends State<PaymentStatusWidget> {
  bool showWholeInfo = false;

  @override
  Widget build(BuildContext context) {

    return  Consumer<OrderDetailsController>(
       builder: (context, orderDetailsController, child) {

        return LavkooGroupWidget(
          title: getTranslated('payment', context)!,
          child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LavkooFactWidget(
                    name: getTranslated('payment_method', context)!,
                    value: getTranslated(widget.orderModel!.paymentMethod, context)!,
                  ),
                  LavkooFactWidget(
                    name: getTranslated('order_amount', context)!,
                    value: PriceConverter.convertPrice(context, orderDetailsController.orderDetails![0].order!.initOrderAmount),
                  ),
                  LavkooFactWidget(
                    name: getTranslated('payment_status', context)!,
                    valueWidget: LavkooPillWidget(
                      text: getTranslated(widget.orderModel!.paymentStatus, context)!,
                      color: widget.orderModel!.paymentStatus == 'paid' ? LavkooPalette.of(context).success : LavkooPalette.of(context).warning,
                    ),
                  ),

                  if(widget.orderModel?.offlinePayments != null)...[
                    Container(
                      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                      decoration: BoxDecoration(color: LavkooPalette.of(context).surfaceAlt, borderRadius: BorderRadius.circular(LavkooShape.inner)),
                      child: Column(
                        children: [
                          Padding(padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                              Text('${getTranslated('customer_payment_info', context)}',style: robotoMedium.copyWith(color: Theme.of(context).textTheme.bodyLarge!.color)),
                            ],),
                          ),

                          ListView.builder(
                              shrinkWrap: true,
                              itemCount: widget.orderModel?.offlinePayments?.infoKey?.length,
                              padding: EdgeInsets.zero,
                              physics: const NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index){
                                String key = widget.orderModel?.offlinePayments?.infoKey?[index];
                                String fittedKey = key.replaceAll('_', ' ');
                                return fittedKey != 'method id' ?
                                PaymentItemCard(leftValue: fittedKey.capitalize(),rightValue: '${widget.orderModel?.offlinePayments?.infoValue?[index]}')
                                    : const SizedBox();
                              }
                          ),
                        ],
                      ),
                    ),


                    if(widget.orderModel!.paymentStatus != 'paid' && widget.orderModel!.paymentMethod == 'offline_payment')...[
                      const SizedBox(height: Dimensions.paddingSizeSmall),

                      LavkooNoticeWidget(icon: Icons.info_outline_rounded, margin: EdgeInsets.zero, child: Text(getTranslated('this_payment_has_not_been_verified_yet', context)!))
                    ]
                  ],

                  if(widget.orderDetailsModel?.editOrderPaymentHistory != null && widget.orderDetailsModel!.editOrderPaymentHistory!.isNotEmpty)...[
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                    Text(
                        '${getTranslated('another_payment_info', context)} : ',
                        style: robotoMedium.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: Dimensions.fontSizeLarge)
                    ),
                    const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                    ListView.builder(
                        shrinkWrap: true,
                        itemCount: widget.orderDetailsModel?.editOrderPaymentHistory?.length,
                        padding: EdgeInsets.zero,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index){
                          final paymentHistory = widget.orderDetailsModel!.editOrderPaymentHistory![index];
                          return Padding(
                              padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                              child: Column(
                                children: [

                                  if(paymentHistory.orderDueAmount != null && paymentHistory.orderDueAmount! > 0)
                                    Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                                      Text(
                                          paymentHistory.orderDuePaymentStatus =='unpaid' ?
                                          '${getTranslated('due', context)} '
                                          : '${getTranslated('pay_by', context)} ',
                                          style: robotoRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)
                                      ),


                                      if(paymentHistory.orderDuePaymentMethod != null)
                                        Text('(${getTranslated(paymentHistory.orderDuePaymentMethod!, context)!}) : ',
                                            style: robotoRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)
                                        ),


                                      Text(
                                          PriceConverter.convertPrice(context, paymentHistory.orderDueAmount!),
                                          style: robotoMedium.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)
                                      ),

                                      const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                                      LavkooPillWidget(text: getTranslated(paymentHistory.orderDuePaymentStatus, context)!, color: paymentHistory.orderDuePaymentStatus == 'paid' ? LavkooPalette.of(context).success : LavkooPalette.of(context).warning),
                                    ],),



                                  if(paymentHistory.orderDuePaymentInfo != null)...[
                                    const SizedBox(height: Dimensions.paddingSizeSmall),

                                    Container(
                                      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                                      decoration: BoxDecoration(color: LavkooPalette.of(context).surfaceAlt, borderRadius: BorderRadius.circular(LavkooShape.inner)),
                                      child: Column(
                                        children: [
                                          Padding(padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                                            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                                              Text('${getTranslated('receiving_account_details', context)}',style: robotoMedium.copyWith(color: Theme.of(context).textTheme.bodyLarge!.color)),
                                            ],),
                                          ),

                                          ListView.builder(
                                              shrinkWrap: true,
                                              itemCount: paymentHistory.orderDuePaymentInfo?.infoKey?.length,
                                              padding: EdgeInsets.zero,
                                              physics: const NeverScrollableScrollPhysics(),
                                              itemBuilder: (context, index){
                                                String key = paymentHistory.orderDuePaymentInfo?.infoKey?[index];
                                                String fittedKey = key.replaceAll('_', ' ');
                                                return fittedKey != 'method id' ?
                                                PaymentItemCard(leftValue: fittedKey.capitalize(),rightValue: '${paymentHistory.orderDuePaymentInfo?.infoValue?[index]}')
                                                    : const SizedBox();
                                              }
                                          ),
                                        ],
                                      ),
                                    ),



                                    if(paymentHistory.orderDuePaymentMethod  == 'offline_payment' && paymentHistory.orderDuePaymentStatus != 'paid')...[
                                      const SizedBox(height: Dimensions.paddingSizeSmall),
                                      LavkooNoticeWidget(icon: Icons.info_outline_rounded, margin: EdgeInsets.zero, child: Text(getTranslated('this_payment_has_not_been_verified_yet', context)!))
                                    ]

                                  ],


                                  if(paymentHistory.orderReturnAmount != null && paymentHistory.orderReturnAmount! > 0)
                                    Row(mainAxisAlignment: MainAxisAlignment.start, children: [
                                      Text(
                                          paymentHistory.orderReturnPaymentStatus =='paid' ?
                                          '${getTranslated('paid_by', context)} ' : '${getTranslated('pay_by', context)} ',
                                          style: robotoRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)
                                      ),


                                      if(paymentHistory.orderReturnPaymentMethod != null)
                                        Text('(${getTranslated(paymentHistory.orderReturnPaymentMethod!, context)!}) : ',
                                            style: robotoRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)
                                        ),


                                      Text(
                                          PriceConverter.convertPrice(context, paymentHistory.orderReturnAmount!),
                                          style: robotoMedium.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color)
                                      ),
                                      const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                                      LavkooPillWidget(text: getTranslated(paymentHistory.orderReturnPaymentStatus, context)!, color: paymentHistory.orderReturnPaymentStatus == 'returned' ? LavkooPalette.of(context).success : LavkooPalette.of(context).warning),

                                    ],),


                                  if(paymentHistory.orderReturnPaymentInfo != null)...[
                                    const SizedBox(height: Dimensions.paddingSizeSmall),

                                    Container(
                                      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                                      decoration: BoxDecoration(color: LavkooPalette.of(context).surfaceAlt, borderRadius: BorderRadius.circular(LavkooShape.inner)),
                                      child: Column(
                                        children: [
                                          Padding(padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                                            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
                                              Text('${getTranslated('sending_account_details', context)}',style: robotoMedium.copyWith(color: Theme.of(context).textTheme.bodyLarge!.color)),
                                            ],),
                                          ),

                                          ListView.builder(
                                              shrinkWrap: true,
                                              itemCount: paymentHistory.orderReturnPaymentInfo?.infoKey?.length,
                                              padding: EdgeInsets.zero,
                                              physics: const NeverScrollableScrollPhysics(),
                                              itemBuilder: (context, index){
                                                String key = paymentHistory.orderReturnPaymentInfo?.infoKey?[index];
                                                String fittedKey = key.replaceAll('_', ' ');
                                                return fittedKey != 'method id' ?
                                                PaymentItemCard(leftValue: fittedKey.capitalize(),rightValue: '${paymentHistory.orderReturnPaymentInfo?.infoValue?[index]}')
                                                    : const SizedBox();
                                              }
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],






                                ],
                              )
                          );
                        }),
                  ],
                ],
              ),
        );
      }
    );
  }
}

class PaymentItemCard extends StatelessWidget {
  final String leftValue;
  final String rightValue;
  const PaymentItemCard({super.key, required this.leftValue, required this.rightValue});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraSmall),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$leftValue  : ', style: robotoRegular.copyWith(color: Theme.of(context).textTheme.titleMedium?.color)),
        Expanded(child: Text(rightValue,style: robotoMedium.copyWith(color: Theme.of(context).hintColor, fontSize: Dimensions.fontSizeDefault),)),
      ],
      ),
    );
  }
}

