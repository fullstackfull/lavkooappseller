import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_details_model.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/approve_reject_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_detail_shimmer.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_details_widget.dart';
import 'package:syriacosmeticsmanger/helper/leave_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// One request for money, from the letter of its customer to the day the money went back.
class RefundDetailsScreen extends StatefulWidget {
  const RefundDetailsScreen({
    super.key,
    this.refundModel,
    this.orderDetailsId,
    this.variation,
    this.fromNotification = false,
  });

  final RefundModel? refundModel;
  final int? orderDetailsId;
  final String? variation;
  final bool? fromNotification;

  @override
  State<RefundDetailsScreen> createState() => _RefundDetailsScreenState();
}

class _RefundDetailsScreenState extends State<RefundDetailsScreen> {
  late final RefundController _refunds = context.read<RefundController>();

  bool get _isFromANotice => widget.fromNotification ?? false;

  /// A notice brings the number of the request alone.
  RefundModel? get _refund =>
      _isFromANotice ? _refunds.refundModel : widget.refundModel;

  @override
  void initState() {
    super.initState();
    _refunds.emptyRefundDetailsModel();
    if (_isFromANotice) _refunds.emptyRefundModel();
    // The page is told what it loads once it is drawn: a controller may not speak while it is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  /// A notice names the refund, and not always the line of the order it is about, which the refund itself knows.
  Future<void> _load() async {
    if (_isFromANotice) {
      await _refunds.getSingleRefundModel(context, widget.refundModel?.id);
    }
    final int? line = widget.orderDetailsId ?? _refund?.orderDetailsId;
    if (line != null && mounted) {
      await _refunds.getRefundReqInfo(context, line);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: Navigator.canPop(context),
        onPopInvokedWithResult: (bool didPop, _) {
          if (!didPop) leavePage(context, home: const DashboardScreen());
        },
        child: Consumer<RefundController>(
          builder: (BuildContext context, RefundController refunds, _) {
            final RefundModel? refund = _refund;
            final RefundDetailsModel? details = refunds.refundDetailsModel;
            final bool isRead = refund != null && details != null;

            return Scaffold(
              appBar: CustomAppBarWidget(
                title: getTranslated('refund_details', context),
                onBackPressed: () =>
                    leavePage(context, home: const DashboardScreen()),
              ),
              body: isRead
                  ? RefreshIndicator(
                      onRefresh: _load,
                      child: AmountsInWidget(
                        currencyCode: refund.order?.currencyCode,
                        child: RefundDetailWidget(
                            refund: refund,
                            details: details,
                            variation: widget.variation),
                      ),
                    )
                  : LavkooUnreadWidget(
                      why: refunds.whyNotRead(RefundController.oneRequest),
                      again: _load,
                      waiting: const RefundDetailShimmer(),
                    ),
              bottomNavigationBar: isRead
                  ? ApprovedAndRejectWidget(refund: refund, details: details)
                  : null,
            );
          },
        ),
      );
}
