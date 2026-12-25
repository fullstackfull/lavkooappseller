import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_details_model.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_attachment_list_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/approve_reject_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/customer_info_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/delivery_man_info_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_pricing_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';



class RefundDetailWidget extends StatefulWidget {
  final RefundModel? refundModel;
  final int? orderDetailsId;
  final String? variation;
  const RefundDetailWidget({super.key, required this.refundModel, required this.orderDetailsId, this.variation});
  @override
  RefundDetailWidgetState createState() => RefundDetailWidgetState();
}

class RefundDetailWidgetState extends State<RefundDetailWidget> {

  final ScrollController _scrollController = ScrollController();
  bool showButton = false;

  @override
  void initState() {
    Provider.of<RefundController>(context, listen: false).setInitialResetButton();
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RefundController>(
      builder: (context, refundReq, _) {
        if(refundReq.refundDetailsModel != null){
          List<RefundStatus>? status =[];

          if(refundReq.refundDetailsModel?.refundRequest != null && refundReq.refundDetailsModel!.refundRequest!.isNotEmpty) {
            status = refundReq.refundDetailsModel?.refundRequest![0].refundStatus;
            widget.refundModel?.status = refundReq.refundDetailsModel?.refundRequest![0].status;
          }


          String changeBy = '';
          for(RefundStatus action in status!){
            if (kDebugMode) {
              print('=====>${action.changeBy}');
            }
            if(action.changeBy == 'admin'){
              changeBy = 'admin';
              showButton = false;
            }
          }

          if(changeBy != 'admin'){
            showButton = true;
          }
        }

        final RefundModel refund = widget.refundModel!;

        return Column(children: [
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                RefundDataWidget(refundModel: refund).animateSectionEntrance(index: 1),
                if (refund.product != null) _product(context, refundReq).animateSectionEntrance(index: 2),
                LavkooGroupWidget(
                  title: getTranslated('refund_reason', context)!,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(refund.refundReason ?? '', style: robotoRegular.copyWith(fontSize: 14, height: 1.7, color: LavkooPalette.of(context).text)),
                    if (refund.images?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 12),
                      RefundAttachmentListWidget(refundModel: refund),
                    ],
                  ]),
                ).animateSectionEntrance(index: 3),
                RefundPricingWidget(refundModel: refund).animateSectionEntrance(index: 4),
                if (refund.customer != null)
                  CustomerInfoWidget(refundModel: refund).animateSectionEntrance(index: 5)
                else
                  LavkooNoticeWidget(
                    icon: Icons.person_off_outlined,
                    color: LavkooPalette.of(context).error,
                    child: Text(getTranslated('customer_not_available', context)!),
                  ),
                if (refundReq.refundDetailsModel?.deliverymanDetails != null)
                  DeliveryManInfoWidget(refundReq: refundReq).animateSectionEntrance(index: 6),
              ],
            ),
          ),

          if (refundReq.refundDetailsModel!.refundRequest![0].refundStatus == null ||
              refundReq.refundDetailsModel!.refundRequest![0].refundStatus!.isEmpty ||
              refundReq.refundDetailsModel!.refundRequest![0].refundStatus!.last.changeBy != 'admin')
            ApprovedAndRejectWidget(refundModel: refund, orderDetailsId: widget.orderDetailsId),
        ]);
      },
    );
  }

  Widget _product(BuildContext context, RefundController refundReq) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final product = widget.refundModel!.product!;
    final String variant = widget.refundModel?.orderDetails?.variant ?? '';
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 13, color: palette.mutedText);

    return LavkooGroupWidget(
      title: getTranslated('product_list', context)!,
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CustomImageWidget(image: '${product.thumbnailFullUrl?.path}', width: 64, height: 64, fit: BoxFit.cover),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14.5, height: 1.4, color: palette.text)),
            if (variant.isNotEmpty) Text(variant, style: quiet),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(
                child: Text(
                  PriceConverter.convertPrice(context,
                    refundReq.refundDetailsModel!.productPrice!,
                    discount: refundReq.refundDetailsModel!.productTotalDiscount,
                    discountType: product.discountType),
                  style: robotoBold.copyWith(fontSize: 15, color: palette.primary),
                ),
              ),
              if ((product.discount ?? 0) > 0) ...[
                LavkooPillWidget(
                  text: PriceConverter.percentageCalculation(context, product.unitPrice, product.discount, product.discountType),
                  color: palette.success,
                ),
                const SizedBox(width: 8),
              ],
              Text('${getTranslated('qty', context)}: ${refundReq.refundDetailsModel?.quntity}', style: quiet),
            ]),
          ]),
        ),
      ]),
    );
  }
}
