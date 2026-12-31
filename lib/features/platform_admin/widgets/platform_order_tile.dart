import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_order_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One order of one market as a stop on the road of its day: the mark and the word of where it stands, its number, the
/// hour it was placed at and how many lines it has. There is no customer here and no money, because the answer this is
/// made from carries neither.
///
/// The tile does not open: this part of the API lists orders and has no page of one. An operator who may move an order a
/// step on is given [onMove], and one who may bring it to its end, or say who carries it, [onSettle].
class PlatformOrderTile extends StatelessWidget {
  final PlatformOrderModel order;
  final VoidCallback? onMove;
  final VoidCallback? onSettle;

  /// Whether the road ends here, which is where the list of its day does.
  final bool isLast;

  const PlatformOrderTile(
      {super.key,
      required this.order,
      this.onMove,
      this.onSettle,
      this.isLast = false});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime? placedAt = order.placedAt;
    final LavkooState state = LavkooState.ofOrder(order.status);

    return LavkooWaysideWidget(
      mark: LavkooStateMark(state, size: 28),
      on: isLast ? LavkooRoadOn.ends : LavkooRoadOn.travelled,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: <Widget>[
                  Expanded(
                    child: Text(
                        '${getTranslated('order_id', context)!} #${order.id}',
                        style: LavkooType.words(
                            16, FontWeight.w800, palette.text)),
                  ),
                  if (placedAt != null)
                    Text(DayNames.hour(context, placedAt.toLocal()),
                        style: LavkooType.note
                            .copyWith(color: palette.mutedText)),
                ]),
            Wrap(spacing: 12, children: <Widget>[
              Text(PlatformAdminTexts.orderStatus(context, order.status),
                  style: LavkooType.words(
                      14,
                      FontWeight.w700,
                      switch (state) {
                        LavkooState.gone => palette.error,
                        LavkooState.delivered => palette.success,
                        _ => palette.secondText,
                      })),
              Text(
                  '${getTranslated('platform_admin_order_lines', context)!}: ${order.lines}',
                  style:
                      LavkooType.note.copyWith(color: palette.secondText)),
            ]),
            if (onMove != null || onSettle != null)
              Padding(
                padding: const EdgeInsets.only(top: 9),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Wrap(spacing: 8, runSpacing: 6, children: <Widget>[
                    if (onMove != null)
                      TextButton(
                        style: platformActionStyle(context),
                        onPressed: onMove,
                        child: Text(getTranslated(
                            'platform_admin_move_order', context)!),
                      ),
                    if (onSettle != null)
                      TextButton(
                        style: platformActionStyle(context),
                        onPressed: onSettle,
                        child: Text(getTranslated(
                            'platform_admin_order_deeds', context)!),
                      ),
                  ]),
                ),
              ),
          ]),
    );
  }
}

/// The orders of one page as the road of each day, the newest first.
List<Widget> platformOrdersByDay(
  BuildContext context,
  List<PlatformOrderModel> orders,
  PlatformOrderTile Function(PlatformOrderModel order, bool isLast) tileOf,
) {
  final List<Widget> road = <Widget>[];
  for (final (int at, PlatformOrderModel order) in orders.indexed) {
    final String? day = _dayOf(context, order);
    if (at == 0 || day != _dayOf(context, orders[at - 1])) {
      road.add(Padding(
        padding: EdgeInsets.only(top: at == 0 ? 4 : 24, bottom: 14),
        child: Text(
            day ?? getTranslated('platform_admin_day_not_recorded', context)!,
            style: LavkooType.words(
                18, FontWeight.w800, LavkooPalette.of(context).text)),
      ));
    }
    final bool isLast = at == orders.length - 1 ||
        day != _dayOf(context, orders[at + 1]);
    road.add(tileOf(order, isLast));
  }

  return road;
}

String? _dayOf(BuildContext context, PlatformOrderModel order) =>
    order.placedAt == null
        ? null
        : DayNames.day(context, order.placedAt!.toLocal());
