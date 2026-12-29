import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The two ways out of the app: leaving it until the next sign-in, and closing the account for good.
class SignOutConfirmationDialogWidget extends StatelessWidget {
  final bool isDelete;
  const SignOutConfirmationDialogWidget({super.key, this.isDelete = false});

  @override
  Widget build(BuildContext context) =>
      isDelete ? const _CloseTheAccount() : const _LeaveTheApp();
}

void _toTheDoor() => Navigator.of(Get.context!).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
    (Route<dynamic> route) => false);

/// Nothing is lost by it, so it is asked lightly: the door, and two buttons that say what they do.
class _LeaveTheApp extends StatelessWidget {
  const _LeaveTheApp();

  void _leave(BuildContext context) {
    Provider.of<ProductController>(context, listen: false).removeCookies();
    Provider.of<AuthController>(context, listen: false).clearSharedData();
    _toTheDoor();
  }

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: getTranslated('want_to_sign_out', context)!,
        actions: <Widget>[
          OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(getTranslated('stay', context)!)),
          FilledButton(
              onPressed: () => _leave(context),
              child: Text(getTranslated('logout', context)!)),
        ],
        child: Column(children: <Widget>[
          const LavkooSceneWidget(LavkooScene.door, size: 148),
          const SizedBox(height: 14),
          Text(getTranslated('need_to_sign_in_again', context)!,
              textAlign: TextAlign.center,
              style: LavkooType.note.copyWith(
                  fontSize: 15,
                  height: 1.6,
                  color: LavkooPalette.of(context).secondText)),
        ]),
      );
}

/// What goes with the account, what has to be settled before, and why the server did not close it when it did not.
class _CloseTheAccount extends StatelessWidget {
  const _CloseTheAccount();

  Future<String?> _close(BuildContext context) async {
    final ApiResponse answer =
        await Provider.of<ProfileController>(context, listen: false)
            .deleteCustomerAccount(context);
    if (answer.response?.statusCode != 200) return ApiChecker.reasonOf(answer);

    Provider.of<AuthController>(Get.context!, listen: false).clearSharedData();
    _toTheDoor();

    return null;
  }

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('want_to_delete_account', context)!,
        action: getTranslated('delete_account', context)!,
        icon: Icons.delete_outline_rounded,
        isGrave: true,
        done: getTranslated('your_account_is_deleted', context)!,
        refused: getTranslated('your_account_was_not_deleted', context)!,
        onDeed: () => _close(context),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final (IconData icon, String what)
                  in const <(IconData, String)>[
                (Icons.storefront_outlined, 'if_once_you_delete_your'),
                (Icons.person_remove_outlined, 'nobody_of_the_shop_can_enter'),
                (Icons.block_rounded, 'deleting_is_for_good'),
              ])
                _goes(context, icon, getTranslated(what, context)!),
              const SizedBox(height: 10),
              LavkooNoticeWidget(
                margin: EdgeInsets.zero,
                icon: Icons.hourglass_top_rounded,
                child: Text(
                    getTranslated('please_check_before_delete_your', context)!,
                    style: LavkooType.note.copyWith(
                        height: 1.6,
                        color: LavkooPalette.of(context).secondText)),
              ),
            ]),
      );

  Widget _goes(BuildContext context, IconData icon, String what) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: <Widget>[
            Icon(icon, size: 22, color: palette.error),
            Expanded(
              child: Text(what,
                  style: LavkooType.note.copyWith(
                      fontSize: 15, height: 1.5, color: palette.text)),
            ),
          ]),
    );
  }
}
