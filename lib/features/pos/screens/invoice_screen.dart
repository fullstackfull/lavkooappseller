import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/invoice_model.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/invoice_element_widget.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import '../../product/domain/models/product_model.dart';
import 'invoice_print_screen.dart';



class InVoiceScreen extends StatefulWidget {
  final int? orderId;
  const InVoiceScreen({super.key, this.orderId});

  @override
  State<InVoiceScreen> createState() => _InVoiceScreenState();
}

class _InVoiceScreenState extends State<InVoiceScreen> {
  Future<void> _loadData() async {
    await Provider.of<CartController>(Get.context!, listen: false).getInvoiceData(widget.orderId);
    Provider.of<ShopController>(Get.context!, listen: false).getShopInfo();
  }
  double totalPayableAmount = 0;
  double couponDiscount = 0;
  double extraDiscountAmount = 0;
  double changeAmount = 0;

  @override
  void initState() {
    _loadData();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 14, height: 1.7, color: palette.mutedText);

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('invoice', context),),

      body: Consumer<ShopController>(
        builder: (context, shopController, _) {

          return Consumer<CartController>(
              builder: (context, cartController, _) {

                // if(widget.orderDetailsModel!.productDetails != null && widget.orderDetailsModel!.variant != null && widget.orderDetailsModel!.variant!.isNotEmpty && widget.orderDetailsModel!.productDetails?.productType == 'digital') {
                //   for(DigitalVariation dv in widget.orderDetailsModel!.productDetails!.digitalVariation!) {
                //     if(dv.variantKey == widget.orderDetailsModel!.variant){
                //       digitalVariation = dv;
                //     }
                //   }
                // }

                DigitalVariation? digitalVariation;

                double includeTax = 0;
                double orderAmount = 0;
                double subTotal= 0;
                double discountAmount = 0;
                couponDiscount = cartController.invoice?.discountAmount ?? 0;

                if(cartController.invoice != null &&  cartController.invoice!.orderAmount != null) {
                  orderAmount = 0;
                  for (int i= 0; i < cartController.invoice!.details!.length; i++) {
                    digitalVariation = null;
                    if(cartController.invoice!.details![i].taxModel == 'include') {
                      if(cartController.invoice!.details![i].productDetails?.productType == 'digital') {
                        // Include  Digital
                        if(cartController.invoice!.details![i].variant != null && cartController.invoice!.details![i].variant!.isNotEmpty && cartController.invoice!.details![i].productDetails?.productType == 'digital') {
                          for(DigitalVariation dv in cartController.invoice!.details![i].productDetails!.digitalVariation ?? []) {
                            if(dv.variantKey == cartController.invoice!.details![i].variant){
                              digitalVariation = dv;
                              orderAmount = orderAmount + ((digitalVariation.price! * cartController.invoice!.details![i].qty!) - cartController.invoice!.details![i].tax!);
                            }
                          }
                        } else {
                          orderAmount = orderAmount + ((cartController.invoice!.details![i].productDetails!.unitPrice! * cartController.invoice!.details![i].qty!)) - cartController.invoice!.details![i].tax!;
                        }

                      }else {
                        // Include Physical
                        orderAmount = orderAmount + ((cartController.invoice!.details![i].price! * cartController.invoice!.details![i].qty!));
                      }
                    } else {

                      if(cartController.invoice!.details![i].productDetails?.productType == 'physical') {
                        orderAmount = orderAmount + ((cartController.invoice!.details![i].price! * cartController.invoice!.details![i].qty!));
                      } else {
                        orderAmount = orderAmount + ((cartController.invoice!.details![i].price! * cartController.invoice!.details![i].qty!));
                      }

                    }


                    subTotal += cartController.calculateInvoiceProductPrice(cartController.invoice!.details![i]);

                    discountAmount += cartController.calculateInvoiceProductDiscount(cartController.invoice!.details![i]);
                  }

                  extraDiscountAmount = double.parse(PriceConverter.discountCalculationWithOutSymbol(context, orderAmount - couponDiscount - discountAmount, cartController.invoice!.extraDiscount!, cartController.invoice!.extraDiscountType));

                  totalPayableAmount = (double.tryParse(PriceConverter.convertPriceWithoutSymbol(context , orderAmount + (cartController.invoice?.totalTaxAmount ?? 0) - (discountAmount) - cartController.invoice!.discountAmount! + includeTax)) ?? 0) - extraDiscountAmount;

                 changeAmount =   double.parse(PriceConverter.convertPriceWithoutSymbol(context, cartController.invoice!.paidAmount)) -  totalPayableAmount;

                }
                final InvoiceModel? invoice = cartController.invoice;
                if(invoice == null) return const Center(child: CircularProgressIndicator());

                return Column(children: [
                  Expanded(child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: LavkooCardWidget(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text(shopController.shopModel?.name ?? '',
                          textAlign: TextAlign.center,
                          style: robotoBold.copyWith(fontSize: 20, color: palette.text),
                        ),
                        const SizedBox(height: 4),
                        for (final String line in <String>[
                          '${getTranslated('phone', context)} : ${shopController.shopModel?.contact ?? ''}',
                          for (final InvoiceIssuerLine issuer in invoice.issuerLines) issuer.asPrinted,
                        ]) Text(line, textAlign: TextAlign.center, style: quiet),

                        if(invoice.details?.isNotEmpty ?? false) ...[
                          Divider(height: 32, color: palette.border),
                          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            // Where the company numbers its invoices, the number of the order is not called an invoice as well.
                            Expanded(child: Text('${getTranslated(invoice.invoiceNumber == null ? 'invoice' : 'order_id', context)!.toUpperCase()} # ${widget.orderId}',
                              style: robotoBold.copyWith(fontSize: 15, color: palette.text),
                            )),
                            Text(getTranslated('payment_method', context)!, style: quiet),
                          ]),
                          if(invoice.invoiceNumber != null) Text('${getTranslated('invoice_number', context)} : ${invoice.invoiceNumber}',
                            style: robotoMedium.copyWith(fontSize: 14, color: palette.text),
                          ),
                          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Expanded(child: Text(DateConverter.dateTimeStringToMonthAndTime(invoice.createdAt!), style: quiet)),
                            Text(getTranslated(invoice.paymentMethod ?? 'cash', context)!,
                              style: robotoMedium.copyWith(fontSize: 14, color: palette.text),
                            ),
                          ]),

                          Divider(height: 32, color: palette.border),
                          InvoiceElementViewWidget(
                            serial: getTranslated('sl', context),
                            title: getTranslated('product_info', context),
                            quantity: getTranslated('qty', context),
                            price: getTranslated('price', context),
                          ),
                          for (final (int index, Details line) in invoice.details!.indexed) InvoiceElementViewWidget(
                            serial: '${index + 1}',
                            title: '${line.productDetails!.name}${line.variant == null ? '' : ' (${line.variant})'}',
                            quantity: '${line.qty}',
                            price: PriceConverter.convertPrice(context, cartController.calculateInvoiceProductPrice(line)),
                            isBold: true,
                          ),

                          Divider(height: 32, color: palette.border),
                          LavkooFactWidget(name: getTranslated('subtotal', context)!, value: PriceConverter.convertPrice(context, subTotal)),
                          LavkooFactWidget(name: getTranslated('product_discount', context)!, value: '- ${PriceConverter.convertPrice(context, cartController.discountOnProduct)}'),
                          LavkooFactWidget(name: getTranslated('coupon_discount', context)!, value: '- ${PriceConverter.convertPrice(context, invoice.discountAmount)}'),
                          LavkooFactWidget(name: getTranslated('extra_discount', context)!, value: '- ${PriceConverter.getUnitCurrency(context, extraDiscountAmount)}'),
                          LavkooFactWidget(name: getTranslated('tax', context)!, value: PriceConverter.convertPrice(context, invoice.totalTaxAmount)),
                          Divider(height: 24, color: palette.border),
                          LavkooFactWidget(name: getTranslated('total', context)!, value: PriceConverter.getUnitCurrency(context, totalPayableAmount), isStrong: true),
                          LavkooFactWidget(name: getTranslated('paid_amount', context)!, value: PriceConverter.convertPrice(context, invoice.paidAmount)),
                          if(invoice.paidAmount != null) LavkooFactWidget(
                            name: getTranslated('change_amount', context)!,
                            value: PriceConverter.getUnitCurrency(context, changeAmount < 1  && changeAmount > -1  ? 0 : changeAmount),
                          ),
                          const SizedBox(height: 24),
                          Text(getTranslated('thank_you', context)!,
                            textAlign: TextAlign.center,
                            style: robotoMedium.copyWith(fontSize: 16, color: palette.primary),
                          ),
                        ],
                      ]),
                    ),
                  )),
                  DecoratedBox(
                    decoration: LavkooShape.bar(context),
                    child: SafeArea(top: false, child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: CustomButtonWidget(
                        btnTxt: getTranslated('print', context),
                        onTap: () {
                              _allowPermission().then((access) {
                                if(context.mounted) {
                                  showDialog(context: context, builder: (BuildContext context){
                                    return Dialog(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LavkooShape.card)),
                                      insetPadding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                                      child: InVoicePrintScreen(
                                        shopModel: shopController.shopModel,
                                        invoice : cartController.invoice,
                                        orderId: widget.orderId,
                                        discountProduct: cartController.discountOnProduct,
                                        couponDiscountProduct: cartController.invoice?.discountAmount ?? 0,
                                        extraDiscountAmount: extraDiscountAmount,
                                        tax: (cartController.invoice?.totalTaxAmount ?? 0),
                                        total: totalPayableAmount,
                                        subTotal: subTotal,
                                      ),
                                    );
                                  });
                                }
                              });

                            },
                      ),
                    )),
                  ),
                ]);

              }
          );
        }
      ),
    );
  }
}


Future<bool> _allowPermission() async {
  if (!await _requestAndCheckPermission(Permission.location)) {
    return false;
  }
  if (!await _requestAndCheckPermission(Permission.bluetooth)) {
    return false;
  }
  if (!await _requestAndCheckPermission(Permission.bluetoothConnect)) {
    return false;
  }
  if (!await _requestAndCheckPermission(Permission.bluetoothScan)) {
    return false;
  }

  return true;
}

Future<bool> _requestAndCheckPermission(Permission permission) async {
  await permission.request();
  var status = await permission.status;
  return !status.isDenied;
}
