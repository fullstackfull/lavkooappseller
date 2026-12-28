import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What somebody has to do about an alert. The alerts of the list are kept together by it.
enum PlatformAlertWork {
  orders(Icons.receipt_long_outlined),
  goods(Icons.inventory_2_outlined),
  links(Icons.webhook_rounded),
  papers(Icons.description_outlined),
  other(Icons.more_horiz_rounded);

  const PlatformAlertWork(this.icon);

  final IconData icon;

  static PlatformAlertWork of(String code) => switch (code) {
        'orders_pending_too_long' ||
        'payments_stuck' ||
        'payments_unreconciled' ||
        'books_need_a_person' =>
          orders,
        'stock_zero' || 'stock_oversold' => goods,
        'channels_failing' || 'carriers_failing' || 'webhooks_failing' => links,
        'legal_not_ready' ||
        'shop_issues_open' ||
        'approvals_pending' =>
          papers,
        _ => other,
      };

  /// The [alerts] by what has to be done, the most pressing first, as the server put them.
  static Map<PlatformAlertWork, List<PlatformAlertModel>> among(
      List<PlatformAlertModel> alerts) {
    final Map<PlatformAlertWork, List<PlatformAlertModel>> found =
        <PlatformAlertWork, List<PlatformAlertModel>>{};
    for (final PlatformAlertModel alert in alerts) {
      (found[of(alert.code)] ??= <PlatformAlertModel>[]).add(alert);
    }

    return found;
  }

  String name(BuildContext context) => switch (this) {
        orders => getTranslated('platform_admin_work_orders', context)!,
        goods => getTranslated('platform_admin_work_goods', context)!,
        links => getTranslated('platform_admin_work_links', context)!,
        papers => getTranslated('platform_admin_work_papers', context)!,
        other => getTranslated('platform_admin_work_other', context)!,
      };
}
