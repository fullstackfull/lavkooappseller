import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';


class PassView extends StatelessWidget {
  const PassView({super.key});

  @override
  Widget build(BuildContext context) {
    return  Consumer<AuthController>(
    builder: (authContext, authProvider, _)  {
        return Padding(
          padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
          child: Wrap(children: [

            view(context, getTranslated('8_or_more_character', context)!, authProvider.lengthCheck),

            view(context, getTranslated('1_number', context)!, authProvider.numberCheck),

            view(context, getTranslated('1_upper_case', context)!, authProvider.uppercaseCheck),

            view(context, getTranslated('1_lower_case', context)!, authProvider.lowercaseCheck),

            view(context, getTranslated('1_special_character', context)!, authProvider.spatialCheck),

          ]),
        );
      }
    );
  }

  Widget view(BuildContext context, String title, bool done){
    return Padding(
      padding:  const EdgeInsetsDirectional.only(end: Dimensions.paddingSizeExtraSmall),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(done ? Icons.check : Icons.clear, color: done ? LavkooPalette.of(context).success : Theme.of(context).colorScheme.error, size: 12),
        Text(title, style: titilliumRegular.copyWith(color: done ? LavkooPalette.of(context).success : Theme.of(context).colorScheme.error, fontSize: 12))
      ]),
    );
  }
}
