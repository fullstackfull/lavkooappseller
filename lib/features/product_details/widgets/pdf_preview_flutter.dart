import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/preview_frame_widget.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfPreview extends StatefulWidget {
  final String url;
  final String fileName;
  const PdfPreview({super.key, required this.url, required this.fileName});

  @override
  State<PdfPreview> createState() => _PdfPreviewState();
}

class _PdfPreviewState extends State<PdfPreview> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();


  @override
  Widget build(BuildContext context) => PreviewFrameWidget(
        title: widget.fileName,
        height: .8,
        child: SfPdfViewer.network(widget.url, key: _pdfViewerKey),
      );
}
