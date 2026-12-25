import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_operations_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Moves one order a step on. The steps are the server's: as far as out for delivery, and none that settles money.
Future<void> showPlatformOrderSteps(
  BuildContext context, {
  required PlatformAdminOperationsController part,
  required int orderId,
}) {
  part
    ..forgetRefusal()
    ..openOrder(orderId);

  return showLavkooSheet<void>(
          context, (_) => _OrderSteps(part: part, orderId: orderId))
      .whenComplete(part.forgetRefusal);
}

class _OrderSteps extends StatelessWidget {
  final PlatformAdminOperationsController part;
  final int orderId;

  const _OrderSteps({required this.part, required this.orderId});

  Future<void> _move(
      BuildContext context, PlatformOrderStep order, String to) async {
    final bool isDone = await carryOutPlatformAct(
      context,
      part: part,
      title: getTranslated('platform_admin_move_order', context)!,
      question:
          '${getTranslated('order_id', context)!} #${order.id}\n${PlatformAdminTexts.orderStatus(context, order.status)} → ${PlatformAdminTexts.orderStatus(context, to)}\n${getTranslated('platform_admin_move_order_question', context)!}',
      act: () => part.moveOrder(order, to),
      done: getTranslated('platform_admin_order_moved', context)!,
    );
    if (isDone && context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: '${getTranslated('order_id', context)!} #$orderId',
        child: ListenableBuilder(
          listenable: part,
          builder: (BuildContext context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (part.refusal
                    case final PlatformAdminFailure refusal) ...<Widget>[
                  PlatformAdminFailureBanner(failure: refusal),
                  const SizedBox(height: 10),
                ],
                PlatformHeldView<PlatformOrderStep>(
                  held: part.order,
                  onRetry: () => part.openOrder(orderId),
                  builder: _steps,
                ),
              ]),
        ),
      );

  List<Widget> _steps(BuildContext context, PlatformOrderStep order) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = robotoRegular.copyWith(
        fontSize: 13.5, height: 1.6, color: palette.mutedText);

    return <Widget>[
      Text(
        '${getTranslated('platform_admin_order_stands_at', context)!}: ${PlatformAdminTexts.orderStatus(context, order.status)}',
        style: robotoBold.copyWith(fontSize: 15, color: palette.text),
      ),
      const SizedBox(height: 6),
      Text(
        getTranslated(
            order.next.isEmpty
                ? 'platform_admin_no_order_steps'
                : 'platform_admin_order_steps_note',
            context)!,
        style: quiet,
      ),
      const SizedBox(height: 12),
      for (final String to in order.next)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextButton(
            style: platformActionStyle(context),
            onPressed: part.isWriting ? null : () => _move(context, order, to),
            child: Text(PlatformAdminTexts.orderStatus(context, to)),
          ),
        ),
    ];
  }
}
