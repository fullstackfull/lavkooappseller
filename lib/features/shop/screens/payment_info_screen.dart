import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/payment_information_model.dart';
import 'package:syriacosmeticsmanger/features/shop/helper/words_of_a_field.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/add_payment_info_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/payment_card_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/status_change_botomsheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where the money of the shop goes: a card for each account, the one that is paid first on top and lit.
class PaymentInfoScreen extends StatefulWidget {
  const PaymentInfoScreen({super.key});

  @override
  State<PaymentInfoScreen> createState() => _PaymentInfoScreenState();
}

class _PaymentInfoScreenState extends State<PaymentInfoScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<ShopController>().getPaymentInfoList(1);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _add() => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const AddPaymentInfoScreen()));

  @override
  Widget build(BuildContext context) {
    final ShopController shops = context.watch<ShopController>();
    final PaymentInformationModel? accounts = shops.paymentInformationModel;

    if (accounts == null) {
      return LavkooUnreadWidget(
        why: shops.whyNotRead('accounts'),
        again: () => shops.getPaymentInfoList(1),
        waiting: const LavkooBonesWidget(
            height: 190, count: 3, padding: EdgeInsets.all(16)),
      );
    }

    final bool isEmpty = accounts.data?.isEmpty ?? true;

    return Scaffold(
      body: isEmpty ? _none(context) : _cards(context, shops, accounts),
      bottomNavigationBar: isEmpty
          ? null
          : LavkooBottomBarWidget(children: <Widget>[
              FilledButton.icon(
                  onPressed: _add,
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: Text(getTranslated('add_payment_info', context)!)),
            ]),
    );
  }

  Widget _none(BuildContext context) => LavkooEmptyWidget(
        scene: LavkooScene.card,
        title: getTranslated('no_payment_info', context)!,
        note: getTranslated('no_payment_info_note', context),
        action: FilledButton(
            onPressed: _add,
            child: Text(getTranslated('add_payment_info', context)!)),
      );

  Widget _cards(BuildContext context, ShopController shops,
      PaymentInformationModel accounts) {
    final List<PaymentInfoData> rows = accounts.data!;
    // Where each stands in the list of the server is what an act on it needs.
    final List<int> inOrder = <int>[
      for (int at = 0; at < rows.length; at++)
        if (rows[at].isDefault ?? false) at,
      for (int at = 0; at < rows.length; at++)
        if (!(rows[at].isDefault ?? false)) at,
    ];

    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
          child: Text(
              getTranslated(
                  shops.withdrawalMethodModel == null
                      ? 'payment_method_not'
                      : 'please_verify_your_payment',
                  context)!,
              style: LavkooType.note.copyWith(
                  height: 1.55, color: LavkooPalette.of(context).secondText)),
        ),
        PaginatedListViewWidget(
          reverse: false,
          scrollController: _scroll,
          totalSize: accounts.totalSize ?? 0,
          offset: accounts.offset ?? 0,
          onPaginate: (int? offset) => shops.getPaymentInfoList(offset ?? 1),
          itemView: Column(children: <Widget>[
            for (final (int place, int at) in inOrder.indexed)
              PaymentInfoWidget(
                      key: ValueKey<int?>(rows[at].id),
                      index: at,
                      isOfAMarket: accounts.markets?.asksForOne ?? false)
                  .animateListEntrance(place),
          ]),
        ),
      ],
    );
  }
}

/// One way the shop is paid, and what can be done about it: whether it is offered when money is asked
/// for, whether it is paid first, changing it and letting it go.
class PaymentInfoWidget extends StatelessWidget {
  const PaymentInfoWidget(
      {super.key, required this.index, this.isOfAMarket = false});

  final int index;
  final bool isOfAMarket;

  @override
  Widget build(BuildContext context) {
    final ShopController shops = context.watch<ShopController>();
    final PaymentInfoData? account =
        shops.paymentInformationModel?.data?.elementAtOrNull(index);
    if (account == null) return const SizedBox.shrink();

    return PaymentCardWidget(
      name: account.methodName ?? '',
      way: nameOfWay(account.withdrawMethod?.methodName ?? '', context),
      market: account.country,
      isOfAMarket: isOfAMarket || account.country != null,
      isFirst: account.isDefault ?? false,
      isResting: !(account.isActive ?? false),
      facts: <(String, String)>[
        for (final MapEntry<String, dynamic> fact
            in account.methodInfo?.entries ??
                const <MapEntry<String, dynamic>>[])
          (nameOfField(fact.key, context), '${fact.value ?? ''}'),
      ],
      menu: LavkooMoreWidget(actions: _actions(context, shops, account)),
      foot: _offered(context, shops, account),
    );
  }

  Widget _offered(BuildContext context, ShopController shops,
      PaymentInfoData account) {
    final bool isActive = account.isActive ?? false;

    return Builder(
      builder: (BuildContext context) => MergeSemantics(
        child: Row(children: <Widget>[
          Expanded(
            child: Text(
                getTranslated(
                    isActive
                        ? 'offered_when_you_withdraw'
                        : 'not_offered_when_you_withdraw',
                    context)!,
                style: LavkooType.label
                    .copyWith(color: LavkooPalette.of(context).text)),
          ),
          LavkooSwitchWidget(
              isOn: isActive,
              onTurn: (bool isOn) =>
                  _askToTurn(context, shops, account, isOn: isOn)),
        ]),
      ),
    );
  }

  void _askToTurn(
          BuildContext context, ShopController shops, PaymentInfoData account,
          {required bool isOn}) =>
      showLavkooSheet<void>(
        context,
        (BuildContext sheet) => StatusChangeBottomSheetWidget(
          title: getTranslated(
                  isOn ? 'turn_on_this_account' : 'turn_off_this_account',
                  context)!
              .replaceFirst(
                  '{name}', '«${lavkooApart(account.methodName ?? '')}»'),
          subtitle: getTranslated(
              isOn
                  ? 'turning_on_this_status_will_make'
                  : 'turned_off_it_is_kept_but_not_offered',
              context),
          yes: getTranslated(isOn ? 'turn_on' : 'turn_off', context),
          onYesPressed: () {
            Navigator.pop(sheet);
            shops.updatePaymentMethodStatus(isOn, index, account.id ?? 0);
          },
        ),
      );

  List<LavkooAction> _actions(BuildContext context, ShopController shops,
          PaymentInfoData account) =>
      <LavkooAction>[
        LavkooAction(
          icon: Icons.star_outline_rounded,
          name: getTranslated('mark_as_default', context)!,
          onTap: () => shops.setDefaultPaymentMethod(account.id ?? 0),
        ),
        LavkooAction(
          icon: Icons.edit_outlined,
          name: getTranslated('edit', context)!,
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                  builder: (_) => AddPaymentInfoScreen(
                      formUpdate: true, paymentInfoData: account))),
        ),
        if (!(account.isDefault ?? false))
          LavkooAction(
            icon: Icons.delete_outline_rounded,
            name: getTranslated('delete', context)!,
            isDanger: true,
            onTap: () => LavkooAskWidget.show(
              context,
              title: getTranslated('delete_this_account', context)!,
              note: getTranslated('are_you_sure_you_want', context)!,
              action: getTranslated('delete', context)!,
              onYes: () =>
                  shops.deletePaymentMethodStatus(account.id ?? 0, index),
            ),
          ),
      ];
}
