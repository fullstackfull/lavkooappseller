import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/login_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The door of the shop. It opens as far as what it asks for has been typed.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.why});

  /// Why somebody who was signed in is asked again: a key of the app's words or a sentence of the server.
  final String? why;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final ValueNotifier<double> _howFarOpen = ValueNotifier<double>(0);

  @override
  void dispose() {
    _howFarOpen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LavkooGateWidget(
        title: getTranslated('login', context)!,
        note: getTranslated('manage_your_business_from_app', context),
        standing: ValueListenableBuilder<double>(
          valueListenable: _howFarOpen,
          builder: (BuildContext context, double isTyped, _) =>
              TweenAnimationBuilder<double>(
            tween: Tween<double>(end: isTyped),
            duration: LavkooMotion.isReducedByDevice(context)
                ? Duration.zero
                : LavkooMotion.grow,
            curve: LavkooMotion.travel,
            builder: (_, double open, __) => LavkooStripWidget(
                LavkooStrip.doorOpen,
                height: LavkooGateWidget.height,
                level: open),
          ),
        ),
        child: LoginScreen(howFarOpen: _howFarOpen, why: widget.why),
      );
}
