import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_history_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_breakdown_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What has happened to this order, oldest first, and beside it who edited it.
///
/// Every entry is a record that exists — a status change someone made, a courier
/// assignment, an edit, a refund request. Nothing is inferred from the current
/// status, because an inferred timeline is a story rather than a history: it
/// would show "confirmed" at a time nobody confirmed anything.
class OrderTimelineWidget extends StatefulWidget {
  const OrderTimelineWidget({super.key, this.edits});

  final List<OrderEditHistory>? edits;

  @override
  State<OrderTimelineWidget> createState() => _OrderTimelineWidgetState();
}

class _OrderTimelineWidgetState extends State<OrderTimelineWidget> {
  bool _isOfEdits = false;

  static const Map<String, IconData> _pictures = <String, IconData>{
    'order_placed': Icons.shopping_bag_outlined,
    'status_pending': Icons.hourglass_empty_rounded,
    'status_confirmed': Icons.check_rounded,
    'status_processing': Icons.inventory_2_outlined,
    'status_out_for_delivery': Icons.local_shipping_outlined,
    'status_delivered': Icons.meeting_room_outlined,
    'fulfillment_picked': Icons.inventory_2_outlined,
    'fulfillment_packed': Icons.inventory_2_outlined,
    'fulfillment_shipped': Icons.local_shipping_outlined,
    'delivery_man_assigned': Icons.delivery_dining_outlined,
    'expected_delivery_date_changed': Icons.calendar_today_rounded,
    'refund_requested': Icons.undo_rounded,
  };

  static const Set<String> _setbacks = <String>{
    'status_canceled',
    'status_failed',
    'status_returned',
  };

  @override
  Widget build(BuildContext context) {
    final List<OrderTimelineEventModel> events =
        context.watch<OrderDetailsController>().breakdown?.timeline ??
            const <OrderTimelineEventModel>[];
    final List<OrderEditHistory> edits =
        widget.edits ?? const <OrderEditHistory>[];
    if (events.isEmpty && edits.isEmpty) return const SizedBox.shrink();

    final bool hasBoth = events.isNotEmpty && edits.isNotEmpty;
    final bool isOfEdits = events.isEmpty || (hasBoth && _isOfEdits);

    return LavkooGroupWidget(
      title: getTranslated(
          isOfEdits && !hasBoth ? 'edit_log' : 'order_timeline', context)!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (hasBoth) ...<Widget>[
            LavkooSegmentsWidget<bool>(
              segments: <bool, String>{
                false: getTranslated('order', context)!,
                true: getTranslated('edit_log', context)!,
              },
              chosen: _isOfEdits,
              onChosen: (bool isOfEdits) =>
                  setState(() => _isOfEdits = isOfEdits),
            ),
            const SizedBox(height: 16),
          ],
          LavkooGrowWidget(
child: LavkooHistoryWidget(
              happenings: isOfEdits
                  ? <LavkooHappening>[
                      for (final OrderEditHistory edit in edits)
                        _ofAnEdit(context, edit),
                    ]
                  : <LavkooHappening>[
                      for (final OrderTimelineEventModel event in events)
                        _ofAnEvent(context, event,
                            isLast: event == events.last),
                    ],
            ),
          ),
        ],
      ),
    );
  }

  /// Who moved it is said as well. A seller chasing a cancellation needs to know
  /// whether it was them, the customer, or the marketplace.
  LavkooHappening _ofAnEvent(
      BuildContext context, OrderTimelineEventModel event,
      {required bool isLast}) {
    final String? actor = event.actor;

    return LavkooHappening(
      name: getTranslated(event.key, context) ?? event.key,
      when: DayNames.dayAndHour(context, event.at),
      note: <String>[
        if (actor != null) _by(context, getTranslated(actor, context) ?? actor),
        if (event.note?.isNotEmpty ?? false) event.note!,
      ].join('\n'),
      icon: _setbacks.contains(event.key)
          ? Icons.close_rounded
          : _pictures[event.key] ?? Icons.edit_outlined,
      happened: _setbacks.contains(event.key)
          ? LavkooHappened.wrong
          : isLast
              ? LavkooHappened.last
              : LavkooHappened.once,
    );
  }

  LavkooHappening _ofAnEdit(BuildContext context, OrderEditHistory edit) =>
      LavkooHappening(
        name: '${getTranslated('edit_by', context)} '
            '${edit.editedUserName ?? getTranslated(edit.editBy ?? '', context) ?? ''}',
        when: DayNames.dayAndHour(context, edit.createdAt),
        note: getTranslated(edit.editBy ?? '', context),
        icon: Icons.edit_outlined,
      );

  String _by(BuildContext context, String name) =>
      getTranslated('by_whom', context)!.replaceFirst('{name}', name);
}
