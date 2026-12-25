import 'dart:isolate';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/preview_frame_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product_details/controllers/product_details_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';

class DownloadPreview extends StatefulWidget {
  final String url;
  final String fileName;
  const DownloadPreview({super.key, required this.url, required this.fileName});

  @override
  State<DownloadPreview> createState() => _DownloadPreviewState();
}

class _DownloadPreviewState extends State<DownloadPreview> {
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




  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return PreviewFrameWidget(
      title: '${getTranslated('download_preview_file', context)}',
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.insert_drive_file_outlined, size: 48, color: palette.primary),
        const SizedBox(height: 10),
        Text(widget.fileName, textAlign: TextAlign.center, style: robotoRegular.copyWith(fontSize: 14, color: palette.mutedText)),
        const SizedBox(height: 20),
        Consumer<ProductDetailsController>(
          builder: (context, productDetailsController, _) => SizedBox(
            width: double.infinity,
            child: LavkooBusyButtonWidget(
              icon: Icons.download_rounded,
              text: getTranslated('download_now', context)!,
              isBusy: productDetailsController.isDownloadLoading,
              onPressed: () => productDetailsController.previewDownload(url: widget.url, fileName: widget.fileName),
            ),
          ),
        ),
      ]),
    );
  }
}
