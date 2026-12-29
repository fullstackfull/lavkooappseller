import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/bank_info/screens/bank_info_screen.dart';
import 'package:syriacosmeticsmanger/features/menu/widgets/sign_out_confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/profile/screens/profile_screen.dart';
import 'package:syriacosmeticsmanger/features/profile/widgets/card_of_the_seller_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/widgets/theme_changer_widget.dart';
import 'package:syriacosmeticsmanger/features/settings/screens/setting_screen.dart';
import 'package:syriacosmeticsmanger/features/shipping/screens/shipping_main_screen.dart';
import 'package:syriacosmeticsmanger/helper/version_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The seller as others on the platform know them, on a card of the house, the light the app is seen in, and what else belongs to the
/// account. Deleting it stands apart from all of that.
class ProfileScreenView extends StatefulWidget {
  const ProfileScreenView({super.key});

  @override
  ProfileScreenViewState createState() => ProfileScreenViewState();
}

class ProfileScreenViewState extends State<ProfileScreenView> {
  String? _whyNotRead;

  @override
  void initState() {
    super.initState();
    if (Provider.of<ProfileController>(context, listen: false).userInfoModel ==
        null) {
      _read();
    }
  }

  Future<void> _read() async {
    final ResponseModel answer =
        await Provider.of<ProfileController>(context, listen: false)
            .getSellerInfo();
    if (!mounted) return;
    setState(() => _whyNotRead = answer.isSuccess
        ? null
        : getTranslated('your_profile_could_not_be_read', context));
  }

  void _readAgain() {
    setState(() => _whyNotRead = null);
    _read();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileInfoModel? seller =
        Provider.of<ProfileController>(context).userInfoModel;

    return Scaffold(
      appBar: CustomAppBarWidget(
          isBackButtonExist: true, title: getTranslated('my_profile', context)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: seller == null
            ? LavkooUnreadWidget(
                why: _whyNotRead,
                again: _readAgain,
                waiting: const Column(children: <Widget>[
                  LavkooBonesWidget(
                      of: LavkooBones.stage,
                      height: 300,
                      padding: EdgeInsets.zero),
                  SizedBox(height: 28),
                  LavkooBonesWidget(
                      of: LavkooBones.row, count: 3, padding: EdgeInsets.zero),
                ]),
              )
            : _account(seller),
      ),
    );
  }

  Widget _account(ProfileInfoModel seller) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          CardOfTheSellerWidget(
            seller: seller,
            onEdit: () => _push(const ProfileScreen()),
          ).animateSectionEntrance(index: 0),
          const SizedBox(height: 32),
          const ThemeChangerWidget().animateSectionEntrance(index: 1),
          const SizedBox(height: 28),
          LavkooRowsWidget(children: <Widget>[
            LavkooRowWidget(
              icon: Icons.local_shipping_outlined,
              title: getTranslated('shipping_method', context)!,
              onTap: () => _push(const ShippingMainScreen()),
            ),
            LavkooRowWidget(
              icon: Icons.account_balance_outlined,
              title: getTranslated('bank_info', context)!,
              onTap: () => _push(const BankInfoScreen()),
            ),
            LavkooRowWidget(
              icon: Icons.settings_outlined,
              title: getTranslated('settings', context)!,
              onTap: () => _push(const SettingsScreen()),
            ),
          ]),
          const SizedBox(height: 16),
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: palette.error,
              minimumSize: const Size.fromHeight(LavkooShape.touch),
              textStyle: LavkooType.words(15, FontWeight.w700),
            ),
            onPressed: () => showLavkooSheet<void>(context,
                (_) => const SignOutConfirmationDialogWidget(isDelete: true)),
            icon: const Icon(Icons.delete_outline_rounded, size: 20),
            label: Text(getTranslated('delete_account', context)!),
          ),
          const SizedBox(height: 12),
          Text(
              '${getTranslated('app_version', context)!} ${AppVersion.current}',
              textAlign: TextAlign.center,
              style: LavkooType.note
                  .copyWith(fontSize: 13, color: palette.mutedText)),
        ]);
  }

  void _push(Widget page) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => page));
}
