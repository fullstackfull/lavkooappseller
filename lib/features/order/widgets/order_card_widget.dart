import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_stack_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_row_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_facts.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/enums/order_step_enum.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/order_step_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/reach_customer_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One order of the list. What still has a way before it is a lit pane with its goods and its next step;
/// what has arrived or left the road is one quiet line.
class OrderCardWidget extends StatelessWidget {
  const OrderCardWidget({super.key, required this.order});

  final Order order;

  /// Under this name the list keeps which of the two ways were already swiped.
  static const String list = 'orders';

  @override
  Widget build(BuildContext context) {
    final OrderStep? step = OrderStep.after(order);
    final double corner = order.isUnderWay ? LavkooShape.card : 20;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, order.isUnderWay ? 12 : 6),
      child: LavkooSwipeRowWidget(
        list: list,
        corner: corner,
        towardsEnd: step == null
            ? null
            : LavkooSwipeAct(
                icon: step.icon,
                label: getTranslated(step.action, context)!,
                onDone: () => OrderStepSheetWidget.show(context,
                    order: order, step: step),
              ),
        towardsStart: !order.canBeReached
            ? null
            : LavkooSwipeAct(
                icon: Icons.call_outlined,
                label: getTranslated('reach_the_customer', context)!,
                isForward: false,
                onDone: () => ReachCustomerSheetWidget.show(context, order),
              ),
        child: AmountsInWidget(
          currencyCode: order.currencyCode,
          child: LavkooPaperWidget(
            corner: corner,
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (_) => OrderDetailsScreen(orderId: order.id))),
            child: order.isUnderWay
                ? _UnderWay(order: order, step: step)
                : _Settled(order: order),
          ),
        ),
      ),
    );
  }
}

String _numberOf(BuildContext context, Order order) =>
    '${getTranslated('order', context)} ${order.id}';

class _UnderWay extends StatelessWidget {
  const _UnderWay({required this.order, required this.step});

  final Order order;
  final OrderStep? step;

  @override
  Widget build(BuildContext context) {
    final TextStyle quiet = LavkooType.small.copyWith(
        fontWeight: FontWeight.w500,
        color: LavkooPalette.of(context).mutedText);
    final bool isOutOfItsHands =
        step == null && OrderStep.isDeliveredByThePlatform(order);
    final bool hasMoreToSay = step != null || isOutOfItsHands;
    // Beside the name of the customer there is room for fewer of them.
    final Widget goods = LavkooPhotoStackWidget(
        urls: order.photos, shown: hasMoreToSay ? 3 : 2, size: 46);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          LavkooFairLineWidget(
            words: OrderTrailWidget(status: order.orderStatus),
            figure: Text(DayNames.ago(context, order.createdAt), style: quiet),
          ),
          const SizedBox(height: 11),
          if (hasMoreToSay) ...<Widget>[
            _WhoAndHowMuch(order: order),
            const SizedBox(height: 12),
            Row(children: <Widget>[
              goods,
              const SizedBox(width: 10),
              const Spacer(),
              if (step != null)
                _Step(order: order, step: step!)
              else
                Flexible(
                  flex: 6,
                  child: Text(
                      getTranslated('platform_delivers_from_here', context)!,
                      textAlign: TextAlign.end,
                      style: quiet),
                ),
            ]),
          ] else
            Row(children: <Widget>[
              goods,
              const SizedBox(width: 12),
              Expanded(child: _WhoAndHowMuch(order: order)),
            ]),
        ],
      ),
    );
  }
}

class _WhoAndHowMuch extends StatelessWidget {
  const _WhoAndHowMuch({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? customer = order.customerName(context);
    final TextStyle quiet = LavkooType.small
        .copyWith(fontWeight: FontWeight.w500, color: palette.mutedText);

    return Column(children: <Widget>[
      LavkooFairLineWidget(
        words: Text(customer ?? _numberOf(context, order),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: LavkooType.title.copyWith(height: 1.3, color: palette.text)),
        figure: FittedBox(
          fit: BoxFit.scaleDown,
          child: LavkooFigureText(
              PriceConverter.convertPrice(context, order.orderAmount ?? 0),
              size: 24),
        ),
      ),
      const SizedBox(height: 2),
      LavkooFairLineWidget(
        words: Wrap(spacing: 10, children: <Widget>[
          if (customer != null)
            Text(_numberOf(context, order),
                style: quiet.copyWith(color: palette.secondText)),
          Text(Counted.pieces.inWords(context, order.pieces), style: quiet),
        ]),
        figure: _Paid(order: order),
      ),
    ]);
  }
}

/// The way of an order so far: a small mark for every step behind it, and where it stands in its own
/// mark and its own word.
class OrderTrailWidget extends StatelessWidget {
  const OrderTrailWidget({super.key, required this.status});

  final String? status;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int behind = switch (status) {
      'confirmed' => 1,
      'processing' => 2,
      'out_for_delivery' => 3,
      _ => 0,
    };

    return Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
      if (behind > 0) ...<Widget>[
        ExcludeSemantics(
          child: CustomPaint(
              size: Size(behind * 13, 18),
              painter: _Behind(steps: behind, color: palette.accent)),
        ),
        const SizedBox(width: 1),
      ],
      LavkooStateMark(LavkooState.ofOrder(status), size: 18),
      const SizedBox(width: 8),
      Flexible(
        child: Text(getTranslated(status ?? '', context) ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: LavkooType.small.copyWith(
                color: LavkooPillWidget.colorOfOrder(context, status))),
      ),
    ]);
  }
}

class _Behind extends CustomPainter {
  const _Behind({required this.steps, required this.color});

  final int steps;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double y = size.height / 2;
    final double step = size.width / steps;
    canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..strokeWidth = 1.5
          ..color = color.withValues(alpha: .6));
    for (int at = 0; at < steps; at++) {
      canvas.drawCircle(
          Offset(step * at + step / 2 - 1, y), 2.6, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_Behind old) => old.steps != steps || old.color != color;
}

class _Paid extends StatelessWidget {
  const _Paid({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String way = order.paymentInWords(context);

    return Text(
      order.isPaid || way.isEmpty
          ? getTranslated(order.isPaid ? 'paid' : 'unpaid', context)!
          : way,
      textAlign: TextAlign.end,
      style: LavkooType.small
          .copyWith(color: order.isPaid ? palette.success : palette.warning),
    );
  }
}

/// The next step of this order, always at the same place of its card.
class _Step extends StatelessWidget {
  const _Step({required this.order, required this.step});

  final Order order;
  final OrderStep step;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: () =>
            OrderStepSheetWidget.show(context, order: order, step: step),
        icon: Icon(step.icon, size: 18),
        label: Text(getTranslated(step.action, context)!),
      );
}

/// An order whose way is over: who, what it came to, and how it ended.
class _Settled extends StatelessWidget {
  const _Settled({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? customer = order.customerName(context);
    final TextStyle quiet = LavkooType.small
        .copyWith(fontWeight: FontWeight.w500, color: palette.mutedText);

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 14, 10),
      child: Row(children: <Widget>[
        LavkooPhotoStackWidget(
            urls: order.photos.take(1).toList(), shown: 1, size: 46),
        const SizedBox(width: 11),
        Expanded(
          child: Column(children: <Widget>[
            LavkooFairLineWidget(
              words: Text(customer ?? _numberOf(context, order),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LavkooType.label
                      .copyWith(fontSize: 14.5, color: palette.text)),
              figure: LavkooFigureText(
                  PriceConverter.convertPrice(context, order.orderAmount ?? 0),
                  size: 17),
            ),
            const SizedBox(height: 3),
            LavkooFairLineWidget(
              words: Text(
                  customer == null
                      ? DayNames.hour(context, order.createdAt)
                      : '${order.id}   ${DayNames.hour(context, order.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: quiet),
              figure: OrderTrailWidget(status: order.orderStatus),
            ),
          ]),
        ),
      ]),
    );
  }
}
