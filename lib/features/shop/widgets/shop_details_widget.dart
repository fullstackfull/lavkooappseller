import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/features/shop/helper/door_of_the_shop.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/shop_update_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/vacation_mode_setup_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/door_sign_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/shop_front_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/shop_state_notice_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/status_change_botomsheet_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The shop from the street and what the seller does at its door: close it for now, or hang out the
/// days on which nobody is there.
class ShopDetailsWidget extends StatelessWidget {
  const ShopDetailsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ShopController shops = context.watch<ShopController>();
    final ShopModel? shop = shops.shopModel;
    if (shop == null) return const SizedBox.shrink();

    final ShopDoor door = shop.doorAt(DateTime.now());
    final bool isWithoutGoods = shops.showAddProductWarning &&
        shop.totalProducts != null &&
        shop.totalProducts! < 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: <Widget>[
        ShopFrontWidget(
          name: shop.name ?? '',
          note:
              '${getTranslated('created_at', context)}: ${DayNames.day(context, shop.createdAt)}',
          door: door,
          cover: ShopPicture(address: shop.bannerFullUrl?.path),
          mark: ShopPicture(address: shop.imageFullUrl?.path),
          onDoor: () => _askToTurn(context, shops),
          foot: _Counts(shop: shop),
        ).animateSectionEntrance(index: 0),
        const SizedBox(height: 14),
        if (door != ShopDoor.open)
          ShopStateNoticeWidget(shop: shop).animateSectionEntrance(index: 1),
        if (isWithoutGoods) _firstProduct(context, shops),
        LavkooRowsWidget(children: <Widget>[
          LavkooSwitchRowWidget(
            icon: Icons.storefront_outlined,
            title: getTranslated('store_availability', context)!,
            note: getTranslated(
                switch (door) {
                  ShopDoor.closed => 'turning_off_the_status_will',
                  ShopDoor.away => 'on_vacation_nobody_can_order',
                  _ => 'your_shop_is_running_up_do_date',
                },
                context),
            value: shop.isOpen,
            onChanged: (_) => _askToTurn(context, shops),
          ),
          Semantics(
            hint: getTranslated('setup_vacation_mode', context),
            child: LavkooRowWidget(
              icon: Icons.beach_access_outlined,
              color: shop.isOpen ? null : LavkooPalette.of(context).mutedText,
              title: getTranslated('go_vacation_mode', context)!,
              note: _daysOff(context, shop),
              onTap: shop.isOpen
                  ? () => _open(context, const VacationModeScreen())
                  : null,
            ),
          ),
        ]).animateSectionEntrance(index: 2),
        _about(context, shop).animateSectionEntrance(index: 3),
      ],
    );
  }

  static void _open(BuildContext context, Widget page) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => page));

  /// The days that are set, or what the days off are for while none are.
  String _daysOff(BuildContext context, ShopModel shop) {
    if (!(shop.vacationStatus ?? false)) {
      return getTranslated('if_you_turn_on_your_shop', context)!;
    }
    final DateTime? from = DayNames.dateOnly(shop.vacationStartDate);
    final DateTime? to = DayNames.dateOnly(shop.vacationEndDate);

    return shop.isAwayUntilItSays || from == null || to == null
        ? getTranslated('until_i_change', context)!
        : DayNames.range(context, from, to);
  }

  Widget _about(BuildContext context, ShopModel shop) => LavkooRowsWidget(
        title: getTranslated('basic_info', context),
        margin: EdgeInsets.zero,
        children: <Widget>[
          if (shop.contact?.isNotEmpty ?? false)
            LavkooRowWidget(
                icon: Icons.phone_outlined,
                title: '\u2066${shop.contact}\u2069',
                note: getTranslated('contact_number', context)),
          if (shop.address?.isNotEmpty ?? false)
            LavkooRowWidget(
                icon: Icons.location_on_outlined,
                title: shop.address!,
                note: getTranslated('address', context)),
          if (shop.taxIdentificationNumber != null)
            LavkooRowWidget(
              icon: Icons.badge_outlined,
              title:
                  '${getTranslated('tin', context)}: \u2066${shop.taxIdentificationNumber}\u2069',
              note: shop.tinExpireDate == null
                  ? null
                  : '${getTranslated('exp', context)}: ${DayNames.day(context, shop.tinExpireDate)}',
            ),
          LavkooRowWidget(
            icon: Icons.edit_outlined,
            title: getTranslated('edit_shop', context)!,
            onTap: () => _open(context, const ShopUpdateScreen()),
          ),
          if (shop.slug?.isNotEmpty ?? false)
            LavkooRowWidget(
              icon: Icons.open_in_new_rounded,
              title: getTranslated('visit_website', context)!,
              onTap: () => openOutside(context, shop.pageOnTheWebsite),
            ),
        ],
      );

  Widget _firstProduct(BuildContext context, ShopController shops) =>
      LavkooNoticeWidget(
        icon: Icons.inventory_2_outlined,
        action: LavkooIconButtonWidget(
          icon: Icons.close_rounded,
          label: getTranslated('close', context)!,
          onTap: () => shops.setShowAddProductWarning(false),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(getTranslated('manage_your_shop_decoration', context)!),
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () =>
                  _open(context, const AddProductTabView(fromHome: false)),
              child: Text(getTranslated('add_new_product', context)!),
            ),
          ],
        ),
      );

  void _askToTurn(BuildContext context, ShopController shops) {
    final ShopModel shop = shops.shopModel!;

    showLavkooSheet<void>(
      context,
      (_) => StatusChangeBottomSheetWidget(
        title: getTranslated(
            shop.isOpen
                ? 'do_you_want_to_make_your_store'
                : 'do_you_want_to_make_your_store_unavailable',
            context)!,
        subtitle: getTranslated(
            shop.isOpen
                ? 'turning_on_the_status_will_activate'
                : 'turning_on_the_status_will_deactivate',
            context),
        yes: getTranslated(
            shop.isOpen ? 'close_the_shop_now' : 'open_the_shop_now', context),
        above: DoorSignWidget(
            door: shop.isOpen ? ShopDoor.closed : ShopDoor.open,
            isTurning: true),
        onYesPressed: () =>
            shops.shopTemporaryClose(context, shop.isOpen ? 1 : 0),
      ),
    );
  }
}

/// What the shop holds, under its name.
class _Counts extends StatelessWidget {
  const _Counts({required this.shop});

  final ShopModel shop;

  @override
  Widget build(BuildContext context) => Column(children: <Widget>[
        const LavkooDottedLineWidget(height: 30),
        Row(children: <Widget>[
          for (final (String name, int? count) in <(String, int?)>[
            ('products', shop.totalProducts),
            ('orders', shop.totalOrder),
            ('reviews', shop.totalReview),
          ])
            Expanded(
              child: MergeSemantics(
                child: Column(children: <Widget>[
                  LavkooFigureText('${count ?? 0}',
                      size: 27, color: LavkooPalette.dark.text),
                  Text(getTranslated(name, context)!,
                      style: LavkooType.note
                          .copyWith(color: LavkooPalette.dark.secondText)),
                ]),
              ),
            ),
        ]),
      ]);
}
