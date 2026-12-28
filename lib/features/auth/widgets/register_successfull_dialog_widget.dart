import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_history_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo_logo_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The application as the platform received it: stamped, with the way it goes from here.
class RegisterSuccessfulWidget extends StatelessWidget {
  const RegisterSuccessfulWidget({super.key});

  String _sentence(BuildContext context) => <String>[
        'shop_register_message1',
        'been_sent',
        'successfully',
        'to_admin'
      ].map((String part) => getTranslated(part, context)!).join(' ');

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: LavkooPaperWidget(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(children: <Widget>[
                      const LavkooLogoWidget(height: 30),
                      const Spacer(),
                      LavkooStampWidget(
                          words: getTranslated('received', context)!,
                          icon: Icons.check_rounded,
                          color: palette.success,
                          lands: true),
                    ]),
                    const SizedBox(height: 22),
                    Text(_sentence(context),
                        style: LavkooType.words(
                                20, FontWeight.w800, palette.text)
                            .copyWith(height: 1.45)),
                    const SizedBox(height: 20),
                    LavkooHistoryWidget(happenings: <LavkooHappening>[
                      LavkooHappening(
                          name: getTranslated('application_sent', context)!,
                          icon: Icons.send_outlined,
                          happened: LavkooHappened.last),
                      LavkooHappening(
                          name: getTranslated('platform_reads_it', context)!,
                          icon: Icons.visibility_outlined,
                          happened: LavkooHappened.ahead),
                      LavkooHappening(
                          name:
                              getTranslated('shop_register_message2', context)!,
                          icon: Icons.mail_outline_rounded,
                          happened: LavkooHappened.ahead),
                    ]),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: () => Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => const AuthScreen()),
                          (Route<dynamic> route) => false),
                      child: Text(getTranslated('ok', context)!),
                    ),
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}
