import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/guideline_model.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What the parts of the open page are for, each under its own name.
class BusinessSetupGuideline extends StatelessWidget {
  const BusinessSetupGuideline({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<GuidelineModel> guidelines =
        switch (Provider.of<ShopController>(context, listen: false).myShopPageIndex) {
      0 => AppConstants.inHouseShopGuidelineList,
      1 => AppConstants.paymentInfoGuidelineList,
      _ => AppConstants.otherSetupGuidelineList,
    };

    return LavkooSheetWidget(
      title: getTranslated('business_setup_guideline', context)!,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final (int index, GuidelineModel guideline) in guidelines.indexed) ...[
          if (index > 0) const Divider(height: 32),
          Text(getTranslated(guideline.title, context)!,
              style: robotoBold.copyWith(fontSize: 15.5, color: palette.text)),
          const SizedBox(height: 6),
          Text(getTranslated(guideline.description, context)!,
              style: robotoRegular.copyWith(fontSize: 14, height: 1.6, color: palette.mutedText)),
        ],
      ]),
    );
  }
}
