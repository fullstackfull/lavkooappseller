import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/other_setup_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/payment_info_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/my_shop_appbar.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/shop_details_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';

import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';

class ShopScreen extends StatefulWidget {
  final int? tabIndex;
  const ShopScreen({super.key, this.tabIndex});

  @override
  ShopScreenState createState() => ShopScreenState();
}

class ShopScreenState extends State<ShopScreen> {
  String sellerId = '0';
  TextEditingController vacationNote = TextEditingController();
  bool freeDeliveryOver = false;
  TextEditingController minimumOrderAmountController = TextEditingController();
  TextEditingController freeDeliveryOverAmountController = TextEditingController();
  bool freeDeliveryOn = false;

  ShopController shopController = Provider.of<ShopController>(Get.context!, listen: false);


  @override
  void initState() {
    if(widget.tabIndex != null || widget.tabIndex != 0) {
      shopController.setShopPageIndex(widget.tabIndex ?? 0, isUpdate: false);
    }
    Provider.of<ShopController>(context, listen: false).getPaymentWithdrawalMethodList();
    freeDeliveryOn = Provider.of<ProfileController>(context, listen: false).userInfoModel?.freeOverDeliveryAmountStatus == 1;
    minimumOrderAmountController.text = Provider.of<ProfileController>(context, listen: false).userInfoModel!.minimumOrderAmount.toString();
    freeDeliveryOverAmountController.text = Provider.of<ProfileController>(context, listen: false).userInfoModel!.freeOverDeliveryAmount.toString();
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    Provider.of<ShopController>(context, listen: false).selectedIndex;
    sellerId = Provider.of<ProfileController>(context, listen: false).userInfoModel!.id.toString();
    Provider.of<ShopController>(context, listen: false).getShopInfo();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        final navigator = Navigator.of(Get.context!);

        if(shopController.myShopPageIndex != 0) {
          shopController.setShopPageIndex(0, isUpdate: true);
        }else if (navigator.canPop()){
          Future.microtask(() {
            Navigator.of(Get.context!).pop();
          });
        }else{
          Future.microtask(() {
            Navigator.pushAndRemoveUntil(Get.context!, MaterialPageRoute(builder: (_) => const DashboardScreen()), (route) => false);
          });
        }
      },

      child: Scaffold(
        resizeToAvoidBottomInset: false,
          appBar: MyShopAppBar(title: getTranslated('my_shop', context)),
          body: RefreshIndicator(
            onRefresh: () async{
              Provider.of<SplashController>(context, listen: false).initConfig();
            },
            child: Consumer<ShopController>(
                builder: (context, shopInfo, child) {
                  return shopInfo.shopModel != null?
                  Consumer<ProfileController>(
                    builder: (context, profileProvider,_) {
                      return Consumer<SplashController>(
                        builder: (context, splashProvider,_) {
                          return shopInfo.myShopPageIndex == 0 ?
                             const ShopDetailsWidget() :
                            shopInfo.myShopPageIndex == 1 ?
                             const PaymentInfoScreen() :
                             const OtherSetupScreen();
                        }
                      );
                    }
                  ):const LavkooBonesWidget(height: 180, count: 3, padding: EdgeInsets.all(16));
                }),
          ),
      ),
    );
  }
}
