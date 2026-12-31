import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_figures.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// The commission of a member: what is expected, what the shop approved and what was paid, each currency for itself.
class OwnEarningsScreen extends StatefulWidget {
  const OwnEarningsScreen({super.key});

  @override
  State<OwnEarningsScreen> createState() => _OwnEarningsScreenState();
}

class _OwnEarningsScreenState extends State<OwnEarningsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MemberController>().readEarnings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final MemberController desk = context.watch<MemberController>();
    final OwnEarnings? earnings = desk.earnings;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: LavkooPageBarWidget(
          name: getTranslated('member_my_earnings', context)!),
      body: earnings == null
          ? LavkooUnreadWidget(
              why: desk.whyNotRead(MemberPart.earnings),
              again: desk.readEarnings,
              waiting:
                  const LavkooBonesWidget(of: LavkooBones.stage, height: 220))
          : RefreshIndicator(
              onRefresh: desk.readEarnings,
              child: ListView(
                padding: const EdgeInsets.only(
                    top: 8, bottom: Dimensions.floatingNavClearance),
                children: _parts(desk, earnings),
              ),
            ),
    );
  }

  List<Widget> _parts(MemberController desk, OwnEarnings earnings) => <Widget>[
        if (earnings.isTrial)
          LavkooNoticeWidget(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            icon: Icons.info_outline_rounded,
            title: getTranslated('member_trial', context),
            child: Text(getTranslated('member_trial_note', context)!,
                style: LavkooType.note.copyWith(
                    height: 1.55, color: LavkooPalette.of(context).text)),
          ),
        if (earnings.sums.isEmpty)
          LavkooEmptyWidget(
            scene: LavkooScene.lipstickChart,
            title: getTranslated('member_no_earnings_yet', context)!,
            note: getTranslated('member_no_earnings_yet_note', context),
          )
        else
          _Sums(sums: earnings.sums),
        if (earnings.payments.isNotEmpty)
          LavkooRowsWidget(
            title: getTranslated('member_payments', context),
            margin: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            children: <Widget>[
              for (final OwnPayment payment in earnings.payments)
                LavkooRowWidget(
                  icon: Icons.payments_outlined,
                  title: payment.paidOn == null
                      ? payment.reference
                      : DayNames.named(context, payment.paidOn!),
                  note: payment.paidOn == null ? null : payment.reference,
                  trailing: _Amount(payment.amount),
                ),
            ],
          ),
        if (earnings.lines.isNotEmpty) ...<Widget>[
          LavkooSectionTitleWidget(
              title: getTranslated('member_products_sold', context)!,
              note: getTranslated('member_latest_first', context)),
          LavkooCardWidget(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(children: <Widget>[
              for (final OwnEarning line in earnings.lines) _Line(line: line),
            ]),
          ),
        ],
        if (earnings.page < earnings.lastPage)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: OutlinedButton(
              onPressed: desk.isReadingMore ? null : desk.readMoreEarnings,
              child: Text(getTranslated(
                  desk.isReadingMore ? 'loading' : 'see_more', context)!),
            ),
          ),
      ];
}

class _Sums extends StatelessWidget {
  const _Sums({required this.sums});

  final List<OwnSum> sums;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        child: Builder(builder: (BuildContext context) {
          final LavkooPalette palette = LavkooPalette.of(context);
          String written(OwnSum sum, double amount) => amountForMember(
              context, OwnAmount(amount: amount, currency: sum.currency));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooStageNameWidget(getTranslated('member_expected', context)!,
                  buttons: 0),
              for (final (int at, OwnSum sum) in sums.indexed) ...<Widget>[
                if (at > 0)
                  Divider(height: 30, color: palette.border)
                else
                  const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: LavkooFigureText(written(sum, sum.expected),
                      size: sums.length > 1 ? 32 : 42, color: palette.text),
                ),
                const SizedBox(height: 8),
                if (sum.approved case final double approved)
                  LavkooFactWidget(
                      name: getTranslated('member_approved_sum', context)!,
                      value: written(sum, approved)),
                if (sum.paid case final double paid)
                  LavkooFactWidget(
                      name: getTranslated('member_paid_sum', context)!,
                      value: written(sum, paid)),
              ],
            ],
          );
        }),
      );
}

class _Line extends StatelessWidget {
  const _Line({required this.line});

  final OwnEarning line;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: <Widget>[
                Text(line.product,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: LavkooType.label
                        .copyWith(height: 1.4, color: palette.text)),
                Text(
                    listed(context, <String?>[
                      line.state,
                      if (line.month case final DateTime month)
                        DayNames.month(context, month),
                    ]),
                    style: LavkooType.note.copyWith(
                        color: line.isLost
                            ? palette.error
                            : line.isApproved
                                ? palette.success
                                : palette.secondText)),
              ],
            ),
          ),
          _Amount(line.amount, isDimmed: line.isLost),
        ],
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount(this.amount, {this.isDimmed = false});

  final OwnAmount amount;
  final bool isDimmed;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooFigureText(
      amountForMember(context, amount),
      size: 17,
      weight: 450,
      color: isDimmed ? palette.mutedText : palette.text,
    );
  }
}
