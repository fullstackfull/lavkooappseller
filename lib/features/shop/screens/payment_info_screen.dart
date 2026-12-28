
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/payment_information_model.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/add_payment_info_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/widgets/status_change_botomsheet_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_of_a_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart' show Get;
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

class PaymentInfoScreen extends StatefulWidget {
  const PaymentInfoScreen({super.key});

  @override
  State<PaymentInfoScreen> createState() => _PaymentInfoScreenState();
}

class _PaymentInfoScreenState extends State<PaymentInfoScreen> {

  @override
  void initState() {
    Provider.of<ShopController>(context, listen: false).getPaymentInfoList(1);
    super.initState();
  }


  ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Consumer<ShopController>(builder: (context, shopController, _) {
      final PaymentInformationModel? payment = shopController.paymentInformationModel;
      final bool hasNone = (payment?.data ?? []).isEmpty;

      return Scaffold(
        body: payment == null
            ? const LavkooBonesWidget(height: 170, count: 3, padding: EdgeInsets.all(16))
            : ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  LavkooNoticeWidget(
                    icon: Icons.info_outline_rounded,
                    child: Text(shopController.withdrawalMethodModel == null
                        ? getTranslated('payment_method_not', context)!
                        : getTranslated('please_verify_your_payment', context)!),
                  ),
                  if (hasNone)
                    const PaymentMethodEmptyWidget()
                  else ...[
                    LavkooSectionTitleWidget(title: getTranslated('payment_method_list', context)!),
                    PaginatedListViewWidget(
                      reverse: false,
                      scrollController: scrollController,
                      totalSize: payment.totalSize ?? 0,
                      offset: payment.offset ?? 0,
                      onPaginate: (int? offset) async {
                        await shopController.getPaymentInfoList(offset ?? 0);
                      },
                      itemView: Column(children: [
                        for (int index = 0; index < (payment.data?.length ?? 0); index++)
                          PaymentInfoWidget(index: index),
                      ]),
                    ),
                  ],
                ],
              ),
        bottomNavigationBar: payment == null || hasNone
            ? null
            : LavkooBottomBarWidget(children: [
                CustomButtonWidget(btnTxt: getTranslated('add_payment_info', context), onTap: () => _add(context)),
              ]),
      );
    });
  }
}

void _add(BuildContext context) => Navigator.push(
    context, MaterialPageRoute<void>(builder: (_) => const AddPaymentInfoScreen()));

/// The name of a field of a method, which the admin wrote: translated where there is a word for it.
String nameOfField(String field, BuildContext context) {
  final String? word = getTranslated(field, context);
  return word == null || word == field ? formatField(field) : word;
}

String formatField(String input) {
  return input.split('_').where((word) => word.isNotEmpty) // Remove empty strings
    .map((word) => word[0].toUpperCase() + word.substring(1)).join(' ');
}

class PaymentMethodEmptyWidget extends StatelessWidget {
  const PaymentMethodEmptyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return LavkooEmptyWidget(
      scene: LavkooScene.card,
      title: getTranslated('no_payment_info', context)!,
      note: getTranslated('no_payment_info_note', context),
      action: CustomButtonWidget(btnTxt: getTranslated('add_payment_info', context), onTap: () => _add(context)),
    );
  }
}

/// One way the shop is paid: its name, whether it is the one used first, what it was given, and
/// whether it is offered when money is withdrawn.
class PaymentInfoWidget extends StatelessWidget {
  final int index;
  const PaymentInfoWidget({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<ShopController>(builder: (context, shopController, _) {
      final PaymentInfoData? method = shopController.paymentInformationModel?.data?[index];
      final String? market = MarketOfARowWidget.lineOf(
        offered: shopController.paymentInformationModel?.markets,
        country: method?.country,
        context: context,
      );
      final bool isDefault = method?.isDefault ?? false;

      return LavkooCardWidget(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 6, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.account_balance_outlined, size: 22, color: palette.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(method?.methodName ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 16, color: palette.text)),
            ),
            if (isDefault) LavkooPillWidget(text: getTranslated('default', context)!, color: palette.success),
            _actions(context, shopController, method, isDefault),
          ]),
          if (market != null)
            Text(market, style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 10),
            child: Column(children: [
              for (final MapEntry<String, dynamic> fact in method?.methodInfo?.entries ?? const [])
                LavkooFactWidget(
                  name: nameOfField(fact.key, context),
                  value: '${fact.value ?? ''}',
                ),
              const Divider(height: 18),
              Row(children: [
                Expanded(
                  child: Text(getTranslated('statuss', context)!,
                      style: robotoMedium.copyWith(fontSize: 14, color: palette.text)),
                ),
                Switch(
                  value: method?.isActive ?? false,
                  onChanged: (bool isActive) => _askToTurn(context, shopController, method, isActive),
                ),
              ]),
            ]),
          ),
        ]),
      );
    });
  }

  void _askToTurn(
      BuildContext context, ShopController shopController, PaymentInfoData? method, bool isActive) {
    showLavkooSheet<void>(context, (_) => StatusChangeBottomSheetWidget(
        title: '${getTranslated(method?.isActive ?? false ? 'do_you_want_to_to_disable_the' : 'do_you_want_to_to_enable_the', context) ?? ''} '
            '${method?.methodName ?? ''}',
        subtitle: getTranslated('turning_on_this_status_will_make', context),
        onNoPressed: () {},
        onYesPressed: () {
          shopController.updatePaymentMethodStatus(isActive, index, method?.id ?? 0);
          Navigator.pop(Get.context!);
        },
      ));
  }

  Widget _actions(
      BuildContext context, ShopController shopController, PaymentInfoData? method, bool isDefault) {
    final LavkooPalette palette = LavkooPalette.of(context);
    PopupMenuItem<int> item(int value, IconData icon, String name, {bool isEnabled = true, Color? color}) =>
        PopupMenuItem<int>(
          value: value,
          enabled: isEnabled,
          child: Row(children: [
            Icon(icon, size: 20, color: isEnabled ? color ?? palette.primary : palette.mutedText),
            const SizedBox(width: 12),
            Text(getTranslated(name, context)!,
                style: robotoMedium.copyWith(
                    fontSize: 14, color: isEnabled ? color ?? palette.text : palette.mutedText)),
          ]),
        );

    return PopupMenuButton<int>(
      tooltip: getTranslated('more', context),
      icon: Icon(Icons.more_vert_rounded, color: palette.mutedText),
      onSelected: (value) {
        if (value == 2) {
          shopController.setDefaultPaymentMethod(method?.id ?? 0);
        } else if (value == 3) {
          Navigator.push(context, MaterialPageRoute<void>(
              builder: (_) => AddPaymentInfoScreen(formUpdate: true, paymentInfoData: method)));
        } else if (value == 4 && method?.isDefault == false) {
          showDialog<void>(
            context: context,
            builder: (BuildContext context) => ConfirmationDialogWidget(
              icon: Images.delete,
              description: getTranslated('are_you_sure_you_want', context),
              onYesPressed: () {
                Navigator.pop(context);
                shopController.deletePaymentMethodStatus(method?.id ?? 0, index);
              },
            ),
          );
        }
      },
      itemBuilder: (_) => [
        item(2, Icons.star_outline_rounded, 'mark_as_default'),
        item(3, Icons.edit_outlined, 'edit'),
        item(4, Icons.delete_outline_rounded, 'delete', isEnabled: !isDefault, color: palette.error),
      ],
    );
  }
}
