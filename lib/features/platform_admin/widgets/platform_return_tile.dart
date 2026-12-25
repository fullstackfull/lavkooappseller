import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_row_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_return_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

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

    return PlatformRowWidget(
      icon: Icons.assignment_return_outlined,
      title: '${getTranslated('platform_admin_return', context)!} #${request.id}',
      tags: [PlatformAdminTag(label: PlatformAdminTexts.returnStatus(context, request.status), color: statusColor)],
      facts: [
        // The order and the product are what an operator follows a return back through, and each is left out when the
        // row it pointed at is gone: a return of a deleted product says nothing about a product rather than naming one
        // that is not there.
        [
          if (requestedAt != null) PlatformAdminTexts.moment(requestedAt),
          if (orderId != null) '${getTranslated('order_id', context)!} #$orderId',
          if (productId != null) '${PlatformAdminTexts.product(context)} #$productId',
        ].join(' · '),
      ],
    );
  }

  /// A return that was turned down or paid out is told from one still waiting by
  /// its colour, and the colour never says more than the word beside it, so a
  /// status this version of the app has not heard of is shown without a claim
  /// about it.
  Color _statusColor(BuildContext context, String status) => switch (status) {
        'refunded' => LavkooPalette.of(context).success,
        'rejected' => Theme.of(context).colorScheme.error,
        _ => Theme.of(context).hintColor,
      };
}
