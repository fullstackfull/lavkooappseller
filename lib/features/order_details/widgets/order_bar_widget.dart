import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_facts.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/order_step_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_edit/screens/edit_product_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Over the page of an order: the way back, changing what was ordered, and its invoice. The number of the
/// order stands large on the page itself and comes up here once it is scrolled out of sight.
class OrderBarWidget extends StatelessWidget implements PreferredSizeWidget {
  const OrderBarWidget({
    super.key,
    required this.lines,
    required this.isNumberOutOfSight,
    required this.onLeave,
  });

  /// Null while the order is read.
  final List<OrderDetailsModel>? lines;
  final ValueNotifier<bool> isNumberOutOfSight;
  final VoidCallback onLeave;

  static const double _button = 44;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final Order? order = lines?.firstOrNull?.order;

    return AppBar(
      centerTitle: true,
      titleSpacing: 8,
      leadingWidth: 68,
      leading: Center(
        child: LavkooRoundButtonWidget(
          icon: Icons.arrow_back_ios,
          label: MaterialLocalizations.of(context).backButtonTooltip,
          size: _button,
          onTap: onLeave,
        ),
      ),
      title: order == null
          ? null
          : _Number(order: order, isShown: isNumberOutOfSight),
      actions: <Widget>[
        if (order != null) ...<Widget>[
          _EditButton(lines: lines!, size: _button),
          const SizedBox(width: 8),
          _InvoiceButton(order: order, size: _button),
          const SizedBox(width: 12),
        ],
      ],
    );
  }
}

class _Number extends StatelessWidget {
  const _Number({required this.order, required this.isShown});

  final Order order;
  final ValueNotifier<bool> isShown;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: isShown,
        builder: (BuildContext context, bool isShown, Widget? number) =>
            ExcludeSemantics(
          excluding: !isShown,
          child: AnimatedSlide(
            offset: Offset(0, isShown ? 0 : .4),
            duration: LavkooMotion.of(context).duration,
            curve: LavkooMotion.curve,
            child: AnimatedOpacity(
              opacity: isShown ? 1 : 0,
              duration: LavkooMotion.of(context).duration,
              child: number,
            ),
          ),
        ),
        child: Text('${getTranslated('order', context)} ${order.id}',
            style: LavkooType.words(
                18, FontWeight.w800, LavkooPalette.of(context).text)),
      );
}

/// Dimmed where the order may not be changed; pressed all the same, it says why.
class _EditButton extends StatelessWidget {
  const _EditButton({required this.lines, required this.size});

  final List<OrderDetailsModel> lines;
  final double size;

  static const Set<String> _open = <String>{'pending', 'confirmed'};

  @override
  Widget build(BuildContext context) {
    final String? refusal = _whyNot(context);

    return Center(
      child: Opacity(
        opacity: refusal == null ? 1 : .5,
        child: LavkooRoundButtonWidget(
          icon: Icons.edit_outlined,
          label: getTranslated('edit_the_order', context)!,
          size: size,
          onTap: () => refusal == null
              ? _ask(context)
              : showCustomSnackBarWidget(
                  getTranslated(refusal, context), context,
                  sanckBarType: SnackBarType.warning),
        ),
      ),
    );
  }

  String? _whyNot(BuildContext context) {
    final Order order = lines.first.order!;
    if (!order.isPaid && order.paymentMethod == 'offline_payment') {
      return 'please_confirm_offline_payment';
    }
    if (lines.length == 1 &&
        lines.first.productDetails?.productType == 'digital') {
      return 'order_containing_only_digital';
    }
    final bool mayEdit =
        context.read<SplashController>().configModel?.canVendorEditOrder == 1 &&
            _open.contains(order.orderStatus?.toLowerCase());
    return mayEdit ? null : 'vendors_are_not_allowed_to_edit';
  }

  void _ask(BuildContext context) => showLavkooSheet<void>(
      context,
      (BuildContext sheet) => LavkooSheetWidget(
            title: getTranslated('edit_this_order', context)!,
            actions: <Widget>[
              FilledButton(
                onPressed: () {
                  Navigator.pop(sheet);
                  Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                          builder: (_) =>
                              EditProductScreen(orderDetails: lines)));
                },
                child: Text(getTranslated('edit_the_order', context)!),
              ),
            ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                OrderInShortWidget(order: lines.first.order!),
                const SizedBox(height: 16),
                Text(
                    getTranslated(
                        'make_sure_you_have_saved_all_changes', context)!,
                    style: LavkooType.words(15, FontWeight.w500,
                            LavkooPalette.of(sheet).secondText)
                        .copyWith(height: 1.6)),
              ],
            ),
          ));
}

class _InvoiceButton extends StatelessWidget {
  const _InvoiceButton({required this.order, required this.size});

  final Order order;
  final double size;

  @override
  Widget build(BuildContext context) {
    final OrderDetailsController details =
        context.watch<OrderDetailsController>();

    return Center(
      child: details.isInvoiceLoading
          ? SizedBox.square(
              dimension: size,
              child: const Center(
                child: SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.2)),
              ),
            )
          : LavkooRoundButtonWidget(
              icon: Icons.receipt_long_outlined,
              label: getTranslated('invoice', context)!,
              size: size,
              onTap: () => details.getOrderInvoice('${order.id}', context),
            ),
    );
  }
}
