import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/main.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// How the shop charges for delivery: one way at a time, each with what it means.
class ChooseShippingDialogWidget extends StatefulWidget {
  const ChooseShippingDialogWidget({super.key});

  @override
  State<ChooseShippingDialogWidget> createState() => _ChooseShippingDialogWidgetState();
}

class _ChooseShippingDialogWidgetState extends State<ChooseShippingDialogWidget> {
  @override
  void initState() {
    Provider.of<ShippingController>(context, listen: false).getSelectedShippingMethodType(context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer2<ShippingController, SplashController>(builder: (context, shippingProvider, splash, _) {
      return LavkooSheetWidget(
        title: getTranslated('choose_shipping', context)!,
        actions: [
          CustomButtonWidget(
            btnTxt: getTranslated('cancel', context),
            backgroundColor: palette.surfaceAlt,
            fontColor: palette.text,
            onTap: () => Navigator.pop(context),
          ),
          CustomButtonWidget(btnTxt: getTranslated('update', context), onTap: () => _save(shippingProvider)),
        ],
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(getTranslated('select_shipping_method', context)!,
              style: robotoRegular.copyWith(fontSize: 14, height: 1.5, color: palette.mutedText)),
          const SizedBox(height: 16),
          for (final (int index, String? way) in splash.shippingTypeList.indexed)
            _way(context, shippingProvider, index, way ?? ''),
        ]),
      );
    });
  }

  Widget _way(BuildContext context, ShippingController shippingProvider, int index, String way) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isChosen = shippingProvider.shippingIndex == index;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      child: LavkooCardWidget(
        margin: const EdgeInsets.only(bottom: 10),
        borderColor: isChosen ? palette.primary : null,
        onTap: () => shippingProvider.setShippingType(index),
        child: Row(children: [
          Icon(isChosen ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              size: 22, color: isChosen ? palette.primary : palette.mutedText),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(getTranslated(way, context) ?? way,
                  style: robotoBold.copyWith(fontSize: 15.5, color: palette.text)),
              if (_means.containsKey(way))
                Text(getTranslated(_means[way], context)!,
                    style: robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.mutedText)),
            ]),
          ),
        ]),
      ),
    );
  }

  static const Map<String, String> _means = <String, String>{
    'order_wise': 'order_wise_means',
    'product_wise': 'product_wise_means',
    'category_wise': 'category_wise_means',
  };

  void _save(ShippingController shippingProvider) {
    final String? type = switch (shippingProvider.shippingIndex) {
      0 => 'order_wise',
      1 => 'product_wise',
      2 => 'category_wise',
      _ => null,
    };

    shippingProvider.setShippingMethodType(context, type).then((value) {
      if (value.response?.statusCode == 200) {
        Provider.of<SplashController>(Get.context!, listen: false).initConfig();
        Navigator.pop(Get.context!);
      }
    });
  }
}
