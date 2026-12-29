import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_journey_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_spoken.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_facts.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/order_card_widget.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/reach_customer_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_sla_countdown_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/copy_number.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The head of an order: the number it is called by, who ordered and how to reach them, how far it has
/// come, how long the shop still has for it, what it comes to, and the code its courier asks for.
class OrderPaymentInfoWidget extends StatelessWidget {
  const OrderPaymentInfoWidget({super.key, required this.total});

  /// What the order comes to, as the bill further down the page adds it up.
  final double total;

  @override
  Widget build(BuildContext context) {
    final Order order =
        context.watch<OrderDetailsController>().orderDetails!.first.order!;

    return LavkooStageWidget(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      buttons: _waysToReach(context, order),
      child: _Said(order: order, total: total),
    );
  }

  List<Widget> _waysToReach(BuildContext context, Order order) => <Widget>[
        if (order.canBeReached && order.customerPhone.isNotEmpty)
          LavkooRoundButtonWidget(
            icon: Icons.call_outlined,
            label: getTranslated('call', context)!,
            size: LavkooShape.touch,
            onTap: () => openOutside(context, 'tel:${order.customerPhone}'),
          ),
        if (order.canBeReached && order.customerEmail.isNotEmpty)
          LavkooRoundButtonWidget(
            icon: Icons.mail_outline_rounded,
            label: getTranslated('email', context)!,
            size: LavkooShape.touch,
            onTap: () => openOutside(
                context,
                ReachCustomerSheetWidget.mailTo(order.customerEmail)
                    .toString()),
          ),
      ];
}

class _Said extends StatelessWidget {
  const _Said({required this.order, required this.total});

  final Order order;
  final double total;

  /// Nobody carries it yet, so it is the shop that has to think of the change.
  bool get _bringsChangeItself =>
      (order.bringCashAmount ?? 0) > 0 && order.deliveryMan == null;

  @override
  Widget build(BuildContext context) {
    final String code = order.verificationCode ?? '';
    final bool isAskedForACode = context
                .read<SplashController>()
                .configModel
                ?.orderVerification ==
            1 &&
        !order.isOfTheTill &&
        code.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Name(order: order),
        const SizedBox(height: 20),
        if (order.isOfTheTill)
          OrderTrailWidget(status: order.orderStatus)
        else
          LavkooJourneyWidget.ofOrder(context, order.orderStatus),
        const OrderSlaCountdownWidget(),
        const SizedBox(height: 18),
        _Worth(order: order, total: total),
        if (isAskedForACode) _Code(code: code),
        if (_bringsChangeItself) _Change(order: order),
      ],
    );
  }
}

class _Name extends StatelessWidget {
  const _Name({required this.order});

  final Order order;

  /// What the page shows by its shapes, for somebody who has it read out.
  String _spoken(BuildContext context) {
    final String kind = getTranslated(
        order.isOfTheTill ? 'pos_order_small' : 'regular', context)!;
    return lavkooSpoken(<String?>[
      '${getTranslated('order', context)} ${order.id ?? ''}',
      '${getTranslated('order_type', context)}: $kind',
      '${getTranslated('your_order_is', context)} ${getTranslated(order.orderStatus ?? '', context) ?? ''}',
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? customer = order.customerName(context);
    final String when = DayNames.dayAndHour(context, order.createdAt);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          container: true,
          excludeSemantics: true,
          label: _spoken(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(getTranslated('order', context)!,
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
              LavkooFigureText('${order.id ?? ''}',
                  size: 46, color: palette.text),
            ],
          ),
        ),
        const SizedBox(height: 4),
        if (customer != null)
          Semantics(
            label: getTranslated('customer_info', context),
            child: Wrap(
              spacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(customer,
                    style: LavkooType.title.copyWith(color: palette.text)),
                if (order.isGuest ?? false)
                  Text(getTranslated('guest_customer', context)!,
                      style: LavkooType.small.copyWith(color: palette.warning)),
              ],
            ),
          ),
        Text(when,
            semanticsLabel:
                '${getTranslated('order_date_details', context)}: $when',
            style: LavkooType.note.copyWith(color: palette.secondText)),
      ],
    );
  }
}

/// What the order comes to, and whether the shop has it.
class _Worth extends StatelessWidget {
  const _Worth({required this.order, required this.total});

  final Order order;
  final double total;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String way = order.paymentInWords(context);

    return LavkooFairLineWidget(
      words: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(getTranslated(order.isPaid ? 'paid' : 'unpaid', context)!,
              style: LavkooType.title.copyWith(
                  color: order.isPaid ? palette.success : palette.warning)),
          if (way.isNotEmpty)
            Text(way,
                style: LavkooType.note.copyWith(color: palette.secondText)),
        ],
      ),
      figure: Semantics(
        label: getTranslated('total_amount', context),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: LavkooFigureText(PriceConverter.convertPrice(context, total),
              size: 32, color: palette.text),
        ),
      ),
    );
  }
}

/// The code the customer tells the courier, one niche to each of its signs, so that it can be read out.
class _Code extends StatelessWidget {
  const _Code({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: true,
      label: '${getTranslated('order_verification_code', context)}: $code',
      hint: getTranslated('copy', context),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => copyNumber(context, code),
        child: Padding(
          padding: const EdgeInsets.only(top: 18),
          child: LavkooFairLineWidget(
          words: Text(getTranslated('order_verification_code', context)!,
              style: LavkooType.note.copyWith(color: palette.secondText)),
          figure: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              textDirection: TextDirection.ltr,
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: <Widget>[
                for (final String sign in code.characters)
                  Container(
                    width: 32,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.fill,
                      border: Border.all(color: palette.strongBorder),
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                          bottom: Radius.circular(9)),
                    ),
                    child: LavkooFigureText(sign, size: 19, weight: 450),
                  ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _Change extends StatelessWidget {
  const _Change({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String currency = order.bringChangeAmountCurrency ?? '';

    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(getTranslated('change_request', context)!,
              style: LavkooType.label.copyWith(color: palette.warning)),
          Text.rich(
            TextSpan(children: <TextSpan>[
              TextSpan(text: getTranslated('please_bring', context)),
              TextSpan(
                  text:
                      ' ${PriceConverter.amountOfCurrency(context, order.bringCashAmount ?? 0, currency)} $currency ',
                  style: LavkooType.label.copyWith(color: palette.text)),
              TextSpan(
                  text: getTranslated(
                      'in_change_when_making_the_delivery', context)),
            ]),
            style: LavkooType.note.copyWith(color: palette.secondText),
          ),
        ],
      ),
    );
  }
}
