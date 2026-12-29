import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/models/order_edit_sum.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What an order came to beside what it comes to now, and what that means for the customer. While the server is reckoning
/// the new sum is dimmed, for it is not true any more.
class OrderEditSumsWidget extends StatelessWidget {
  const OrderEditSumsWidget({
    super.key,
    required this.edit,
    required this.before,
    required this.isPaidToTheCourier,
  });

  final OrderEditController edit;
  final double? before;
  final bool isPaidToTheCourier;

  /// Whether the order comes to something else now: goods were changed, or their prices moved since it was placed. Two sums
  /// that read alike are the same one, however many decimals the server keeps.
  static bool isAnother(
      BuildContext context, OrderEditController edit, double? before) {
    String written(double? amount) =>
        PriceConverter.convertPrice(context, amount ?? 0);

    return edit.isChanged ||
        (edit.sum != null && written(edit.sum!.amount) != written(before));
  }

  @override
  Widget build(BuildContext context) => LavkooGrowWidget(
        child: edit.refusal != null && !edit.isLoading
            ? LavkooNoticeWidget(
                icon: Icons.error_outline_rounded,
                color: LavkooPalette.of(context).error,
                margin: EdgeInsets.zero,
                title: getTranslated('cannot_be_saved_like_this', context)!,
                child: Text(edit.refusal!),
              )
            : _sums(context),
      );

  Widget _sums(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final OrderEditSum? sum = edit.sum;
    final TextStyle label = LavkooType.small.copyWith(color: palette.mutedText);

    final double now = sum?.amount ?? before ?? 0;
    final bool isNew = isAnother(context, edit, before);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
          Expanded(
            flex: 2,
            child: isNew
                ? _Was(amount: before ?? 0)
                : Text(getTranslated('total_amount_text', context)!,
                    style: LavkooType.label.copyWith(color: palette.text)),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                if (isNew)
                  Text(getTranslated('will_become', context)!, style: label),
                AnimatedOpacity(
                  duration: LavkooMotion.lightIn,
                  opacity: edit.isLoading || sum == null ? .38 : 1,
                  child: LavkooCountWidget(
                    PriceConverter.convertPrice(context, now),
                    size: isNew ? 36 : 28,
                    rollsIn: false,
                    align: AlignmentDirectional.centerEnd,
                    color: palette.text,
                  ),
                ),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 4),
        Text(_meaning(context, sum, isNew),
            style: LavkooType.note
                .copyWith(height: 1.45, color: palette.secondText)),
      ],
    );
  }

  String _meaning(BuildContext context, OrderEditSum? sum, bool isNew) {
    String amount(String key, double amount) =>
        '${getTranslated(key, context)}: ${PriceConverter.convertPrice(context, amount)}';

    if ((sum?.due ?? 0) > 0) {
      return amount('still_to_be_paid_by_the_customer', sum!.due);
    }
    if ((sum?.goesBack ?? 0) > 0) {
      return amount('goes_back_to_the_customer', sum!.goesBack);
    }

    return getTranslated(
        !isNew
            ? 'there_is_no_change_to_update'
            : isPaidToTheCourier
                ? 'courier_collects_the_new_sum'
                : 'vat_tax_others',
        context)!;
  }
}

class _Was extends StatelessWidget {
  const _Was({required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(getTranslated('it_was', context)!,
            style: LavkooType.small.copyWith(color: palette.mutedText)),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: LavkooFigureText(PriceConverter.convertPrice(context, amount),
              size: 20, color: palette.mutedText),
        ),
      ],
    );
  }
}
