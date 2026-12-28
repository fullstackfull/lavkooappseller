import 'package:flutter/material.dart';
// It comes with the viewer, and pubspec.yaml pins its version.
// ignore: depend_on_referenced_packages
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The pages of a document, read over the page it belongs to.
class PdfPreview extends StatefulWidget {
  const PdfPreview({super.key, required this.url, required this.fileName});

  final String url;
  final String fileName;

  @override
  State<PdfPreview> createState() => _PdfPreviewState();
}

class _PdfPreviewState extends State<PdfPreview> {
  static const double _partOfTheScreen = .62;

  bool _cannotBeRead = false;

  /// How many pages it has, once that is known.
  int _pages = 0;
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: widget.fileName,
      child: _cannotBeRead
          ? LavkooEmptyWidget(
              scene: LavkooScene.candleOut,
              title: getTranslated('document_cannot_be_read', context)!)
          : Column(children: <Widget>[
              Container(
                clipBehavior: Clip.antiAlias,
                foregroundDecoration: BoxDecoration(
                    border: Border.all(color: palette.border),
                    borderRadius: BorderRadius.circular(LavkooShape.photo)),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(LavkooShape.photo)),
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * _partOfTheScreen,
                  child: SfPdfViewerTheme(
                    data: SfPdfViewerThemeData(
                        backgroundColor: palette.surfaceAlt,
                        progressBarColor: palette.accent),
                    child: SfPdfViewer.network(
                      widget.url,
                      canShowPageLoadingIndicator: false,
                      canShowScrollStatus: false,
                      onDocumentLoaded: (PdfDocumentLoadedDetails read) =>
                          setState(() => _pages = read.document.pages.count),
                      onDocumentLoadFailed: (_) =>
                          setState(() => _cannotBeRead = true),
                      onPageChanged: (PdfPageChangedDetails turned) =>
                          setState(() => _page = turned.newPageNumber),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                  _pages == 0
                      ? ''
                      : getTranslated('page_of_pages', context)!
                          .replaceFirst('{page}', '$_page')
                          .replaceFirst('{count}', '$_pages'),
                  style: LavkooType.note.copyWith(color: palette.secondText)),
            ]),
    );
  }
}
