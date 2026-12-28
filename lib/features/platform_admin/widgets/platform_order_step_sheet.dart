import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_journey_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_operations_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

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
          getTranslated('platform_admin_move_order_question', context)!,
      changes: <PlatformChange>[
        PlatformChange(
            name: '${getTranslated('order_id', context)!} #${order.id}',
            before: PlatformAdminTexts.orderStatus(context, order.status),
            after: PlatformAdminTexts.orderStatus(context, to),
            isFigure: false),
      ],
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

    return <Widget>[
      LavkooJourneyWidget.ofOrder(context, order.status),
      const SizedBox(height: 18),
      Text(
        '${getTranslated('platform_admin_order_stands_at', context)!}: ${PlatformAdminTexts.orderStatus(context, order.status)}',
        style: LavkooType.words(17, FontWeight.w800, palette.text),
      ),
      const SizedBox(height: 4),
      Text(
        getTranslated(
            order.next.isEmpty
                ? 'platform_admin_no_order_steps'
                : 'platform_admin_order_steps_note',
            context)!,
        style: LavkooType.note
            .copyWith(height: 1.6, color: palette.secondText),
      ),
      const SizedBox(height: 16),
      for (final (int at, String to) in order.next.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: at == 0
              ? LavkooBusyButtonWidget(
                  icon: LavkooState.ofOrder(to).icon,
                  text: PlatformAdminTexts.orderStatus(context, to),
                  isBusy: part.isWriting,
                  onPressed: () => _move(context, order, to),
                )
              : TextButton.icon(
                  style: platformActionStyle(context),
                  onPressed:
                      part.isWriting ? null : () => _move(context, order, to),
                  icon: Icon(LavkooState.ofOrder(to).icon, size: 20),
                  label: Text(PlatformAdminTexts.orderStatus(context, to)),
                ),
        ),
    ];
  }
}
