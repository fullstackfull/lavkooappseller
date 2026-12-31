import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_stack_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_advice.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_goods.dart';
import 'package:syriacosmeticsmanger/features/member/screens/edit_own_page_screen.dart';
import 'package:syriacosmeticsmanger/features/member/screens/own_links_screen.dart';
import 'package:syriacosmeticsmanger/features/member/screens/own_list_screen.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the figures suggest for the own page. Each suggestion opens the form where the member does it, or does not.
class OwnAdviceScreen extends StatefulWidget {
  const OwnAdviceScreen({super.key});

  @override
  State<OwnAdviceScreen> createState() => _OwnAdviceScreenState();
}

class _OwnAdviceScreenState extends State<OwnAdviceScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MemberController>().readAdvice();
    });
  }

  @override
  Widget build(BuildContext context) {
    final MemberController desk = context.watch<MemberController>();
    final OwnAdvice? advice = desk.advice;

    return Scaffold(
      appBar: LavkooPageBarWidget(
          name: getTranslated('member_advice', context)!,
          onBack: () => Navigator.of(context).maybePop()),
      body: advice == null
          ? LavkooUnreadWidget(
              why: desk.whyNotRead(MemberPart.advice),
              again: desk.readAdvice,
              waiting:
                  const LavkooBonesWidget(of: LavkooBones.stage, height: 260))
          : RefreshIndicator(
              onRefresh: desk.readAdvice,
              child: ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 32),
                children: <Widget>[
                  if (advice.findings.isEmpty)
                    LavkooEmptyWidget(
                      scene: LavkooScene.lipstickChart,
                      title: getTranslated('member_no_advice_now', context)!,
                      note: getTranslated('member_no_advice_now_note', context),
                    )
                  else ...<Widget>[
                    LavkooStageWidget(
                        child: _Finding(
                            finding: advice.findings.first, leads: true)),
                    if (advice.findings.length > 1)
                      LavkooSectionTitleWidget(
                          title: getTranslated('member_more_advice', context)!),
                    for (final (int at, OwnFinding finding)
                        in advice.findings.skip(1).indexed) ...<Widget>[
                      if (at > 0)
                        const Divider(height: 33, indent: 20, endIndent: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _Finding(finding: finding),
                      ),
                    ],
                  ],
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                        getTranslated('member_advice_note', context)!
                            .replaceFirst('{days}',
                                Counted.days.inWords(context, advice.days)),
                        style: LavkooType.note.copyWith(
                            height: 1.6,
                            color: LavkooPalette.of(context).secondText)),
                  ),
                ],
              ),
            ),
    );
  }
}

class _Finding extends StatelessWidget {
  const _Finding({required this.finding, this.leads = false});

  final OwnFinding finding;

  /// The most pressing one: its first figure is the largest thing of the page.
  final bool leads;

  @override
  Widget build(BuildContext context) =>
      // The stage wears the colours of the night, so its own context is asked.
      Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);
        final (String, String)? first =
            leads ? finding.figures.firstOrNull : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (finding.kindName case final String kind)
              Text(kind,
                  style: LavkooType.note.copyWith(color: palette.accent)),
            const SizedBox(height: 6),
            Semantics(
              header: true,
              child: Text(finding.says,
                  style: leads
                      ? LavkooType.words(21, FontWeight.w800, palette.text)
                          .copyWith(height: 1.4)
                      : LavkooType.title
                          .copyWith(height: 1.4, color: palette.text)),
            ),
            if (finding.about case final String about) ...<Widget>[
              const SizedBox(height: 6),
              Text(about,
                  style: LavkooType.label.copyWith(color: palette.text)),
            ],
            if (first != null) ...<Widget>[
              const SizedBox(height: 16),
              LavkooFigureText(first.$2, size: 50, color: palette.text),
              Text(first.$1,
                  style: LavkooType.note.copyWith(color: palette.secondText)),
            ],
            const SizedBox(height: 10),
            for (final (String name, String value)
                in finding.figures.skip(first == null ? 0 : 1))
              LavkooFactWidget(name: name, value: value),
            if (finding.why case final String why) ...<Widget>[
              const SizedBox(height: 4),
              Text(why,
                  style: LavkooType.note
                      .copyWith(height: 1.55, color: palette.secondText)),
            ],
            if (finding.products.isNotEmpty) ...<Widget>[
              const SizedBox(height: 14),
              LavkooPhotoStackWidget(urls: <String>[
                for (final OwnProduct product in finding.products)
                  product.picture
              ]),
            ],
            if (finding.button case final String button
                when finding.leadsTo != AdviceLeadsTo.nowhere) ...<Widget>[
              const SizedBox(height: 16),
              leads
                  ? FilledButton(
                      onPressed: _wayOf(context), child: Text(button))
                  : OutlinedButton(
                      onPressed: _wayOf(context), child: Text(button)),
            ],
          ],
        );
      });

  /// While the shop is deciding nothing may be written, so the way to a form is shut.
  VoidCallback? _wayOf(BuildContext context) {
    final MemberController desk = context.watch<MemberController>();
    if (desk.isLocked && finding.leadsTo != AdviceLeadsTo.links) return null;

    return switch (finding.leadsTo) {
      AdviceLeadsTo.page => () =>
          openForMember<void>(context, const EditOwnPageScreen()),
      AdviceLeadsTo.links => () =>
          openForMember<void>(context, const OwnLinksScreen(isAPlace: false)),
      AdviceLeadsTo.goods => () => _openAList(context, desk),
      AdviceLeadsTo.nowhere => null,
    };
  }

  /// What a list may be and how much it holds is known to the page of the products.
  Future<void> _openAList(BuildContext context, MemberController desk) async {
    if (desk.goods == null) await desk.readGoods();
    if (!context.mounted) return;
    if (desk.goods case final OwnGoods goods) {
      return openForMember<void>(
          context, OwnListScreen(list: finding.listIn(goods)));
    }
    showCustomSnackBarWidget(
        getTranslated(
            desk.whyNotRead(MemberPart.goods) ?? 'server_error', context),
        context,
        sanckBarType: SnackBarType.error);
  }
}
