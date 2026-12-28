import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/hold_order_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_page_transitions.dart';

/// The head of the bill, with the way to the sales that were put aside.
class PosAppbarWidget extends StatelessWidget implements PreferredSizeWidget {
  const PosAppbarWidget({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) => CustomAppBarWidget(
        title: getTranslated('billing_section', context),
        isAction: true,
        isTooltip: true,
        widget: Center(
          child: Builder(
            builder: (BuildContext chip) {
              final int held = chip.select<CartController, int>(
                  (CartController till) => till.customerCartList.length);

              return LavkooChipWidget(
                label: getTranslated('held_sales', context)!,
                icon: Icons.pause_rounded,
                count: held == 0 ? null : held,
                isChosen: null,
                onTap: () {
                  LavkooOpening.touched(chip);
                  Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) => const HoldOrderScreen()));
                },
              );
            },
          ),
        ),
      );
}
