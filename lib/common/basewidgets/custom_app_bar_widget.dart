import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo_logo_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/pos_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/product_details/controllers/product_details_controller.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class CustomAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool isBackButtonExist;
  final Function? onBackPressed;
  final Function? filter;
  final Function? switchAction;
  final bool isAction;
  final bool isSwitch;
  final bool isCart;
  final bool activeProduct;
  final bool activeDelivery;
  final bool productSwitch;
  final bool reviewSwitch;
  final bool productReviewSwitch;
  final bool fromProduct;
  final int? index;
  final bool isTooltip;
  final Widget? widget;
  final TextStyle? titleTextStyle;
  final bool isFilter;
  final bool? centerTitle;
  const CustomAppBarWidget({super.key, required this.title,
    this.isBackButtonExist = true,
    this.onBackPressed,
    this.isAction = false,
    this.filter,
    this.isSwitch = false,
    this.switchAction,
    this.isCart = false,
    this.activeProduct = false,
    this.productSwitch = false,
    this.activeDelivery = false,
    this.reviewSwitch = false,
    this.index,
    this.isTooltip = false,
    this.widget,
    this.productReviewSwitch = false,
    this.fromProduct = false,
    this.titleTextStyle,
    this.isFilter = false,
    this.centerTitle = true
  });

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: preferredSize,
      child: AppBar(
          titleSpacing: 0,
          title: Text(title!, style: titleTextStyle ?? robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge,
            color: Theme.of(context).textTheme.bodyLarge!.color)),
          centerTitle: centerTitle,
          leading: isBackButtonExist ? IconButton(icon: const Icon(Icons.arrow_back_ios, size: Dimensions.iconSizeDefault),
            color: Theme.of(context).textTheme.bodyLarge!.color,
            onPressed: () => onBackPressed != null ? onBackPressed!() : Navigator.pop(context)) :
          const Padding(
            padding: EdgeInsetsDirectional.only(start: Dimensions.paddingSizeSmall),
            child: Center(child: LavkooLogoWidget(height: 16)),
          ),
          actions: isAction? [
            isSwitch ?
            Consumer<ProductDetailsController>(
              builder: (context, details,_) {
                return Consumer<DeliveryManController>(
                  builder: (context, delivery,_) {
                    return Consumer<ProductReviewController>(
                      builder: (context, productReview,_) {
                        return Padding(
                          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                          child: FlutterSwitch(
                            activeColor: Theme.of(context).primaryColor,
                            width: 40,height: 22,toggleSize: 18,
                            padding: 2,
                            value: productSwitch? details.productDetails?.status == 1 :
                            reviewSwitch? productReview.reviewList[index!].status==1 :
                            productReviewSwitch? productReview.productReviewList[index!].status ==1:
                            delivery.deliveryManDetails?.deliveryMan?.isActive == 1,
                            onToggle: switchAction as void Function(bool)
                          ),
                        );
                      }
                    );
                  }
                );
              }
            ): isCart?
            Consumer<CartController>(
                builder: (context, cartController, _) {
                  final int count = cartController.currentCartModel?.cart?.length ?? 0;

                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: IconButton(
                      tooltip: getTranslated('pos', context),
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PosScreen())),
                      icon: Badge.count(
                        count: count,
                        isLabelVisible: count > 0,
                        backgroundColor: LavkooPalette.of(context).primary,
                        textColor: LavkooPalette.of(context).onPrimary,
                        child: Icon(Icons.shopping_bag_outlined, color: LavkooPalette.of(context).primary),
                      ),
                    ),
                  );
                }
            ) : (isFilter || isTooltip) ?
            Padding(
              padding: const EdgeInsetsDirectional.only(end: Dimensions.paddingSizeDefault),
              child: widget,
            ): const SizedBox()
          ] : [],
        ),
    );
  }
  @override
  Size get preferredSize => const Size(double.maxFinite, 56);
}
