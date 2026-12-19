import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What ONE market is configured to be, as one panel per part of the answer.
///
/// Every verdict here is the verdict of the code that decides it, shown with the
/// REASON that code gave, because in all three gates yes and no each have more
/// than one cause and an operator acts on the cause. Nothing is recomputed from
/// the figures beside it.
///
/// A block that says `recorded: false` shows its reason and NOT its figures: the
/// API sends null rather than zero for a record this installation does not keep,
/// and a zero drawn there would read as a market with none of something when the
/// truth is a question the platform cannot be asked.
class PlatformConfigurationCard extends StatelessWidget {
  final PlatformConfigurationState configuration;

  const PlatformConfigurationCard({super.key, required this.configuration});

  @override
  Widget build(BuildContext context) {
    final String? supportReason = configuration.customerService.reason;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Section(child: _Settings(marketSettings: configuration.marketSettings)),
      const SizedBox(height: Dimensions.paddingSizeSmall),
      _Section(child: _Campaigns(campaigns: configuration.campaigns)),
      const SizedBox(height: Dimensions.paddingSizeSmall),
      _Section(child: _Policies(policies: configuration.policies)),
      const SizedBox(height: Dimensions.paddingSizeSmall),
      _Section(child: _Theme(theme: configuration.theme)),
      // Said only while the API has something to say about support, which today
      // is always the one sentence about there being one help desk. A heading
      // over nothing would promise an answer this version cannot show.
      if (supportReason != null) ...[
        const SizedBox(height: Dimensions.paddingSizeSmall),
        _Section(
          child: _Titled(
            title: getTranslated('platform_admin_customer_service', context)!,
            children: <Widget>[
              PlatformFigureNote(
                  text:
                      PlatformAdminTexts.supportReason(context, supportReason))
            ],
          ),
        ),
      ],
      const SizedBox(height: Dimensions.paddingSizeSmall),
      _Section(
        child: _Integrations(
          marketplace: configuration.marketplace,
          accounting: configuration.accounting,
        ),
      ),
    ]);
  }
}

/// One bordered panel, drawn as the shell's other cards are.
class _Section extends StatelessWidget {
  final Widget child;

  const _Section({required this.child});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          border: Border.all(
              color: Theme.of(context).hintColor.withValues(alpha: .15)),
        ),
        child: child,
      );
}

/// A heading and what is under it.
class _Titled extends StatelessWidget {
  final String title;
  final Widget? beside;
  final List<Widget> children;

  const _Titled({required this.title, required this.children, this.beside});

  @override
  Widget build(BuildContext context) {
    final Widget? beside = this.beside;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
          child: Text(title,
              style:
                  robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault)),
        ),
        if (beside != null) beside,
      ]),
      const SizedBox(height: Dimensions.paddingSizeExtraSmall),
      ...children,
    ]);
  }
}

/// A verdict's own tag: green for yes, the theme's error colour for no.
class _Verdict extends StatelessWidget {
  final bool answer;

  const _Verdict({required this.answer});

  @override
  Widget build(BuildContext context) => PlatformAdminTag(
        label: PlatformAdminTexts.yesOrNo(context, answer),
        color: answer
            ? Colors.green.shade700
            : Theme.of(context).colorScheme.error,
      );
}

class _Settings extends StatelessWidget {
  final PlatformMarketSettings marketSettings;

  const _Settings({required this.marketSettings});

  @override
  Widget build(BuildContext context) {
    final PlatformLegalEntity? company = marketSettings.legalEntity;
    final PlatformLifecycleState lifecycle = marketSettings.lifecycle;
    final String? state = lifecycle.state;
    final String? stopMode = lifecycle.stopMode;
    final DateTime? changedAt = lifecycle.changedAt;

    return _Titled(
      title: getTranslated('settings', context)!,
      beside: _Verdict(answer: marketSettings.active),
      children: <Widget>[
        if (marketSettings.path != null)
          PlatformFigureRow(
            label: getTranslated('platform_admin_storefront_path', context)!,
            value: marketSettings.path!,
          ),
        if (marketSettings.currency != null)
          PlatformFigureRow(
              label: getTranslated('currency', context)!,
              value: marketSettings.currency!),
        PlatformFigureRow(
          label: getTranslated('platform_admin_storefronts_enabled', context)!,
          value: PlatformAdminTexts.yesOrNo(
              context, marketSettings.storefrontsEnabled),
        ),
        // A company with no trade name is not a company trading under its own:
        // the second row is drawn only where there is a second name.
        if (company?.name != null)
          PlatformFigureRow(
              label: getTranslated('platform_admin_selling_company', context)!,
              value: company!.name!),
        if (company?.tradeName != null)
          PlatformFigureRow(
              label: getTranslated('platform_admin_trading_as', context)!,
              value: company!.tradeName!),
        if (company == null)
          PlatformFigureNote(
              text: getTranslated('platform_admin_no_legal_entity', context)!),
        if (state != null)
          PlatformFigureRow(
            label: getTranslated('platform_admin_activation_state', context)!,
            value: PlatformAdminTexts.lifecycleState(context, state),
            emphasised: true,
          ),
        // Only a paused market has one, so this row appearing is itself part of
        // the answer.
        if (stopMode != null)
          PlatformFigureRow(
            label: getTranslated('platform_admin_stop_mode', context)!,
            value: PlatformAdminTexts.stopMode(context, stopMode),
          ),
        if (changedAt != null)
          PlatformFigureRow(
            label: getTranslated('platform_admin_state_recorded_at', context)!,
            value: PlatformAdminTexts.moment(changedAt),
          ),
        // A state nobody decided is the platform's default, and an operator
        // reading `draft` needs to know which of the two it is.
        if (lifecycle.implicit == true) ...[
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          PlatformFigureNote(
              text: getTranslated(
                  'platform_admin_state_is_the_default', context)!),
        ],
      ],
    );
  }
}

class _Campaigns extends StatelessWidget {
  final PlatformCampaignState campaigns;

  const _Campaigns({required this.campaigns});

  @override
  Widget build(BuildContext context) {
    final int? coupons = campaigns.couponsOfThisMarket;
    final String? reason =
        PlatformAdminTexts.recordReason(context, campaigns.reason);

    return _Titled(
      title: getTranslated('platform_admin_campaigns', context)!,
      children: <Widget>[
        if (coupons != null)
          PlatformFigureRow(
            label: getTranslated(
                'platform_admin_coupons_of_this_market', context)!,
            value: '$coupons',
          ),
        if (reason != null) PlatformFigureNote(text: reason),
      ],
    );
  }
}

class _Policies extends StatelessWidget {
  final PlatformPolicyState policies;

  const _Policies({required this.policies});

  @override
  Widget build(BuildContext context) {
    final int? required = policies.requiredDocuments;
    final DateTime? next = policies.nextTextTakesEffectAt;

    return _Titled(
      title: getTranslated('platform_admin_policies', context)!,
      beside: _Verdict(answer: policies.legalReady),
      children: <Widget>[
        PlatformFigureRow(
          label: getTranslated('platform_admin_legal_ready', context)!,
          value: PlatformAdminTexts.yesOrNo(context, policies.legalReady),
        ),
        // A market ready WITHOUT the texts the gate would require is ready for a
        // different reason from one that published them, so the two are read
        // together or not at all.
        PlatformFigureRow(
          label: getTranslated('platform_admin_grandfathered', context)!,
          value: PlatformAdminTexts.yesOrNo(context, policies.grandfathered),
        ),
        if (required != null)
          PlatformFigureRow(
            label: getTranslated('platform_admin_required_documents', context)!,
            value: '$required',
          ),
        if (next != null)
          PlatformFigureRow(
            label: getTranslated(
                'platform_admin_next_text_takes_effect', context)!,
            value: PlatformAdminTexts.moment(next),
          ),
      ],
    );
  }
}

class _Theme extends StatelessWidget {
  final PlatformThemeState theme;

  const _Theme({required this.theme});

  @override
  Widget build(BuildContext context) {
    final String? reason = theme.reason;

    return _Titled(
      title: getTranslated('platform_admin_theme', context)!,
      beside: _Verdict(answer: theme.ready),
      children: <Widget>[
        PlatformFigureRow(
          label: getTranslated('platform_admin_theme_ready', context)!,
          value: PlatformAdminTexts.yesOrNo(context, theme.ready),
        ),
        PlatformFigureRow(
          label: getTranslated(
              'platform_admin_theme_asked_before_selling', context)!,
          value: PlatformAdminTexts.yesOrNo(
              context, theme.askedBeforeAMarketMaySell),
        ),
        if (reason != null) ...[
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          PlatformFigureNote(
              text: PlatformAdminTexts.themeReason(context, reason)),
        ],
      ],
    );
  }
}

class _Integrations extends StatelessWidget {
  final PlatformMarketplaceIntegration marketplace;
  final PlatformAccountingIntegration accounting;

  const _Integrations({required this.marketplace, required this.accounting});

  @override
  Widget build(BuildContext context) {
    final int? accounts = marketplace.accounts;
    final int? enabled = marketplace.enabledAccounts;
    final bool? connected = accounting.connected;
    final bool? own = accounting.ownConnection;
    final String? marketplaceReason =
        PlatformAdminTexts.recordReason(context, marketplace.reason);
    final String? accountingReason =
        PlatformAdminTexts.recordReason(context, accounting.reason);

    return _Titled(
      title: getTranslated('platform_admin_integrations', context)!,
      children: <Widget>[
        if (accounts != null)
          PlatformFigureRow(
            label:
                getTranslated('platform_admin_marketplace_accounts', context)!,
            value: '$accounts',
          ),
        // An account that exists and is switched off is an integration nobody is
        // using, which reads as neither connected nor absent in the total alone.
        if (enabled != null)
          PlatformFigureRow(
            label: getTranslated(
                'platform_admin_marketplace_accounts_on', context)!,
            value: '$enabled',
          ),
        if (marketplaceReason != null)
          PlatformFigureNote(text: marketplaceReason),
        if (connected != null)
          PlatformFigureRow(
            label: getTranslated('platform_admin_accounting', context)!,
            value: connected
                ? getTranslated('connected', context)!
                : PlatformAdminTexts.yesOrNo(context, false),
          ),
        // Whose books they are is asked only once there are books: a platform
        // connection standing in for a company's own is a different state from
        // no connection at all.
        if (own != null)
          PlatformFigureRow(
            label: getTranslated('platform_admin_own_books', context)!,
            value: PlatformAdminTexts.yesOrNo(context, own),
          ),
        if (accountingReason != null)
          PlatformFigureNote(text: accountingReason),
      ],
    );
  }
}
