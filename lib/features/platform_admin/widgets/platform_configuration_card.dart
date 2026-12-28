import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_seal_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_doorway.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What ONE market is configured to be, as the licence it trades under: the company and the road it stands on inside the frame,
/// the state it is in as the stamp, and under it a sealed clause for each gate the market has to pass.
///
/// Every verdict here is the verdict of the code that decides it, shown with the REASON that code gave, because in all three
/// gates yes and no each have more than one cause and an operator acts on the cause. Nothing is recomputed from the figures
/// beside it.
///
/// A block that says `recorded: false` shows its reason and NOT its figures: the API sends null rather than zero for a record
/// this installation does not keep, and a zero drawn there would read as a market with none of something when the truth is a
/// question the platform cannot be asked.
class PlatformConfigurationCard extends StatelessWidget {
  final PlatformConfigurationState configuration;

  const PlatformConfigurationCard({super.key, required this.configuration});

  @override
  Widget build(BuildContext context) {
    final String? supportReason = configuration.customerService.reason;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Licence(
              market: configuration.market,
              settings: configuration.marketSettings),
          const SizedBox(height: 14),
          _policies(context, configuration.policies),
          const SizedBox(height: 10),
          _theme(context, configuration.theme),
          const SizedBox(height: 24),
          _Entry(
            icon: Icons.sell_outlined,
            title: getTranslated('platform_admin_campaigns', context)!,
            children: _campaigns(context, configuration.campaigns),
          ),
          // Said only while the API has something to say about support, which today is always the one sentence about there being
          // one help desk. A heading over nothing would promise an answer this version cannot show.
          if (supportReason != null)
            _Entry(
              icon: Icons.chat_bubble_outline_rounded,
              title: getTranslated('platform_admin_customer_service', context)!,
              children: <Widget>[
                PlatformFigureNote(
                    text: PlatformAdminTexts.supportReason(
                        context, supportReason)),
              ],
            ),
          _Entry(
            icon: Icons.webhook_rounded,
            title: getTranslated('platform_admin_integrations', context)!,
            children: _integrations(
                context, configuration.marketplace, configuration.accounting),
          ),
        ]);
  }

  static Widget _policies(BuildContext context, PlatformPolicyState policies) {
    final int? required = policies.requiredDocuments;
    final DateTime? next = policies.nextTextTakesEffectAt;

    return _Clause(
      title: getTranslated('platform_admin_policies', context)!,
      isMet: policies.legalReady,
      children: <Widget>[
        _fact(context, getTranslated('platform_admin_legal_ready', context)!,
            PlatformAdminTexts.yesOrNo(context, policies.legalReady)),
        // A market ready WITHOUT the texts the gate would require is ready for a different reason from one that published them, so
        // the two are read together or not at all.
        _fact(context, getTranslated('platform_admin_grandfathered', context)!,
            PlatformAdminTexts.yesOrNo(context, policies.grandfathered)),
        if (required != null)
          _fact(
              context,
              getTranslated('platform_admin_required_documents', context)!,
              '$required'),
        if (next != null)
          _fact(
              context,
              getTranslated('platform_admin_next_text_takes_effect', context)!,
              PlatformAdminTexts.moment(next)),
      ],
    );
  }

  static Widget _theme(BuildContext context, PlatformThemeState theme) =>
      _Clause(
        title: getTranslated('platform_admin_theme', context)!,
        isMet: theme.ready,
        children: <Widget>[
          _fact(context, getTranslated('platform_admin_theme_ready', context)!,
              PlatformAdminTexts.yesOrNo(context, theme.ready)),
          _fact(
              context,
              getTranslated(
                  'platform_admin_theme_asked_before_selling', context)!,
              PlatformAdminTexts.yesOrNo(
                  context, theme.askedBeforeAMarketMaySell)),
          if (theme.reason != null)
            PlatformFigureNote(
                text: PlatformAdminTexts.themeReason(context, theme.reason!)),
        ],
      );

  static List<Widget> _campaigns(
      BuildContext context, PlatformCampaignState campaigns) {
    final int? coupons = campaigns.couponsOfThisMarket;
    final String? reason =
        PlatformAdminTexts.recordReason(context, campaigns.reason);

    return <Widget>[
      if (coupons != null)
        _fact(
            context,
            getTranslated('platform_admin_coupons_of_this_market', context)!,
            '$coupons'),
      if (reason != null) PlatformFigureNote(text: reason),
    ];
  }

  static List<Widget> _integrations(
      BuildContext context,
      PlatformMarketplaceIntegration marketplace,
      PlatformAccountingIntegration accounting) {
    final int? accounts = marketplace.accounts;
    final int? enabled = marketplace.enabledAccounts;
    final bool? connected = accounting.connected;
    final bool? own = accounting.ownConnection;
    final String? marketplaceReason =
        PlatformAdminTexts.recordReason(context, marketplace.reason);
    final String? accountingReason =
        PlatformAdminTexts.recordReason(context, accounting.reason);

    return <Widget>[
      if (accounts != null)
        _fact(
            context,
            getTranslated('platform_admin_marketplace_accounts', context)!,
            '$accounts'),
      // An account that exists and is switched off is an integration nobody is using, which reads as neither connected nor absent
      // in the total alone.
      if (enabled != null)
        _fact(
            context,
            getTranslated('platform_admin_marketplace_accounts_on', context)!,
            '$enabled'),
      if (marketplaceReason != null)
        PlatformFigureNote(text: marketplaceReason),
      if (connected != null)
        _fact(
            context,
            getTranslated('platform_admin_accounting', context)!,
            connected
                ? getTranslated('connected', context)!
                : PlatformAdminTexts.yesOrNo(context, false)),
      // Whose books they are is asked only once there are books: a platform connection standing in for a company's own is a
      // different state from no connection at all.
      if (own != null)
        _fact(context, getTranslated('platform_admin_own_books', context)!,
            PlatformAdminTexts.yesOrNo(context, own)),
      if (accountingReason != null) PlatformFigureNote(text: accountingReason),
    ];
  }

  static Widget _fact(BuildContext context, String name, String value) =>
      PlatformFigureRow(label: name, value: value);
}

/// The licence itself: whose name the market trades in, on which road, in which money, and the stamp of the state it is in.
class _Licence extends StatelessWidget {
  const _Licence({required this.market, required this.settings});

  final String market;
  final PlatformMarketSettings settings;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final PlatformLegalEntity? company = settings.legalEntity;

    return LavkooPaperWidget(
      child: CustomPaint(
        painter: _Frame(line: palette.accent),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 28, 26, 24),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                    child: PlatformDoorway.of(market, isLit: settings.active)),
                const SizedBox(height: 10),
                Text(getTranslated('settings', context)!,
                    textAlign: TextAlign.center,
                    style: LavkooType.small
                        .copyWith(height: 1.6, color: palette.accent)),
                // A company with no trade name is not a company trading under its own: the second line is drawn only where there is
                // a second name.
                if (company?.name != null)
                  _name(
                      context,
                      getTranslated('platform_admin_selling_company', context)!,
                      company!.name!,
                      21),
                if (company?.tradeName != null)
                  _name(
                      context,
                      getTranslated('platform_admin_trading_as', context)!,
                      company!.tradeName!,
                      17),
                if (company == null)
                  PlatformFigureNote(
                      text: getTranslated(
                          'platform_admin_no_legal_entity', context)!),
                const SizedBox(height: 14),
                const LavkooDottedLineWidget(),
                const SizedBox(height: 8),
                if (settings.path != null)
                  PlatformConfigurationCard._fact(
                      context,
                      getTranslated('platform_admin_storefront_path', context)!,
                      settings.path!),
                if (settings.currency != null)
                  PlatformConfigurationCard._fact(context,
                      getTranslated('currency', context)!, settings.currency!),
                PlatformConfigurationCard._fact(
                    context,
                    getTranslated(
                        'platform_admin_storefronts_enabled', context)!,
                    PlatformAdminTexts.yesOrNo(
                        context, settings.storefrontsOn)),
                PlatformConfigurationCard._fact(
                    context,
                    getTranslated('platform_admin_on_sale', context)!,
                    PlatformAdminTexts.yesOrNo(context, settings.active)),
                _State(lifecycle: settings.lifecycle),
              ]),
        ),
      ),
    );
  }

  static Widget _name(
      BuildContext context, String what, String name, double size) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(children: <Widget>[
        Text(what,
            style: LavkooType.small.copyWith(
                fontWeight: FontWeight.w500, color: palette.mutedText)),
        LavkooNameText(name,
            align: TextAlign.center,
            style: LavkooType.words(size, FontWeight.w800, palette.text)
                .copyWith(height: 1.35)),
      ]),
    );
  }
}

/// The state the market is in, as the stamp on its licence, beside when it was put there and what a visitor meets meanwhile.
class _State extends StatelessWidget {
  const _State({required this.lifecycle});

  final PlatformLifecycleState lifecycle;

  static const String _paused = 'paused';

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? state = lifecycle.state;
    final String? stopMode = lifecycle.stopMode;
    final DateTime? changedAt = lifecycle.changedAt;
    final bool isPaused = state == _paused;

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Row(children: <Widget>[
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (state != null)
                  Text(
                      getTranslated(
                          'platform_admin_activation_state', context)!,
                      style: LavkooType.words(15, FontWeight.w800, palette.text)
                          .copyWith(height: 1.5)),
                // Only a paused market has one, so this line appearing is itself part of the answer.
                if (stopMode != null)
                  ..._said(
                      context,
                      getTranslated('platform_admin_stop_mode', context)!,
                      PlatformAdminTexts.stopMode(context, stopMode)),
                if (changedAt != null)
                  ..._said(
                      context,
                      getTranslated(
                          'platform_admin_state_recorded_at', context)!,
                      PlatformAdminTexts.moment(changedAt)),
                // A state nobody decided is the platform's default, and an operator reading `draft` needs to know which of the two
                // it is.
                if (lifecycle.implicit == true)
                  Text(
                      getTranslated(
                          'platform_admin_state_is_the_default', context)!,
                      style: LavkooType.note
                          .copyWith(height: 1.5, color: palette.secondText)),
              ]),
        ),
        if (state != null) ...<Widget>[
          const SizedBox(width: 14),
          LavkooStampWidget(
            words: PlatformAdminTexts.lifecycleState(context, state),
            icon: isPaused ? Icons.pause_rounded : Icons.storefront_outlined,
            color: isPaused || lifecycle.implicit == true
                ? palette.warning
                : palette.successMark,
            size: 104,
          ),
        ],
      ]),
    );
  }

  static List<Widget> _said(BuildContext context, String name, String value) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return <Widget>[
      const SizedBox(height: 4),
      Text(name,
          style: LavkooType.small
              .copyWith(fontWeight: FontWeight.w500, color: palette.mutedText)),
      Text(value,
          style: LavkooType.words(14, FontWeight.w600, palette.text)
              .copyWith(height: 1.4)),
    ];
  }
}

/// One gate the market has to pass, with the seal of its verdict: pressed where it is passed, and only marked out where it is not.
class _Clause extends StatelessWidget {
  const _Clause(
      {required this.title, required this.isMet, required this.children});

  final String title;
  final bool isMet;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LavkooPaperWidget(
        padding: const EdgeInsets.fromLTRB(16, 16, 18, 14),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ExcludeSemantics(
                child: LavkooSealWidget(
                  size: 46,
                  wax: isMet ? LavkooPalette.of(context).successMark : null,
                  child: Icon(isMet
                      ? Icons.check_rounded
                      : Icons.hourglass_top_rounded),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                  child: PlatformAdminPanelHeading(
                      title: title, children: children)),
            ]),
      );
}

/// What else belongs to the market, without a verdict: an open entry under the papers.
class _Entry extends StatelessWidget {
  const _Entry(
      {required this.icon, required this.title, required this.children});

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 14),
      decoration: BoxDecoration(
          border: Border(top: BorderSide(color: palette.strongBorder))),
      child:
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 24, color: palette.accent),
        ),
        const SizedBox(width: 14),
        Expanded(
            child: PlatformAdminPanelHeading(title: title, children: children)),
      ]),
    );
  }
}

/// The double line of a licence, drawn in at its four corners.
class _Frame extends CustomPainter {
  const _Frame({required this.line});

  final Color line;

  static const double _in = 8;
  static const double _corner = 15;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect outer = (Offset.zero & size).deflate(_in);
    canvas
      ..drawPath(
          _cutIn(outer),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = line)
      ..drawPath(
          _cutIn(outer.deflate(4)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = .8
            ..color = line.withValues(alpha: .55));
  }

  static Path _cutIn(Rect rect) {
    const Radius round = Radius.circular(_corner);

    return Path()
      ..moveTo(rect.left + _corner, rect.top)
      ..lineTo(rect.right - _corner, rect.top)
      ..arcToPoint(Offset(rect.right, rect.top + _corner),
          radius: round, clockwise: false)
      ..lineTo(rect.right, rect.bottom - _corner)
      ..arcToPoint(Offset(rect.right - _corner, rect.bottom),
          radius: round, clockwise: false)
      ..lineTo(rect.left + _corner, rect.bottom)
      ..arcToPoint(Offset(rect.left, rect.bottom - _corner),
          radius: round, clockwise: false)
      ..lineTo(rect.left, rect.top + _corner)
      ..arcToPoint(Offset(rect.left + _corner, rect.top),
          radius: round, clockwise: false)
      ..close();
  }

  @override
  bool shouldRepaint(_Frame old) => old.line != line;
}
