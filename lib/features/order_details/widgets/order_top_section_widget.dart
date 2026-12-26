import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/screens/edit_product_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The head of an order's page: the way back, the number of the order, changing it and its invoice.
class OrderTopSectionWidget extends StatelessWidget {
  final Order? orderModel;
  final bool? fromNotification;
  const OrderTopSectionWidget(
      {super.key, this.orderModel, this.fromNotification});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(children: <Widget>[
      IconButton(
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: () => _leave(context),
        icon: Icon(Icons.arrow_back_ios_new_rounded,
            size: 20, color: palette.text),
      ),
      Expanded(
        child: orderModel == null
            ? const SizedBox()
            : Text(
                '${getTranslated('order', context)} #${orderModel!.id}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(fontSize: 18, color: palette.text),
              ),
      ),
      if (orderModel != null)
        Consumer<OrderDetailsController>(
            builder: (BuildContext context, OrderDetailsController controller,
                    _) =>
                _actions(context, controller)),
    ]);
  }

  void _leave(BuildContext context) {
    if (fromNotification == true) {
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(
              builder: (BuildContext context) => const DashboardScreen()),
          (Route<dynamic> route) => false);
    } else {
      Navigator.of(context).pop();
    }
    Provider.of<OrderDetailsController>(context, listen: false)
        .emptyOrderDetails();
  }

  Widget _actions(BuildContext context, OrderDetailsController controller) {
    final String status = orderModel?.orderStatus?.toLowerCase() ?? '';
    final bool canEdit =
        Provider.of<SplashController>(Get.context!, listen: false)
                    .configModel
                    ?.canVendorEditOrder ==
                1 &&
            (status == 'pending' || status == 'confirmed');
    final bool isOnlyDigital = controller.orderDetails?.length == 1 &&
        controller.orderDetails?[0].productDetails?.productType == 'digital';
    final bool waitsForPayment = orderModel?.paymentStatus != 'paid' &&
        orderModel?.paymentMethod == 'offline_payment';

    void refuse(String why) => showCustomSnackBarWidget(
        getTranslated(why, context) ?? '', context,
        sanckBarType: SnackBarType.warning);

    return Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
      LavkooIconButtonWidget(
        icon: Icons.edit_outlined,
        label: getTranslated('edit_this_order', context) ?? '',
        isDimmed: !canEdit || isOnlyDigital || waitsForPayment,
        onTap: () {
          if (waitsForPayment) {
            refuse('please_confirm_offline_payment');
          } else if (isOnlyDigital) {
            refuse('order_containing_only_digital');
          } else if (canEdit) {
            showAnimatedDialogWidget(
                context,
                CustomConfirmationDialogWidget(
                  icon: Images.editOrderWarningIcon,
                  title: getTranslated('edit_this_order', context) ?? '',
                  description: getTranslated(
                          'make_sure_you_have_saved_all_changes', context) ??
                      '',
                  onYesPressed: () {
                    Navigator.of(context).pop();
                    Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                            builder: (_) => EditProductScreen(
                                orderDetails:
                                    controller.orderDetails ?? const [])));
                  },
                ));
          } else {
            refuse('vendors_are_not_allowed_to_edit');
          }
        },
      ),
      const SizedBox(width: 8),
      LavkooIconButtonWidget(
        icon: Icons.receipt_long_outlined,
        label: getTranslated('invoice', context) ?? '',
        isBusy: controller.isInvoiceLoading,
        onTap: () =>
            controller.getOrderInvoice(orderModel!.id.toString(), context),
      ),
    ]);
  }
}
