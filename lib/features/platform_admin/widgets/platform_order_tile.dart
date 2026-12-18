import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_order_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One order of one market, as the platform admin API names it.
///
/// Everything on it is what the server sent and nothing else: the order's own
/// number, the status in the reader's language, when it was placed, and how many
/// lines it has. There is no customer here and no money, because the answer this
/// is made from carries neither.
///
/// The tile does not open: this part of the API lists orders and has no answer
/// for one order, so a tile that could be tapped would lead nowhere.
class PlatformOrderTile extends StatelessWidget {
  final PlatformOrderModel order;

  const PlatformOrderTile({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final DateTime? placedAt = order.placedAt;
    final Color statusColor = _statusColor(context, order.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: Theme.of(context).hintColor.withValues(alpha: .15)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(
              '${getTranslated('order_id', context)!} #${order.id}',
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeExtraSmall),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeOrder),
            decoration: BoxDecoration(
                color: statusColor.withValues(alpha: .1), borderRadius: BorderRadius.circular(Dimensions.radiusPill)),
            child: Text(PlatformAdminTexts.orderStatus(context, order.status),
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: statusColor)),
          ),
        ]),
        const SizedBox(height: 2),
        Text(
          [
            if (placedAt != null) PlatformAdminTexts.moment(placedAt),
            '${getTranslated('platform_admin_order_lines', context)!}: ${order.lines}',
          ].join(' · '),
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor),
        ),
      ]),
    );
  }

  /// An order that ended badly is told from one that ended well by its colour, and
  /// one still on its way carries the quiet colour: the colour never says more than
  /// the word beside it, so a status this version of the app has not heard of is
  /// shown without a claim about it.
  Color _statusColor(BuildContext context, String status) => switch (status) {
        'delivered' => Colors.green.shade700,
        'canceled' || 'failed' || 'returned' => Theme.of(context).colorScheme.error,
        _ => Theme.of(context).hintColor,
      };
}
