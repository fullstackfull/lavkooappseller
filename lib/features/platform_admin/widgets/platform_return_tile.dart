import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_return_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_way_back.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One refund request of one market, drawn as the way back it has come: asked for, agreed to, paid back. One that was
/// turned down stops at the first bend.
///
/// The order and the product are what an operator follows a return back through, and each is left out when the row it
/// pointed at is gone. There is no customer here, nothing the customer wrote, and no amount, because the answer this is
/// made from carries none of them; and the tile does not open, because the server has no answer for one return.
class PlatformReturnTile extends StatelessWidget {
  final PlatformReturnModel request;

  const PlatformReturnTile({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime? requestedAt = request.requestedAt;
    final int? orderId = request.orderId;
    final int? productId = request.productId;
    final String status = request.status;

    return PlatformAdminPanel(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                      '${getTranslated('platform_admin_return', context)!} #${request.id}',
                      style:
                          LavkooType.words(16, FontWeight.w800, palette.text)),
                  const SizedBox(width: 10),
                  if (requestedAt != null)
                    Expanded(
                      child: Text(PlatformAdminTexts.moment(requestedAt),
                          textAlign: TextAlign.end,
                          style: LavkooType.note
                              .copyWith(color: palette.mutedText)),
                    ),
                ]),
            const SizedBox(height: 14),
            PlatformWayBack(status: status),
            const SizedBox(height: 10),
            Wrap(
                spacing: 14,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                children: <Widget>[
                  Text(PlatformAdminTexts.returnStatus(context, status),
                      style: LavkooType.words(
                          14, FontWeight.w700, _inkOf(palette, status))),
                  if (orderId != null || productId != null)
                    Text(
                        listed(context, <String?>[
                          if (orderId != null)
                            '${getTranslated('order_id', context)!} #$orderId',
                          if (productId != null)
                            '${PlatformAdminTexts.product(context)} #$productId',
                        ]),
                        style: LavkooType.note
                            .copyWith(color: palette.secondText)),
                ]),
          ]),
    );
  }

  /// The colour never says more than the word: a status this version of the app has not heard of is written without a claim.
  static Color _inkOf(LavkooPalette palette, String status) => switch (status) {
        'refunded' => palette.success,
        'rejected' => palette.error,
        _ => palette.secondText,
      };
}
