import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ticket_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/coupon_discount_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/on_the_bill_already_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The ticket on which the code of a coupon is written. The server says what it takes off; the bill then shows it.
class CouponDialogWidget extends StatelessWidget {
  const CouponDialogWidget({
    super.key,
    required this.extraDiscountAmount,
    required this.productDiscountAmount,
    this.given,
  });

  final double extraDiscountAmount;
  final double productDiscountAmount;

  /// What the coupon on the bill takes off already.
  final String? given;

  Future<String?> _apply(BuildContext context) async {
    final CouponDiscountController coupons =
        Provider.of<CouponDiscountController>(context, listen: false);
    final String? why = await coupons.getCouponDiscount(
        context,
        coupons.couponController.text.trim(),
        Provider.of<CustomerController>(context, listen: false).customerId,
        Provider.of<CartController>(context, listen: false).amount -
            productDiscountAmount,
        extraDiscountAmount);
    // What else it changed on the bill is said before the sheet goes.
    if (why == null && !coupons.isDiscountTakenBack && context.mounted) {
      Navigator.pop(context);
    }

    return why;
  }

  @override
  Widget build(BuildContext context) {
    final CartController till =
        Provider.of<CartController>(context, listen: false);
    final TextEditingController code =
        context.read<CouponDiscountController>().couponController;

    return ListenableBuilder(
      listenable: code,
      builder: (BuildContext context, _) => LavkooDeedSheetWidget(
        title: getTranslated('coupon', context)!,
        action: getTranslated('apply', context)!,
        done: getTranslated('coupon_took_the_discount_back', context)!,
        refused: getTranslated('coupon_cannot_be_used', context)!,
        filled: code.text,
        isReady: code.text.trim().isNotEmpty,
        onDeed: () => _apply(context),
        about: given == null
            ? null
            : (BuildContext context, _) => OnTheBillAlreadyWidget(
                  icon: Icons.sell_outlined,
                  name: till.currentCartModel?.couponCode,
                  takesOff: given!,
                  onTakeOff: () => till
                    ..setCouponCodeAndAmount(0, null)
                    ..getTaxAmount(),
                ),
        child: _Ticket(code: code),
      ),
    );
  }
}

class _Ticket extends StatelessWidget {
  const _Ticket({required this.code});

  final TextEditingController code;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooTicketWidget(
      stub: 76,
      worth: Icon(Icons.sell_outlined, size: 32, color: palette.accent),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(getTranslated('coupon_code', context)!,
              style: LavkooType.small.copyWith(color: palette.secondText)),
          TextField(
            controller: code,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            style: LavkooType.figure(26, color: palette.text),
            cursorColor: palette.accent,
            decoration: InputDecoration(
              filled: false,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              hintText: getTranslated('coupon_code_hint', context),
              hintStyle: LavkooType.note.copyWith(color: palette.mutedText),
              border: InputBorder.none,
              enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: palette.strongBorder)),
              focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(width: 1.6, color: palette.accent)),
            ),
          ),
        ],
      ),
    );
  }
}
