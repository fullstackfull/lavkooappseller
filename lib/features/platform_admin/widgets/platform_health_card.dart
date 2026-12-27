import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_health_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One market's operational health, or the rows whose market the platform does
/// not record (L-09).
///
/// Its groups are never added together: the payment attempts that never came
/// back, the sales channels, the carriers, the webhook events, the books and the
/// open issues. Each figure carries the SERVER'S sentence about what it means,
/// shown under it, so the screen explains a number in the words of the thing that
/// counted it. Of webhooks nothing is drawn for a server that counts none.
///
/// No figure is coloured and none is called bad: the thresholds belong to
/// whoever is watching, and this card has no ruling on when a count becomes an
/// incident. The border marks a card with something on it; the figures say what,
/// drawn the way every other figure of this shell is drawn.
class PlatformHealthCard extends StatelessWidget {
  final PlatformMarketHealth health;

  /// What each figure means, keyed by its path, as the server sent it.
  final Map<String, String> means;

  const PlatformHealthCard({super.key, required this.health, this.means = const <String, String>{}});

  @override
  Widget build(BuildContext context) {
    final PlatformWebhookHealth? webhooks = health.webhooks;
    final Color border = health.needsAttention
        ? Theme.of(context).colorScheme.error.withValues(alpha: .35)
        : LavkooPalette.of(context).border;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(LavkooShape.card),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(context),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          _figure(
            context,
            label: getTranslated('platform_admin_stuck_payments', context)!,
            value: health.payments.stuckAttempts,
            meaning: PlatformAdminTexts.meaning(context, 'payments.stuck_attempts', means),
          ),
          _figure(
            context,
            label: getTranslated('platform_admin_reconciliation_breaks', context)!,
            value: health.payments.reconciliationBreaks,
            meaning: PlatformAdminTexts.meaning(context, 'payments.reconciliation_breaks', means),
          ),
          const Divider(height: Dimensions.paddingSizeLarge),
          _group(
            context,
            heading: getTranslated('platform_admin_sales_channels', context)!,
            connections: health.channels.accounts,
            connectionsLabel: getTranslated('platform_admin_accounts', context)!,
            failing: health.channels.failingResources,
            failingMeaning: PlatformAdminTexts.meaning(context, 'integrations.channels.failing_resources', means),
            late: health.channels.lateResources,
            lateMeaning: PlatformAdminTexts.meaning(context, 'integrations.channels.late_resources', means),
            lastSuccessAt: health.channels.lastSuccessAt,
          ),
          const Divider(height: Dimensions.paddingSizeLarge),
          _group(
            context,
            heading: getTranslated('platform_admin_carriers', context)!,
            connections: health.carriers.connections,
            connectionsLabel: getTranslated('platform_admin_connections', context)!,
            failing: health.carriers.failingCapabilities,
            failingMeaning: PlatformAdminTexts.meaning(context, 'integrations.carriers.failing_capabilities', means),
            late: health.carriers.lateCapabilities,
            lateMeaning: PlatformAdminTexts.meaning(context, 'integrations.carriers.late_capabilities', means),
            lastSuccessAt: health.carriers.lastSuccessAt,
          ),
          if (webhooks != null) ...[
            const Divider(height: Dimensions.paddingSizeLarge),
            _webhooks(context, webhooks),
          ],
          const Divider(height: Dimensions.paddingSizeLarge),
          Text(
            getTranslated('platform_admin_books', context)!,
            style: robotoBold.copyWith(fontSize: 15),
          ),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          _figure(
            context,
            label: getTranslated('platform_admin_postings_needing_a_person', context)!,
            value: health.books.postingsNeedingAPerson,
            meaning: PlatformAdminTexts.meaning(context, 'integrations.books.postings_needing_a_person', means),
          ),
          _figure(
            context,
            label: getTranslated('platform_admin_overdue_postings', context)!,
            value: health.books.overduePostings,
            meaning: PlatformAdminTexts.meaning(context, 'integrations.books.overdue_postings', means),
          ),
          _figure(
            context,
            label: getTranslated('platform_admin_queued_postings', context)!,
            value: health.books.queuedPostings,
            meaning: PlatformAdminTexts.meaning(context, 'integrations.books.queued_postings', means),
          ),
          Padding(
            padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall),
            child: Text(
              health.books.lastPostedAt == null
                  ? getTranslated('platform_admin_never_posted', context)!
                  : '${getTranslated('platform_admin_last_posted', context)!}: ${PlatformAdminTexts.moment(health.books.lastPostedAt!)}',
              style: robotoRegular.copyWith(fontSize: 13.5, color: Theme.of(context).hintColor),
            ),
          ),
          const Divider(height: Dimensions.paddingSizeLarge),
          Text(
            getTranslated('platform_admin_issues', context)!,
            style: robotoBold.copyWith(fontSize: 15),
          ),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          _figure(
            context,
            label: getTranslated('platform_admin_open_shop_issues', context)!,
            value: health.issues.openShopIssues,
            meaning: PlatformAdminTexts.meaning(context, 'issues.open_shop_issues', means),
          ),
          _figure(
            context,
            label: getTranslated('platform_admin_pending_approvals', context)!,
            value: health.issues.pendingApprovals,
            meaning: PlatformAdminTexts.meaning(context, 'issues.pending_approvals', means),
          ),
        ],
      ),
    );
  }

  Widget _title(BuildContext context) {
    final String name = health.isUnattributed
        ? getTranslated('platform_admin_unattributed', context)!
        : PlatformAdminTexts.marketName(context, health.market!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: robotoBold.copyWith(fontSize: 18)),
        if (health.isUnattributed && means['unattributed'] != null)
          Padding(
            padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall),
            child: Text(
              PlatformAdminTexts.meaning(context, 'unattributed', means)!,
              style: robotoRegular.copyWith(fontSize: 13.5, color: Theme.of(context).hintColor),
            ),
          ),
        if (!health.isUnattributed && health.legalEntity != null)
          Padding(
            padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall),
            child: Text(
              health.legalEntity!,
              style: robotoRegular.copyWith(fontSize: 13.5, color: Theme.of(context).hintColor),
            ),
          ),
      ],
    );
  }

  Widget _group(
    BuildContext context, {
    required String heading,
    required int connections,
    required String connectionsLabel,
    required int failing,
    required String? failingMeaning,
    required int late,
    required String? lateMeaning,
    required DateTime? lastSuccessAt,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading, style: robotoBold.copyWith(fontSize: 15)),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        _figure(context, label: connectionsLabel, value: connections),
        _figure(
          context,
          label: getTranslated('platform_admin_failing', context)!,
          value: failing,
          meaning: failingMeaning,
        ),
        _figure(context, label: getTranslated('platform_admin_late', context)!, value: late, meaning: lateMeaning),
        Padding(
          padding: const EdgeInsets.only(top: Dimensions.paddingSizeExtraSmall),
          child: Text(
            lastSuccessAt == null
                ? getTranslated('platform_admin_never_succeeded', context)!
                : '${getTranslated('platform_admin_last_success', context)!}: ${PlatformAdminTexts.moment(lastSuccessAt)}',
            style: robotoRegular.copyWith(fontSize: 13.5, color: Theme.of(context).hintColor),
          ),
        ),
      ],
    );
  }

  /// The events by who sent them, under the total the alert is raised on.
  Widget _webhooks(BuildContext context, PlatformWebhookHealth webhooks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          getTranslated('webhooks', context)!,
          style: robotoBold.copyWith(fontSize: 15),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        _figure(
          context,
          label: getTranslated('platform_admin_failed_webhook_events', context)!,
          value: webhooks.failedEvents,
          meaning: PlatformAdminTexts.meaning(context, 'integrations.webhooks.failed_events', means),
        ),
        _figure(
          context,
          label: getTranslated('platform_admin_failed_carrier_events', context)!,
          value: webhooks.failedCarrierEvents,
          meaning: PlatformAdminTexts.meaning(context, 'integrations.webhooks.failed_carrier_events', means),
        ),
        _figure(
          context,
          label: getTranslated('platform_admin_failed_payment_events', context)!,
          value: webhooks.failedPaymentEvents,
          meaning: PlatformAdminTexts.meaning(context, 'integrations.webhooks.failed_payment_events', means),
        ),
        _figure(
          context,
          label: getTranslated('platform_admin_failed_shop_deliveries', context)!,
          value: webhooks.failedShopDeliveries,
          meaning: PlatformAdminTexts.meaning(context, 'integrations.webhooks.failed_shop_deliveries', means),
        ),
      ],
    );
  }

  /// One count, drawn the way every other figure of this shell is drawn
  /// (`PlatformFigureRow`), with the server's sentence under it when there is
  /// one.
  ///
  /// No colour and no word for how bad a number is: the thresholds belong to
  /// whoever is watching, and this card has no ruling on when a count becomes
  /// an incident. The border says there is something to look at; the figures
  /// say what.
  Widget _figure(BuildContext context, {required String label, required int value, String? meaning}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PlatformFigureRow(label: label, value: '$value'),
        if (meaning != null)
          Padding(
            padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraSmall),
            child: Text(
              meaning,
              style: robotoRegular.copyWith(fontSize: 12.5, color: Theme.of(context).hintColor),
            ),
          ),
      ],
    );
  }
}
