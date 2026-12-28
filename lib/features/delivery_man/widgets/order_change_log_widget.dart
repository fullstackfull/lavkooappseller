import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_history_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/order_history_log_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What happened to an order, by whom and when, in the order it happened.
class OrderChangeLogWidget extends StatefulWidget {
  const OrderChangeLogWidget({super.key, this.orderId});

  final int? orderId;

  @override
  State<OrderChangeLogWidget> createState() => _OrderChangeLogWidgetState();
}

class _OrderChangeLogWidgetState extends State<OrderChangeLogWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _read();
    });
  }

  Future<void> _read() => context
      .read<DeliveryManController>()
      .getDeliveryManOrderHistoryLogList(context, widget.orderId);

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: '${getTranslated('history_of_order_no', context)} '
            '\u2066#${widget.orderId}\u2069',
        child: Consumer<DeliveryManController>(
          builder: (BuildContext context, DeliveryManController riders, _) {
            final List<OrderHistoryLogModel>? steps = riders.changeLogList;
            if (steps == null) {
              return LavkooUnreadWidget(
                  why: riders.whyNotRead('log'),
                  again: _read,
                  waiting: const LavkooBonesWidget(
                      height: 56, count: 4, padding: EdgeInsets.zero));
            }
            if (steps.isEmpty) {
              return LavkooEmptyWidget(
                  scene: LavkooScene.hourglass,
                  title: getTranslated('no_data_found', context)!);
            }

            return LavkooHistoryWidget(happenings: <LavkooHappening>[
              for (final (int at, OrderHistoryLogModel step) in steps.indexed)
                LavkooHappening(
                  name: getTranslated(step.status, context) ??
                      step.status ??
                      '',
                  when: DayNames.dayAndHour(context, step.createdAt),
                  note: _by(context, step.userType),
                  happened: switch (step.status) {
                    'failed' ||
                    'canceled' ||
                    'returned' =>
                      LavkooHappened.wrong,
                    _ when at == steps.length - 1 => LavkooHappened.last,
                    _ => LavkooHappened.once,
                  },
                ),
            ]);
          },
        ),
      );

  /// Who took the step, in the words the shop uses for him.
  String? _by(BuildContext context, String? who) =>
      (who?.isNotEmpty ?? false)
          ? getTranslated(
              switch (who) {
                'customer' => 'the_customer',
                'delivery_man' => 'delivery-man',
                _ => who,
              },
              context)
          : null;
}
