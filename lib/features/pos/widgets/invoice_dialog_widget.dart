import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/invoice_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/receipt_sum.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/receipt_content_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';

/// The paper that leaves the printer, which is a picture of this: black ink on white, whatever the look of the app and
/// however large its reader has set the letters.
class InvoiceDialogWidget extends StatelessWidget {
  const InvoiceDialogWidget({
    super.key,
    required this.shopModel,
    required this.orderId,
    required this.invoice,
    required this.discountProduct,
    required this.total,
    required this.screenshotController,
    this.couponDiscountProduct,
    this.tax,
    this.extraDiscountAmount,
    this.subTotal,
  });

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

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        child: MediaQuery.withNoTextScaling(
          child: Screenshot(
            controller: screenshotController,
            child: ColoredBox(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 18, 12, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: <Widget>[
                    ReceiptContentWidget(
                      shop: shopModel,
                      sale: invoice,
                      orderId: orderId,
                      ink: ReceiptInk.printed,
                      sum: ReceiptSum(
                        goods: subTotal ?? 0,
                        discount: discountProduct ?? 0,
                        coupon: couponDiscountProduct ?? 0,
                        extraDiscount: extraDiscountAmount ?? 0,
                        tax: tax ?? 0,
                        total: total ?? 0,
                        paid: invoice?.paidAmount ?? total ?? 0,
                      ),
                    ),
                    const ReceiptThanksWidget(ink: ReceiptInk.printed),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
