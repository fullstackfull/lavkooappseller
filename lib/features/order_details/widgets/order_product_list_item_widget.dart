import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/data/model/image_full_url.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';

import 'package:syriacosmeticsmanger/core/app_context.dart';



class OrderedProductListItemWidget extends StatefulWidget {
  final OrderDetailsModel? orderDetailsModel;
  final String? paymentStatus;
  final OrderModel? orderModel;
  final int? orderId;
  final int? index;
  final int? length;
  const OrderedProductListItemWidget({super.key, this.orderDetailsModel, this.paymentStatus, this.orderModel, this.orderId, this.index, this.length});

  @override
  State<OrderedProductListItemWidget> createState() => _OrderedProductListItemWidgetState();
}

class _OrderedProductListItemWidgetState extends State<OrderedProductListItemWidget> {
  final ReceivePort _port = ReceivePort();


  @override
  void initState() {
    super.initState();

    IsolateNameServer.registerPortWithName(_port.sendPort, 'downloader_send_port');
    _port.listen((dynamic data) {
      setState((){ });
    });

    FlutterDownloader.registerCallback(downloadCallback);
  }

  static void downloadCallback(String id, int status, int progress) {
    final SendPort? send = IsolateNameServer.lookupPortByName('downloader_send_port');
    send?.send([id, status, progress]);
  }


  PlatformFile? fileNamed;
  File? file;
  int?  fileSize;
  DigitalVariation? digitalVariation;
  Variation? variation;
  @override
  Widget build(BuildContext context) {
    if(widget.orderDetailsModel!.productDetails != null && widget.orderDetailsModel!.variant != null && widget.orderDetailsModel!.variant!.isNotEmpty && widget.orderDetailsModel!.productDetails?.productType == 'digital') {
      for(DigitalVariation dv in widget.orderDetailsModel!.productDetails!.digitalVariation ?? []) {
        if(dv.variantKey == widget.orderDetailsModel!.variant){
          digitalVariation = dv;
        }
      }
    }

    if (widget.orderDetailsModel?.productDetails?.productType == 'physical' && widget.orderDetailsModel!.productDetails?.variation != null && widget.orderDetailsModel!.productDetails!.variation!.isNotEmpty) {
      for(Variation v in widget.orderDetailsModel!.productDetails!.variation ?? []) {
        if(v.type == widget.orderDetailsModel!.variant){
          variation = v;
        }
      }
    }

    if (widget.orderDetailsModel!.productDetails == null) return const SizedBox();

    final LavkooPalette palette = LavkooPalette.of(context);
    final product = widget.orderDetailsModel!.productDetails!;
    final bool hasVariant = widget.orderDetailsModel!.variant != null && widget.orderDetailsModel!.variant!.isNotEmpty;
    final double price = (hasVariant && product.productType == 'digital' && digitalVariation != null) ?
      double.parse(digitalVariation!.price!.toString()) :
      (product.productType == 'physical' && product.variation != null && product.variation!.isNotEmpty) ?
      variation?.price ?? 0 : product.unitPrice!.toDouble();
    final bool hasDiscount = (product.discount ?? 0) > 0;

    return Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(LavkooShape.inner),
                child: CustomImageWidget(height: 72, width: 72,
                  image: '${product.thumbnailFullUrl?.path}'),
              ),

              if(hasDiscount || product.clearanceSale != null)
                PositionedDirectional(bottom: 4, start: 4, child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(color: palette.primary, borderRadius: BorderRadius.circular(LavkooShape.button)),
                  child: Text(PriceConverter.percentageCalculation(
                      context,
                      product.unitPrice,
                      product.clearanceSale != null ? product.clearanceSale?.discountAmount : product.discount,
                      product.clearanceSale != null ? product.clearanceSale?.discountType : product.discountType,
                    ), style: robotoBold.copyWith(color: palette.onPrimary, fontSize: 12.5)),
                )),
            ]),
            const SizedBox(width: 12),

            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(product.name ?? '',
                  style: robotoMedium.copyWith(fontSize: 14, height: 1.4, color: palette.text),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
                if(hasVariant)
                  Text(widget.orderDetailsModel!.variant!,
                    style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
                const SizedBox(height: 6),
                Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(PriceConverter.convertPrice(context, price, discount: product.discount, discountType: product.discountType),
                    style: robotoBold.copyWith(fontSize: 14.5, color: palette.primary)),
                  if(hasDiscount)
                    Text(PriceConverter.convertPrice(context, price),
                      style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText, decoration: TextDecoration.lineThrough)),
                ]),
              ]),
            ),
            const SizedBox(width: 8),

            Semantics(
              label: '${getTranslated('qty', context)}: ${widget.orderDetailsModel!.qty}',
              excludeSemantics: true,
              child: Container(
                constraints: const BoxConstraints(minWidth: 40),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(color: palette.surfaceAlt, borderRadius: BorderRadius.circular(LavkooShape.button)),
                child: Text('\u00d7 ${widget.orderDetailsModel!.qty}', textDirection: TextDirection.ltr,
                  style: robotoBold.copyWith(fontSize: 13, color: palette.text)),
              ),
            ),
          ]),


          SizedBox(height: widget.orderDetailsModel!.productDetails!.productType =='digital'?
          Dimensions.paddingSizeSmall : 0),
          widget.orderDetailsModel!.productDetails!.productType =='digital' ?
          Consumer<OrderDetailsController>(
              builder: (context, orderDetailsController, _) {
                return Row(mainAxisAlignment: MainAxisAlignment.end,crossAxisAlignment: CrossAxisAlignment.end, children: [
                  FilledButton.icon(
                    onPressed: () {
                      if(widget.orderDetailsModel!.productDetails!.digitalProductType == 'ready_after_sell' &&
                          widget.orderDetailsModel!.digitalFileAfterSell == null ){
                        showCustomSnackBarWidget(getTranslated('product_not_uploaded_yet', context), context, isToaster: true);
                      }else{
                        _downloadProduct(widget.index!);
                      }
                    },
                    icon: (orderDetailsController.isDownloadLoading && orderDetailsController.downloadIndex == widget.index) ?
                      SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: palette.onPrimary)) :
                      const Icon(Icons.download_rounded, size: 18),
                    label: Text('${getTranslated('download', context)}'),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeDefault),
                  widget.orderDetailsModel!.productDetails!.digitalProductType == 'ready_after_sell' ?
                  Expanded(
                    child: Column(children: [
                      InkWell(onTap: ()async {
                        List<String> disallowedFileExtensions = [];
                        disallowedFileExtensions.addAll(AppConstants.disallowedExtensions);

                        if(AppConstants.demo) {
                          disallowedFileExtensions.addAll(['zip']);
                        }

                        FilePickerResult? result = await FilePicker.platform.pickFiles();

                        bool hasInvalidFile = false;

                        if(result != null) {
                          if (disallowedFileExtensions.contains(result.files.first.extension?.toLowerCase())) {
                            hasInvalidFile = true;
                            result = null;
                          }
                        }

                        if(hasInvalidFile) {
                          showCustomSnackBarWidget('${getTranslated('invalid_file_type', Get.context!)} ', Get.context!, sanckBarType: SnackBarType.error);
                        }

                        ConfigModel? configModel = Provider.of<SplashController>(Get.context!, listen: false).configModel;

                        if (result != null) {
                          file = File(result.files.single.path!);
                          double fileSizeInMB = ImageValidationHelper.getFileSizeFromFile(file!);

                          if(fileSizeInMB > (configModel?.systemGeneralFileUploadMaxSize ?? AppConstants.fileImageMaxLimit)) {
                            if(context.mounted){
                              showCustomSnackBarWidget('${getTranslated('maximum_image_size', context)} ${(configModel?.systemGeneralFileUploadMaxSize ?? AppConstants.fileImageMaxLimit)}MB', context, sanckBarType: SnackBarType.warning);
                            }
                          } else {
                            fileSize = await file!.length();
                            fileNamed = result.files.first;
                            orderDetailsController.setSelectedFileName(file);
                          }
                        } else {

                        }
                      },
                        child: Builder(
                            builder: (context) {
                              return Column(mainAxisAlignment: MainAxisAlignment.center,crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    widget.orderDetailsModel!.digitalFileAfterSell != null && fileNamed == null?
                                    Text(widget.orderDetailsModel!.digitalFileAfterSell!, maxLines: 2,overflow: TextOverflow.ellipsis,
                                        style: robotoRegular.copyWith()):
                                    Text(fileNamed != null? fileNamed?.name??'':'',maxLines: 2,overflow: TextOverflow.ellipsis,
                                        style: robotoRegular.copyWith()),
                                    if(fileNamed == null)
                                    IgnorePointer(child: OutlinedButton.icon(onPressed: () {},
                                      icon: const Icon(Icons.attach_file_rounded, size: 18),
                                      label: Text('${getTranslated('choose_file', context)}'))),
                                  ]);
                            }
                        ),
                      ),

                      if(fileNamed != null)
                      FilledButton.icon(
                        onPressed: () async {
                          final ApiResponse answer = await orderDetailsController.uploadReadyAfterSellDigitalProduct(context, orderDetailsController.selectedFileForImport,
                              Provider.of<AuthController>(context, listen: false).getUserToken(), widget.orderDetailsModel!.id.toString());
                          if (answer.response?.statusCode != 200) return;

                          if (mounted) setState(() => fileNamed = null);
                          final int? orderId = widget.orderDetailsModel!.orderId;
                          if (orderId != null) await orderDetailsController.getOrderDetails('$orderId');
                        },
                        icon: orderDetailsController.isUploadLoading ?
                          SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: palette.onPrimary)) :
                          const Icon(Icons.upload_rounded, size: 18),
                        label: Text('${getTranslated('upload', context)}'),
                      ),
                    ]),
                  ) : const SizedBox()
                ]);
              }
          ) : const SizedBox(),
        ]);
  }

  void _downloadProduct(int index ){
    // Read, not interpolated. A file the platform cannot address answers `path: null` beside its 404, and interpolating that
    // null handed the downloader the four letters "null" as a URL (K-17).
    final bool afterSell = widget.orderDetailsModel!.productDetails!.digitalProductType == 'ready_after_sell';
    final ImageFullUrl? file = afterSell
        ? widget.orderDetailsModel?.digitalFileAfterSellFullUrl
        : widget.orderDetailsModel?.productDetails?.digitalFileReadyFullUrl;

    String url = file?.path ?? '';

    String filename = file?.key ?? '';

    Provider.of<OrderDetailsController>(context, listen: false).productDownload(
        url: url,
        fileName: filename,
        index: index
    );
  }

}




