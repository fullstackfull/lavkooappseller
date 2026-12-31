import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_journey_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_operations_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_part_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_settling_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_held_view.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What can be done about an order beside moving it a step on. Each is a key of its own.
enum PlatformOrderDeed {
  delivery(PlatformCapability.orderDelivery, Icons.task_alt_rounded),
  payment(PlatformCapability.offlinePayments, Icons.account_balance_outlined),
  rider(PlatformCapability.riderAppointment, Icons.two_wheeler_rounded),
  cancellation(PlatformCapability.orderCancellation, Icons.cancel_outlined);

  const PlatformOrderDeed(this.capability, this.icon);

  final PlatformCapability capability;
  final IconData icon;

  String name(BuildContext context) => switch (this) {
        PlatformOrderDeed.delivery =>
          getTranslated('platform_admin_deliver_order', context)!,
        PlatformOrderDeed.payment =>
          getTranslated('platform_admin_confirm_transfer', context)!,
        PlatformOrderDeed.rider =>
          getTranslated('platform_admin_appoint_rider', context)!,
        PlatformOrderDeed.cancellation =>
          getTranslated('platform_admin_cancel_order', context)!,
      };

  /// Those this operator may do.
  static List<PlatformOrderDeed> openTo(
          PlatformAdminOperationsController part) =>
      values
          .where((PlatformOrderDeed deed) => part.may(deed.capability))
          .toList();
}

/// Lists what this operator may do about one order. Choosing one opens the page of it, which first asks the server
/// where the order stands now.
Future<void> showPlatformOrderDeeds(
  BuildContext context, {
  required PlatformAdminOperationsController part,
  required int orderId,
}) async {
  final PlatformOrderDeed? chosen = await showLavkooSheet<PlatformOrderDeed>(
    context,
    (BuildContext sheet) => LavkooSheetWidget(
      title: '${getTranslated('order_id', sheet)!} #$orderId',
      child: LavkooRowsWidget(margin: EdgeInsets.zero, children: <Widget>[
        for (final PlatformOrderDeed deed in PlatformOrderDeed.openTo(part))
          LavkooRowWidget(
            icon: deed.icon,
            title: deed.name(sheet),
            color: deed == PlatformOrderDeed.cancellation
                ? LavkooPalette.of(sheet).error
                : null,
            onTap: () => Navigator.pop(sheet, deed),
          ),
      ]),
    ),
  );
  if (chosen == null || !context.mounted) return;

  await _showDeed(context, part: part, orderId: orderId, deed: chosen);
}

Future<void> _showDeed(
  BuildContext context, {
  required PlatformAdminOperationsController part,
  required int orderId,
  required PlatformOrderDeed deed,
}) {
  part.forgetRefusal();

  return showLavkooSheet<void>(
    context,
    (_) => switch (deed) {
      PlatformOrderDeed.delivery =>
        _Ending(part: part, orderId: orderId, end: PlatformOrderEnd.delivered),
      PlatformOrderDeed.cancellation =>
        _Ending(part: part, orderId: orderId, end: PlatformOrderEnd.cancelled),
      PlatformOrderDeed.rider => _Rider(part: part, orderId: orderId),
      PlatformOrderDeed.payment => _Payment(part: part, orderId: orderId),
    },
  ).whenComplete(part.forgetRefusal);
}

/// The page of one act: what the server says of the order, why the act is not possible where it is not, and otherwise
/// the one button that does it.
class _Deed<T extends PlatformOrderAct> extends StatefulWidget {
  const _Deed({
    required this.part,
    required this.deed,
    required this.held,
    required this.open,
    required this.about,
    required this.onDeed,
    this.isGrave = false,
  });

  final PlatformAdminOperationsController part;
  final PlatformOrderDeed deed;
  final PlatformAdminHeld<T> held;
  final Future<void> Function() open;
  final List<Widget> Function(BuildContext context, T order) about;

  /// What the button does, or nothing while something is still to be chosen.
  final Future<void> Function()? Function(BuildContext context, T order) onDeed;
  final bool isGrave;

  @override
  State<_Deed<T>> createState() => _DeedState<T>();
}

class _DeedState<T extends PlatformOrderAct> extends State<_Deed<T>> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.open());
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.part,
        builder: (BuildContext context, _) => LavkooSheetWidget(
          title: widget.deed.name(context),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PlatformRefusalView(part: widget.part, onReadAgain: _readAgain),
                PlatformHeldView<T>(
                  held: widget.held,
                  onRetry: widget.open,
                  builder: _page,
                ),
              ]),
        ),
      );

  void _readAgain() {
    widget.part.forgetRefusal();
    widget.open();
  }

  List<Widget> _page(BuildContext context, T order) {
    final Future<void> Function()? onDeed = widget.onDeed(context, order);

    return <Widget>[
      Text(
          listed(context, <String?>[
            '${getTranslated('order_id', context)!} #${order.id}',
            PlatformAdminTexts.marketName(context, order.market),
          ]),
          style: LavkooType.note
              .copyWith(color: LavkooPalette.of(context).secondText)),
      const SizedBox(height: 14),
      ...widget.about(context, order),
      const SizedBox(height: 18),
      if (!order.isPossible)
        LavkooNoticeWidget(
          icon: Icons.info_outline_rounded,
          margin: EdgeInsets.zero,
          child: Text(PlatformAdminTexts.notPossible(context, order.whyNot)),
        )
      else
        LavkooBusyButtonWidget(
          icon: widget.deed.icon,
          text: widget.deed.name(context),
          isBusy: widget.part.isWriting,
          onPressed: onDeed == null ? null : () => onDeed(),
        ),
    ];
  }
}

class _Ending extends StatelessWidget {
  const _Ending({required this.part, required this.orderId, required this.end});

  final PlatformAdminOperationsController part;
  final int orderId;
  final PlatformOrderEnd end;

  bool get _isDelivery => end == PlatformOrderEnd.delivered;

  @override
  Widget build(BuildContext context) => _Deed<PlatformOrderEnding>(
        part: part,
        deed: _isDelivery
            ? PlatformOrderDeed.delivery
            : PlatformOrderDeed.cancellation,
        held: part.ending,
        open: () => part.openEnding(orderId, end),
        about: (BuildContext context, PlatformOrderEnding order) => <Widget>[
          LavkooJourneyWidget.ofOrder(context, order.status),
          const SizedBox(height: 14),
          _Money(
              total: order.total,
              isPaid: order.isPaid,
              method: order.paymentMethod),
        ],
        onDeed: (BuildContext context, PlatformOrderEnding order) =>
            () => _end(context, order),
      );

  Future<void> _end(BuildContext context, PlatformOrderEnding order) async {
    final bool isDone = await carryOutPlatformAct(
      context,
      part: part,
      title: (_isDelivery
              ? PlatformOrderDeed.delivery
              : PlatformOrderDeed.cancellation)
          .name(context),
      question: getTranslated(
          _isDelivery
              ? 'platform_admin_deliver_order_question'
              : 'platform_admin_cancel_order_question',
          context)!,
      changes: <PlatformChange>[
        PlatformChange(
            name: '${getTranslated('order_id', context)!} #${order.id}',
            before: PlatformAdminTexts.orderStatus(context, order.status),
            after: PlatformAdminTexts.orderStatus(context, end.status),
            isFigure: false),
      ],
      act: () => part.endOrder(order, end),
      done: getTranslated(
          _isDelivery
              ? 'platform_admin_order_is_delivered'
              : 'platform_admin_order_is_cancelled',
          context)!,
    );
    if (isDone && context.mounted) Navigator.pop(context);
  }
}

class _Rider extends StatefulWidget {
  const _Rider({required this.part, required this.orderId});

  final PlatformAdminOperationsController part;
  final int orderId;

  @override
  State<_Rider> createState() => _RiderState();
}

class _RiderState extends State<_Rider> {
  int? _chosen;

  @override
  Widget build(BuildContext context) => _Deed<PlatformOrderRider>(
        part: widget.part,
        deed: PlatformOrderDeed.rider,
        held: widget.part.rider,
        open: () => widget.part.openRider(widget.orderId),
        about: (BuildContext context, PlatformOrderRider order) => <Widget>[
          LavkooFactWidget(
              name: getTranslated('platform_admin_rider_now', context)!,
              value: _nameOf(context, order, order.riderId)),
          if (order.isPossible) ...<Widget>[
            const SizedBox(height: 10),
            LavkooSelectWidget<int>(
              label: getTranslated('platform_admin_new_rider', context)!,
              options: order.riders,
              chosen: _chosen,
              placeholder:
                  getTranslated('platform_admin_choose_rider', context),
              onChosen: order.riders.isEmpty
                  ? null
                  : (int rider) => setState(() => _chosen = rider),
              fault: order.riders.isEmpty
                  ? getTranslated('platform_admin_no_riders', context)
                  : null,
            ),
          ],
        ],
        onDeed: (BuildContext context, PlatformOrderRider order) =>
            _chosen == null || _chosen == order.riderId
                ? null
                : () => _appoint(context, order, _chosen!),
      );

  String _nameOf(BuildContext context, PlatformOrderRider order, int? rider) =>
      rider == null
          ? getTranslated('platform_admin_no_rider_yet', context)!
          : order.riders[rider] ??
              '${getTranslated('deliveryman', context)!} #$rider';

  Future<void> _appoint(
      BuildContext context, PlatformOrderRider order, int rider) async {
    final bool isDone = await carryOutPlatformAct(
      context,
      part: widget.part,
      title: PlatformOrderDeed.rider.name(context),
      question:
          getTranslated('platform_admin_appoint_rider_question', context)!,
      changes: <PlatformChange>[
        PlatformChange(
            name: '${getTranslated('order_id', context)!} #${order.id}',
            before: _nameOf(context, order, order.riderId),
            after: _nameOf(context, order, rider),
            isFigure: false),
      ],
      act: () => widget.part.appointRider(order, rider),
      done: getTranslated('platform_admin_rider_is_appointed', context)!,
    );
    if (isDone && context.mounted) Navigator.pop(context);
  }
}

class _Payment extends StatelessWidget {
  const _Payment({required this.part, required this.orderId});

  final PlatformAdminOperationsController part;
  final int orderId;

  @override
  Widget build(BuildContext context) => _Deed<PlatformOfflinePayment>(
        part: part,
        deed: PlatformOrderDeed.payment,
        held: part.payment,
        open: () => part.openPayment(orderId),
        about: (BuildContext context, PlatformOfflinePayment payment) =>
            <Widget>[
          if (payment.said.isNotEmpty || payment.note != null) ...<Widget>[
            Text(getTranslated('platform_admin_transfer_said', context)!,
                style: LavkooType.words(
                    15, FontWeight.w800, LavkooPalette.of(context).text)),
            const SizedBox(height: 6),
            for (final (String name, String value) in payment.said)
              LavkooFactWidget(
                name: name,
                // A reference is not a figure: it stands as it was typed, for it to be compared letter by letter.
                valueWidget: SelectableText(value,
                    style: LavkooType.words(
                        14, FontWeight.w700, LavkooPalette.of(context).text)),
              ),
            if (payment.note case final String note)
              LavkooFactWidget(
                  name: getTranslated('note', context)!, value: note),
            const SizedBox(height: 14),
          ],
          _Money(
              total: payment.total,
              isPaid: payment.isPaid,
              method: 'offline_payment'),
        ],
        onDeed: (BuildContext context, PlatformOfflinePayment payment) =>
            () => _confirm(context, payment),
      );

  Future<void> _confirm(
      BuildContext context, PlatformOfflinePayment payment) async {
    final bool isDone = await carryOutPlatformAct(
      context,
      part: part,
      title: PlatformOrderDeed.payment.name(context),
      question:
          getTranslated('platform_admin_confirm_transfer_question', context)!,
      changes: <PlatformChange>[
        PlatformChange(
            name: listed(context, <String?>[
              '${getTranslated('order_id', context)!} #${payment.id}',
              payment.total,
            ]),
            before: getTranslated('unpaid', context)!,
            after: getTranslated('paid', context)!,
            isFigure: false),
      ],
      act: () => part.confirmPayment(payment),
      done: getTranslated('platform_admin_transfer_is_confirmed', context)!,
    );
    if (isDone && context.mounted) Navigator.pop(context);
  }
}

/// What the order costs, how it is paid, and whether it is. The amount stands as the server wrote it.
class _Money extends StatelessWidget {
  const _Money(
      {required this.total, required this.isPaid, required this.method});

  final String total;
  final bool isPaid;
  final String method;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooReceiptWidget(
      lines: <Widget>[
        LavkooFactWidget(
            name: getTranslated('payment_method', context)!,
            value: getTranslated(method, context)),
        LavkooFactWidget(
            name: getTranslated('payment_status', context)!,
            value: getTranslated(isPaid ? 'paid' : 'unpaid', context),
            color: isPaid ? palette.success : palette.warning),
      ],
      total: LavkooFactWidget(
          name: getTranslated('total_amount', context)!,
          value: total,
          isStrong: true),
    );
  }
}
