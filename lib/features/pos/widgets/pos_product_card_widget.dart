import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/bill_capsule_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/put_on_the_bill.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_price.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A product on the counter: its picture fills an arch, and a touch anywhere on it puts one more on the bill.
class POSProductWidget extends StatelessWidget {
  const POSProductWidget({super.key, required this.productModel});

  final Product productModel;

  static const double _tall = 152;
  static const double _edge = 6;

  @override
  Widget build(BuildContext context) {
    final ProductPrice price = ProductPrice.of(context, productModel);

    return LavkooPressWidget(
      onTap: () => putOnTheBill(context, productModel),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Stack(
            alignment: AlignmentDirectional.bottomEnd,
            children: <Widget>[
              _Arch(product: productModel, height: _tall),
              Padding(
                padding: const EdgeInsets.all(_edge),
                child: BillCapsuleWidget(product: productModel),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                LavkooProductNameWidget(name: productModel.name, maxLines: 4),
                const SizedBox(height: 3),
                LavkooPriceWidget(
                    now: price.now,
                    before: price.before,
                    size: 18,
                    isInLine: true),
                _remark(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _remark(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final (String, Color)? remark = productModel.isSoldOut
        ? ('stock_out', palette.warning)
        : ProductPrice.discountOf(productModel).isClearance
            ? ('clearance_sale', palette.warning)
            : productModel.isDigital
                ? ('digital', palette.mutedText)
                : null;
    if (remark == null) return const SizedBox.shrink();

    return Text(getTranslated(remark.$1, context)!,
        style: LavkooType.small.copyWith(height: 1.5, color: remark.$2));
  }
}

/// Lit along its edge as long as some of it are on the bill, and pale when there is none left to sell.
class _Arch extends StatelessWidget {
  const _Arch({required this.product, required this.height});

  final Product product;
  final double height;

  static const double _foot = 20;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isOnTheBill = context.select<CartController, bool>(
        (CartController till) => till.countOf(product) > 0);

    return LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
      final BorderRadius arch = BorderRadius.vertical(
          top: Radius.circular(room.maxWidth / 2),
          bottom: const Radius.circular(_foot));

      return AnimatedContainer(
        duration: LavkooMotion.of(context).duration,
        height: height,
        foregroundDecoration: BoxDecoration(
          borderRadius: arch,
          border: Border.all(
              color: isOnTheBill ? palette.accent : palette.border,
              width: isOnTheBill ? 2 : 1),
        ),
        child: Opacity(
          opacity: product.isSoldOut ? .45 : 1,
          child: LavkooPhotoWidget(
              url: product.thumbnailFullUrl?.path ?? '',
              width: room.maxWidth,
              height: height,
              corners: arch),
        ),
      );
    });
  }
}
