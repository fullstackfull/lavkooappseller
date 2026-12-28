import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_journey_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/payout_models.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One request for a payout, as the cheque it will be paid with: how much, under which number and since
/// when, and how far it has come. One that is still open can be taken back.
class PayoutChequeWidget extends StatelessWidget {
  const PayoutChequeWidget({
    super.key,
    required this.request,
    required this.amount,
    this.onCancel,
  });

  final PayoutRequestModel request;

  /// Finished, in the currency it was asked for in.
  final String amount;
  final VoidCallback? onCancel;

  static const List<String> _way = <String>[
    'requested',
    'under_review',
    'approved',
    'processing',
    'paid',
  ];

  static const Map<String, IconData> _icons = <String, IconData>{
    'requested': Icons.edit_note_rounded,
    'under_review': Icons.checklist_rounded,
    'approved': Icons.verified_outlined,
    'processing': Icons.outbox_outlined,
    'paid': Icons.account_balance_outlined,
  };

  static const Set<String> _closed = <String>{
    'rejected',
    'failed',
    'cancelled'
  };

  /// A payout that is "processed" or "failed" is money on its way, not a parcel; a state this app does not
  /// know yet is said as the server wrote it.
  static String wordOf(BuildContext context, String status) =>
      _icons.containsKey(status) || _closed.contains(status)
          ? getTranslated('payout_step_$status', context) ?? status
          : status.replaceAll('_', ' ');

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaneWidget(
      margin: const EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.zero,
      isClipped: true,
      child: CustomPaint(
        painter: _Guilloche(
            colour: palette.accent.withValues(alpha: .16),
            isLeftToRight: Directionality.of(context) == TextDirection.ltr),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooFairLineWidget(
                words: Text(DayNames.day(context, request.createdAt),
                    style: LavkooType.note.copyWith(color: palette.mutedText)),
                figure: Text(lavkooApart(request.reference ?? ''),
                    style: LavkooType.figure(13,
                        weight: 500, color: palette.mutedText)),
              ),
              const SizedBox(height: 8),
              Row(children: <Widget>[
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: LavkooFigureText(amount,
                        size: 32,
                        color: palette.text,
                        markColor: palette.accent),
                  ),
                ),
                if (!request.isOpen) _stamp(context),
              ]),
              if (request.isOpen) ...<Widget>[
                const SizedBox(height: 16),
                _journey(context),
                if (onCancel != null) _cancel(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _journey(BuildContext context) => LavkooJourneyWidget(
        at: math.max(0, _way.indexOf(request.status)),
        steps: <LavkooStep>[
          for (final String step in _way)
            LavkooStep(icon: _icons[step]!, name: wordOf(context, step)),
        ],
      );

  /// Apart from everything else, because it cannot be taken back.
  Widget _cancel(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton(
          style: TextButton.styleFrom(
              foregroundColor: LavkooPalette.of(context).error,
              minimumSize: const Size(LavkooShape.touch, LavkooShape.touch)),
          onPressed: () => LavkooAskWidget.show(
            context,
            title: getTranslated('cancel_payout_request', context)!,
            note: getTranslated('cancel_payout_request_confirmation', context)!,
            action: getTranslated('cancel_request', context)!,
            onYes: onCancel!,
          ),
          child: Text(getTranslated('cancel_request', context)!),
        ),
      );

  Widget _stamp(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooStampWidget(
      size: 78,
      words: wordOf(context, request.status),
      icon:
          request.status == 'paid' ? Icons.check_rounded : Icons.close_rounded,
      color: switch (request.status) {
        'paid' => palette.success,
        'cancelled' => palette.mutedText,
        _ => palette.error,
      },
    );
  }
}

/// The fine rings that are printed on a cheque.
class _Guilloche extends CustomPainter {
  const _Guilloche({required this.colour, required this.isLeftToRight});

  final Color colour;
  final bool isLeftToRight;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset middle =
        Offset(isLeftToRight ? size.width - 34 : 34, size.height * .42);
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..color = colour;
    for (int turn = 0; turn < 12; turn++) {
      canvas
        ..save()
        ..translate(middle.dx, middle.dy)
        ..rotate(turn * math.pi / 12)
        ..drawOval(
            Rect.fromCenter(center: Offset.zero, width: 168, height: 74), line)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Guilloche old) =>
      old.colour != colour || old.isLeftToRight != isLeftToRight;
}
