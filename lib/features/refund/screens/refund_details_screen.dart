import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_detail_shimmer.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/change_log_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_details_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';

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

  @override
  void initState() {
    super.initState();

    final refundController = Provider.of<RefundController>(context, listen: false);
    refundController.emptyRefundDetailsModel();
    refundController.getRefundReqInfo(context, widget.orderDetailsId);

    if(widget.fromNotification!){
      Provider.of<RefundController>(context, listen: false).emptyRefundModel();
      Provider.of<RefundController>(context, listen: false).getSingleRefundModel(Get.context!, widget.refundModel?.id);
    } else {
      refundModel = widget.refundModel;
    }
    _tabController = TabController(length: 2, initialIndex: 0, vsync: this);

    _tabController?.addListener((){
      if (kDebugMode) {
        print('my index is${_tabController!.index}');
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) async{
        if(widget.fromNotification == true) {
          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (BuildContext context) => const DashboardScreen()), (route)=> false);
        } else {
          return;
        }
      },
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: getTranslated('refund_details', context),
          onBackPressed: () {
            if(widget.fromNotification == true) {
              Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (BuildContext context) => const DashboardScreen()), (route)=> false);
            } else {
              Navigator.of(context).pop();
            }
          },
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
              child: RefundDetailWidget(refundModel: refundModel, orderDetailsId: widget.orderDetailsId, variation: widget.variation),
            );
          }
        )
      ),
    );
  }
}
