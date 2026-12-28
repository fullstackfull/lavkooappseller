import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The till under the bill: the slot its paper stands in, what the customer pays, and the two ways a sale goes from here.
class BillFootWidget extends StatelessWidget {
  const BillFootWidget({
    super.key,
    required this.sum,
    required this.onHold,
    required this.onPay,
    required this.isAwaited,
    this.missing,
  });

  /// As it is written, with its currency.
  final String sum;
  final VoidCallback onHold;
  final VoidCallback onPay;

  /// The sum is not certain yet, and nothing is paid meanwhile.
  final bool isAwaited;

  /// What has to be put right before it can be paid, and the words of the button that does it.
  final ({String why, String action})? missing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
            8, 0, 8, 8 + MediaQuery.paddingOf(context).bottom),
        child: Stack(children: <Widget>[
          Padding(
            padding:
                const EdgeInsets.only(top: LavkooPaperSlotWidget.height / 2),
            child: LavkooStageWidget(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
              child: Builder(builder: _inside),
            ),
          ),
          const LavkooPaperSlotWidget(),
        ]),
      );

  Widget _inside(BuildContext context) {
    final LavkooPalette night = LavkooPalette.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(spacing: 14, children: <Widget>[
          Text(getTranslated('total', context)!,
              style: LavkooType.label.copyWith(color: night.secondText)),
          Expanded(
            child: LavkooCountWidget(sum,
                size: 42,
                rollsIn: false,
                align: AlignmentDirectional.centerEnd,
                semanticsLabel: '${getTranslated('total', context)}: $sum',
                color: night.text),
          ),
        ]),
        if (missing != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(missing!.why,
                style: LavkooType.note
                    .copyWith(height: 1.5, color: night.warning)),
          ),
        const SizedBox(height: 12),
        Row(spacing: 10, children: <Widget>[
          Expanded(
            flex: 2,
            child: OutlinedButton.icon(
              onPressed: onHold,
              icon: const Icon(Icons.pause_rounded, size: 20),
              label: Text(getTranslated('hold', context)!,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
          Expanded(
            flex: 3,
            child: LavkooBusyButtonWidget(
              text: missing?.action ??
                  getTranslated('take_the_payment', context)!,
              isBusy: isAwaited && missing == null,
              onPressed: onPay,
            ),
          ),
        ]),
      ],
    );
  }
}
