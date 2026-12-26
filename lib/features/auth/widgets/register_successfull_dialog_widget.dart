import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';

class RegisterSuccessfulWidget extends StatelessWidget {
  const RegisterSuccessfulWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            height: 72, width: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: palette.success.withValues(alpha: .1), shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, size: 36, color: palette.success),
          ),
          const SizedBox(height: 16),
          Text('${getTranslated('shop_register_message1', context)} ${getTranslated('been_sent', context)} ${getTranslated('successfully', context)} ${getTranslated('to_admin', context)}',
            textAlign: TextAlign.center,
            style: robotoBold.copyWith(fontSize: 16, height: 1.5, color: palette.text),
          ),
          const SizedBox(height: 8),
          Text(getTranslated('shop_register_message2', context)!,
            textAlign: TextAlign.center,
            style: robotoRegular.copyWith(fontSize: 14, height: 1.6, color: palette.mutedText),
          ),
          const SizedBox(height: 20),
          CustomButtonWidget(
            btnTxt: getTranslated('ok', context),
            onTap: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const AuthScreen()), (route) => false),
          ),
        ]),
      ),
    );
  }
}
