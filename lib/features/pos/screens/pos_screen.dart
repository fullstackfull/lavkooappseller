import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/coupon_discount_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/customer_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/place_order_body.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_customer_id.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_order_answer.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/temporary_cart_for_customer_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/till_sum.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/invoice_screen.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/bill_customer_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/bill_foot_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/bill_paper_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/offline_sales_banner.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/paid_amount_field_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/pos_appbar_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/put_on_the_bill.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The bill of the sale in hand: a strip of paper with the customer, the goods and the sums, standing in the till that
/// takes the money for it.
class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => PosScreenState();
}

class PosScreenState extends State<PosScreen> {
  CartController get _till =>
      Provider.of<CartController>(context, listen: false);

  @override
  void initState() {
    super.initState();
    if (_till.currentCartModel == null) _till.initTempCartData(isUpdate: false);
  }

  void _serveTheNext() =>
      Provider.of<CustomerController>(context, listen: false).serveAWalkIn();

  void _putAside() {
    _till.addToHoldUserList();
    _serveTheNext();
  }

  void _empty() {
    _till
      ..clearCardForCancel()
      ..resetUserCard()
      ..removeModifiedTax();
    _serveTheNext();
  }

  /// Once the sale is made there is nothing left on this page: it gives way to the receipt, or to the goods for the next one.
  Future<void> _takeThePayment(TillSum sum) async {
    final NavigatorState pages = Navigator.of(context);
    final int? receipt = await showLavkooSheet<int>(
      context,
      (BuildContext sheet) => _PayingSheet(
        sum: sum,
        due: PriceConverter.convertPriceWithoutSymbol(context, sum.total),
      ),
    );
    if (!mounted || _till.lines.isNotEmpty) return;

    receipt == null
        ? await pages.maybePop()
        : await pages.pushReplacement(MaterialPageRoute<void>(
            builder: (_) => InVoiceScreen(orderId: receipt)));
  }

  @override
  Widget build(BuildContext context) {
    final CartController till = context.watch<CartController>();
    final CustomerController customerController =
        context.watch<CustomerController>();
    final bool hasDigitalProduct = till.lines
        .any((CartModel line) => line.product?.isDigital ?? false);
    final bool isNameless = hasDigitalProduct && PosCustomerId.isWalkIn(customerController.customerId);
    final TillSum sum = TillSum.of(context, till);

    return Scaffold(
      appBar: const PosAppbarWidget(),
      body: Column(children: <Widget>[
        Expanded(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints room) =>
                SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
              child: Column(children: <Widget>[
                const OfflineSalesBanner(),
                BillPaperWidget(
                    minHeight: room.maxHeight - 4, onEmptied: _empty),
              ]),
            ),
          ),
        ),
        if (till.lines.isNotEmpty)
          BillFootWidget(
            sum: PriceConverter.convertPrice(context, sum.total),
            isAwaited: till.isTaxAwaited,
            missing: isNameless
                ? (
                    why:
                        getTranslated('orders_with_digital_products', context)!,
                    action: getTranslated('choose_a_customer', context)!,
                  )
                : null,
            onHold: _putAside,
            onPay: () => isNameless
                ? BillCustomerWidget.choose(context)
                : _takeThePayment(sum),
          ),
      ]),
    );
  }
}

/// Takes the money: how it is paid, what is given and what goes back, and what came of the sale.
class _PayingSheet extends StatefulWidget {
  const _PayingSheet({required this.sum, required this.due});

  final TillSum sum;

  /// The total as the digits of a field.
  final String due;

  @override
  State<_PayingSheet> createState() => _PayingSheetState();
}

class _PayingSheetState extends State<_PayingSheet> {
  static const int _byCash = 0;
  static const int _fromTheWallet = 2;

  late final TextEditingController _paidAmountController =
      TextEditingController(text: widget.due);
  final FocusNode _paidAmountNode = FocusNode();
  int? _orderId;
  bool _isKeptHere = false;

  late final double _balance =
      Provider.of<CartController>(context, listen: false)
              .currentCartModel
              ?.customerBalance ??
          0;

  @override
  void initState() {
    super.initState();
    Provider.of<CartController>(context, listen: false)
        .setPaidAmountles(false, isUpdate: false);
  }

  @override
  void dispose() {
    _paidAmountController.dispose();
    _paidAmountNode.dispose();
    super.dispose();
  }

  double get _paid => double.tryParse(_paidAmountController.text) ?? 0;

  /// In the money on the screen: below nothing while something is still to be paid.
  double get _change => _paid - double.parse(widget.due);

  void _payBy(CartController cartController, int way) {
    LavkooHaptics.selection();
    FocusScope.of(context).unfocus();
    _paidAmountController.text = widget.due;
    cartController
      ..setPaidAmountles(false, isUpdate: false)
      ..setPaymentTypeIndex(way, true);
  }

  /// Why the sale cannot be made yet, for a customer whose money does not do.
  String? _lack(CartController cartController) {
    if (cartController.paymentTypeIndex == _fromTheWallet &&
        _balance < widget.sum.total) {
      return 'your_wallet_balance_is_less_then_order_amount';
    }
    if (_paid == 0) return 'paid_amount_cannot_zero';

    return cartController.isPaidAmountLess
        ? 'paid_amount_cannot_less_then_order_amount'
        : null;
  }

  Future<String?> _sell() async {
    final CartController cartController =
        Provider.of<CartController>(context, listen: false);
    final CustomerController customers =
        Provider.of<CustomerController>(context, listen: false);
    final ApiResponse value = await cartController.placeOrder(
        context,
        onPlaceOrder(
            paidAmount: _paidAmountController.text,
            amountDue: widget.sum.total),
        isToldByItsSheet: true);

    // A refusal comes with a 200 too, and the bill of a refused sale keeps its priced lines: it is sent again with them.
    final bool isPlaced = PosOrderAnswer.isPlacedAnswer(statusCode: value.response?.statusCode, data: value.response?.data);
    final bool isKept = value.response == null && cartController.lines.isEmpty;
    if (!isPlaced && !isKept) return _whyNot(value);

    cartController.removeModifiedTax();
    customers.serveAWalkIn();
    if (mounted) {
      setState(() {
        _orderId = isPlaced ? value.response!.data['order_id'] : null;
        _isKeptHere = isKept;
      });
    }

    return null;
  }

  String _whyNot(ApiResponse answer) => answer.response?.statusCode == 200
      ? PosOrderAnswer.refusalMessage(answer.response?.data) ??
          getTranslated('something_went_wrong', context)!
      : ApiChecker.reasonOf(answer);

  @override
  Widget build(BuildContext context) {
    final CartController cartController = context.watch<CartController>();
    final String? lack = _lack(cartController);

    return LavkooDeedSheetWidget(
      title: getTranslated('payment', context)!,
      about: (BuildContext context, bool isDone) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (!isDone) ...<Widget>[
            _WaysToPay(
              chosen: cartController.paymentTypeIndex,
              isWalletOffered: _isWalletOffered(context),
              onChosen: (int way) => _payBy(cartController, way),
            ),
            const SizedBox(height: 12),
          ],
          LavkooStageWidget(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            litBy: isDone,
            child: LavkooGrowWidget(
              child: Builder(
                builder: (BuildContext context) => isDone
                    ? _handBack(context)
                    : _reckoning(context, cartController),
              ),
            ),
          ),
          if (isDone) const SizedBox(height: 18),
        ],
      ),
      filled: (cartController.paymentTypeIndex, _paidAmountController.text),
      isReady: lack == null,
      action: getTranslated('place_order', context)!,
      onDeed: _sell,
      done: getTranslated(
          _isKeptHere ? 'sale_saved_offline' : 'order_placed_successfully',
          context)!,
      refused: getTranslated('sale_was_refused', context)!,
      strip: _isKeptHere ? LavkooStrip.sandTurn : LavkooStrip.ringsLink,
      onward: (BuildContext context) => <Widget>[
        if (_orderId != null)
          OutlinedButton(
              onPressed: () => Navigator.pop(context, _orderId),
              child: Text(getTranslated('invoice', context)!)),
        FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(getTranslated('next_sale', context)!)),
      ],
      child: LavkooGrowWidget(
        child: lack == null || cartController.isPaidAmountLess && _paid > 0
            ? const SizedBox(width: double.infinity)
            : Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(getTranslated(lack, context)!,
                    style: LavkooType.note.copyWith(
                        height: 1.5, color: LavkooPalette.of(context).warning)),
              ),
      ),
    );
  }

  bool _isWalletOffered(BuildContext context) =>
      (Provider.of<SplashController>(context, listen: false)
              .configModel
              ?.walletStatus ??
          false) &&
      !PosCustomerId.isWalkIn(
          Provider.of<CustomerController>(context, listen: false).customerId);

  Widget _reckoning(BuildContext context, CartController cartController) {
    final LavkooPalette night = LavkooPalette.of(context);
    final int way = cartController.paymentTypeIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Line(
          words: getTranslated('total', context)!,
          figure: _figure(
              PriceConverter.convertPrice(context, widget.sum.total),
              night.text),
        ),
        const LavkooDottedLineWidget(height: 17),
        _Line(
          words: getTranslated('paid_amount', context)!,
          figure: PaidAmountFieldWidget(
            controller: _paidAmountController,
            focusNode: _paidAmountNode,
            isEnabled: cartController.paymentTypeIndex == 0,
            isPaidAmountLess: cartController.isPaidAmountLess,
            onChanged: (_) => cartController.setPaidAmountles(_change < 0),
          ),
        ),
        const LavkooDottedLineWidget(height: 17),
        if (way == _byCash)
          _whatGoesBack(context, night)
        else if (way == _fromTheWallet)
          _Line(
            words: getTranslated(
                _balance < widget.sum.total
                    ? 'insufficient_balance'
                    : 'balance_of_the_wallet',
                context)!,
            colour: _balance < widget.sum.total ? night.warning : null,
            figure: _figure(PriceConverter.convertPrice(context, _balance),
                _balance < widget.sum.total ? night.warning : night.text),
          )
        else
          Text(getTranslated('card_is_charged_on_its_machine', context)!,
              style: LavkooType.note
                  .copyWith(height: 1.55, color: night.secondText)),
      ],
    );
  }

  Widget _whatGoesBack(BuildContext context, LavkooPalette night) {
    final bool isShort = _change < 0;
    final String left =
        PriceConverter.getUnitCurrency(context, _change.abs());

    return _Line(
      words: getTranslated(isShort ? 'still_to_pay' : 'change_amount', context)!,
      colour: isShort ? night.warning : null,
      figure: _figure(left, isShort ? night.warning : night.accentBright,
          spoken: isShort
              ? '${getTranslated('paid_amount_cannot_less_then_order_amount', context)}, ${getTranslated('still_to_pay', context)}: $left'
              : null),
    );
  }

  /// The last thing the cashier does for this customer, large enough to be read while the drawer is open.
  Widget _handBack(BuildContext context) {
    final LavkooPalette night = LavkooPalette.of(context);
    final String total = PriceConverter.convertPrice(context, widget.sum.total);
    final bool isSomethingLeft = _change > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
            getTranslated(
                isSomethingLeft ? 'give_back_to_the_customer' : 'paid_in_full',
                context)!,
            style: LavkooType.label.copyWith(color: night.secondText)),
        LavkooCountWidget(
            isSomethingLeft
                ? PriceConverter.getUnitCurrency(context, _change)
                : total,
            size: 56,
            color: night.text,
            markColor: night.accentBright),
        if (isSomethingLeft) ...<Widget>[
          const LavkooDottedLineWidget(height: 17),
          LavkooFactWidget(name: getTranslated('total', context)!, value: total),
          LavkooFactWidget(
              name: getTranslated('paid_amount', context)!,
              value: PriceConverter.getUnitCurrency(context, _paid)),
        ],
      ],
    );
  }

  Widget _figure(String amount, Color colour, {String? spoken}) =>
      LavkooCountWidget(amount,
          size: 36,
          rollsIn: false,
          align: AlignmentDirectional.centerEnd,
          semanticsLabel: spoken,
          color: colour);
}

/// One line of the reckoning: the figures stand under each other, as on paper.
class _Line extends StatelessWidget {
  const _Line({required this.words, required this.figure, this.colour});

  final String words;
  final Widget figure;
  final Color? colour;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: LavkooShape.touch),
        child: Row(spacing: 12, children: <Widget>[
          Expanded(
            flex: 2,
            child: Text(words,
                style: LavkooType.label.copyWith(
                    height: 1.35,
                    color: colour ?? LavkooPalette.of(context).secondText)),
          ),
          Expanded(flex: 3, child: figure),
        ]),
      );
}

/// Cash, card, and for a customer who has one, the wallet.
class _WaysToPay extends StatelessWidget {
  const _WaysToPay({
    required this.chosen,
    required this.isWalletOffered,
    required this.onChosen,
  });

  final int chosen;
  final bool isWalletOffered;
  final ValueChanged<int> onChosen;

  static const List<(String, IconData)> _ways = <(String, IconData)>[
    ('cash', Icons.payments_outlined),
    ('card', Icons.credit_card_rounded),
    ('wallet', Icons.account_balance_wallet_outlined),
  ];

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
            child: Text(getTranslated('paid_by', context)!,
                style: LavkooType.label
                    .copyWith(color: LavkooPalette.of(context).text)),
          ),
          Row(spacing: 10, children: <Widget>[
            for (final (int index, (String, IconData) way)
                in _ways.take(isWalletOffered ? 3 : 2).indexed)
              Expanded(child: _tile(context, index, way)),
          ]),
        ],
      );

  Widget _tile(BuildContext context, int index, (String, IconData) way) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isChosen = index == chosen;
    final Color colour = isChosen ? palette.accent : palette.mutedText;

    return Semantics(
      button: true,
      selected: isChosen,
      child: LavkooPaneWidget(
        corner: LavkooShape.inner,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        colour: isChosen
            ? Color.alphaBlend(
                palette.accent.withValues(alpha: .14), palette.surface)
            : palette.fill,
        edge: isChosen ? palette.accent : palette.border,
        onTap: () => onChosen(index),
        child: Column(children: <Widget>[
          Icon(way.$2, size: 24, color: colour),
          const SizedBox(height: 5),
          Text(getTranslated(way.$1, context)!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LavkooType.label.copyWith(
                  color: isChosen ? palette.text : palette.secondText)),
        ]),
      ),
    );
  }
}

/// The sale in hand, as the server is asked for its tax and as it is made.
///
/// What is sold are its priced lines: those the server answered for this very bill, and the lines of the bill itself
/// where it has not answered for them. The server takes every price from the shelf in both cases.
PlaceOrderBody onPlaceOrder({String? paidAmount, double? amountDue}) {
  final CartController cartController = Provider.of<CartController>(Get.context!,listen: false);
  final CustomerController customerController = Provider.of<CustomerController>(Get.context!,listen: false);
  final CouponDiscountController couponDiscountController = Provider.of<CouponDiscountController>(Get.context!,listen: false);
  final TemporaryCartListModel? basket = cartController.currentCartModel;

  return PlaceOrderBody(
    cart: cartController.lines.map(_asked).toList(),
    couponDiscountAmount: basket?.couponAmount,
    couponCode: basket?.couponCode,
    couponAmount: basket?.couponAmount,
    orderAmount: double.tryParse(PriceConverter.convertPriceWithoutSymbol(Get.context!, cartController.amount)),
    userId:  PosCustomerId.forServer(customerController.customerId),
    extraDiscountType: basket?.extraDiscountType ?? couponDiscountController.selectedDiscountType,
    paymentMethod: cartController.paymentTypeIndex == 0 ? 'cash' : cartController.paymentTypeIndex == 1 ? 'card' : 'wallet',
    extraDiscount: basket?.extraDiscount ?? 0,
    totalTaxAmount: cartController.modifiedCart?.totalTaxAmount ?? 0,
    paidAmount: paidAmount != null ? double.tryParse(paidAmount) : null,
    amountDue: amountDue,
    modifiedCart: cartController.modifiedCart?.modifiedCart ?? cartController.lines.map(_sold).toList(),
  );
}

Cart _asked(CartModel line) => Cart(
      '${line.product!.id}',
      line.price.toString(),
      line.takenOffOne,
      line.quantity,
      line.variant,
      line.varientKey,
      line.digitalVariationPrice,
      <Variation>[if (line.variation != null) line.variation!],
    );

ModifiedCart _sold(CartModel line) => ModifiedCart(
      id: line.product!.id,
      price: line.unitPrice,
      discountedPrice: line.unitPrice - line.takenOffOne,
      discount: line.takenOffOne,
      discountType: line.product!.discountType,
      quantity: line.quantity,
      variant: line.variant,
      variantKey: line.varientKey,
      digitalVariationPrice: line.digitalVariationPrice,
      variation: <Variation>[if (line.variation != null) line.variation!],
    );
