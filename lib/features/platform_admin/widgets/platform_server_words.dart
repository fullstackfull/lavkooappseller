import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The words the platform administration's API answers in its own spelling or in English, in the reader's language.
///
/// A word this build does not know is shown as it came: a name falls back to itself, and a sentence to the server's own.
abstract final class PlatformServerWords {
  /// What a figure of the health page means.
  static String figure(
          BuildContext context, String word, String fromTheServer) =>
      _isRead(context)
          ? fromTheServer
          : switch (word) {
              'payments.reconciliation_breaks' => getTranslated(
                  'platform_admin_means_payments_reconciliation_breaks',
                  context)!,
              'payments.stuck_attempts' => getTranslated(
                  'platform_admin_means_payments_stuck_attempts', context)!,
              'integrations.channels.failing_resources' => getTranslated(
                  'platform_admin_means_integrations_channels_failing_resources',
                  context)!,
              'integrations.channels.late_resources' => getTranslated(
                  'platform_admin_means_integrations_channels_late_resources',
                  context)!,
              'integrations.carriers.failing_capabilities' => getTranslated(
                  'platform_admin_means_integrations_carriers_failing_capabilities',
                  context)!,
              'integrations.carriers.late_capabilities' => getTranslated(
                  'platform_admin_means_integrations_carriers_late_capabilities',
                  context)!,
              'issues.open_shop_issues' => getTranslated(
                  'platform_admin_means_issues_open_shop_issues', context)!,
              'issues.pending_approvals' => getTranslated(
                  'platform_admin_means_issues_pending_approvals', context)!,
              'integrations.books.queued_postings' => getTranslated(
                  'platform_admin_means_integrations_books_queued_postings',
                  context)!,
              'integrations.books.postings_needing_a_person' => getTranslated(
                  'platform_admin_means_integrations_books_postings_needing_a_person',
                  context)!,
              'integrations.books.overdue_postings' => getTranslated(
                  'platform_admin_means_integrations_books_overdue_postings',
                  context)!,
              'integrations.webhooks.failed_events' => getTranslated(
                  'platform_admin_means_integrations_webhooks_failed_events',
                  context)!,
              'integrations.webhooks.failed_carrier_events' => getTranslated(
                  'platform_admin_means_integrations_webhooks_failed_carrier_events',
                  context)!,
              'integrations.webhooks.failed_payment_events' => getTranslated(
                  'platform_admin_means_integrations_webhooks_failed_payment_events',
                  context)!,
              'integrations.webhooks.failed_shop_deliveries' => getTranslated(
                  'platform_admin_means_integrations_webhooks_failed_shop_deliveries',
                  context)!,
              'unattributed' =>
                getTranslated('platform_admin_means_unattributed', context)!,
              _ => fromTheServer,
            };

  /// What an alert says, without its number.
  static String alert(
          BuildContext context, String word, String fromTheServer) =>
      _isRead(context)
          ? fromTheServer
          : switch (word) {
              'legal_not_ready' => getTranslated(
                  'platform_admin_alert_says_legal_not_ready', context)!,
              'stock_zero' =>
                getTranslated('platform_admin_alert_says_stock_zero', context)!,
              'stock_oversold' => getTranslated(
                  'platform_admin_alert_says_stock_oversold', context)!,
              'orders_pending_too_long' => getTranslated(
                  'platform_admin_alert_says_orders_pending_too_long',
                  context)!,
              'payments_stuck' => getTranslated(
                  'platform_admin_alert_says_payments_stuck', context)!,
              'payments_unreconciled' => getTranslated(
                  'platform_admin_alert_says_payments_unreconciled', context)!,
              'channels_failing' => getTranslated(
                  'platform_admin_alert_says_channels_failing', context)!,
              'carriers_failing' => getTranslated(
                  'platform_admin_alert_says_carriers_failing', context)!,
              'shop_issues_open' => getTranslated(
                  'platform_admin_alert_says_shop_issues_open', context)!,
              'approvals_pending' => getTranslated(
                  'platform_admin_alert_says_approvals_pending', context)!,
              'webhooks_failing' => getTranslated(
                  'platform_admin_alert_says_webhooks_failing', context)!,
              'books_need_a_person' => getTranslated(
                  'platform_admin_alert_says_books_need_a_person', context)!,
              _ => fromTheServer,
            };

  static String issueStatus(BuildContext context, String word) =>
      switch (word) {
        'open' => getTranslated('platform_admin_issue_status_open', context)!,
        'close' => getTranslated('platform_admin_issue_status_close', context)!,
        'pending' =>
          getTranslated('platform_admin_issue_status_pending', context)!,
        _ => word,
      };

  static String issuePriority(BuildContext context, String word) =>
      switch (word.toLowerCase()) {
        'low' => getTranslated('platform_admin_issue_priority_low', context)!,
        'medium' =>
          getTranslated('platform_admin_issue_priority_medium', context)!,
        'high' => getTranslated('platform_admin_issue_priority_high', context)!,
        'urgent' =>
          getTranslated('platform_admin_issue_priority_urgent', context)!,
        _ => word,
      };

  static String issueType(BuildContext context, String word) => switch (word) {
        'Website problem' =>
          getTranslated('platform_admin_issue_type_website_problem', context)!,
        'Partner request' =>
          getTranslated('platform_admin_issue_type_partner_request', context)!,
        'Complaint' =>
          getTranslated('platform_admin_issue_type_complaint', context)!,
        'Info inquiry' =>
          getTranslated('platform_admin_issue_type_info_inquiry', context)!,
        _ => word,
      };

  /// What a setting of a market is for.
  static String settingMeans(
          BuildContext context, String word, String fromTheServer) =>
      _isRead(context)
          ? fromTheServer
          : switch (word) {
              'support_telephone' => getTranslated(
                  'platform_admin_setting_means_support_telephone', context)!,
              'delivery_window' => getTranslated(
                  'platform_admin_setting_means_delivery_window', context)!,
              'order_note_template' => getTranslated(
                  'platform_admin_setting_means_order_note_template', context)!,
              _ => fromTheServer,
            };

  static String settingNotHere(BuildContext context, String word) =>
      switch (word) {
        'currency' =>
          getTranslated('platform_admin_setting_not_here_currency', context)!,
        'active' =>
          getTranslated('platform_admin_setting_not_here_active', context)!,
        'lifecycle' =>
          getTranslated('platform_admin_setting_not_here_lifecycle', context)!,
        'legal_entity' => getTranslated(
            'platform_admin_setting_not_here_legal_entity', context)!,
        'tax' => getTranslated('platform_admin_setting_not_here_tax', context)!,
        'commission' =>
          getTranslated('platform_admin_setting_not_here_commission', context)!,
        'payment_gateways' => getTranslated(
            'platform_admin_setting_not_here_payment_gateways', context)!,
        'theme' =>
          getTranslated('platform_admin_setting_not_here_theme', context)!,
        _ => word,
      };

  /// Why something is not among the settings of a market.
  static String settingWhyNot(
          BuildContext context, String word, String fromTheServer) =>
      _isRead(context)
          ? fromTheServer
          : switch (word) {
              'currency' => getTranslated(
                  'platform_admin_setting_why_not_currency', context)!,
              'active' => getTranslated(
                  'platform_admin_setting_why_not_active', context)!,
              'lifecycle' => getTranslated(
                  'platform_admin_setting_why_not_lifecycle', context)!,
              'legal_entity' => getTranslated(
                  'platform_admin_setting_why_not_legal_entity', context)!,
              'tax' =>
                getTranslated('platform_admin_setting_why_not_tax', context)!,
              'commission' => getTranslated(
                  'platform_admin_setting_why_not_commission', context)!,
              'payment_gateways' => getTranslated(
                  'platform_admin_setting_why_not_payment_gateways', context)!,
              'theme' =>
                getTranslated('platform_admin_setting_why_not_theme', context)!,
              _ => fromTheServer,
            };

  /// What a task of a shop allows.
  static String taskMeans(
          BuildContext context, String word, String fromTheServer) =>
      _isRead(context)
          ? fromTheServer
          : switch (word) {
              'payouts.request' => getTranslated(
                  'platform_admin_task_means_payouts_request', context)!,
              'promotions.manage' => getTranslated(
                  'platform_admin_task_means_promotions_manage', context)!,
              'staff.manage' => getTranslated(
                  'platform_admin_task_means_staff_manage', context)!,
              _ => fromTheServer,
            };

  /// Why a task is not one the platform decides on.
  static String taskWhyNot(
          BuildContext context, String word, String fromTheServer) =>
      _isRead(context)
          ? fromTheServer
          : switch (word) {
              'unsent_sales.write_off' => getTranslated(
                  'platform_admin_task_why_not_unsent_sales_write_off',
                  context)!,
              'products.view' => getTranslated(
                  'platform_admin_task_why_not_products_view', context)!,
              'orders.view' => getTranslated(
                  'platform_admin_task_why_not_orders_view', context)!,
              'finance.view' => getTranslated(
                  'platform_admin_task_why_not_finance_view', context)!,
              'reviews.view' => getTranslated(
                  'platform_admin_task_why_not_reviews_view', context)!,
              'products.manage' => getTranslated(
                  'platform_admin_task_why_not_products_manage', context)!,
              'orders.manage' => getTranslated(
                  'platform_admin_task_why_not_orders_manage', context)!,
              'inventory.manage' => getTranslated(
                  'platform_admin_task_why_not_inventory_manage', context)!,
              'shop_settings.manage' => getTranslated(
                  'platform_admin_task_why_not_shop_settings_manage', context)!,
              _ => fromTheServer,
            };

  static String setting(BuildContext context, String word) => switch (word) {
        'support_telephone' =>
          getTranslated('platform_admin_setting_support_telephone', context)!,
        'delivery_window' =>
          getTranslated('platform_admin_setting_delivery_window', context)!,
        'order_note_template' =>
          getTranslated('platform_admin_setting_order_note_template', context)!,
        _ => word,
      };

  static String task(BuildContext context, String word) => switch (word) {
        'payouts.request' => getTranslated('payouts.request', context)!,
        'promotions.manage' => getTranslated('promotions.manage', context)!,
        'staff.manage' => getTranslated('staff.manage', context)!,
        'products.view' => getTranslated('products.view', context)!,
        'orders.view' => getTranslated('orders.view', context)!,
        'finance.view' => getTranslated('finance.view', context)!,
        'reviews.view' => getTranslated('reviews.view', context)!,
        'products.manage' => getTranslated('products.manage', context)!,
        'orders.manage' => getTranslated('orders.manage', context)!,
        'unsent_sales.write_off' =>
          getTranslated('unsent_sales.write_off', context)!,
        'inventory.manage' => getTranslated('inventory.manage', context)!,
        'shop_settings.manage' =>
          getTranslated('shop_settings.manage', context)!,
        _ => word,
      };

  /// The server explains in English only.
  static bool _isRead(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'en';
}
