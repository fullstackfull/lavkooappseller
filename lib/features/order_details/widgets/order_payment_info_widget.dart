import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The order at a glance: what it comes to, where it stands on its way, when it was made, of which kind
/// it is and the code its courier asks for.
class OrderPaymentInfoWidget extends StatelessWidget {
  const OrderPaymentInfoWidget({super.key, required this.total});

  /// What the order comes to, as the bill further down the page adds it up.
  final double total;

  static const List<String> _way = <String>[
    'pending',
    'confirmed',
    'processing',
    'out_for_delivery',
    'delivered',
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderDetailsController>(
      builder: (BuildContext context, OrderDetailsController controller, _) {
        final Order order = controller.orderDetails!.first.order!;
        final bool isPos = order.orderType == 'POS';
        final bool hasCode =
            Provider.of<SplashController>(context, listen: false)
                        .configModel
                        ?.orderVerification ==
                    1 &&
                !isPos;
        final double change = order.bringCashAmount ?? 0;
        final String changeCurrency = order.bringChangeAmountCurrency ?? '';

        return LavkooNightPanelWidget(
          margin: EdgeInsets.zero,
          child: Builder(builder: (BuildContext context) {
            final LavkooPalette palette = LavkooPalette.of(context);

            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(children: <Widget>[
                    Expanded(
                      child: Text(getTranslated('total_amount', context) ?? '',
                          style: robotoRegular.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              color: palette.mutedText)),
                    ),
                    LavkooPillWidget(
                      text: getTranslated(
                              isPos ? 'pos_order_small' : 'regular', context) ??
                          '',
 about: getTranslated('order_type', context),
                      color: palette.text,
                    ),
                  ]),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(PriceConverter.convertPrice(context, total),
                        style: robotoBold.copyWith(
                            fontSize: 34, height: 1.3, color: palette.text)),
                  ),
                  const SizedBox(height: 14),
                  if (_way.contains(order.orderStatus) && !isPos) ...<Widget>[
                    ExcludeSemantics(child: _steps(palette, order)),
                    const SizedBox(height: 10),
                  ],
                  Row(children: <Widget>[
                    Expanded(
                      child: Text(
                          getTranslated('${order.orderStatus}', context) ?? '',
 semanticsLabel: '${getTranslated('your_order_is', context)} ${getTranslated('${order.orderStatus}', context)}',
                          style: robotoBold.copyWith(
                              fontSize: 16, color: palette.text)),
                    ),
                    Text(
                        DateConverter.localDateToIsoStringAMPMOrder(
                            DateTime.parse(order.createdAt!)),
 semanticsLabel: '${getTranslated('order_date_details', context)}: ${DateConverter.localDateToIsoStringAMPMOrder(DateTime.parse(order.createdAt!))}',
                        style: robotoRegular.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: palette.mutedText)),
                  ]),
                  if (hasCode) ...<Widget>[
                    Divider(height: 28, color: palette.border),
                    Row(children: <Widget>[
                      Expanded(
                        child: Text(
                            getTranslated('order_verification_code', context) ??
                                '',
                            style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeDefault,
                                color: palette.mutedText)),
                      ),
                      SelectableText(order.verificationCode ?? '',
                          style: robotoBold.copyWith(
                              fontSize: 18,
                              letterSpacing: 3,
                              color: palette.text)),
                    ]),
                  ],
                  if (change > 0) ...<Widget>[
                    Divider(height: 28, color: palette.border),
                    Text(getTranslated('change_request', context) ?? '',
                        style: robotoMedium.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: palette.text)),
                    const SizedBox(height: 4),
                    Text.rich(TextSpan(
                        style: robotoRegular.copyWith(
                            fontSize: Dimensions.fontSizeDefault,
                            color: palette.mutedText),
                        children: <TextSpan>[
                          TextSpan(
                              text: getTranslated('please_bring', context)),
                          TextSpan(
                              text:
                                  ' ${PriceConverter.amountOfCurrency(context, change, changeCurrency)} $changeCurrency ',
                              style: robotoBold.copyWith(color: palette.text)),
                          TextSpan(
                              text: getTranslated(
                                  'in_change_when_making_the_delivery',
                                  context)),
                        ])),
                  ],
                ]);
          }),
        );
      },
    );
  }

  Widget _steps(LavkooPalette palette, Order order) {
    final int reached = _way.indexOf(order.orderStatus!);

    return Row(children: <Widget>[
      for (int step = 0; step < _way.length; step++) ...<Widget>[
        if (step > 0) const SizedBox(width: 6),
        Expanded(
          child: Container(
            height: 5,
            decoration: BoxDecoration(
              color: step <= reached
                  ? palette.accent
                  : palette.text.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ],
    ]);
  }
}
