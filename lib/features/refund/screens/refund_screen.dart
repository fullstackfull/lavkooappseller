import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/vat_management/controllers/vat_controller.dart';
import 'package:syriacosmeticsmanger/features/vat_management/widgets/vat_filter_bottomsheet.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';

class RefundScreen extends StatefulWidget {
  final bool isBacButtonExist;
  final bool fromNotification;
  const RefundScreen({super.key, this.isBacButtonExist = false, required this.fromNotification});

  @override
  State<RefundScreen> createState() => _RefundScreenState();
}

class _RefundScreenState extends State<RefundScreen> {
  String result  = 'all_time';


  @override
  void initState() {
    Provider.of<VatController>(context, listen: false).resetReviewData(isUpdate: false);
    Provider.of<RefundController>(context, listen: false).setFilterActive(false, isUpdate: false);

    super.initState();
  }

  void _showPeriod(RefundController refundController, String selected) {
    result = selected;
    if (selected == 'all_time') {
      refundController.getRefundList(context, type: 'all', isReload: true);
    } else {
      refundController.setFilterActive(true);
      if (selected == 'custom_date') {
        showModalBottomSheet(
          backgroundColor: Theme.of(context).cardColor,
          useSafeArea: true,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(LavkooShape.card))),
          isScrollControlled: true,
          context: context,
          builder: (BuildContext context) => const VatFilterBottomSheet(formRefund: true),
        );
      } else {
        refundController.getRefundList(context, type: selected, isReload: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<RefundController>(context, listen: false).getRefundList(context);

    return PopScope(
      canPop: !widget.fromNotification,
      onPopInvokedWithResult: (didPop, _) async {
        if(!didPop && widget.fromNotification) {
          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (BuildContext context) => const DashboardScreen()), (route) => false);
        }
        return;
      },
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: getTranslated('refund', context), isBackButtonExist: widget.isBacButtonExist,
          onBackPressed: () {
            if(widget.fromNotification) {
              Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (BuildContext context) => const DashboardScreen()));
            } else {
              Navigator.of(context).pop();
            }
          },
          isAction: true, isFilter: true,
          widget: Consumer<RefundController>(builder: (context, refundController, _) => _periodMenu(refundController)),
        ),
        body: Consumer<RefundController>(builder: (context, refund, child) {
          final List<RefundModel>? refundList = switch (refund.refundTypeIndex) {
            0 => refund.refundList,
            1 => refund.pendingList,
            2 => refund.approvedList,
            3 => refund.deniedList,
            4 => refund.doneList,
            _ => [],
          };

          if (refund.pendingList == null) {
            return LavkooUnreadWidget(
              why: refund.whyNotRead(),
              again: () => refund.getRefundList(context, isReload: true),
              waiting: const LavkooBonesWidget(height: 150, count: 5, padding: EdgeInsets.fromLTRB(16, 8, 16, 0)),
            );
          }

          return Column(children: [
            LavkooChoicesWidget<int>(
              choices: {
                0: getTranslated('all', context)!,
                1: getTranslated('pending', context)!,
                2: getTranslated('approved', context)!,
                3: getTranslated('rejected', context)!,
                4: getTranslated('refunded', context)!,
              },
              counts: {
                0: refund.refundList?.length ?? 0,
                1: refund.pendingList?.length ?? 0,
                2: refund.approvedList?.length ?? 0,
                3: refund.deniedList?.length ?? 0,
                4: refund.doneList?.length ?? 0,
              },
              chosen: refund.refundTypeIndex,
              onChosen: refund.setIndex,
            ),
            if (result != 'all_time')
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: InputChip(
                    avatar: const Icon(Icons.calendar_today_outlined, size: 17),
                    label: Text(getTranslated(result, context)!),
                    deleteButtonTooltipMessage: getTranslated('all_time', context),
                    onPressed: () => _showPeriod(refund, 'all_time'),
                    onDeleted: () => _showPeriod(refund, 'all_time'),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: refundList!.isNotEmpty
                  ? RefreshIndicator(
                      onRefresh: () async {
                        await refund.getRefundList(context, isReload: true);
                      },
                      child: ListView.builder(
                        itemCount: refundList.length,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemBuilder: (context, index) => AmountsInWidget(currencyCode: refundList[index].order?.currencyCode, child: RefundWidget(refundModel: refundList[index]).animateListEntrance(index)),
                      ),
                    )
                  : const NoDataScreen(title: 'no_refund_request_found'),
            ),
          ]);
        }),
      ),
    );
  }

  Widget _periodMenu(RefundController refundController) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PopupMenuButton<String>(
      tooltip: getTranslated('refund_period', context),
      icon: Badge(
        isLabelVisible: result != 'all_time' && (refundController.isFilterActive ?? false),
        smallSize: 8,
        child: Icon(Icons.calendar_month_outlined, color: palette.text),
      ),
      onSelected: (String selected) => _showPeriod(refundController, selected),
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        for (final (String period, String? name) in [
          ('all_time', getTranslated('all_time', context)),
          ('today', getTranslated('today', context)),
          ('this_week', getTranslated('this_week', context)),
          ('this_month', getTranslated('this_month', context)),
          ('custom_date', getTranslated('custom_date', context)),
        ])
          PopupMenuItem<String>(
            value: period,
            child: Row(children: [
              Expanded(child: Text(name!, style: (result == period ? robotoBold : robotoRegular).copyWith(fontSize: 14, color: result == period ? palette.primary : palette.text))),
              if (result == period) Icon(Icons.check_rounded, size: 19, color: palette.primary),
            ]),
          ),
      ],
    );
  }
}

/// The shape of a list of cards while it is on its way.
class OrderShimmer extends StatelessWidget {
  const OrderShimmer({super.key});

  @override
  Widget build(BuildContext context) => const LavkooBonesWidget(height: 120, count: 6, padding: EdgeInsets.fromLTRB(16, 8, 16, 0));
}
