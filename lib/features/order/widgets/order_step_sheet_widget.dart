import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_journey_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_stack_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_facts.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/enums/order_step_enum.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Asks before an order goes one step on, says what follows from it, sends it, and tells what the server
/// answered. The sheet names the order in full, so that nobody moves another one on.
class OrderStepSheetWidget extends StatelessWidget {
  const OrderStepSheetWidget({
    super.key,
    required this.order,
    required this.step,
  });

  final Order order;
  final OrderStep step;

  static Future<void> show(BuildContext context,
          {required Order order, required OrderStep step}) =>
      showLavkooSheet<void>(
          context, (_) => OrderStepSheetWidget(order: order, step: step));

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title: '${getTranslated('order', context)} ${order.id}',
        action: getTranslated(step.action, context)!,
        icon: step.icon,
        done: getTranslated(step.done, context)!,
        refused: getTranslated('order_did_not_move', context)!,
        strip: step.strip,
        onDeed: () =>
            context.read<OrderDetailsController>().moveOrder(order, step.to),
        about: (BuildContext context, bool isDone) => Column(children: <Widget>[
          OrderInShortWidget(order: order),
          const SizedBox(height: 20),
          LavkooJourneyWidget.ofOrder(context, isDone ? step.to : step.from),
          const SizedBox(height: 18),
        ]),
        child: Text(getTranslated(step.note, context)!,
            style: LavkooType.words(
                    15, FontWeight.w500, LavkooPalette.of(context).secondText)
                .copyWith(height: 1.6)),
      );
}

/// Asks before an order is cancelled: its goods go back into the stock and the customer is told.
class CancelOrderSheetWidget extends StatelessWidget {
  const CancelOrderSheetWidget({super.key, required this.order});

  final Order order;

  static const String status = 'canceled';

  static Future<void> show(BuildContext context, Order order) =>
      showLavkooSheet<void>(
          context, (_) => CancelOrderSheetWidget(order: order));

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('cancel_the_order_question', context)!
            .replaceFirst('{number}', '${order.id}'),
        action: getTranslated('cancel_the_order', context)!,
        isGrave: true,
        done: getTranslated('order_was_cancelled', context)!,
        refused: getTranslated('order_did_not_move', context)!,
        onDeed: () =>
            context.read<OrderDetailsController>().moveOrder(order, status),
        about: (BuildContext context, bool isDone) => Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: OrderInShortWidget(order: order),
        ),
        child: Text(getTranslated('cancel_the_order_note', context)!,
            style: LavkooType.words(
                    15, FontWeight.w500, LavkooPalette.of(context).secondText)
                .copyWith(height: 1.6)),
      );
}

/// Who ordered, how many pieces, and what it comes to.
class OrderInShortWidget extends StatelessWidget {
  const OrderInShortWidget({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(children: <Widget>[
      if (order.photos.isNotEmpty) ...<Widget>[
        LavkooPhotoStackWidget(urls: order.photos, shown: 2, size: 48),
        const SizedBox(width: 12),
      ],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (order.customerName(context) case final String name)
              Text(name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: LavkooType.title
                      .copyWith(height: 1.3, color: palette.text)),
            AmountsInWidget(
              currencyCode: order.currencyCode,
              child: Builder(
                builder: (BuildContext context) => LavkooFigureText(
                    PriceConverter.convertPrice(
                        context, order.orderAmount ?? 0),
                    size: 22,
                    color: palette.secondText),
              ),
            ),
          ],
        ),
      ),
    ]);
  }
}
