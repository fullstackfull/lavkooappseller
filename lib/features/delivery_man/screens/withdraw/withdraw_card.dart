import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_withdraw_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_details_screen.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What a delivery man asks to be paid, and what was answered.
class WithdrawCardWidget extends StatelessWidget {
  final Withdraws? withdraw;
  final int? index;
  final bool isDetails;
  const WithdrawCardWidget({super.key, this.withdraw, this.index, this.isDetails = false});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Withdraws request = withdraw!;
    final String amount = RiderMoney.ofRow(context, request.amount, request.currencyCode);
    final String number = '${getTranslated('xid', context)} #${request.id}';
    final String asked = DayNames.dayAndHour(context, request.createdAt);
    final Widget answer = Builder(builder: (BuildContext context) {
      final LavkooPalette palette = LavkooPalette.of(context);
      final (String word, Color color) = switch (request.approved) {
        1 => ('approved', palette.success),
        2 => ('denied', palette.error),
        _ => ('pending', palette.warning),
      };

      return LavkooPillWidget(text: getTranslated(word, context)!, color: color);
    });
    final bool hasNote = request.transactionNote?.isNotEmpty ?? false;

    if (isDetails) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LavkooNightPanelWidget(
          margin: EdgeInsets.zero,
          child: LavkooMainFigureWidget(name: number, value: amount, note: asked, trailing: answer),
        ),
        const SizedBox(height: 12),
        if (hasNote)
          LavkooNoticeWidget(
            icon: Icons.sticky_note_2_outlined,
            title: getTranslated('note', context)!,
            margin: const EdgeInsets.only(bottom: 12),
            child: Text(request.transactionNote!,
                style: robotoRegular.copyWith(fontSize: 14, height: 1.5, color: palette.text)),
          ),
      ]);
    }

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => WithdrawDetailsScreen(withdraw: request, index: index))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(amount, style: robotoBold.copyWith(fontSize: 18, color: palette.text)),
              Text('$number · $asked',
                  style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText)),
            ]),
          ),
          const SizedBox(width: 10),
          answer,
        ]),
        if (hasNote) ...[
          const SizedBox(height: 8),
          Text(request.transactionNote!, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoRegular.copyWith(fontSize: 13.5, color: palette.text)),
        ],
      ]),
    );
  }
}
