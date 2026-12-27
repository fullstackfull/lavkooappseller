import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_detail_shimmer.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/change_log_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_details_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/helper/leave_page.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';

class RefundDetailsScreen extends StatefulWidget {
  final RefundModel? refundModel;
  final int? orderDetailsId;
  final String? variation;
  final bool? fromNotification;
  const RefundDetailsScreen({super.key, this.refundModel, this.orderDetailsId, this.variation, this.fromNotification = false});

  @override
  State<RefundDetailsScreen> createState() => _RefundDetailsScreenState();
}

class _RefundDetailsScreenState extends State<RefundDetailsScreen> with TickerProviderStateMixin {
  TabController? _tabController;
  int selectedIndex = 0;
  RefundModel? refundModel;
  late int? _orderDetailsId = widget.orderDetailsId;

  @override
  void initState() {
    super.initState();

    final refundController = Provider.of<RefundController>(context, listen: false);
    refundController.emptyRefundDetailsModel();

    if(widget.fromNotification!){
      refundController.emptyRefundModel();
      _openFromTheNotice(refundController);
    } else {
      refundController.getRefundReqInfo(context, widget.orderDetailsId);
      refundModel = widget.refundModel;
    }
    _tabController = TabController(length: 2, initialIndex: 0, vsync: this);

    _tabController?.addListener((){
      if (kDebugMode) {
        print('my index is${_tabController!.index}');
      }
    });
  }


  /// A notice names the refund, and not always the line of the order it is about, which the refund itself knows.
  Future<void> _openFromTheNotice(RefundController refunds) async {
    await refunds.getSingleRefundModel(Get.context!, widget.refundModel?.id);
    _orderDetailsId ??= refunds.refundModel?.orderDetailsId;
    if (_orderDetailsId != null) await refunds.getRefundReqInfo(Get.context!, _orderDetailsId);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) leavePage(context, home: const DashboardScreen());
      },
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: getTranslated('refund_details', context),
          onBackPressed: () => leavePage(context, home: const DashboardScreen()),
          isAction: true, isFilter: true,
          widget: Consumer<RefundController>(
            builder: (context, refundReq, _) => IconButton(
              tooltip: getTranslated('change_log', context),
              icon: const Icon(Icons.history_rounded),
              onPressed: refundModel?.order?.paymentMethod == null ? null : () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChangeLogWidget(paidBy: refundModel!.order!.paymentMethod ?? '')));
              },
            ),
          ),
        ),
        body: Consumer<RefundController>(
          builder: (context,refundController,_) {
            if(widget.fromNotification! && widget.refundModel?.status == null){
              refundModel = refundController.refundModel;
            }
            return ((widget.fromNotification! &&  refundController.refundModel == null) || refundController.refundDetailsModel == null) ?
            const RefundDetailShimmer() :
            AmountsInWidget(
              currencyCode: refundModel?.order?.currencyCode,
              child: RefundDetailWidget(refundModel: refundModel, orderDetailsId: _orderDetailsId, variation: widget.variation),
            );
          }
        )
      ),
    );
  }
}
