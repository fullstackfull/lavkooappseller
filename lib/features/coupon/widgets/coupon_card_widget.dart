import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_loader_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/screens/add_new_coupon_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

/// A coupon as it is handed out: what it takes off, the code to type, and until when.
class CouponCardWidget extends StatelessWidget {
  final Coupons? coupons;
  final int? index;

  /// Said beneath it, such as who pays for a coupon of the platform.
  final String? note;
  final VoidCallback? onTap;
  const CouponCardWidget({super.key, this.coupons, this.index, this.note, this.onTap});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Coupons coupon = coupons!;
    final bool adminCoupon = !coupon.mayBeChangedBy(Provider.of<ProfileController>(context, listen: false).userId);
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 12.5, height: 1.5, color: palette.mutedText);

    return LavkooCardWidget(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Worth(coupon: coupon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(coupon.title ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
              Text(getTranslated(coupon.couponType == 'free_delivery' ? 'free_delivery' : 'discount_on_purchase', context)!, style: quiet),
              Text(
                '${DateConverter.localDateToIsoStringDate(DateTime.parse(coupon.startDate!))} - ${DateConverter.localDateToIsoStringDate(DateTime.parse(coupon.expireDate!))}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: quiet,
              ),
              Text('${getTranslated('limit_for', context)} ${plainNumber(coupon.limit)} ${getTranslated('user', context)}', style: quiet),
            ]),
          ),
          if (coupon.mayChange != false) _menu(context, adminCoupon),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: CouponCodeWidget(code: coupon.code ?? ''))),
          if (coupon.mayChange != false)
            Consumer<CouponController>(
              builder: (context, couponProvider, _) => MergeSemantics(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(getTranslated(coupon.status == 1 ? 'active' : 'inactive', context)!, style: quiet),
                  const SizedBox(width: 6),
                  Semantics(
                    label: getTranslated('statuss', context),
                    child: Switch(
                      value: coupon.status == 1,
                      onChanged: (bool isActive) => adminCoupon
                          ? showCustomSnackBarWidget(getTranslated('coupon_tooltip', context), context, sanckBarType: SnackBarType.warning)
                          : couponProvider.updateCouponStatus(context, coupon.id, isActive ? 1 : 0, index),
                    ),
                  ),
                ]),
              ),
            ),
        ]),
        if (note != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(note!, style: quiet)),
      ]),
    );
  }

  Widget _menu(BuildContext context, bool adminCoupon) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PopupMenuButton<String>(
      tooltip: getTranslated('more_actions', context),
      icon: Icon(Icons.more_vert_rounded, color: palette.mutedText),
      onSelected: (String result) async {
        if (adminCoupon) {
          showCustomSnackBarWidget(getTranslated('coupon_tooltip', context), context, sanckBarType: SnackBarType.warning);
        } else if (result == 'delete') {
          showDialog<void>(
            context: context,
            builder: (BuildContext context) => ConfirmationDialogWidget(
              icon: Images.delete,
              description: getTranslated('are_you_sure_you_want', context),
              onYesPressed: () async {
                Navigator.pop(context);
                showDialog(context: Get.context!, builder: (ctx) => const CustomLoaderWidget());
                await Provider.of<CouponController>(Get.context!, listen: false).deleteCoupon(Get.context!, coupons!.id);
                Navigator.of(Get.context!).pop();
              },
            ),
          );
        } else {
          Navigator.push(context, MaterialPageRoute(builder: (_) => AddNewCouponScreen(coupons: coupons)));
        }
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        for (final (String action, IconData icon, String name, Color color) in [
          ('edit', Icons.edit_outlined, getTranslated('edit', context)!, palette.text),
          ('delete', Icons.delete_outline_rounded, getTranslated('delete', context)!, palette.error),
        ])
          PopupMenuItem<String>(
            value: action,
            child: Opacity(
              opacity: adminCoupon ? .5 : 1,
              child: Row(children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 12),
                Text(name, style: robotoMedium.copyWith(fontSize: 14, color: color)),
              ]),
            ),
          ),
      ],
    );
  }
}

class _Worth extends StatelessWidget {
  const _Worth({required this.coupon});

  final Coupons coupon;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      width: 78,
      height: 78,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: palette.surfaceAlt, borderRadius: BorderRadius.circular(LavkooShape.inner)),
      child: coupon.couponType == 'free_delivery'
          ? Icon(Icons.local_shipping_outlined, size: 32, color: palette.primary)
          : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              FittedBox(
                child: Text(
                  coupon.discountType == 'percentage' ? '${plainNumber(coupon.discount)}%' : PriceConverter.convertPrice(context, coupon.discount),
                  style: robotoBold.copyWith(fontSize: 21, height: 1.3, color: palette.primary),
                ),
              ),
              Text(getTranslated('off', context)!, style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
            ]),
    );
  }
}

/// The code of a coupon. Touching it copies it.
class CouponCodeWidget extends StatelessWidget {
  const CouponCodeWidget({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 14)),
      onPressed: () {
        Clipboard.setData(ClipboardData(text: code));
        showCustomSnackBarWidget(getTranslated('coupon_code_copied', context), context, isError: false);
      },
      icon: const Icon(Icons.copy_rounded, size: 17),
      label: Text(code, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: 14, color: palette.text)),
    );
  }
}
