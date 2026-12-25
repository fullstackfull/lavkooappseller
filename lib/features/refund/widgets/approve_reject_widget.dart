import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_details_model.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';

class ApprovedAndRejectWidget extends StatefulWidget {
  final RefundModel? refundModel;
  final int? orderDetailsId;
  const ApprovedAndRejectWidget({super.key, this.refundModel, this.orderDetailsId});

  @override
  State<ApprovedAndRejectWidget> createState() => _ApprovedAndRejectWidgetState();
}

class _ApprovedAndRejectWidgetState extends State<ApprovedAndRejectWidget> {
  bool approved = false;
  bool reject = false;
  final TextEditingController noteController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Consumer<RefundController>(
        builder: (context,refundReq,_) {
          if(refundReq.refundDetailsModel != null){
            List<RefundStatus>? status =[];

            if(refundReq.refundDetailsModel?.refundRequest != null && refundReq.refundDetailsModel!.refundRequest!.isNotEmpty){
              status = refundReq.refundDetailsModel?.refundRequest![0].refundStatus;
            }

            if(status!.isNotEmpty){
              if(status[status.length-1].status == 'approved'){
                approved = true;
                reject = false;
              }else if(status[status.length-1].status == 'rejected'){
                approved = false;
                reject = true;
              }
            }
          }
          return LavkooBottomBarWidget(children: [
            if(!reject)
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: LavkooPalette.of(context).error,
                  side: BorderSide(color: LavkooPalette.of(context).error),
                ),
                onPressed: () => _reject(refundReq),
                child: Text(getTranslated('reject', context)!),
              ),
            if(!approved)
              FilledButton(
                onPressed: () => _approve(refundReq),
                child: Text(getTranslated('approve', context)!),
              ),
          ]);
        }
    );
  }

  void _reject(RefundController refundReq) {
    if(widget.refundModel!.customer == null){
      showCustomSnackBarWidget(getTranslated('customer_account_was_deleted_you_cant_update_status', context), context);
    }else{
      showDialog(context: context, builder: (BuildContext context){
        return ConfirmationDialogWidget(icon:  Images.cross,
            description: getTranslated('are_you_sure_want_to_reject', context),
            note: noteController,
            refund: true,
            onYesPressed: () {
              if(noteController.text.trim().isEmpty) {
                showCustomToast(isSuccess: false, message: getTranslated('note_required', context) ?? '', context: context);
              } else{
                refundReq.isLoading ?
                const Center(child: CircularProgressIndicator()):refundReq.updateRefundStatus(context, widget.refundModel!.id, 'rejected', noteController.text.trim()).then((value) {
                  if(value.response?.statusCode ==200) {
                    Provider.of<RefundController>(Get.context!, listen: false).getRefundReqInfo(Get.context!, widget.orderDetailsId);
                    Provider.of<RefundController>(Get.context!, listen: false).getRefundList(Get.context!);
                    Navigator.pop(Get.context!);
                    noteController.clear();
                  }
                });
              }
            }
        );
      });
    }
  }

  void _approve(RefundController refundReq) {
    if(widget.refundModel!.customer == null){
      showCustomSnackBarWidget(getTranslated('customer_account_was_deleted_you_cant_update_status', context), context);
    }else{
      showDialog(context: context,barrierDismissible: false, builder: (BuildContext context){
        return ConfirmationDialogWidget(
          icon:  Images.okIcon,
          description: getTranslated('are_you_sure_want_to_approve', context),
          color: LavkooPalette.of(context).success,
          note: noteController,
          refund: true,
          onYesPressed: () {
            refundReq.isLoading?
            const Center(child: CircularProgressIndicator()):refundReq.updateRefundStatus(context, widget.refundModel!.id, 'approved',noteController.text.trim()).then((value) {
              if(value.response?.statusCode == 200) {
                Provider.of<RefundController>(Get.context!, listen: false).getRefundReqInfo(Get.context!, widget.orderDetailsId);
                Provider.of<RefundController>(Get.context!, listen: false).getRefundList(Get.context!);
                Navigator.pop(Get.context!);
                noteController.clear();
              }
            });
          });
      });
    }}
}
