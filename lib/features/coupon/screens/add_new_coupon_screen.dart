import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_leaves_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_two_in_a_row_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/coupon/controllers/coupon_controller.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_card_widget.dart';
import 'package:syriacosmeticsmanger/features/coupon/widgets/coupon_gift_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/customer_search_screen.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Writing a coupon: the ticket stands above and fills while its words and figures are typed. What is
/// missing is said beside its field, and the first of them is brought before the eye.
class AddNewCouponScreen extends StatefulWidget {
  final Coupons? coupons;

  const AddNewCouponScreen({super.key, this.coupons});

  @override
  State<AddNewCouponScreen> createState() => _AddNewCouponScreenState();
}

/// The parts of the form that can be wrong, in the order in which they stand.
enum _Part { discount, most, title, code, least, limit, from, to }

class _AddNewCouponScreenState extends State<AddNewCouponScreen> {
  final TextEditingController couponTitleController = TextEditingController();
  final TextEditingController limitController = TextEditingController();
  final TextEditingController couponCodeController = TextEditingController();
  final TextEditingController discountAmountController = TextEditingController();
  final TextEditingController minimumPurchaseController = TextEditingController();
  final TextEditingController maximumDiscountController = TextEditingController();

  late final List<TextEditingController> _typed = <TextEditingController>[
    couponTitleController,
    limitController,
    couponCodeController,
    discountAmountController,
    minimumPurchaseController,
    maximumDiscountController,
  ];

  final Map<_Part, GlobalKey> _places = <_Part, GlobalKey>{for (final _Part part in _Part.values) part: GlobalKey()};

  /// Set once somebody tried to send it: from then on a fault is said and unsaid as he types.
  bool _isChecked = false;

  bool get _isOld => widget.coupons != null;

  @override
  void initState() {
    super.initState();
    final CouponController controller = Provider.of<CouponController>(context, listen: false);
    controller.clearCouponData();
    controller.setCustomerInfo(0, CouponController.everyCustomer, false);
    if (_isOld) {
      _fill(widget.coupons!);
      controller.openForm(widget.coupons!);
    }
    controller.getCouponCustomerList(context, '');
  }

  void _fill(Coupons coupon) {
    couponTitleController.text = coupon.title!;
    couponCodeController.text = coupon.code!;
    discountAmountController.text =
        coupon.discountType == 'amount' ? PriceConverter.convertPriceWithoutSymbol(Get.context!, coupon.discount) : plainNumber(coupon.discount);
    minimumPurchaseController.text = PriceConverter.convertPriceWithoutSymbol(Get.context!, coupon.minPurchase);
    limitController.text = plainNumber(coupon.limit);
    maximumDiscountController.text = PriceConverter.convertPriceWithoutSymbol(Get.context!, coupon.maxDiscount);
  }

  @override
  void dispose() {
    for (final TextEditingController field in _typed) {
      field.dispose();
    }
    super.dispose();
  }

  void _generateCode() {
    const String letters = 'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
    final Random random = Random();
    couponCodeController.text = String.fromCharCodes(Iterable<int>.generate(10, (_) => letters.codeUnitAt(random.nextInt(letters.length))));
  }

  /// What is missing or cannot be, by the part it belongs to.
  Map<_Part, String> _faults(CouponController coupon) {
    final bool isDiscount = coupon.selectedCouponType != 'free_delivery';
    final bool isPercent = coupon.discountTypeName == 'percentage';
    final double? discount = double.tryParse(discountAmountController.text.trim());
    final double? least = double.tryParse(minimumPurchaseController.text.trim());
    final DateTime? from = coupon.startDate;
    final DateTime? to = coupon.endDate;

    return <_Part, String>{
      if (isDiscount && discount == null)
        _Part.discount: 'amount_is_required'
      else if (isDiscount && isPercent && discount! > 100)
        _Part.discount: 'discount_amount_should_be_less_then'
      else if (isDiscount && !isPercent && least != null && discount! > least)
        _Part.discount: 'minimum_purchase_amount_should_be_greater_than_the_discount_amount',
      if (isDiscount && isPercent && double.tryParse(maximumDiscountController.text.trim()) == null) _Part.most: 'max_discount_is_required',
      if (couponTitleController.text.trim().isEmpty) _Part.title: 'coupon_title_is_required',
      if (couponCodeController.text.trim().isEmpty) _Part.code: 'coupon_code_is_required',
      if (least == null) _Part.least: 'minimum_purchase_is_required',
      if (double.tryParse(limitController.text.trim()) == null) _Part.limit: 'limit_is_required',
      if (from == null && !_isOld) _Part.from: 'start_date_is_required',
      if (to == null && !_isOld)
        _Part.to: 'end_date_is_required'
      else if (from != null && to != null && to.isBefore(from))
        _Part.to: 'end_date_should_not_before_start_date',
    };
  }

  void _submit(CouponController coupon) {
    final Map<_Part, String> faults = _faults(coupon);
    if (faults.isEmpty) {
      coupon.addNewCoupon(context, _written(coupon), _isOld);
      return;
    }

    setState(() => _isChecked = true);
    final BuildContext? first = _places[_Part.values.firstWhere(faults.containsKey)]!.currentContext;
    if (first != null) Scrollable.ensureVisible(first, alignment: .2, duration: LavkooMotion.of(context).duration);
  }

  Coupons _written(CouponController coupon) => Coupons(
        id: widget.coupons?.id,
        title: couponTitleController.text.trim(),
        couponType: coupon.selectedCouponType,
        customerId: coupon.selectedCustomerIdForCoupon,
        code: couponCodeController.text.trim(),
        limit: double.parse(limitController.text.trim()),
        discountType: coupon.discountTypeName,
        discount: coupon.selectedCouponType == 'discount_on_purchase' ? double.parse(discountAmountController.text.trim()) : 0,
        minPurchase: double.parse(minimumPurchaseController.text.trim()),
        maxDiscount: double.tryParse(maximumDiscountController.text.trim()) ?? 0,
        startDate: coupon.dateFormat.format(coupon.startDate ?? DateTime.now()),
        expireDate: coupon.dateFormat.format(coupon.endDate ?? DateTime.now()),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('coupon_setup', context)),
      body: Consumer<CouponController>(
        builder: (BuildContext context, CouponController coupon, _) => ListenableBuilder(
          listenable: Listenable.merge(_typed),
          builder: (BuildContext context, _) => _form(context, coupon, _isChecked ? _faults(coupon) : const <_Part, String>{}),
        ),
      ),
      bottomNavigationBar: Consumer<CouponController>(
        builder: (BuildContext context, CouponController coupon, _) => LavkooBottomBarWidget(children: <Widget>[
          LavkooBusyButtonWidget(
            text: getTranslated(_isOld ? 'update' : 'submit', context)!,
            isBusy: coupon.isAdd,
            onPressed: () => _submit(coupon),
          ),
        ]),
      ),
    );
  }

  Widget _form(BuildContext context, CouponController coupon, Map<_Part, String> faults) {
    String? faultOf(_Part part) => faults[part] == null ? null : getTranslated(faults[part], context);
    final bool isPercentOff = coupon.selectedCouponType == 'discount_on_purchase' && coupon.discountTypeName == 'percentage';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        CouponCardWidget(
          isDraft: true,
          typed: discountAmountController.text.isEmpty ? '0' : discountAmountController.text,
          coupon: Coupons(
            title: couponTitleController.text,
            couponType: coupon.selectedCouponType,
            discountType: coupon.discountTypeName,
            startDate: coupon.startDate?.toIso8601String(),
            expireDate: coupon.endDate?.toIso8601String(),
          ),
        ),
        _title(context, 'what_the_coupon_gives'),
        KeyedSubtree(key: _places[_Part.discount], child: CouponGiftWidget(amount: discountAmountController, fault: faultOf(_Part.discount))),
        if (isPercentOff) ...<Widget>[
          const SizedBox(height: 18),
          _field(_Part.most, 'maximum_discount', maximumDiscountController, 'minimum_purchase_hint', faultOf, isFigure: true, isMoney: true),
        ],
        _title(context, 'its_name_and_code'),
        _field(_Part.title, 'coupon_title', couponTitleController, 'coupon_title_hint', faultOf),
        _field(_Part.code, 'coupon_code', couponCodeController, 'coupon_code_example', faultOf, isCode: true),
        _title(context, 'who_may_use_it'),
        _customer(context, coupon),
        const SizedBox(height: 16),
        LavkooTwoInARowWidget(children: <Widget>[
          _field(_Part.least, 'minimum_purchase', minimumPurchaseController, null, faultOf, isFigure: true, isMoney: true),
          _field(_Part.limit, 'limit_for_same_user', limitController, null, faultOf, isFigure: true, isCount: true),
        ]),
        _title(context, 'when_it_works'),
        KeyedSubtree(
          key: _places[_Part.from],
          child: LavkooLeavesWidget(
            key: _places[_Part.to],
            from: coupon.startDate,
            to: coupon.endDate,
            toName: getTranslated('expire_date', context),
            fromFault: faultOf(_Part.from),
            toFault: faultOf(_Part.to),
            onFrom: () => coupon.selectDate('start', context),
            onTo: () => coupon.selectDate('end', context),
          ),
        ),
      ]),
    );
  }

  /// For everybody, or for one customer by his face and name. Pressed, it leads to the customers.
  Widget _customer(BuildContext context, CouponController coupon) {
    final String customer = coupon.searchCustomerController.text;
    final bool isEveryone = customer == CouponController.everyCustomer;

    return LavkooRowsWidget(children: <Widget>[
      LavkooRowWidget(
        icon: Icons.groups_outlined,
        leading: isEveryone ? null : LavkooFaceWidget(name: customer, size: 40),
        title: isEveryone ? getTranslated('all_customer', context)! : customer,
        note: getTranslated('select_customer', context),
        onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const CustomerSearchScreen(isCoupon: true))),
      ),
    ]);
  }

  Widget _title(BuildContext context, String title) =>
      LavkooSectionTitleWidget(title: getTranslated(title, context)!, padding: const EdgeInsets.only(top: 26, bottom: 14));

  Widget _field(_Part part, String name, TextEditingController controller, String? hint, String? Function(_Part) faultOf,
      {bool isFigure = false, bool isMoney = false, bool isCount = false, bool isCode = false}) {
    return LavkooFieldWidget(
      key: _places[part],
      name: getTranslated(name, context)!,
      isRequired: true,
      margin: EdgeInsets.only(bottom: isFigure ? 0 : 16),
      child: TextField(
        controller: controller,
        textInputAction: isCount ? TextInputAction.done : TextInputAction.next,
        keyboardType: isCount
            ? TextInputType.number
            : isFigure
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
        inputFormatters: <TextInputFormatter>[
          if (isCount) FilteringTextInputFormatter.digitsOnly,
          if (isFigure && !isCount) FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
          if (isCode) FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
        ],
        decoration: InputDecoration(
          hintText: hint == null ? null : getTranslated(hint, context),
          // The currency stands in the field before anything is typed.
          floatingLabelBehavior: FloatingLabelBehavior.always,
          errorText: faultOf(part),
          errorMaxLines: 3,
          suffixText: isMoney ? PriceConverter.currencyMark(context) : null,
          suffixIcon: isCode
              ? IconButton(tooltip: getTranslated('generate_code', context), onPressed: _generateCode, icon: const Icon(Icons.casino_outlined))
              : null,
        ),
      ),
    );
  }
}
