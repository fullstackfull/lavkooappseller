import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/hold_order_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class PosAppbarWidget extends StatelessWidget implements PreferredSizeWidget {
  const PosAppbarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return AppBar(
      title: Text(getTranslated('billing_section', context)!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: palette.text),
      ),
      actions: [
        Consumer<CartController>(builder: (context, cartController, _) {
          final int held = cartController.customerCartList.length;

          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Badge(
              isLabelVisible: held > 0,
              label: Text('$held'),
              backgroundColor: palette.error,
              textColor: palette.onPrimary,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: palette.primary,
                  minimumSize: const Size(0, LavkooShape.touch),
                  textStyle: robotoMedium.copyWith(fontSize: 13.5),
                ),
                icon: const Icon(Icons.pause_circle_outline_rounded, size: 20),
                label: Text(getTranslated('hold_orders', context) ?? ''),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HoldOrderScreen())),
              ),
            ),
          );
        }),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
