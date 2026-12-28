import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_hint_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_facts.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/enums/refund_period_enum.dart';
import 'package:syriacosmeticsmanger/features/refund/enums/refund_stand_enum.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_period_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/controllers/vat_controller.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/vat_filter_bottomsheet.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/leave_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What customers want their money back for: first the letters that wait for a word of the shop, and under
/// them what has been decided.
class RefundScreen extends StatefulWidget {
  const RefundScreen(
      {super.key,
      this.isBacButtonExist = false,
      required this.fromNotification});

  final bool isBacButtonExist;
  final bool fromNotification;

  @override
  State<RefundScreen> createState() => _RefundScreenState();
}

class _RefundScreenState extends State<RefundScreen> {
  late final RefundController _refunds = context.read<RefundController>();

  @override
  void initState() {
    super.initState();
    context.read<VatController>().resetReviewData(isUpdate: false);
    // The page is told what it loads once it is drawn: a controller may not speak while it is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _show(RefundPeriod.all));
  }

  Future<void> _show(RefundPeriod period, {bool isReload = false}) async {
    if (!mounted) return;
    if (period == RefundPeriod.chosenDays) {
      return showLavkooSheet<void>(
          context, (_) => const VatFilterBottomSheet(formRefund: true));
    }
    await _refunds.getRefundList(context,
        type: period.asked, isReload: isReload);
  }

  Future<void> _choosePeriod() async {
    final RefundPeriod? period = await showLavkooSheet<RefundPeriod>(
        context, (_) => RefundPeriodSheetWidget(chosen: _refunds.period));
    if (period != null) await _show(period, isReload: true);
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !widget.fromNotification,
        onPopInvokedWithResult: (bool didPop, _) {
          if (!didPop) leavePage(context, home: const DashboardScreen());
        },
        child: Scaffold(
          appBar: CustomAppBarWidget(
            title: getTranslated('refund', context),
            isBackButtonExist: widget.isBacButtonExist,
            onBackPressed: () =>
                leavePage(context, home: const DashboardScreen()),
            isAction: true,
            isFilter: true,
            widget: _PeriodButton(onTap: _choosePeriod),
          ),
          body: Consumer<RefundController>(
            builder: (BuildContext context, RefundController refunds, _) =>
                refunds.refundList == null
                    ? LavkooUnreadWidget(
                        why: refunds.whyNotRead(),
                        again: () => refunds.readListAgain(isReload: true),
                        waiting: const LavkooBonesWidget(
                            height: 172,
                            count: 5,
                            padding: EdgeInsets.fromLTRB(16, 8, 16, 0)),
                      )
                    : Column(children: <Widget>[
                        _Stands(refunds: refunds),
                        const SizedBox(height: 4),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: refunds.readListAgain,
                            child: _Requests(
                              refunds: refunds,
                              onEveryDay: () =>
                                  _show(RefundPeriod.all, isReload: true),
                            ),
                          ),
                        ),
                      ]),
          ),
        ),
      );
}

class _PeriodButton extends StatelessWidget {
  const _PeriodButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Badge(
        isLabelVisible: context.select((RefundController refunds) =>
            refunds.period != RefundPeriod.all),
        smallSize: 9,
        child: LavkooIconButtonWidget(
          icon: Icons.calendar_month_outlined,
          label: getTranslated('refund_period', context)!,
          onTap: onTap,
        ),
      );
}

class _Stands extends StatelessWidget {
  const _Stands({required this.refunds});

  final RefundController refunds;

  @override
  Widget build(BuildContext context) => LavkooChoicesWidget<int>(
        choices: <int, String>{
          0: getTranslated('all', context)!,
          for (final (int index, RefundStand stand) in _order.indexed)
            index + 1: getTranslated(stand.word, context)!,
        },
        counts: <int, int>{
          0: refunds.refundList?.length ?? 0,
          for (final (int index, RefundStand stand) in _order.indexed)
            index + 1: refunds.thoseThatStand(stand).length,
        },
        chosen: refunds.refundTypeIndex,
        onChosen: refunds.setIndex,
      );

  static const List<RefundStand> _order = RefundController.stands;
}

class _Requests extends StatelessWidget {
  const _Requests({required this.refunds, required this.onEveryDay});

  final RefundController refunds;
  final VoidCallback onEveryDay;

  @override
  Widget build(BuildContext context) {
    final List<RefundModel> shown = refunds.shownList;
    final List<RefundModel> waiting = <RefundModel>[
      for (final RefundModel refund in shown)
        if (refund.stand == RefundStand.waiting) refund,
    ];
    final List<RefundModel> decided = <RefundModel>[
      for (final RefundModel refund in shown)
        if (refund.stand != RefundStand.waiting) refund,
    ];

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        if (shown.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(children: <Widget>[
              if (refunds.period != RefundPeriod.all)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child:
                      _OnlyThoseDays(period: refunds.period, onTap: onEveryDay),
                ),
              const Expanded(
                child: NoDataScreen(
                    title: 'no_refund_request_found',
                    scene: LavkooScene.parcel),
              ),
            ]),
          )
        else ...<Widget>[
          SliverToBoxAdapter(
            child: _Head(
              count: shown.length,
              hasWaiting: waiting.isNotEmpty,
              period: refunds.period,
              onEveryDay: onEveryDay,
            ),
          ),
          _cards(waiting),
          if (waiting.isNotEmpty && decided.isNotEmpty)
            SliverToBoxAdapter(
              child: LavkooSectionTitleWidget(
                title: getTranslated('refunds_that_were_decided', context)!,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              ),
            ),
          _cards(decided),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ],
      ],
    );
  }

  Widget _cards(List<RefundModel> requests) => SliverList.builder(
        itemCount: requests.length,
        itemBuilder: (_, int index) => AmountsInWidget(
          key: ValueKey<int?>(requests[index].id),
          currencyCode: requests[index].order?.currencyCode,
          child: RefundWidget(refundModel: requests[index]),
        ).animateListEntrance(index),
      );
}

/// How many there are, how they are laid, what a swipe does, and the way out of a period.
class _Head extends StatelessWidget {
  const _Head({
    required this.count,
    required this.hasWaiting,
    required this.period,
    required this.onEveryDay,
  });

  final int count;
  final bool hasWaiting;
  final RefundPeriod period;
  final VoidCallback onEveryDay;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (hasWaiting)
          LavkooSwipeHintWidget(
            list: RefundWidget.list,
            words: getTranslated('swipe_a_refund', context)!,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: LavkooFairLineWidget(
            words: Text(Counted.refunds.inWords(context, count),
                style: LavkooType.title.copyWith(color: palette.text)),
            figure: period == RefundPeriod.all
                ? Text(getTranslated('latest_first', context)!,
                    style: LavkooType.small.copyWith(color: palette.mutedText))
                : _OnlyThoseDays(period: period, onTap: onEveryDay),
          ),
        ),
      ],
    );
  }
}

class _OnlyThoseDays extends StatelessWidget {
  const _OnlyThoseDays({required this.period, required this.onTap});

  final RefundPeriod period;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => LavkooChipWidget(
        icon: Icons.close_rounded,
        label: getTranslated(period.word, context)!,
        does: getTranslated('all_time', context),
        isChosen: null,
        onTap: onTap,
      );
}
