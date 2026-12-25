import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/login_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LavkooGateWidget(
      title: getTranslated('login', context)!,
      note: getTranslated('manage_your_business_from_app', context),
      child: const LoginScreen(),
    );
  }
}
