import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The pages of a document, read over the page it belongs to.
class PdfPreview extends StatelessWidget {
  const PdfPreview({super.key, required this.url, required this.fileName});

  final String url;
  final String fileName;

  static const double _partOfTheScreen = .68;

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: fileName,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(LavkooShape.photo),
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * _partOfTheScreen,
            child: SfPdfViewer.network(url),
          ),
        ),
      );
}
