import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/models/category_wise_shipping_model.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What delivering a product of a category costs, and whether each piece is charged for.
class CategoryWiseShippingCardWidget extends StatelessWidget {
  final ShippingController? shipProv;
  final Category? category;
  final int? index;
  const CategoryWiseShippingCardWidget({super.key, this.shipProv, this.category, this.index});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String mark = Provider.of<SplashController>(context, listen: false).myCurrency!.symbol ?? '';

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(category?.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 15.5, color: palette.text)),
              Text('${getTranslated('cost_per_product', context)} ($mark)',
                  style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText)),
            ]),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 124,
            child: CustomTextFieldWidget(
              border: true,
              controller: shipProv!.shippingCostController[index!],
              focusNode: shipProv!.shippingCostNode[index!],
              textInputAction: TextInputAction.next,
              textInputType: TextInputType.number,
              isAmount: true,
            ),
          ),
        ]),
        const Divider(height: 18),
        Row(children: [
          Expanded(
            child: Text(getTranslated('multiply_with_qty', context)!,
                style: robotoRegular.copyWith(fontSize: 13.5, color: palette.text)),
          ),
          Switch(
            value: shipProv!.isMultiply[index!],
            onChanged: (bool value) => shipProv!.toggleMultiply(context, value, index!),
          ),
        ]),
      ]),
    );
  }
}
