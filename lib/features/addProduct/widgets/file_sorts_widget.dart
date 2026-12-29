import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tick_tiles_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/file_upload_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_chapter_frame_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_figure_input_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_file_slot_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_names_field_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What sorts of file a digital product comes as. Each sort has its extensions, and every extension is a sheet with a price
/// and a code of its own and, where the file is ready, the file itself.
class FileSortsWidget extends StatelessWidget {
  const FileSortsWidget({super.key, required this.draft, required this.at});

  final ProductDraft draft;
  final PlaceOfPart at;

  /// The words are the ones the server knows.
  static const Map<String, IconData> sorts = <String, IconData>{
    'Audio': Icons.volume_up_rounded,
    'Video': Icons.play_circle_outline_rounded,
    'Document': Icons.description_outlined,
    'Software': Icons.settings_outlined,
  };

  static String nameOf(String sort, BuildContext context) =>
      getTranslated('files_of_${sort.toLowerCase()}', context) ?? sort;

  DigitalProductController get _files => draft.files;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: LavkooGrowWidget(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              at(ProductPart.sortsOfFile, _tiles(context)),
              if (draft.fault(ProductPart.sortsOfFile, context)
                  case final String fault)
                LavkooFaultWidget(fault),
              for (final (int place, String sort)
                  in _files.selectedDigitalVariation.indexed)
                _sort(context, place, sort),
            ],
          ),
        ),
      );

  Widget _tiles(BuildContext context) =>
      LavkooTickTilesWidget(ticks: <LavkooTick>[
        for (final MapEntry<String, IconData> sort in sorts.entries)
          LavkooTick(
            name: nameOf(sort.key, context),
            icon: sort.value,
            isOn: _files.selectedDigitalVariation.contains(sort.key),
            onChanged: (bool isOn) => isOn
                ? _files.addDigitalProductVariation(sort.key)
                : _takeAway(context, sort.key),
          ),
      ]);

  /// Its prices and its files go with it, so that is asked where there are any.
  Future<void> _takeAway(BuildContext context, String sort) async {
    final int place = _files.selectedDigitalVariation.indexOf(sort);
    void takeAway() => _files.removeDigitalVariant(place);

    _files.variationFileList[place].isEmpty
        ? takeAway()
        : await LavkooAskWidget.show(
            context,
            title:
                '${getTranslated('take_these_files_out', context)}: ${nameOf(sort, context)}',
            note: getTranslated('take_these_files_out_note', context)!,
            action: getTranslated('take_out', context)!,
            onYes: takeAway,
          );
  }

  Widget _sort(BuildContext context, int place, String sort) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<String> extensions = _files.digitalVariationExtantion[place];
    final int firstEmpty = _files.digitalVariationExtantion
        .indexWhere((List<String> extensions) => extensions.isEmpty);
    final Widget field = ProductNamesFieldWidget(
      label: getTranslated('extension', context)!,
      placeholder: getTranslated('extension_example', context),
      controller: _files.extentionControllerList[place],
      names: extensions,
      fault: extensions.isEmpty
          ? draft.fault(ProductPart.extensions, context)
          : null,
      onAdded: (String extension) => _files.addExtension(place, extension),
      onRemoved: (int file) => _files.removeExtension(place, file),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(children: <Widget>[
            Icon(sorts[sort] ?? Icons.insert_drive_file_outlined,
                size: 22, color: palette.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(nameOf(sort, context),
                  style: LavkooType.title.copyWith(color: palette.text)),
            ),
          ]),
          const SizedBox(height: 10),
          if (place == firstEmpty)
            at(ProductPart.extensions, const SizedBox.shrink()),
          field,
          if (extensions.isNotEmpty)
            LavkooPaperWidget(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: <Widget>[
                for (final (int file, String extension)
                    in extensions.indexed) ...<Widget>[
                  if (file > 0) LavkooDottedLineWidget(color: palette.border),
                  _sheet(context, extension,
                      _files.variationFileList[place][file]),
                ],
              ]),
            ),
        ],
      ),
    );
  }

  Widget _sheet(BuildContext context, String extension, FileUploadModel file) {
    String? faultWhere(ProductPart part, bool isMissing) =>
        isMissing ? draft.fault(part, context) : null;
    final bool isFileMissing = file.fileName == null;

    return Padding(
      key: ObjectKey(file),
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _FoldedSheet(extension),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: <Widget>[
                ProductFigureInputWidget.amount(
                  controller: file.priceController!,
                  label: getTranslated('price', context)!,
                  money: draft.original?.money,
                  fault: faultWhere(ProductPart.filePrices,
                      file.priceController!.text.trim().isEmpty),
                ),
                TextField(
                  controller: file.skuController,
                  textDirection: TextDirection.ltr,
                  textInputAction: TextInputAction.done,
                  style: LavkooType.figure(17,
                      color: LavkooPalette.of(context).text),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: getTranslated('sku', context),
                    errorText: faultWhere(ProductPart.fileCodes,
                        file.skuController!.text.trim().isEmpty),
                    errorMaxLines: 3,
                  ),
                ),
                if (draft.isAReadyFile) ...<Widget>[
                  ProductFileSlotWidget(
                    label: getTranslated('upload_file', context)!,
                    fileName: file.fileName,
                    isBusy: _files.isOnItsWayOut(file),
                    isFaulty:
                        faultWhere(ProductPart.files, isFileMissing) != null,
                    onPick: () => _files.pickFileForDigitalProduct(file),
                    onRemove: () => _emptyTheSlot(context, file),
                  ),
                  if (faultWhere(ProductPart.files, isFileMissing)
                      case final String fault)
                    LavkooFaultWidget(fault),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A file that was only chosen here is simply let go; one the server has is deleted there at once, so that is asked.
  Future<void> _emptyTheSlot(BuildContext context, FileUploadModel file) async {
    LavkooHaptics.selection();
    if (file.file != null || file.keyAtTheServer == null) {
      _files.removeFileForDigitalProduct(file);
      return;
    }

    await LavkooAskWidget.show(
      context,
      title: getTranslated('delete_this_file', context)!,
      note: getTranslated('delete_this_file_note', context)!,
      action: getTranslated('delete', context)!,
      onYes: () => _files.deleteDigitalVariationFile(draft.original!.id!, file),
    );
  }
}

/// A sheet with a folded corner that carries the extension of a file.
class _FoldedSheet extends StatelessWidget {
  const _FoldedSheet(this.extension);

  final String extension;

  static const double _fold = 16;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: CustomPaint(
        painter: _SheetPainter(
            ground: palette.surfaceOver,
            line: palette.strongBorder,
            fold: palette.accent),
        child: SizedBox(
          width: 58,
          height: 74,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(5, _fold, 5, 0),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(extension,
                    textDirection: TextDirection.ltr,
                    style: LavkooType.words(15, FontWeight.w800, palette.text)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetPainter extends CustomPainter {
  const _SheetPainter(
      {required this.ground, required this.line, required this.fold});

  final Color ground;
  final Color line;
  final Color fold;

  static const double _corner = 7;

  @override
  void paint(Canvas canvas, Size size) {
    const double cut = _FoldedSheet._fold;
    final Path sheet = Path()
      ..moveTo(_corner, 0)
      ..lineTo(size.width - cut, 0)
      ..lineTo(size.width, cut)
      ..lineTo(size.width, size.height - _corner)
      ..arcToPoint(Offset(size.width - _corner, size.height),
          radius: const Radius.circular(_corner))
      ..lineTo(_corner, size.height)
      ..arcToPoint(Offset(0, size.height - _corner),
          radius: const Radius.circular(_corner))
      ..lineTo(0, _corner)
      ..arcToPoint(const Offset(_corner, 0),
          radius: const Radius.circular(_corner))
      ..close();
    final Path folded = Path()
      ..moveTo(size.width - cut, 0)
      ..lineTo(size.width - cut, cut)
      ..lineTo(size.width, cut)
      ..close();

    canvas
      ..drawPath(sheet, Paint()..color = ground)
      ..drawPath(folded, Paint()..color = fold)
      ..drawPath(
          sheet,
          Paint()
            ..color = line
            ..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(_SheetPainter old) =>
      old.ground != ground || old.line != line || old.fold != fold;
}
