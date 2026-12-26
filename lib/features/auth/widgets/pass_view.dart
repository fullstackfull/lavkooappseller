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
          child: Wrap(spacing: 12, runSpacing: 6, children: [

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
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color color = done ? palette.success : palette.mutedText;

    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(done ? Icons.check_circle_rounded : Icons.circle_outlined, color: color, size: 16),
      const SizedBox(width: 4),
      Text(title, style: robotoRegular.copyWith(fontSize: 12.5, color: color)),
    ]);
  }
}
