import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/pos_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// The bar of a page as the pages of this app ask for it: which way back, and whether a [widget] or the bill of the till stands in it.
class CustomAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool isBackButtonExist;
  final Function? onBackPressed;
  final bool isAction;
  final bool isCart;
  final bool isTooltip;
  final Widget? widget;
  final bool isFilter;
  final bool? centerTitle;
  const CustomAppBarWidget({super.key, required this.title,
    this.isBackButtonExist = true,
    this.onBackPressed,
    this.isAction = false,
    this.isCart = false,
    this.isTooltip = false,
    this.widget,
    this.isFilter = false,
    this.centerTitle = true
  });

  @override
  Widget build(BuildContext context) => LavkooPageBarWidget(
        name: title!,
        isInTheMiddle: centerTitle ?? true,
        onBack: isBackButtonExist
            ? () => onBackPressed != null ? onBackPressed!() : Navigator.pop(context)
            : null,
        offers: !isAction
            ? null
            : isCart
                ? const _TheBillWidget()
                : isFilter || isTooltip
                    ? Padding(
                        padding: const EdgeInsetsDirectional.only(end: Dimensions.paddingSizeDefault),
                        child: widget,
                      )
                    : null,
      );

  @override
  Size get preferredSize => const Size(double.maxFinite, 56);
}

/// The way from the shelf of the till to its bill, with how many products are on it.
class _TheBillWidget extends StatelessWidget {
  const _TheBillWidget();

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int count = context.select<CartController, int>(
        (CartController till) => till.currentCartModel?.cart?.length ?? 0);

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 12),
      child: Center(
        child: Badge.count(
          count: count,
          isLabelVisible: count > 0,
          backgroundColor: palette.badge,
          textColor: palette.onBadge,
          child: LavkooRoundButtonWidget(
            icon: Icons.shopping_bag_outlined,
            label: getTranslated('pos', context)!,
            size: 44,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PosScreen())),
          ),
        ),
      ),
    );
  }
}
