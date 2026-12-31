import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ticket_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_figures.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/new_link_sheet.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// The links and codes a member hands on, and what came of them. Counts only: who ordered is never told, and a count so small
/// that somebody could be recognised by it is not told either.
class OwnLinksScreen extends StatefulWidget {
  const OwnLinksScreen({super.key});

  @override
  State<OwnLinksScreen> createState() => _OwnLinksScreenState();
}

class _OwnLinksScreenState extends State<OwnLinksScreen> {
  int? _days;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MemberController>().readLinks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final MemberController desk = context.watch<MemberController>();
    final OwnLinks? links = desk.links;
    final bool mayMakeOne =
        desk.page!.parts.newLinks && links != null && links.choices.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: LavkooPageBarWidget(
        name: getTranslated('member_my_links', context)!,
        offers: mayMakeOne
            ? Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: LavkooRoundButtonWidget(
                  icon: Icons.add_rounded,
                  label: getTranslated('member_new_link', context)!,
                  look: LavkooRoundLook.lamp,
                  onTap: () => askMember<void>(context, const NewLinkSheet()),
                ),
              )
            : null,
      ),
      body: links == null
          ? LavkooUnreadWidget(
              why: desk.whyNotRead(MemberPart.links),
              again: desk.readLinks,
              waiting:
                  const LavkooBonesWidget(of: LavkooBones.stage, height: 220))
          : RefreshIndicator(
              onRefresh: desk.readLinks,
              child: ListView(
                padding: const EdgeInsets.only(
                    top: 8, bottom: Dimensions.floatingNavClearance),
                children: <Widget>[
                  if (links.periods.length > 1) _periods(desk, links),
                  _WhatCameOfIt(links: links),
                  if (links.links.isEmpty && links.coupons.isEmpty)
                    LavkooEmptyWidget(
                      scene: LavkooScene.megaphone,
                      title: getTranslated('member_no_links_yet', context)!,
                      note: getTranslated(
                          mayMakeOne
                              ? 'member_no_links_yet_note'
                              : 'member_the_shop_makes_links',
                          context),
                    ),
                  if (links.links.isNotEmpty) ...<Widget>[
                    LavkooSectionTitleWidget(
                        title: getTranslated('member_links', context)!),
                    for (final OwnLink link in links.links)
                      _Link(link: link, least: links.least),
                  ],
                  if (links.coupons.isNotEmpty) ...<Widget>[
                    LavkooSectionTitleWidget(
                        title: getTranslated('member_codes', context)!),
                    for (final OwnCoupon coupon in links.coupons)
                      _Coupon(coupon: coupon, least: links.least),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _periods(MemberController desk, OwnLinks links) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: LavkooSegmentsWidget<int>(
          segments: <int, String>{
            for (final int days in links.periods)
              days: Counted.days.inWords(context, days)
          },
          chosen: _days ?? links.days,
          onChosen: (int days) {
            setState(() => _days = days);
            desk.readLinks(days: days);
          },
        ),
      );
}

class _WhatCameOfIt extends StatelessWidget {
  const _WhatCameOfIt({required this.links});

  final OwnLinks links;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        litBy: links.days,
        child: Builder(builder: (BuildContext context) {
          final LavkooPalette palette = LavkooPalette.of(context);
          final bool isTold = links.orders.state == OwnFigureIs.counted;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooStageNameWidget(
                getTranslated('member_orders_through_you', context)!,
                buttons: 0,
                note: links.since == null
                    ? null
                    : getTranslated('member_counted_since', context)!
                        .replaceFirst(
                            '{day}', DayNames.named(context, links.since!)),
              ),
              const SizedBox(height: 10),
              if (isTold)
                LavkooFigureText((links.orders.count ?? 0).grouped,
                    size: 54, color: palette.text)
              else
                Text(figureForMember(context, links.orders, links.least),
                    style: LavkooType.words(24, FontWeight.w800, palette.text)),
              const SizedBox(height: 16),
              LavkooFactWidget(
                name: getTranslated('member_openings', context)!,
                value: figureForMember(context, links.openings, links.least),
              ),
              // Each currency has its own line: two of them are never one sum.
              for (final OwnAmount sale in links.sales)
                LavkooFactWidget(
                  name: getTranslated('member_goods_for', context)!,
                  value: amountForMember(context, sale),
                ),
              if (!isTold) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                    getTranslated('member_small_figures', context)!
                        .replaceFirst('{count}', '${links.least}'),
                    style: LavkooType.note
                        .copyWith(height: 1.55, color: palette.secondText)),
              ],
            ],
          );
        }),
      );
}

class _Link extends StatelessWidget {
  const _Link({required this.link, required this.least});

  final OwnLink link;
  final int least;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 10, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(spacing: 4, children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: <Widget>[
                  Text(link.name,
                      style: LavkooType.label.copyWith(color: palette.text)),
                  Text(link.address.replaceFirst(RegExp('^https?://'), ''),
                      textDirection: TextDirection.ltr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          LavkooType.note.copyWith(color: palette.secondText)),
                ],
              ),
            ),
            if (link.isActive) ...<Widget>[
              _CopyButton(words: link.address, said: 'member_link_is_copied'),
              LavkooIconButtonWidget(
                icon: Icons.ios_share_rounded,
                label: getTranslated('member_share', context)!,
                onTap: () => _share(context),
              ),
            ] else
              LavkooPillWidget(
                  text: getTranslated('member_link_is_off', context)!,
                  color: palette.mutedText),
          ]),
          const SizedBox(height: 10),
          _Counts(<(String, OwnFigure)>[
            ('member_openings', link.openings),
            ('member_orders', link.orders),
          ], least: least),
        ],
      ),
    );
  }

  Future<void> _share(BuildContext context) async {
    // An iPad hangs the sheet of the system on what was touched.
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(ShareParams(
        text: link.address,
        sharePositionOrigin: box == null || !box.hasSize
            ? null
            : box.localToGlobal(Offset.zero) & box.size));
  }
}

class _Coupon extends StatelessWidget {
  const _Coupon({required this.coupon, required this.least});

  final OwnCoupon coupon;
  final int least;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: LavkooTicketWidget(
        isSpent: coupon.validUntil
                ?.isBefore(DateTime.now().subtract(const Duration(days: 1))) ??
            false,
        worth: Icon(Icons.confirmation_number_outlined,
            size: 26, color: palette.accent),
        child: Row(spacing: 10, children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 5,
              children: <Widget>[
                Text(coupon.code,
                    textDirection: TextDirection.ltr,
                    style: LavkooType.title.copyWith(color: palette.text)),
                if (coupon.validUntil case final DateTime day)
                  Text(
                      getTranslated('member_valid_until', context)!
                          .replaceFirst('{day}', DayNames.named(context, day)),
                      style:
                          LavkooType.note.copyWith(color: palette.secondText)),
                _Counts(<(String, OwnFigure)>[('member_orders', coupon.orders)],
                    least: least),
              ],
            ),
          ),
          _CopyButton(words: coupon.code, said: 'member_code_is_copied'),
        ]),
      ),
    );
  }
}

/// What a link or a code brought, each with its word.
class _Counts extends StatelessWidget {
  const _Counts(this.figures, {required this.least});

  final List<(String, OwnFigure)> figures;
  final int least;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Wrap(spacing: 22, runSpacing: 6, children: <Widget>[
      for (final (String word, OwnFigure figure) in figures)
        Text.rich(TextSpan(
          style: LavkooType.note.copyWith(color: palette.secondText),
          children: <InlineSpan>[
            TextSpan(text: '${getTranslated(word, context)}  '),
            TextSpan(
                text: figureForMember(context, figure, least),
                style: LavkooType.label.copyWith(color: palette.text)),
          ],
        )),
    ]);
  }
}

class _CopyButton extends StatelessWidget {
  const _CopyButton({required this.words, required this.said});

  final String words;
  final String said;

  @override
  Widget build(BuildContext context) => LavkooIconButtonWidget(
        icon: Icons.content_copy_rounded,
        label: getTranslated('copy', context)!,
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: words));
          if (!context.mounted) return;
          showCustomSnackBarWidget(getTranslated(said, context), context,
              isToaster: true, isError: false);
        },
      );
}
