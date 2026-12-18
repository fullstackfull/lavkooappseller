import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_return_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One refund request of one market, as the platform admin API names it.
///
/// Everything on it is what the server sent and nothing else: the request's own
/// number, where it stands in the reader's language, when it was asked for, and
/// the order and product it is against. There is no customer here, nothing the
/// customer wrote, and no amount, because the answer this is made from carries
/// none of them.
///
/// The tile does not open: this part of the API lists returns and has no answer
/// for one return, so a tile that could be tapped would lead nowhere.
class PlatformReturnTile extends StatelessWidget {
  final PlatformReturnModel request;

  const PlatformReturnTile({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final DateTime? requestedAt = request.requestedAt;
    final int? orderId = request.orderId;
    final int? productId = request.productId;
    final Color statusColor = _statusColor(context, request.status);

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
              '${getTranslated('platform_admin_return', context)!} #${request.id}',
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeExtraSmall),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeOrder),
            decoration: BoxDecoration(
                color: statusColor.withValues(alpha: .1), borderRadius: BorderRadius.circular(Dimensions.radiusPill)),
            child: Text(PlatformAdminTexts.returnStatus(context, request.status),
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: statusColor)),
          ),
        ]),
        const SizedBox(height: 2),
        // The order and the product are what an operator follows a return back
        // through, and each is left out when the row it pointed at is gone: a
        // return of a deleted product says nothing about a product rather than
        // naming one that is not there.
        Text(
          [
            if (requestedAt != null) PlatformAdminTexts.moment(requestedAt),
            if (orderId != null) '${getTranslated('order_id', context)!} #$orderId',
            if (productId != null) '${getTranslated('platform_admin_return_product', context)!} #$productId',
          ].join(' · '),
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor),
        ),
      ]),
    );
  }

  /// A return that was turned down or paid out is told from one still waiting by
  /// its colour, and the colour never says more than the word beside it, so a
  /// status this version of the app has not heard of is shown without a claim
  /// about it.
  Color _statusColor(BuildContext context, String status) => switch (status) {
        'refunded' => Colors.green.shade700,
        'rejected' => Theme.of(context).colorScheme.error,
        _ => Theme.of(context).hintColor,
      };
}
