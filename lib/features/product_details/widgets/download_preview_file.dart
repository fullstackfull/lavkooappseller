import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_file_leaf_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/controllers/product_details_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A file this app cannot show: what it is called, and the button that brings it to the phone.
class DownloadPreview extends StatefulWidget {
  const DownloadPreview({super.key, required this.url, required this.fileName});

  final String url;
  final String fileName;

  @override
  State<DownloadPreview> createState() => _DownloadPreviewState();
}

class _DownloadPreviewState extends State<DownloadPreview> {
  final ReceivePort _port = ReceivePort();

  static const String _portName = 'downloader_send_port';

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

  static void _tellOfTheDownload(String id, int status, int progress) =>
      IsolateNameServer.lookupPortByName(_portName)
          ?.send(<Object>[id, status, progress]);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: getTranslated('download_preview_file', context)!,
      actions: <Widget>[
        Consumer<ProductDetailsController>(
          builder: (_, ProductDetailsController details, __) =>
              LavkooBusyButtonWidget(
            icon: Icons.download_rounded,
            text: getTranslated('download_now', context)!,
            isBusy: details.isDownloadLoading,
            onPressed: () => details.previewDownload(
                url: widget.url, fileName: widget.fileName),
          ),
        ),
      ],
      child: Center(
          child: Column(children: <Widget>[
        LavkooNicheWidget(
          width: 128,
          height: 132,
          child: Center(
            child: SizedBox(
                height: 84,
                child: FittedBox(
                    child: LavkooFileLeafWidget(name: widget.fileName))),
          ),
        ),
        const SizedBox(height: 14),
        LavkooNameText(widget.fileName,
            style: LavkooType.label.copyWith(color: palette.text)),
      ])),
    );
  }
}
