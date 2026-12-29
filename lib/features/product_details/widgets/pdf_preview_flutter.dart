import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_rings_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wheel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_pass_textfeild_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/file_not_shown_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The pages of a document, read over the page it belongs to. They are pushed on with a finger or turned with the two
/// buttons under them, and a touch on their number leads to any of them.
class PdfPreview extends StatefulWidget {
  const PdfPreview({super.key, required this.url, required this.fileName});

  final String url;
  final String fileName;

  @override
  State<PdfPreview> createState() => _PdfPreviewState();
}

class _PdfPreviewState extends State<PdfPreview> {
  static const double _partOfTheScreen = .62;

  final PdfViewerController _document = PdfViewerController();
  bool _cannotBeRead = false;

  /// Its owner locked it with a password.
  bool _isLocked = false;
  String? _password;

  /// How many pages it has, once that is known.
  int _pages = 0;
  int _page = 1;

  @override
  void dispose() {
    _document.dispose();
    super.dispose();
  }

  Future<void> _chooseThePage() async {
    final int? page = await showLavkooSheet<int>(
        context, (_) => _PageSheet(page: _page, pages: _pages));
    if (page != null && mounted) _document.jumpToPage(page);
  }

  void _wasNotRead(PdfDocumentLoadFailedDetails refusal) => setState(() {
        _isLocked = refusal.error == 'Empty Password Error' ||
            refusal.error == 'Invalid Password Error';
        _cannotBeRead = !_isLocked;
      });

  void _openWith(String password) => setState(() {
        _password = password;
        _isLocked = false;
      });

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: widget.fileName,
        child: _cannotBeRead
            ? FileNotShownWidget(
                getTranslated('document_cannot_be_read', context)!,
                again: () => setState(() => _cannotBeRead = false))
            : _isLocked
                ? _LockedDocument(
                    wasRefused: _password != null, onOpen: _openWith)
                : Column(children: <Widget>[
                    _frame(context),
                    const SizedBox(height: 12),
                    _turning(context),
                  ]),
      );

  Widget _frame(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      height: MediaQuery.sizeOf(context).height * _partOfTheScreen,
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
          border: Border.all(color: palette.border),
          borderRadius: BorderRadius.circular(LavkooShape.photo)),
      decoration: BoxDecoration(
          color: palette.surfaceAlt,
          borderRadius: BorderRadius.circular(LavkooShape.photo)),
      child: Stack(fit: StackFit.expand, children: <Widget>[
        SfPdfViewer.network(
          widget.url,
          controller: _document,
          password: _password,
          canShowPasswordDialog: false,
          canShowPageLoadingIndicator: false,
          canShowScrollHead: false,
          canShowScrollStatus: false,
          onDocumentLoaded: (PdfDocumentLoadedDetails read) =>
              setState(() => _pages = read.document.pages.count),
          onDocumentLoadFailed: _wasNotRead,
          onPageChanged: (PdfPageChangedDetails turned) =>
              setState(() => _page = turned.newPageNumber),
        ),
        if (_pages == 0)
          ColoredBox(
              color: palette.surfaceAlt,
              child: const Center(child: LavkooRingsWidget())),
      ]),
    );
  }

  /// Its place is kept while the document comes, so that nothing jumps under the thumb.
  Widget _turning(BuildContext context) {
    if (_pages < 2) {
      return SizedBox(
          height: LavkooShape.touch,
          child: Center(child: _pages == 0 ? null : _number(context)));
    }

    return Row(children: <Widget>[
      LavkooRoundButtonWidget(
          icon: Icons.keyboard_arrow_up_rounded,
          label: getTranslated('previous_page', context)!,
          size: LavkooShape.touch,
          onTap: _page > 1 ? _document.previousPage : null),
      Expanded(
        child: Center(
            child:
                TextButton(onPressed: _chooseThePage, child: _number(context))),
      ),
      LavkooRoundButtonWidget(
          icon: Icons.keyboard_arrow_down_rounded,
          label: getTranslated('next_page', context)!,
          size: LavkooShape.touch,
          onTap: _page < _pages ? _document.nextPage : null),
    ]);
  }

  Widget _number(BuildContext context) => Text(
      getTranslated('page_of_pages', context)!
          .replaceFirst('{page}', '$_page')
          .replaceFirst('{count}', '$_pages'),
      style: LavkooType.label.copyWith(color: LavkooPalette.of(context).text));
}

/// A document opens to whoever knows its password.
class _LockedDocument extends StatefulWidget {
  const _LockedDocument({required this.wasRefused, required this.onOpen});

  /// A password was given and is not the right one.
  final bool wasRefused;
  final ValueChanged<String> onOpen;

  @override
  State<_LockedDocument> createState() => _LockedDocumentState();
}

class _LockedDocumentState extends State<_LockedDocument> {
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LavkooEmptyWidget(
        scene: LavkooScene.lock,
        title: getTranslated('document_is_locked', context)!,
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 12),
        action: Column(children: <Widget>[
          LavkooFieldWidget(
            name: getTranslated('password', context)!,
            fault: widget.wasRefused
                ? getTranslated('document_password_is_wrong', context)
                : null,
            child: CustomPasswordTextFieldWidget(
                controller: _password, textInputAction: TextInputAction.done),
          ),
          ListenableBuilder(
            listenable: _password,
            builder: (BuildContext context, _) => SizedBox(
              width: double.infinity,
              child: LavkooBusyButtonWidget(
                text: getTranslated('open_the_document', context)!,
                onPressed: _password.text.isEmpty
                    ? null
                    : () => widget.onOpen(_password.text),
              ),
            ),
          ),
        ]),
      );
}

/// Any page of a document, turned to with the thumb.
class _PageSheet extends StatefulWidget {
  const _PageSheet({required this.page, required this.pages});

  final int page;
  final int pages;

  @override
  State<_PageSheet> createState() => _PageSheetState();
}

class _PageSheetState extends State<_PageSheet> {
  late int _page = widget.page;

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: getTranslated('go_to_page', context)!,
        actions: <Widget>[
          LavkooBusyButtonWidget(
              text: getTranslated('open_the_page', context)!,
              onPressed: () => Navigator.pop(context, _page)),
        ],
        child: LavkooWheelWidget(
          label: getTranslated('go_to_page', context)!,
          values: <String>[
            for (int page = 1; page <= widget.pages; page++) '$page',
          ],
          chosen: _page - 1,
          onChosen: (int place) => setState(() => _page = place + 1),
        ),
      );
}
