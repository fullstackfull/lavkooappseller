import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/invoice_model.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class InvoiceDialogWidget extends StatelessWidget {
  final InvoiceModel? invoice;
  final ShopModel? shopModel;
  final int? orderId;
  final double? discountProduct;
  final double? couponDiscountProduct;
  final double? extraDiscountAmount;
  final double? tax;
  final double? total;
  final double? subTotal;
  final ScreenshotController screenshotController;

  const InvoiceDialogWidget({super.key,
    required this.shopModel,
    required this.orderId,
    required this.invoice,
    required this.discountProduct,
    required this.total, required this.screenshotController, this.couponDiscountProduct, this.tax, this.extraDiscountAmount, this.subTotal,
  });

  @override
  Widget build(BuildContext context) {
    double fontSize = View.of(context).physicalSize.width > 1000 ? Dimensions.fontSizeExtraSmall : Dimensions.paddingSizeSmall;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      child: Column(
        children: [
          Container(
            width: MediaQuery.of(context).size.width - ((View.of(context).physicalSize.width - 700) * 0.4),
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: Screenshot(
              controller: screenshotController,
              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      shopModel?.name ?? '',
                      style: robotoRegular.copyWith(fontSize: fontSize),
                    ),
                  ),
                  Center(
                    child: Text(
                      shopModel?.contact ?? '',
                      style: robotoRegular.copyWith(fontSize: fontSize),
                    ),
                  ),
                  for (final line in invoice?.issuerLines ?? const <InvoiceIssuerLine>[])
                    Center(
                      child: Text(
                        line.asPrinted,
                        style: robotoRegular.copyWith(fontSize: fontSize),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  //Divider(color: Theme.of(context).textTheme.bodyLarge!.color, thickness: 1),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: Text(
                          '${getTranslated(invoice?.invoiceNumber == null ? 'invoice' : 'order_id', context)!.toUpperCase()}#$orderId',
                          style: robotoRegular.copyWith(fontSize: fontSize, decoration: TextDecoration.underline),
                        ),
                      ),
                      Expanded(
                        flex: 6,
                        child: Text(
                            getTranslated('payment_method', context)!,
                            textAlign: TextAlign.right,
                            style: robotoRegular.copyWith(fontSize: fontSize)
                        ),
                      ),
                    ],
                  ),
                  if (invoice?.invoiceNumber != null)
                    Text(
                      '${getTranslated('invoice_number', context)} : ${invoice!.invoiceNumber}',
                      style: robotoRegular.copyWith(fontSize: fontSize),
                    ),
                  Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: Text(
                            DateConverter.dateTimeStringToMonthAndTime(invoice!.createdAt!),
                            style: robotoRegular.copyWith(fontSize: fontSize)
                        ),
                      ),
                      Expanded(
                        flex: 6,
                        child: Text(
                            // Was hardcoded 'Cash', so every receipt claimed a
                            // cash sale regardless of how the customer paid.
                            getTranslated(invoice?.paymentMethod ?? 'cash', context) ??
                                (invoice?.paymentMethod ?? ''),
                            textAlign: TextAlign.end,
                            style: robotoRegular.copyWith(fontSize: fontSize)
                        ),
                      ),
                    ],
                  ),
                  Divider(color: Theme.of(context).textTheme.bodyLarge!.color, thickness: 1),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                            getTranslated('sl', context)!.toUpperCase(),
                            style: robotoRegular.copyWith(fontSize: fontSize)
                        ),
                      ),
                      Expanded(
                        flex: 6,
                        child: Text(
                            getTranslated('product_info', context)!,
                            style: robotoRegular.copyWith(fontSize: fontSize)
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          getTranslated('qty', context)!,
                          style: robotoRegular.copyWith(fontSize: fontSize),
                          textAlign: TextAlign.right,
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          getTranslated('price', context)!,
                          style: robotoRegular.copyWith(fontSize: fontSize),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                  Divider(color: Theme.of(context).textTheme.bodyLarge!.color, thickness: 1),
                  Column(
                    children: invoice!.details!.map((detail) {
                      return Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: Text(
                                '${invoice!.details!.indexOf(detail) + 1}',
                                style: robotoRegular.copyWith(fontSize: fontSize)
                            ),
                          ),
                          Expanded(
                            flex: 7,
                            child: Text(
                                '${detail.productDetails!.name}',
                                style: robotoRegular.copyWith(fontSize: fontSize)
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Text(
                              detail.qty.toString(),
                              style: robotoRegular.copyWith(fontSize: fontSize),
                              textAlign: TextAlign.right,
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              _amount(context, detail.price),
                              style: robotoRegular.copyWith(fontSize: fontSize),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                  Divider(color: Theme.of(context).textTheme.bodyLarge!.color, thickness: 1),
                  Row(
                    children: [
                      Expanded(
                        flex: 14,
                        child: Text(
                          getTranslated('subtotal', context)!,
                          style: robotoRegular.copyWith(fontSize: fontSize),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          _amount(context, subTotal),
                          style: robotoRegular.copyWith(fontSize: fontSize),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 14,
                        child: Text(
                            getTranslated('product_discount', context)!,
                            style: robotoRegular.copyWith(fontSize: fontSize)
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          _amount(context, discountProduct),
                          style: robotoRegular.copyWith(fontSize: fontSize),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 14,
                        child: Text(
                            getTranslated('coupon_discount', context)!,
                            style: robotoRegular.copyWith(fontSize: fontSize)
                        ),
                      ),

                      Expanded(
                        flex: 4,
                        child: Text(
                          _amount(context, couponDiscountProduct),
                          style: robotoRegular.copyWith(fontSize: fontSize),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 14,
                        child: Text(
                          getTranslated('extra_discount', context)!,
                          style: robotoRegular.copyWith(fontSize: fontSize)
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          _amount(context, extraDiscountAmount),
                          style: robotoRegular.copyWith(fontSize: fontSize),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 14,
                        child: Text(
                            getTranslated('tax', context)!,
                            style: robotoRegular.copyWith(fontSize: fontSize)
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          _amount(context, tax),
                          style: robotoRegular.copyWith(fontSize: fontSize),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                  Divider(color: Theme.of(context).textTheme.bodyLarge!.color, thickness: 1),
                  Row(
                    children: [
                      Expanded(
                        flex: 14,
                        child: Text(
                            getTranslated('total', context)!,
                            style: robotoRegular.copyWith(fontSize: fontSize)
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          _amount(context, total),
                          style: robotoRegular.copyWith(fontSize: fontSize),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                  // Row(
                  //   children: [
                  //     Expanded(
                  //       flex: 6,
                  //       child: Text(
                  //           getTranslated('change', context)!,
                  //           style: robotoRegular.copyWith(fontSize: fontSize)
                  //       ),
                  //     ),
                  //     Expanded(
                  //       flex: 6,
                  //       child: Text(
                  //         '${invoice!.orderAmount! - total! - discountProduct!}',
                  //         textAlign: TextAlign.right,
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  const SizedBox(height: 10),
                  Divider(color: Theme.of(context).textTheme.bodyLarge!.color, thickness: 1),
                  Center(
                    child: Text(
                      getTranslated('thank_you', context)!,
                      style: robotoRegular.copyWith(fontSize: fontSize),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  /// An amount of the receipt, which says its currency once: the figure alone, with the decimals of that currency.
  String _amount(BuildContext context, double? figure) => PriceConverter.amountToType(context, figure ?? 0);
}
