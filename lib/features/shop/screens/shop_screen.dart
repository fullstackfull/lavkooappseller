import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/other_setup_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/payment_info_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/my_shop_appbar.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/shop_details_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The shop itself, in three parts: how it looks from the street, where its money goes, and its rules.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, this.tabIndex});

  /// The part that is open first.
  final int? tabIndex;

  @override
  ShopScreenState createState() => ShopScreenState();
}

class ShopScreenState extends State<ShopScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ShopController>()
      ..setShopPageIndex(widget.tabIndex ?? 0, isUpdate: false)
      ..getPaymentWithdrawalMethodList()
      ..getShopInfo();
  }

  Future<void> _readAgain() => Future.wait<void>(<Future<void>>[
        context.read<ShopController>().getShopInfo(),
        context.read<SplashController>().initConfig(),
      ]);

  /// Back goes to the first part, and from there out of the shop.
  void _back(ShopController shops) {
    if (shops.myShopPageIndex != 0) {
      shops.setShopPageIndex(0);
    } else {
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute<void>(builder: (_) => const DashboardScreen()),
          (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ShopController shops = context.watch<ShopController>();

    return PopScope(
      canPop: shops.myShopPageIndex == 0 && Navigator.canPop(context),
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) _back(shops);
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: MyShopAppBar(title: getTranslated('my_shop', context)),
        body: shops.shopModel == null
            ? LavkooUnreadWidget(
                why: shops.whyNotRead('shop'),
                again: shops.getShopInfo,
                waiting: const LavkooBonesWidget(
                    of: LavkooBones.stage,
                    height: 330,
                    padding: EdgeInsets.all(16)),
              )
            : RefreshIndicator(
                onRefresh: _readAgain,
                child: AnimatedSwitcher(
                  duration: LavkooMotion.of(context).duration,
                  child: KeyedSubtree(
                    key: ValueKey<int>(shops.myShopPageIndex),
                    child: switch (shops.myShopPageIndex) {
                      0 => const ShopDetailsWidget(),
                      1 => const PaymentInfoScreen(),
                      _ => const OtherSetupScreen(),
                    },
                  ),
                ),
              ),
      ),
    );
  }
}
