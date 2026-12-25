import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_row_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_order_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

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

    return PlatformRowWidget(
      icon: Icons.receipt_long_outlined,
      title: '${getTranslated('order_id', context)!} #${order.id}',
      tags: [PlatformAdminTag(label: PlatformAdminTexts.orderStatus(context, order.status), color: statusColor)],
      facts: [[
            if (placedAt != null) PlatformAdminTexts.moment(placedAt),
            '${getTranslated('platform_admin_order_lines', context)!}: ${order.lines}',
          ].join(' · ')],
    );
  }

  /// An order that ended badly is told from one that ended well by its colour, and
  /// one still on its way carries the quiet colour: the colour never says more than
  /// the word beside it, so a status this version of the app has not heard of is
  /// shown without a claim about it.
  Color _statusColor(BuildContext context, String status) => switch (status) {
        'delivered' => LavkooPalette.of(context).success,
        'canceled' ||
        'failed' ||
        'returned' =>
          Theme.of(context).colorScheme.error,
        _ => Theme.of(context).hintColor,
      };
}
