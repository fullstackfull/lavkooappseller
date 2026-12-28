import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// The file of a digital product. One that is made after the sale is chosen here and sent to the customer.
class FileOfDigitalGoodsWidget extends StatefulWidget {
  const FileOfDigitalGoodsWidget({
    super.key,
    required this.goods,
    required this.index,
    required this.isMadeAfterTheSale,
    required this.onDownload,
  });

  final OrderDetailsModel goods;
  final int index;
  final bool isMadeAfterTheSale;
  final VoidCallback onDownload;

  @override
  State<FileOfDigitalGoodsWidget> createState() =>
      _FileOfDigitalGoodsWidgetState();
}

class _FileOfDigitalGoodsWidgetState extends State<FileOfDigitalGoodsWidget> {
  final ReceivePort _port = ReceivePort();
  PlatformFile? _chosen;

  @override
  void initState() {
    super.initState();
    IsolateNameServer.registerPortWithName(_port.sendPort, _portName);
    _port.listen((dynamic _) {
      if (mounted) setState(() {});
    });
    FlutterDownloader.registerCallback(_tellOfTheDownload);
  }

  @override
  void dispose() {
    _port.close();
    super.dispose();
  }

  static const String _portName = 'downloader_send_port';

  static void _tellOfTheDownload(String id, int status, int progress) =>
      IsolateNameServer.lookupPortByName(_portName)
          ?.send(<Object>[id, status, progress]);

  bool get _isWaitedFor =>
      widget.isMadeAfterTheSale && widget.goods.digitalFileAfterSell == null;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final OrderDetailsController orderDetailsController =
        context.watch<OrderDetailsController>();
    final bool isOnItsWay = orderDetailsController.isDownloadLoading &&
        orderDetailsController.downloadIndex == widget.index;
    final String name = _chosen?.name ??
        widget.goods.digitalFileAfterSell ??
        getTranslated(
            _isWaitedFor ? 'product_not_uploaded_yet' : 'digital', context) ??
        '';

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
          color: palette.fill,
          borderRadius: BorderRadius.circular(LavkooShape.input)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(children: <Widget>[
            Icon(Icons.attach_file_rounded,
                size: 20,
                color: _isWaitedFor && _chosen == null
                    ? palette.warning
                    : palette.secondText),
            const SizedBox(width: 9),
            Expanded(
              child: Text(name,
                  style: LavkooType.note
                      .copyWith(height: 1.4, color: palette.text)),
            ),
          ]),
          const SizedBox(height: 10),
          Row(spacing: 10, children: <Widget>[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isOnItsWay ? null : _download,
                icon: isOnItsWay
                    ? const LavkooBusyMarkWidget(size: 18)
                    : const Icon(Icons.download_rounded, size: 18),
                label: Text(getTranslated('download', context)!),
              ),
            ),
            if (widget.isMadeAfterTheSale)
              Expanded(
                child: _chosen == null
                    ? OutlinedButton.icon(
                        onPressed: _choose,
                        icon: const Icon(Icons.attach_file_rounded, size: 18),
                        label: Text(getTranslated('choose_file', context)!),
                      )
                    : LavkooBusyButtonWidget(
                        text: getTranslated('upload', context)!,
                        icon: Icons.upload_rounded,
                        isBusy: orderDetailsController.isUploadLoading,
                        onPressed: _send,
                      ),
              ),
          ]),
        ],
      ),
    );
  }

  void _download() => _isWaitedFor
      ? showCustomSnackBarWidget(
          getTranslated('product_not_uploaded_yet', context), context,
          isToaster: true)
      : widget.onDownload();

  Future<void> _choose() async {
    final OrderDetailsController orderDetailsController =
        context.read<OrderDetailsController>();
    final double most = context
            .read<SplashController>()
            .configModel
            ?.systemGeneralFileUploadMaxSize
            ?.toDouble() ??
        AppConstants.fileImageMaxLimit.toDouble();
    final FilePickerResult? answer = await FilePicker.platform.pickFiles();
    final PlatformFile? picked = answer?.files.single;
    if (picked == null || !mounted) return;

    final Set<String> refused = <String>{
      ...AppConstants.disallowedExtensions,
      if (AppConstants.demo) 'zip',
    };
    if (refused.contains(picked.extension?.toLowerCase())) {
      return showCustomSnackBarWidget(
          getTranslated('invalid_file_type', context), context,
          sanckBarType: SnackBarType.error);
    }
    final File file = File(picked.path!);
    if (ImageValidationHelper.getFileSizeFromFile(file) > most) {
      return showCustomSnackBarWidget(
          '${getTranslated('maximum_image_size', context)} ${most.round()} MB',
          context,
          sanckBarType: SnackBarType.error);
    }
    setState(() => _chosen = picked);
    orderDetailsController.setSelectedFileName(file);
  }

  Future<void> _send() async {
    final OrderDetailsController orderDetailsController =
        context.read<OrderDetailsController>();
    final ApiResponse answer =
        await orderDetailsController.uploadReadyAfterSellDigitalProduct(
            context,
            orderDetailsController.selectedFileForImport,
            Provider.of<AuthController>(context, listen: false).getUserToken(),
            widget.goods.id.toString());
    if (answer.response?.statusCode != 200) return;

    if (mounted) setState(() => _chosen = null);
    final int? orderId = widget.goods.orderId;
    if (orderId != null) {
      await orderDetailsController.readOrderAgain('$orderId');
    }
  }
}
