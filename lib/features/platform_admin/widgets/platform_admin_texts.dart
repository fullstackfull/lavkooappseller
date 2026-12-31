import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_server_words.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_audit_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_device_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_mfa_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_sales_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_product_models.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_market_name.dart';

/// The words of the platform admin shell, chosen by the codes the API speaks in.
///
/// The API's own error messages are plain English for a person reading a log and
/// are never shown. The sentence of an alert is shown only as detail under its
/// translated title, because the count of what is wrong is only in it. Every key
/// is written out where it is used, so that the translation check can see it.
abstract final class PlatformAdminTexts {
  /// An amount digit for digit as the server wrote it, with its thousands set apart and its [currency] before it. It is
  /// never worked with. A [language] that writes amounts in a way of its own has its marks, and the currency behind.
  static String money(String amount, String? currency,
      {required String? language}) {
    final String written = amount.replaceFirstMapped(
        RegExp(r'\d+'), (Match whole) => whole[0]!.replaceAll(RegExp(r'\B(?=(\d{3})+$)'), ','));

    return AmountInWords.besideItsMark(
            AmountInWords.figure(written, language: language),
            mark: currency ?? '',
            language: language) ??
        (currency == null ? written : '$currency $written');
  }

  static final RegExp _codeBehind = RegExp(r'^([-\u2212]?[\d,.]+)\s*([A-Z]{3})$');

  /// An amount the server wrote together with its currency, digit for digit, with the code before it as everywhere in the app. For a
  /// [language] that writes amounts in a way of its own the server has written it that way, with the code behind.
  static String codeFirst(String amount, {required String? language}) =>
      AmountInWords.hasMarksOfItsOwn(language)
          ? amount
          : amount.replaceFirstMapped(_codeBehind,
              (Match parts) => '${parts[2]} ${parts[1]}');

  /// A moment, in the zone of the phone, as the rest of the app writes one.
  static String moment(DateTime moment) => DateConverter.formatTimeDateShort(moment);

  /// The market chip, and the name of a market on its card: as the platform calls it, then as this app does, and by its code when neither names it.
  static String marketName(BuildContext context, String code) {
    final String? own = _ownMarketName(context, code);
    final ServedMarketName? served =
        Provider.of<PlatformAdminController?>(context, listen: false)?.marketInfo(code)?.servedName;

    return (served == null
            ? own
            : served.inLanguage(Localizations.maybeLocaleOf(context)?.languageCode, orOwn: own)) ??
        code;
  }

  static String? _ownMarketName(BuildContext context, String code) => switch (code) {
        'SA' => getTranslated('platform_admin_market_sa', context),
        'AE' => getTranslated('platform_admin_market_ae', context),
        'KW' => getTranslated('platform_admin_market_kw', context),
        'QA' => getTranslated('platform_admin_market_qa', context),
        'BH' => getTranslated('platform_admin_market_bh', context),
        'OM' => getTranslated('platform_admin_market_om', context),
        'IQ' => getTranslated('market_iraq', context),
        'SY' => getTranslated('market_syria', context),
        'IT' => getTranslated('market_italy', context),
        'FR' => getTranslated('market_france', context),
        _ => null,
      };

  /// The chip that means every market the viewer may see: all of them for the
  /// platform owner, and only their own for anyone else.
  static String allMarkets(BuildContext context, {required bool restricted}) => restricted
      ? getTranslated('platform_admin_my_markets', context)!
      : getTranslated('platform_admin_all_markets', context)!;

  /// An order status in the words the seller app already uses for it. A status the
  /// app has never heard of is written out from its own name.
  static String orderStatus(BuildContext context, String status) => switch (status) {
        'pending' => getTranslated('pending', context)!,
        'confirmed' => getTranslated('confirmed', context)!,
        'processing' => getTranslated('processing', context)!,
        'out_for_delivery' => getTranslated('out_for_delivery', context)!,
        'delivered' => getTranslated('delivered', context)!,
        'returned' => getTranslated('returned', context)!,
        'failed' => getTranslated('failed', context)!,
        'canceled' => getTranslated('canceled', context)!,
        _ => status.toTitleCase(),
      };

  /// Where a refund request stands, in the reader's language. The four the server
  /// can send are `pending`, `approved`, `rejected` and `refunded`; a word a later
  /// server adds is shown as the word it sent.
  static String returnStatus(BuildContext context, String status) => switch (status) {
        'pending' => getTranslated('pending', context)!,
        'approved' => getTranslated('approved', context)!,
        'rejected' => getTranslated('rejected', context)!,
        'refunded' => getTranslated('refunded', context)!,
        _ => status.toTitleCase(),
      };

  /// What a product's shelf says, in the reader's language, or nothing at all.
  ///
  /// Three answers and never two: oversold is below zero, out of stock is zero,
  /// low is at or under the limit with some left. [PlatformProductModel.low] and
  /// [PlatformProductModel.oversold] are the SERVER's readings and are used as
  /// they came, because the counts this list drills into were made from them;
  /// zero is read from the figure itself, which is the same figure the market's
  /// `stock_zero` count was made from.
  ///
  /// A product with enough on the shelf gets no word, because having stock is the
  /// absence of a problem and not a state worth labelling.
  static String? stockState(BuildContext context, PlatformProductModel product) {
    if (product.oversold) return getTranslated('platform_admin_product_oversold', context)!;
    if (product.stock == 0) return getTranslated('out_of_stock', context)!;
    if (product.low) return getTranslated('platform_admin_product_low', context)!;

    return null;
  }

  /// Where a product would ship from. A carrier is shown by its own code, which
  /// is what the platform calls it; the two answers that are not carriers are
  /// translated.
  static String fulfillmentSource(BuildContext context, String source) => switch (source) {
        'in_house' => getTranslated('platform_admin_fulfillment_in_house', context)!,
        'unknown' => getTranslated('platform_admin_fulfillment_unknown', context)!,
        _ => source,
      };

  /// The word for a product, wherever a row names one by its id alone. One
  /// reader for the one key, so that rewording it rewords every list at once.
  static String product(BuildContext context) => getTranslated('platform_admin_return_product', context)!;

  /// Where a shop's approval stands. The three the platform publishes are
  /// translated; a word this version has not heard of is shown as the platform's
  /// own, because guessing at it would be a claim about a shop.
  static String shopStatus(BuildContext context, String status) => switch (status) {
        'approved' => getTranslated('approved', context)!,
        'pending' => getTranslated('pending', context)!,
        'rejected' => getTranslated('rejected', context)!,
        _ => status,
      };

  /// Why a count of who may reach a market does not mean what it appears to.
  ///
  /// A market with nobody scoped to it and a market where scopes are switched off
  /// are opposite facts that look identical in a number, so the one that applies
  /// is said beside the figures. A reason this version has never heard of is
  /// shown as the server's own word for it.
  /// A fact the server states as true or false, in the reader's language.
  ///
  /// The two words are the app's existing ones, so this adds no wording of its
  /// own; what it adds is that one answer is rendered one way everywhere.
  static String yesOrNo(BuildContext context, bool answer) =>
      getTranslated(answer ? 'yes' : 'no', context)!;

  /// Why a market can or cannot be quoted a delivery charge, in the selling
  /// gate's own word for it.
  ///
  /// Every one of these is shown, `ready` included: a market that is ready
  /// because a method of its own is offered and one that is ready because
  /// nobody is asking yet are the same verdict for opposite reasons, and an
  /// operator acts on them differently. A word this version has not heard of is
  /// shown as the server said it, because inventing a sentence for it would be
  /// inventing the state it describes.
  static String deliveryReason(BuildContext context, String reason) => switch (reason) {
        'not_asked' => getTranslated('platform_admin_delivery_not_asked', context)!,
        'shipping_methods_are_not_kept_per_storefront_yet_so_every_market_reads_the_one_set' =>
          getTranslated('platform_admin_delivery_one_set_of_methods', context)!,
        'no_shipping_type_is_order_wise_so_a_delivery_charge_comes_from_the_products_and_not_from_a_method' =>
          getTranslated('platform_admin_delivery_charged_per_product', context)!,
        'ready' => getTranslated('platform_admin_delivery_ready', context)!,
        'no_shipping_method_of_this_storefront_is_one_a_customer_of_it_could_be_offered' =>
          getTranslated('platform_admin_delivery_no_method', context)!,
        _ => reason,
      };

  /// The activation state a market is recorded in, in the lifecycle's own word.
  ///
  /// A word this version has not heard of is shown as the server said it: a
  /// state the app cannot name is still a state the operator should see, and
  /// guessing at it would be inventing a verdict.
  static String lifecycleState(BuildContext context, String state) => switch (state) {
        'draft' => getTranslated('platform_admin_lifecycle_draft', context)!,
        'ready' => getTranslated('platform_admin_lifecycle_ready', context)!,
        'active' => getTranslated('active', context)!,
        'paused' => getTranslated('platform_admin_lifecycle_paused', context)!,
        _ => state,
      };

  /// How a paused market is stopped: what its visitors get instead of a shop.
  static String stopMode(BuildContext context, String mode) => switch (mode) {
        'browse_only' => getTranslated('platform_admin_stop_browse_only', context)!,
        'maintenance' => getTranslated('platform_admin_stop_maintenance', context)!,
        'redirect' => getTranslated('platform_admin_stop_redirect', context)!,
        _ => mode,
      };

  /// Why a market's pages do or do not have a theme, in the theme gate's own
  /// word, `ready` included and for the reason the delivery gate's is.
  static String themeReason(BuildContext context, String reason) => switch (reason) {
        'not_asked' => getTranslated('platform_admin_theme_not_asked', context)!,
        'ready' => getTranslated('platform_admin_theme_ready_reason', context)!,
        'no_theme_of_this_storefront_or_of_the_default_storefront_has_a_published_version' =>
          getTranslated('platform_admin_theme_no_published', context)!,
        _ => reason,
      };

  /// How a customer of a market reaches support, in the API's own word.
  ///
  /// There is one sentence today and it is a fact about the platform rather than
  /// a gap in the answer: one help desk serves every market. A word this version
  /// has not heard of is shown as the server said it.
  static String supportReason(BuildContext context, String reason) => switch (reason) {
        'customer_service_is_not_kept_per_market_on_this_installation' =>
          getTranslated('platform_admin_support_not_per_market', context)!,
        _ => reason,
      };

  /// Why a block of a market's configuration carries no figures.
  ///
  /// The "one set for the platform" word the server sends names campaigns, and
  /// it is sent for the marketplace accounts too, so the sentence here names
  /// neither: it says what the word means -- these are not kept per market --
  /// which is true of every block that carries it. Naming campaigns under the
  /// accounts would be a sentence the server did not say.
  static String? recordReason(BuildContext context, String? reason) => switch (reason) {
        null => null,
        'not_recorded' => getTranslated('platform_admin_record_not_kept', context)!,
        'campaigns_are_not_kept_per_market_so_every_market_reads_the_one_set' =>
          getTranslated('platform_admin_one_set_for_the_platform', context)!,
        _ => reason,
      };

  /// Why a block of a market's summary carries no figures at all.
  ///
  /// Each of these says that a question cannot be ASKED on this installation --
  /// the column, the ledger or the record is not there -- which is a different
  /// fact from a market that sold nothing, settled nothing or has no company.
  /// A zero in their place would be the one reading that is certainly false.
  static String? reportReason(BuildContext context, String? reason) => switch (reason) {
        null => null,
        'order_currency_not_recorded' => getTranslated('platform_admin_no_order_currency', context)!,
        'order_payment_not_recorded' => getTranslated('platform_admin_no_order_payment', context)!,
        'order_tax_not_recorded' => getTranslated('platform_admin_no_order_tax', context)!,
        'settlement_ledger_not_present' => getTranslated('platform_admin_no_settlement_ledger', context)!,
        'no_company_recorded_for_this_market' => getTranslated('platform_admin_no_legal_entity', context)!,
        _ => reason,
      };

  /// Why there is no one figure across the currencies.
  ///
  /// Both reasons name something the OWNER has not written down, not something
  /// the app could work out: the currency to convert into, a rate for every
  /// currency the window holds, where the rates came from and the day they are
  /// from. Anything missing and there is no figure, because an unlabelled total
  /// of six currencies looks like money and is none.
  static String? combinedReason(BuildContext context, String? reason) => switch (reason) {
        null => null,
        'no_conversion_rule_recorded' => getTranslated('platform_admin_no_conversion_rule', context)!,
        'no_conversion_rate_for_every_currency' =>
          getTranslated('platform_admin_no_conversion_rate', context)!,
        _ => reason,
      };

  /// The payment method money arrived through, as the market records it.
  ///
  /// Null is its OWN answer and not a missing one: these are the orders that
  /// record no method at all. Calling them "other" would put them with methods
  /// the market does take, and which methods it takes is the question the figure
  /// is read for.
  static String paymentMethod(BuildContext context, String? method) =>
      method ?? getTranslated('platform_admin_method_not_recorded', context)!;

  static String? marketScopeReason(BuildContext context, String? reason) => switch (reason) {
        null => null,
        'not_recorded' => getTranslated('platform_admin_scopes_not_recorded', context)!,
        'scopes_are_not_enforced_so_every_principal_reaches_every_market' =>
          getTranslated('platform_admin_scopes_not_enforced', context)!,
        _ => reason,
      };

  /// Why a market's list of promised stock is empty.
  ///
  /// An installation that keeps neither holds nor pools is told apart from a
  /// market that holds nothing: the first is a fact about the platform and the
  /// second about the market, and a reader who was shown one for the other would
  /// draw the wrong conclusion. A reason this version of the app has never heard
  /// of is shown as the server's own word for it rather than as "nothing here".
  static String inventoryEmpty(BuildContext context, String? reason) => switch (reason) {
        null => getTranslated('platform_admin_no_inventory', context)!,
        'inventory_not_recorded' => getTranslated('platform_admin_inventory_none_recorded', context)!,
        _ => reason,
      };

  /// What to say about a half of the promised-stock question this installation
  /// does not keep, so that a figure nobody can see is SAID and never drawn as a
  /// zero. Null while both halves are kept, or while neither is: with neither
  /// there are no rows to explain and [inventoryEmpty] says it instead.
  static String? inventoryUnrecordedHalf(BuildContext context, {required bool holds, required bool pools}) {
    if (holds == pools) return null;

    return holds
        ? getTranslated('platform_admin_pools_not_recorded', context)!
        : getTranslated('platform_admin_holds_not_recorded', context)!;
  }

  static String severity(BuildContext context, String severity) => switch (severity) {
        PlatformSeverity.critical => getTranslated('platform_admin_severity_critical', context)!,
        PlatformSeverity.warning => getTranslated('platform_admin_severity_warning', context)!,
        PlatformSeverity.info => getTranslated('platform_admin_severity_info', context)!,
        _ => severity.toTitleCase(),
      };

  /// What an alert says, with the number it counted. [fromTheServer] is what is left when this build does not know the alert.
  static String alertMessage(BuildContext context, String code, int? count, String fromTheServer) {
    final String words = PlatformServerWords.alert(context, code, fromTheServer);

    return words == fromTheServer || count == null || code == 'legal_not_ready' ? words : '$words: $count';
  }

  /// What a figure of the health page means, for one the server explains.
  static String? meaning(BuildContext context, String path, Map<String, String> fromTheServer) =>
      fromTheServer[path] == null ? null : PlatformServerWords.figure(context, path, fromTheServer[path]!);

  /// The name of a version of a design: a person's own words, or one of the two the server writes by itself.
  static String themeVersion(BuildContext context, String label) {
    final String? of = RegExp(r'^Draft of #(\d+)$').firstMatch(label)?.group(1);
    if (of != null) return '${getTranslated('platform_admin_theme_version_draft_of', context)!} #$of';
    final String? restored = RegExp(r'^Restored from #(\d+)$').firstMatch(label)?.group(1);
    if (restored != null) return '${getTranslated('platform_admin_theme_version_restored_from', context)!} #$restored';

    return switch (label) {
      'Imported' => getTranslated('platform_admin_theme_version_imported', context)!,
      'Initial draft' => getTranslated('platform_admin_theme_version_initial_draft', context)!,
      _ => label,
    };
  }

  /// What an alert is about, by its code. The API's own sentence is English only, and
  /// carries the count, so it is shown under this as detail and never parsed.
  static String alertTitle(BuildContext context, String code) => switch (code) {
        'legal_not_ready' => getTranslated('platform_admin_alert_legal_not_ready', context)!,
        'stock_zero' => getTranslated('platform_admin_alert_stock_zero', context)!,
        'stock_oversold' => getTranslated('platform_admin_alert_stock_oversold', context)!,
        'orders_pending_too_long' => getTranslated('platform_admin_alert_orders_pending_too_long', context)!,
        // The eight operational health signals (L-09). An operator who does not hold
        // the health capability never receives any of these, so a title for one is
        // never drawn for them.
        'payments_stuck' => getTranslated('platform_admin_alert_payments_stuck', context)!,
        'payments_unreconciled' => getTranslated('platform_admin_alert_payments_unreconciled', context)!,
        'channels_failing' => getTranslated('platform_admin_alert_channels_failing', context)!,
        'carriers_failing' => getTranslated('platform_admin_alert_carriers_failing', context)!,
        'books_need_a_person' => getTranslated('platform_admin_alert_books_need_a_person', context)!,
        'shop_issues_open' => getTranslated('platform_admin_alert_shop_issues_open', context)!,
        'approvals_pending' => getTranslated('platform_admin_alert_approvals_pending', context)!,
        'webhooks_failing' => getTranslated('platform_admin_alert_webhooks_failing', context)!,
        _ => code.toTitleCase(),
      };

  /// What the rows of a list have in common when an alert led to it, in the words that alert is titled with, so that
  /// the list says what the alert said. A condition the app has not heard of is written out from its own name.
  static String condition(BuildContext context, String condition) => switch (condition) {
        'zero_stock' => alertTitle(context, 'stock_zero'),
        'oversold' => alertTitle(context, 'stock_oversold'),
        'pending_too_long' => alertTitle(context, 'orders_pending_too_long'),
        'payment_stuck' => alertTitle(context, 'payments_stuck'),
        'webhook_failed' => alertTitle(context, 'webhooks_failing'),
        'open_issue' => alertTitle(context, 'shop_issues_open'),
        'awaiting_approval' => alertTitle(context, 'approvals_pending'),
        _ => condition.toTitleCase(),
      };

  /// What a list was narrowed to, said over its rows: the condition, and the one row when it is of one.
  static String narrowing(BuildContext context, PlatformListNarrowing narrowing) => listed(context, <String>[
        getTranslated('platform_admin_only_what_the_alert_counted', context)!,
        if (narrowing.condition != null) condition(context, narrowing.condition!),
        if (narrowing.id != null) '#${narrowing.id}',
      ]);

  /// What a phone is told about, by the name of the topic the server gave it: a market, the health of one, or what concerns
  /// everybody of its level.
  static String topic(BuildContext context, String topic) {
    const String ofThePlatform = 'lavkoo_pa_';
    const String ofHealth = '_health';
    if (!topic.startsWith(ofThePlatform)) return topic;

    final String name = topic.substring(ofThePlatform.length);
    final String? level = RegExp(r'^level_(\d+)$').firstMatch(name)?.group(1);
    if (level != null) return '${getTranslated('platform_admin_topic_level', context)!} $level';
    if (!name.endsWith(ofHealth)) return marketName(context, name.toUpperCase());

    final String market = marketName(context, name.substring(0, name.length - ofHealth.length).toUpperCase());

    return '${getTranslated('platform_admin_topic_health', context)!} $market';
  }

  /// A place an alert leads to, by the name its tab has.
  static String place(BuildContext context, PlatformAlertPlace place) => switch (place) {
        PlatformAlertPlace.market => getTranslated('platform_admin_open_market', context)!,
        PlatformAlertPlace.orders => getTranslated('orders', context)!,
        PlatformAlertPlace.returns => getTranslated('returns', context)!,
        PlatformAlertPlace.products => getTranslated('products', context)!,
        PlatformAlertPlace.inventory => getTranslated('inventory', context)!,
        PlatformAlertPlace.sellers => getTranslated('sellers', context)!,
      };

  /// What a line of the audit log says was done. An action the app has not heard of
  /// is shown as its own name, as the server wrote it: the log is evidence, and a name the app made up
  /// from it would be a different line.
  static String auditAction(BuildContext context, String action) => switch (action) {
        'alerts.acknowledge' => getTranslated('platform_admin_action_alerts_acknowledge', context)!,
        'auth.mfa' => getTranslated('platform_admin_action_auth_mfa', context)!,
        'auth.step_up' => getTranslated('platform_admin_action_auth_step_up', context)!,
        'configuration.view' => getTranslated('platform_admin_action_configuration_view', context)!,
        'device.forget' => getTranslated('platform_admin_action_device_forget', context)!,
        'devices.list' => getTranslated('platform_admin_action_devices_list', context)!,
        'devices.register' => getTranslated('platform_admin_action_devices_register', context)!,
        'exports.orders' => getTranslated('platform_admin_action_exports_orders', context)!,
        'health.view' => getTranslated('platform_admin_action_health_view', context)!,
        'inventory.view' => getTranslated('platform_admin_action_inventory_view', context)!,
        'logistics.view' => getTranslated('platform_admin_action_logistics_view', context)!,
        'market_notes.view' => getTranslated('platform_admin_action_market_notes_view', context)!,
        'market_notes.write' => getTranslated('platform_admin_action_market_notes_write', context)!,
        'market_settings.view' => getTranslated('platform_admin_action_market_settings_view', context)!,
        'market_settings.write' => getTranslated('platform_admin_action_market_settings_write', context)!,
        'orders.view' => getTranslated('platform_admin_action_orders_view', context)!,
        'products.view' => getTranslated('platform_admin_action_products_view', context)!,
        'reports.view' => getTranslated('platform_admin_action_reports_view', context)!,
        'returns.view' => getTranslated('platform_admin_action_returns_view', context)!,
        'seller_task_approvals.decide' => getTranslated('platform_admin_action_seller_task_approvals_decide', context)!,
        'seller_task_approvals.view' => getTranslated('platform_admin_action_seller_task_approvals_view', context)!,
        'sellers.view' => getTranslated('platform_admin_action_sellers_view', context)!,
        'stock_reviews.ask' => getTranslated('platform_admin_action_stock_reviews_ask', context)!,
        'stock_reviews.view' => getTranslated('platform_admin_action_stock_reviews_view', context)!,
        'support_issues.assign' => getTranslated('platform_admin_action_support_issues_assign', context)!,
        'support_issues.view' => getTranslated('platform_admin_action_support_issues_view', context)!,
        'auth.login' => getTranslated('platform_admin_action_auth_login', context)!,
        'auth.login_failed' => getTranslated('platform_admin_action_auth_login_failed', context)!,
        'auth.logout' => getTranslated('platform_admin_action_auth_logout', context)!,
        'me.view' => getTranslated('platform_admin_action_me_view', context)!,
        'sessions.list' => getTranslated('platform_admin_action_sessions_list', context)!,
        'session.revoke' => getTranslated('platform_admin_action_session_revoke', context)!,
        'markets.view' => getTranslated('platform_admin_action_markets_view', context)!,
        'overview.view' => getTranslated('platform_admin_action_overview_view', context)!,
        'alerts.view' => getTranslated('platform_admin_action_alerts_view', context)!,
        'alerts.entities' => getTranslated('platform_admin_action_alerts_entities', context)!,
        'audit_logs.view' => getTranslated('platform_admin_action_audit_logs_view', context)!,
        'grant.created' => getTranslated('platform_admin_action_grant_created', context)!,
        'grant.updated' => getTranslated('platform_admin_action_grant_updated', context)!,
        'grant.reactivated' => getTranslated('platform_admin_action_grant_reactivated', context)!,
        'grant.revoked' => getTranslated('platform_admin_action_grant_revoked', context)!,
        'tokens.revoked' => getTranslated('platform_admin_action_tokens_revoked', context)!,
        'auth.mfa_challenge' => getTranslated('platform_admin_action_auth_mfa_challenge', context)!,
        'auth.mfa_failed' => getTranslated('platform_admin_action_auth_mfa_failed', context)!,
        'auth.mfa_locked' => getTranslated('platform_admin_action_auth_mfa_locked', context)!,
        'mfa.recovery_code_used' => getTranslated('platform_admin_action_mfa_recovery_code_used', context)!,
        'sessions.end_others' => getTranslated('platform_admin_action_sessions_end_others', context)!,
        'session.evicted' => getTranslated('platform_admin_action_session_evicted', context)!,
        'session.idle_ended' => getTranslated('platform_admin_action_session_idle_ended', context)!,
        'session.grant_expired' => getTranslated('platform_admin_action_session_grant_expired', context)!,
        'audit.pruned' => getTranslated('platform_admin_action_audit_pruned', context)!,
        'mfa.enrolled' => getTranslated('platform_admin_action_mfa_enrolled', context)!,
        'mfa.confirmed' => getTranslated('platform_admin_action_mfa_confirmed', context)!,
        'mfa.confirm_failed' => getTranslated('platform_admin_action_mfa_confirm_failed', context)!,
        'mfa.reset' => getTranslated('platform_admin_action_mfa_reset', context)!,
        'mfa.status' => getTranslated('platform_admin_action_mfa_status', context)!,
        'own_products.view' => getTranslated('platform_admin_action_own_products_view', context)!,
        'own_products.one' => getTranslated('platform_admin_action_own_products_one', context)!,
        'own_products.draft' => getTranslated('platform_admin_action_own_products_draft', context)!,
        'own_products.words' => getTranslated('platform_admin_action_own_products_words', context)!,
        'own_products.picture' => getTranslated('platform_admin_action_own_products_picture', context)!,
        'own_products.visibility' => getTranslated('platform_admin_action_own_products_visibility', context)!,
        'order_steps.view' => getTranslated('platform_admin_action_order_steps_view', context)!,
        'order_steps.move' => getTranslated('platform_admin_action_order_steps_move', context)!,
        'support_issues.status' => getTranslated('platform_admin_action_support_issues_status', context)!,
        'order_delivery.view' => getTranslated('platform_admin_action_order_delivery_view', context)!,
        'order_delivery.record' => getTranslated('platform_admin_action_order_delivery_record', context)!,
        'order_cancellation.view' => getTranslated('platform_admin_action_order_cancellation_view', context)!,
        'order_cancellation.record' => getTranslated('platform_admin_action_order_cancellation_record', context)!,
        'order_rider.view' => getTranslated('platform_admin_action_order_rider_view', context)!,
        'order_rider.appoint' => getTranslated('platform_admin_action_order_rider_appoint', context)!,
        'offline_payment.view' => getTranslated('platform_admin_action_offline_payment_view', context)!,
        'offline_payment.confirm' => getTranslated('platform_admin_action_offline_payment_confirm', context)!,
        'customer_answers.view' => getTranslated('platform_admin_action_customer_answers_view', context)!,
        'customer_answers.write' => getTranslated('platform_admin_action_customer_answers_write', context)!,
        'market_readiness.view' => getTranslated('platform_admin_action_market_readiness_view', context)!,
        'banners.view' => getTranslated('platform_admin_action_banners_view', context)!,
        'banners.draft' => getTranslated('platform_admin_action_banners_draft', context)!,
        'banners.words' => getTranslated('platform_admin_action_banners_words', context)!,
        'banners.picture' => getTranslated('platform_admin_action_banners_picture', context)!,
        'banners.visibility' => getTranslated('platform_admin_action_banners_visibility', context)!,
        'coupon_drafts.view' => getTranslated('platform_admin_action_coupon_drafts_view', context)!,
        'coupon_drafts.write' => getTranslated('platform_admin_action_coupon_drafts_write', context)!,
        'campaign_drafts.view' => getTranslated('platform_admin_action_campaign_drafts_view', context)!,
        'campaign_drafts.write' => getTranslated('platform_admin_action_campaign_drafts_write', context)!,
        'themes.view' => getTranslated('platform_admin_action_themes_view', context)!,
        'theme_versions.view' => getTranslated('platform_admin_action_theme_versions_view', context)!,
        'theme_draft.view' => getTranslated('platform_admin_action_theme_draft_view', context)!,
        'theme_section.view' => getTranslated('platform_admin_action_theme_section_view', context)!,
        'theme_look.view' => getTranslated('platform_admin_action_theme_look_view', context)!,
        'theme_pictures.view' => getTranslated('platform_admin_action_theme_pictures_view', context)!,
        'theme_preview.view' => getTranslated('platform_admin_action_theme_preview_view', context)!,
        'theme_starts.view' => getTranslated('platform_admin_action_theme_starts_view', context)!,
        'theme_starts.begin' => getTranslated('platform_admin_action_theme_starts_begin', context)!,
        'theme_parts.view' => getTranslated('platform_admin_action_theme_parts_view', context)!,
        'theme_parts.add' => getTranslated('platform_admin_action_theme_parts_add', context)!,
        'theme_draft.start' => getTranslated('platform_admin_action_theme_draft_start', context)!,
        'theme_draft.step' => getTranslated('platform_admin_action_theme_draft_step', context)!,
        'theme_section.words' => getTranslated('platform_admin_action_theme_section_words', context)!,
        'theme_pictures.keep' => getTranslated('platform_admin_action_theme_pictures_keep', context)!,
        'theme_draft.order' => getTranslated('platform_admin_action_theme_draft_order', context)!,
        'theme_section.visibility' => getTranslated('platform_admin_action_theme_section_visibility', context)!,
        'theme_look.write' => getTranslated('platform_admin_action_theme_look_write', context)!,
        'own_products.details' => getTranslated('platform_admin_action_own_products_details', context)!,
        'own_products.figures' => getTranslated('platform_admin_action_own_products_figures', context)!,
        'own_products.price' => getTranslated('platform_admin_action_own_products_price', context)!,
        'own_products.stock' => getTranslated('platform_admin_action_own_products_stock', context)!,
        'offers.view' => getTranslated('platform_admin_action_offers_view', context)!,
        'offers.one' => getTranslated('platform_admin_action_offers_one', context)!,
        'offers.draft' => getTranslated('platform_admin_action_offers_draft', context)!,
        'offers.change' => getTranslated('platform_admin_action_offers_change', context)!,
        'offers.products' => getTranslated('platform_admin_action_offers_products', context)!,
        'offers.switch' => getTranslated('platform_admin_action_offers_switch', context)!,
        'coupons.view' => getTranslated('platform_admin_action_coupons_view', context)!,
        'coupons.change' => getTranslated('platform_admin_action_coupons_change', context)!,
        'coupons.switch' => getTranslated('platform_admin_action_coupons_switch', context)!,
        'product_sets.view' => getTranslated('platform_admin_action_product_sets_view', context)!,
        'product_sets.one' => getTranslated('platform_admin_action_product_sets_one', context)!,
        'product_sets.draft' => getTranslated('platform_admin_action_product_sets_draft', context)!,
        'product_sets.change' => getTranslated('platform_admin_action_product_sets_change', context)!,
        'product_sets.switch' => getTranslated('platform_admin_action_product_sets_switch', context)!,
        'theme_publication.view' => getTranslated('platform_admin_action_theme_publication_view', context)!,
        'theme_publication.publish' => getTranslated('platform_admin_action_theme_publication_publish', context)!,
        'theme_versions.keep' => getTranslated('platform_admin_action_theme_versions_keep', context)!,
        'commerce.collection_created' => getTranslated('platform_admin_action_product_sets_draft', context)!,
        'commerce.collection_updated' => getTranslated('platform_admin_action_product_sets_change', context)!,
        'theme_versions.restore' => getTranslated('platform_admin_action_theme_versions_restore', context)!,
        _ => action,
      };

  /// Who a line of the audit log is about: this admin, another, or the operator at the console.
  static String auditActor(BuildContext context, PlatformAuditLine line, {required int? me}) {
    final int? adminId = line.adminId;
    if (adminId == null) return getTranslated('platform_admin_audit_operator', context)!;
    if (adminId == me) return getTranslated('platform_admin_audit_you', context)!;

    return '${getTranslated('platform_admin_audit_admin', context)!} $adminId';
  }

  /// A window of days, written the way a chip says it.
  static String windowLabel(BuildContext context, int days) => switch (days) {
        7 => getTranslated('platform_admin_window_7', context)!,
        30 => getTranslated('platform_admin_window_30', context)!,
        92 => getTranslated('platform_admin_window_92', context)!,
        _ => '$days ${getTranslated('platform_admin_window_days', context)!}',
      };

  /// The days the overview counted, as the server resolved them.
  static String windowSummary(BuildContext context, PlatformWindowModel window) {
    final bool hasDates = window.from.isNotEmpty && window.to.isNotEmpty;
    final String days = windowLabel(context, window.days);
    if (!hasDates) return days;

    return listed(context, <String>[
      '${DateConverter.stringToLocalDateOnly(window.from)} \u2013 ${DateConverter.stringToLocalDateOnly(window.to)}',
      days,
    ]);
  }

  /// How old figures are, and where it matters that they are kept from an earlier look.
  static String age(BuildContext context, DateTime? moment, {bool isSaved = false}) => listed(context, <String?>[
        if (isSaved) getTranslated('platform_admin_saved_copy', context),
        if (moment != null) '${getTranslated('platform_admin_updated', context)!} ${DayNames.ago(context, moment)}',
      ]);

  /// Why there is no sales figure.
  static String noSales(BuildContext context, PlatformSalesSummary sales) => switch (sales.reason) {
        'order_currency_not_recorded' => getTranslated('platform_admin_sales_order_currency_not_recorded', context)!,
        _ => getTranslated('platform_admin_sales_not_shown', context)!,
      };

  static String failureTitle(BuildContext context, PlatformAdminFailure failure) => switch (failure.kind) {
        PlatformAdminFailureKind.network => getTranslated('connection_failed_title', context)!,
        PlatformAdminFailureKind.marketNotAllowed => getTranslated('platform_admin_market_not_allowed', context)!,
        PlatformAdminFailureKind.capabilityNotAllowed =>
          getTranslated('platform_admin_capability_not_allowed', context)!,
        PlatformAdminFailureKind.notAvailable => getTranslated('platform_admin_not_available', context)!,
        PlatformAdminFailureKind.notReady => getTranslated('platform_admin_not_ready', context)!,
        PlatformAdminFailureKind.appTooOld => getTranslated('platform_admin_app_too_old', context)!,
        PlatformAdminFailureKind.throttled => _tryAgain(context, failure),
        PlatformAdminFailureKind.unauthenticated => getTranslated('platform_admin_session_ended', context)!,
        PlatformAdminFailureKind.stepUpRequired => getTranslated('platform_admin_step_up_required', context)!,
        PlatformAdminFailureKind.levelNotAllowed => getTranslated('platform_admin_level_not_allowed', context)!,
        PlatformAdminFailureKind.orderMarketNotRecorded =>
          getTranslated('platform_admin_export_market_not_recorded', context)!,
        PlatformAdminFailureKind.orderLegalEntityNotRecorded =>
          getTranslated('platform_admin_orders_company_not_recorded', context)!,
        PlatformAdminFailureKind.alertNotFound => getTranslated('platform_admin_alert_over', context)!,
        PlatformAdminFailureKind.notFound => getTranslated('platform_admin_row_not_found', context)!,
        PlatformAdminFailureKind.panelPermissionMissing =>
          getTranslated('platform_admin_panel_permission_missing', context)!,
        PlatformAdminFailureKind.notPossible => notPossible(context, failure.reason),
        PlatformAdminFailureKind.themeDraftChanged => getTranslated('platform_admin_theme_draft_changed', context)!,
        PlatformAdminFailureKind.changedMeanwhile => _changedMeanwhile(context, failure.code),
        PlatformAdminFailureKind.invalidFields => getTranslated('platform_admin_invalid_fields', context)!,
        PlatformAdminFailureKind.sessionNotFound ||
        PlatformAdminFailureKind.deviceNotFound ||
        PlatformAdminFailureKind.invalidRequest ||
        PlatformAdminFailureKind.server ||
        PlatformAdminFailureKind.malformed =>
          getTranslated('something_went_wrong', context)!,
      };

  /// What changed before the act arrived, by the code of the conflict.
  static String _changedMeanwhile(BuildContext context, String? code) => switch (code) {
        'product_price_changed' => getTranslated('platform_admin_price_changed_meanwhile', context)!,
        'product_stock_changed' => getTranslated('platform_admin_stock_changed_meanwhile', context)!,
        'offer_changed' => getTranslated('platform_admin_offer_changed_meanwhile', context)!,
        'coupon_changed' => getTranslated('platform_admin_coupon_changed_meanwhile', context)!,
        'product_set_changed' => getTranslated('platform_admin_set_changed_meanwhile', context)!,
        'theme_version_changed' => getTranslated('platform_admin_theme_version_changed_meanwhile', context)!,
        'support_issue_changed' => getTranslated('platform_admin_issue_changed_meanwhile', context)!,
        _ => getTranslated('platform_admin_theme_draft_in_use_changed', context)!,
      };

  /// The rule that stood in the way of an act, by the word the API has for it.
  static String notPossible(BuildContext context, String? reason) => switch (reason) {
        'product_has_no_price' => getTranslated('platform_admin_not_possible_product_price', context)!,
        'product_is_not_approved' => getTranslated('platform_admin_not_possible_product_approval', context)!,
        'product_has_all_its_pictures' => getTranslated('platform_admin_not_possible_product_pictures', context)!,
        'order_status_changed_meanwhile' => getTranslated('platform_admin_not_possible_order_changed', context)!,
        'not_a_step_forward' => getTranslated('platform_admin_not_possible_order_step', context)!,
        'banner_also_runs_in_another_market' =>
          getTranslated('platform_admin_not_possible_banner_elsewhere', context)!,
        'popup_would_replace_one_of_another_market' => getTranslated('platform_admin_not_possible_popup', context)!,
        'markets_do_not_have_banners_of_their_own' ||
        'markets_do_not_have_coupons_of_their_own' ||
        'markets_do_not_have_campaigns_of_their_own' ||
        'markets_do_not_have_offers_of_their_own' ||
        'markets_do_not_have_themes_of_their_own' =>
          getTranslated('platform_admin_not_possible_markets_together', context)!,
        'campaigns_are_not_installed' => getTranslated('platform_admin_not_possible_no_campaigns', context)!,
        'theme_draft_is_there_already' => getTranslated('platform_admin_not_possible_draft_exists', context)!,
        'theme_has_no_published_version' =>
          getTranslated('platform_admin_not_possible_nothing_published', context)!,
        'market_has_a_theme_of_its_own' => getTranslated('platform_admin_not_possible_has_a_theme', context)!,
        'the_theme_could_not_be_copied' => getTranslated('platform_admin_not_possible_theme_copy', context)!,
        'section_does_not_fit_the_page' => getTranslated('platform_admin_not_possible_section_page', context)!,
        'nothing_to_undo_or_redo' => getTranslated('platform_admin_not_possible_nothing_to_undo', context)!,
        'colours_cannot_be_read_on_each_other' => getTranslated('platform_admin_not_possible_colours', context)!,
        'product_is_priced_by_its_files' =>
          getTranslated('platform_admin_not_possible_product_files', context)!,
        'discount_is_not_below_the_price' =>
          getTranslated('platform_admin_not_possible_discount', context)!,
        'price_is_zero' =>
          getTranslated('platform_admin_not_possible_price_zero', context)!,
        'product_is_not_counted' =>
          getTranslated('platform_admin_not_possible_not_counted', context)!,
        'stock_is_set_by_the_warehouse_sync' =>
          getTranslated('platform_admin_not_possible_warehouse_stock', context)!,
        'stock_is_below_what_is_held' =>
          getTranslated('platform_admin_not_possible_stock_held', context)!,
        'product_variant_not_found' =>
          getTranslated('platform_admin_not_possible_variant', context)!,
        'adjustment_would_make_stock_negative' =>
          getTranslated('platform_admin_not_possible_stock_negative', context)!,
        'stock_change_could_not_be_written_down' =>
          getTranslated('platform_admin_not_possible_stock_not_recorded', context)!,
        'product_has_no_unit' =>
          getTranslated('platform_admin_not_possible_no_unit', context)!,
        'offer_also_runs_in_another_market' =>
          getTranslated('platform_admin_not_possible_offer_elsewhere', context)!,
        'offer_would_replace_one_of_another_market' =>
          getTranslated('platform_admin_not_possible_offer_replaces', context)!,
        'product_is_not_sold_in_this_market' =>
          getTranslated('platform_admin_not_possible_product_not_sold', context)!,
        'offer_has_ended' =>
          getTranslated('platform_admin_not_possible_offer_ended', context)!,
        'offer_has_no_products' =>
          getTranslated('platform_admin_not_possible_offer_empty', context)!,
        'coupon_is_changed_on_the_web' =>
          getTranslated('platform_admin_not_possible_coupon_on_the_web', context)!,
        'coupon_market_has_no_active_currency' =>
          getTranslated('platform_admin_not_possible_no_currency', context)!,
        'coupon_has_ended' =>
          getTranslated('platform_admin_not_possible_coupon_ended', context)!,
        'product_set_belongs_to_every_market' =>
          getTranslated('platform_admin_not_possible_set_of_every_market', context)!,
        'product_set_name_is_taken' =>
          getTranslated('platform_admin_not_possible_set_name', context)!,
        'product_sets_are_not_ready_here' =>
          getTranslated('platform_admin_not_possible_sets_not_ready', context)!,
        'theme_is_seen_in_markets_that_are_not_yours' =>
          getTranslated('platform_admin_not_possible_theme_elsewhere', context)!,
        'theme_is_not_ready_to_publish' =>
          getTranslated('platform_admin_not_possible_theme_not_ready', context)!,
        'website_and_apps_are_published_together' =>
          getTranslated('platform_admin_not_possible_surfaces_together', context)!,
        'version_is_the_draft_already' =>
          getTranslated('platform_admin_not_possible_version_is_draft', context)!,
        'order_is_over' => getTranslated('platform_admin_not_possible_order_over', context)!,
        'money_is_not_confirmed' => getTranslated('platform_admin_not_possible_money_not_confirmed', context)!,
        'money_would_go_back' => getTranslated('platform_admin_not_possible_money_goes_back', context)!,
        'nothing_to_carry' => getTranslated('platform_admin_not_possible_nothing_to_carry', context)!,
        'a_company_carries_it' => getTranslated('platform_admin_not_possible_company_carries', context)!,
        'not_a_rider_of_this_order' => getTranslated('platform_admin_not_possible_not_this_rider', context)!,
        'rider_changed_meanwhile' => getTranslated('platform_admin_not_possible_rider_changed', context)!,
        'not_paid_by_transfer' => getTranslated('platform_admin_not_possible_not_a_transfer', context)!,
        'already_confirmed' => getTranslated('platform_admin_not_possible_already_confirmed', context)!,
        'has_a_balance_of_an_edit' => getTranslated('platform_admin_not_possible_edit_balance', context)!,
        // The panel's own code stood in the way and said why in a sentence of its own.
        final String said when said.contains(' ') => said,
        _ => getTranslated('platform_admin_not_possible', context)!,
      };

  /// What stands under a field the server did not take, and nothing for one it did.
  static String? fieldError(BuildContext context, List<String> refused, String field) =>
      refused.contains(field) ? getTranslated('platform_admin_field_refused', context) : null;

  /// Whether customers see a row, by the server's word for it.
  static String shownOrHidden(BuildContext context, String state) => switch (state) {
        'visible' || 'shown' => getTranslated('platform_admin_visible', context)!,
        'hidden' => getTranslated('platform_admin_hidden', context)!,
        _ => state.toTitleCase(),
      };

  /// Whether an offer, a coupon or a set of products is on, by the server's word for it.
  static String onOrOff(BuildContext context, {required bool isOn}) =>
      getTranslated(isOn ? 'platform_admin_is_on' : 'platform_admin_is_off', context)!;

  /// Why a stock is changed, by the word of the inventory ledger.
  static String stockChangeReason(BuildContext context, String reason) => switch (reason) {
        'count_correction' => getTranslated('platform_admin_stock_reason_count', context)!,
        'damage' => getTranslated('platform_admin_stock_reason_damage', context)!,
        'loss' => getTranslated('platform_admin_stock_reason_loss', context)!,
        'theft' => getTranslated('platform_admin_stock_reason_theft', context)!,
        'found' => getTranslated('platform_admin_stock_reason_found', context)!,
        'expiry' => getTranslated('platform_admin_stock_reason_expiry', context)!,
        'other' => getTranslated('platform_admin_stock_reason_other', context)!,
        _ => reason.toTitleCase(),
      };

  static String offerKind(BuildContext context, String kind) => switch (kind) {
        PlatformOffer.flash => getTranslated('platform_admin_flash_deal', context)!,
        PlatformOffer.featured => getTranslated('platform_admin_feature_deal', context)!,
        _ => kind.toTitleCase(),
      };

  /// What a rule of a set of products is about.
  static String setField(BuildContext context, String field) => switch (field) {
        'price' => getTranslated('price', context)!,
        'stock' => getTranslated('platform_admin_stock_available', context)!,
        'discount' => getTranslated('discount', context)!,
        'category' => getTranslated('category', context)!,
        'brand' => getTranslated('brand', context)!,
        'featured' => getTranslated('platform_admin_set_featured', context)!,
        'created_at' => getTranslated('platform_admin_set_added', context)!,
        'rating' => getTranslated('platform_admin_set_rating', context)!,
        'sales_30d' => getTranslated('platform_admin_set_sales', context)!,
        'views_30d' => getTranslated('platform_admin_set_views', context)!,
        'carted_30d' => getTranslated('platform_admin_set_carted', context)!,
        'wishlist_count' => getTranslated('platform_admin_set_wishlist', context)!,
        _ => field.toTitleCase(),
      };

  static String setOperator(BuildContext context, String operator) => switch (operator) {
        'equals' => getTranslated('platform_admin_rule_equals', context)!,
        'not_equals' => getTranslated('platform_admin_rule_not_equals', context)!,
        'greater_than' => getTranslated('platform_admin_rule_more', context)!,
        'greater_than_or_equal' => getTranslated('platform_admin_rule_at_least', context)!,
        'less_than' => getTranslated('platform_admin_rule_less', context)!,
        'less_than_or_equal' => getTranslated('platform_admin_rule_at_most', context)!,
        'between' => getTranslated('platform_admin_rule_between', context)!,
        'in' => getTranslated('platform_admin_rule_in', context)!,
        'not_in' => getTranslated('platform_admin_rule_not_in', context)!,
        'within_last_days' => getTranslated('platform_admin_rule_within_days', context)!,
        _ => operator.toTitleCase(),
      };

  static String setSort(BuildContext context, String sort) => switch (sort) {
        'newest' => getTranslated('platform_admin_sort_newest', context)!,
        'price_low' => getTranslated('platform_admin_sort_price_low', context)!,
        'price_high' => getTranslated('platform_admin_sort_price_high', context)!,
        _ => setField(context, sort),
      };

  static String versionState(BuildContext context, String state) => switch (state) {
        'published' => getTranslated('platform_admin_version_published', context)!,
        'draft' => getTranslated('platform_admin_draft', context)!,
        'archived' => getTranslated('platform_admin_version_replaced', context)!,
        _ => state.toTitleCase(),
      };

  /// Where a banner stands, by the name the shop has for the place.
  static String bannerPlace(BuildContext context, String place) => switch (place) {
        'Main Banner' => getTranslated('platform_admin_place_main', context)!,
        'Popup Banner' => getTranslated('platform_admin_place_popup', context)!,
        'Footer Banner' => getTranslated('platform_admin_place_footer', context)!,
        'Main Section Banner' => getTranslated('platform_admin_place_section', context)!,
        'Home Promo Banner' => getTranslated('platform_admin_place_promo', context)!,
        _ => place,
      };

  static String shopPage(BuildContext context, String page) => switch (page) {
        'home' => getTranslated('platform_admin_page_home', context)!,
        'header' => getTranslated('platform_admin_page_header', context)!,
        'footer' => getTranslated('platform_admin_page_footer', context)!,
        _ => page.toTitleCase(),
      };

  /// What a market needs before it is opened, by the server's name for it. One the app has not heard of is shown as it is.
  static String readiness(BuildContext context, String requirement) => switch (requirement) {
        'legal_texts' => getTranslated('platform_admin_ready_legal_texts', context)!,
        'legal_review' => getTranslated('platform_admin_ready_legal_review', context)!,
        'currency' => getTranslated('platform_admin_ready_currency', context)!,
        'legal_entity' => getTranslated('platform_admin_ready_legal_entity', context)!,
        'tax' => getTranslated('platform_admin_ready_tax', context)!,
        'payment_account' => getTranslated('platform_admin_ready_payment_account', context)!,
        'catalogue' => getTranslated('platform_admin_ready_catalogue', context)!,
        'theme' => getTranslated('platform_admin_ready_theme', context)!,
        'shipping' => getTranslated('platform_admin_ready_shipping', context)!,
        _ => requirement.toTitleCase(),
      };

  /// Two days, as the calendar of the reader writes them.
  static String days(BuildContext context, String from, String until) => '${_day(context, from)} – ${_day(context, until)}';

  static String _day(BuildContext context, String day) {
    final DateTime? parsed = DateTime.tryParse(day);
    return parsed == null ? day : DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(parsed);
  }

  /// What to do about it, when there is something to say beyond the title.
  ///
  /// A build the server will not answer gets one too, and it is the only hint
  /// that names an action: there is nothing to retry and no setting to change,
  /// so saying only "no" would leave an operator with nowhere to go.
  static String? failureHint(BuildContext context, PlatformAdminFailure failure) => switch (failure.kind) {
        PlatformAdminFailureKind.network => getTranslated('connection_failed_message', context),
        PlatformAdminFailureKind.appTooOld => getTranslated('platform_admin_app_too_old_hint', context),
        PlatformAdminFailureKind.stepUpRequired => getTranslated('platform_admin_step_up_required_hint', context),
        PlatformAdminFailureKind.levelNotAllowed => getTranslated('platform_admin_level_not_allowed_hint', context),
        PlatformAdminFailureKind.orderMarketNotRecorded =>
          getTranslated('platform_admin_export_market_not_recorded_hint', context),
        PlatformAdminFailureKind.orderLegalEntityNotRecorded =>
          getTranslated('platform_admin_orders_company_not_recorded_hint', context),
        PlatformAdminFailureKind.panelPermissionMissing =>
          getTranslated('platform_admin_panel_permission_missing_hint', context),
        PlatformAdminFailureKind.themeDraftChanged => getTranslated('platform_admin_theme_draft_changed_hint', context),
        PlatformAdminFailureKind.changedMeanwhile => getTranslated('platform_admin_changed_meanwhile_hint', context),
        PlatformAdminFailureKind.invalidFields => getTranslated('platform_admin_invalid_fields_hint', context),
        _ => null,
      };

  /// The picture of a failure: the line that is cut, the lock, the clock, the shut door.
  static LavkooScene failureScene(PlatformAdminFailure failure) => switch (failure.kind) {
        PlatformAdminFailureKind.marketNotAllowed ||
        PlatformAdminFailureKind.capabilityNotAllowed ||
        PlatformAdminFailureKind.stepUpRequired ||
        PlatformAdminFailureKind.levelNotAllowed ||
        PlatformAdminFailureKind.panelPermissionMissing ||
        PlatformAdminFailureKind.unauthenticated =>
          LavkooScene.lock,
        PlatformAdminFailureKind.throttled || PlatformAdminFailureKind.notReady => LavkooScene.hourglass,
        PlatformAdminFailureKind.notAvailable || PlatformAdminFailureKind.appTooOld => LavkooScene.door,
        PlatformAdminFailureKind.notFound ||
        PlatformAdminFailureKind.alertNotFound ||
        PlatformAdminFailureKind.sessionNotFound ||
        PlatformAdminFailureKind.deviceNotFound =>
          LavkooScene.searchNone,
        _ => LavkooScene.ringsApart,
      };

  static IconData failureIcon(PlatformAdminFailure failure) => switch (failure.kind) {
        PlatformAdminFailureKind.network => Icons.wifi_off_rounded,
        PlatformAdminFailureKind.marketNotAllowed ||
        PlatformAdminFailureKind.capabilityNotAllowed ||
        PlatformAdminFailureKind.stepUpRequired ||
        PlatformAdminFailureKind.levelNotAllowed ||
        PlatformAdminFailureKind.panelPermissionMissing ||
        PlatformAdminFailureKind.unauthenticated =>
          Icons.lock_outline,
        PlatformAdminFailureKind.themeDraftChanged ||
        PlatformAdminFailureKind.changedMeanwhile =>
          Icons.sync_problem_rounded,
        PlatformAdminFailureKind.notAvailable => Icons.block_outlined,
        PlatformAdminFailureKind.notReady => Icons.hourglass_empty_rounded,
        // Chosen because it is already in this app's own code and therefore compiles: there is no Flutter here to check a prettier one against.
        PlatformAdminFailureKind.appTooOld => Icons.download_rounded,
        PlatformAdminFailureKind.throttled => Icons.timer_outlined,
        _ => Icons.error_outline,
      };

  /// What a failed sign-in says: a refusal says nothing about which check failed,
  /// because the API does not either.
  static String signInFailure(BuildContext context, PlatformAdminFailure failure) =>
      failure.kind == PlatformAdminFailureKind.unauthenticated
          ? getTranslated('platform_admin_sign_in_failed', context)!
          : failureTitle(context, failure);

  /// What the second step says when a code did not open a session. A code the API refused is said as that and with how
  /// many tries are left and nothing more, because the API says no more; anything else is said as what it is.
  static String secondFactorFailure(BuildContext context, PlatformAdminFailure failure, {required int triesLeft}) =>
      failure.kind == PlatformAdminFailureKind.unauthenticated
          ? '${getTranslated('platform_admin_mfa_wrong_code', context)!}\n${getTranslated('platform_admin_mfa_tries_left', context)!}: $triesLeft'
          : failureTitle(context, failure);

  /// What the step-up says when a code did not prove the second factor again.
  ///
  /// A wrong code is the same 401 a dead token is, and the session is NOT ended on it, so the sentence that kind says
  /// everywhere else -- that the session has ended -- would be plainly untrue here. Nor is there a count of tries: a
  /// step-up has no challenge to use one of, and what ends it is the server's own lockout, which answers 429.
  static String stepUpFailure(BuildContext context, PlatformAdminFailure failure) =>
      failure.kind == PlatformAdminFailureKind.unauthenticated
          ? getTranslated('platform_admin_mfa_wrong_code', context)!
          : failureTitle(context, failure);

  /// What a registered phone is called, by the word the server sent for it.
  ///
  /// Falls through to the server's own word title-cased, as a status does: the
  /// two the API takes today are `android` and `ios`, and a third it adds later
  /// must draw as itself rather than as nothing.
  static String devicePlatform(BuildContext context, String platform) => switch (platform) {
        'android' => getTranslated('platform_admin_device_android', context)!,
        'ios' => getTranslated('platform_admin_device_ios', context)!,
        '' => getTranslated('platform_admin_device_platform_unknown', context)!,
        _ => platform.toTitleCase(),
      };

  /// Why this phone cannot be registered for alerts. Neither reason is a failure
  /// of a call: nothing was sent.
  static String deviceObstacle(BuildContext context, PlatformDeviceObstacle obstacle) => switch (obstacle) {
        PlatformDeviceObstacle.notAPhone => getTranslated('platform_admin_device_not_a_phone', context)!,
        PlatformDeviceObstacle.noPushToken => getTranslated('platform_admin_device_no_push_token', context)!,
      };

  /// How a session passed the second factor.
  static String mfaMethodName(BuildContext context, PlatformAdminMfaMethod method) => switch (method) {
        PlatformAdminMfaMethod.totp => getTranslated('platform_admin_mfa_totp', context)!,
        PlatformAdminMfaMethod.recoveryCode => getTranslated('platform_admin_mfa_recovery_code', context)!,
      };

  /// What to say when few recovery codes are left. With none, the admin has to ask for a new second factor; with some, for new codes.
  static String recoveryCodesLow(BuildContext context, int left) => left == 0
      ? getTranslated('platform_admin_mfa_recovery_none', context)!
      : '${getTranslated('platform_admin_mfa_recovery_low', context)!}: $left. ${getTranslated('platform_admin_mfa_recovery_low_advice', context)!}';

  /// Why the second step was left, said on the password step.
  static String secondFactorEnd(BuildContext context, PlatformAdminSecondFactorEnd end) => switch (end) {
        PlatformAdminSecondFactorEnd.expired => getTranslated('platform_admin_mfa_expired', context)!,
        PlatformAdminSecondFactorEnd.triesUsed => getTranslated('platform_admin_mfa_tries_used', context)!,
      };

  /// The time of day a wait ends, in the phone's own zone.
  static String tryAgainClock(DateTime retryAt) => DateFormat('HH:mm').format(retryAt.toLocal());

  /// "Try again at 12:35", with the time the API named.
  static String _tryAgain(BuildContext context, PlatformAdminFailure failure) {
    final DateTime? retryAt = failure.retryAt;
    if (retryAt == null) return getTranslated('platform_admin_try_again_later', context)!;

    return '${getTranslated('platform_admin_try_again_at', context)!} ${tryAgainClock(retryAt)}';
  }
}
