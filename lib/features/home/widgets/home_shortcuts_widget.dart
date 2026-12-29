import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/chat/screens/inbox_screen.dart';
import 'package:syriacosmeticsmanger/features/coupon/screens/coupon_list_screen.dart';
import 'package:syriacosmeticsmanger/features/inventory/screens/inventory_screen.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_screen.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/seller_permission_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/seller_permission_scope.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/analytics_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/wallet/screens/wallet_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_letters.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What a seller does many times a day, one touch from home. A role that may not use a screen is not
/// offered it here either.
class HomeShortcutsWidget extends StatelessWidget {
  const HomeShortcutsWidget({super.key, this.onSelectTab});

  final ValueChanged<int>? onSelectTab;

  /// How many stand side by side: a word that would break asks for a wider place.
  static int _aRow(
          BuildContext context, List<_Shortcut> shortcuts, double room) =>
      LavkooLetters.widestWord(
                  context,
                  shortcuts.map((_Shortcut shortcut) => shortcut.label ?? ''),
                  LavkooType.small) <=
              room / 4 - 2
          ? 4
          : 3;

  @override
  Widget build(BuildContext context) {
    final GetIt locator = GetIt.instance;
    if (!locator.isRegistered<SellerPermissionController>()) {
      return _shortcuts(context, const SellerPermissionScope.unrestricted());
    }

    final SellerPermissionController permissions =
        locator<SellerPermissionController>();
    return ListenableBuilder(
      listenable: permissions,
      builder: (BuildContext context, Widget? child) =>
          _shortcuts(context, permissions.scope),
    );
  }

  Widget _shortcuts(BuildContext context, SellerPermissionScope scope) {
    final bool sellsAtTheTill =
        context.watch<SplashController>().configModel?.posActive == 1 &&
            context.watch<ProfileController>().userInfoModel?.posActive == 1;

    void open(Widget page) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));

    final List<_Shortcut> shortcuts = <_Shortcut>[
      if (scope.allows(SellerScreen.addProduct))
        _Shortcut(
            icon: Icons.add_rounded,
            label: getTranslated('add_product', context),
            onTap: () => open(const AddProductTabView(fromHome: false))),
      if (sellsAtTheTill && scope.allows(SellerScreen.pointOfSale))
        _Shortcut(
            icon: Icons.point_of_sale_rounded,
            label: getTranslated('pos', context),
            onTap: () => onSelectTab?.call(2)),
      if (scope.allows(SellerScreen.inventory))
        _Shortcut(
            icon: Icons.inventory_2_outlined,
            label: getTranslated('inventory', context),
            onTap: () => open(const InventoryScreen())),
      if (scope.allows(SellerScreen.refund))
        _Shortcut(
            icon: Icons.assignment_return_outlined,
            label: getTranslated('refund', context),
            onTap: () => open(const RefundScreen(
                fromNotification: false, isBacButtonExist: true))),
      if (scope.allows(SellerScreen.inbox))
        _Shortcut(
            icon: Icons.chat_bubble_outline_rounded,
            label: getTranslated('inbox', context),
            onTap: () => open(const InboxScreen())),
      if (scope.allows(SellerScreen.coupons))
        _Shortcut(
            icon: Icons.local_offer_outlined,
            label: getTranslated('coupons', context),
            onTap: () => open(const CouponListScreen())),
      if (scope.allows(SellerScreen.wallet))
        _Shortcut(
            icon: Icons.account_balance_wallet_outlined,
            label: getTranslated('wallet', context),
            onTap: () => open(const WalletScreen())),
      if (scope.allows(SellerScreen.analytics))
        _Shortcut(
            icon: Icons.insights_rounded,
            label: getTranslated('analytics', context),
            onTap: () => open(const AnalyticsScreen())),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 0),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints room) => Wrap(
          runSpacing: 14,
          children: <Widget>[
            for (final Widget shortcut in shortcuts)
              SizedBox(
                  width:
                      room.maxWidth / _aRow(context, shortcuts, room.maxWidth),
                  child: shortcut),
          ],
        ),
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut(
      {required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String? label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: LavkooPressWidget(
        onTap: onTap,
        child: Column(children: <Widget>[
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: palette.fill,
              shape: BoxShape.circle,
              border: Border.all(color: palette.border),
            ),
            child: Icon(icon, size: 24, color: palette.text),
          ),
          const SizedBox(height: 7),
          Text(label ?? '',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: LavkooType.small
                  .copyWith(height: 1.3, color: palette.secondText)),
        ]),
      ),
    );
  }
}
