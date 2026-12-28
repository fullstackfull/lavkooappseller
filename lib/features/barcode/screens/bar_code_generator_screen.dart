import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/barcode/controllers/barcode_controller.dart';
import 'package:syriacosmeticsmanger/features/barcode/widgets/barcode_label_widget.dart';
import 'package:syriacosmeticsmanger/features/barcode/widgets/sheet_of_labels_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The labels of a product, on the paper they will be printed on. The paper fills while the number is chosen under the
/// thumb, and one label is shown as large as it can be read.
class BarCodeGenerateScreen extends StatefulWidget {
  const BarCodeGenerateScreen({super.key, this.product});

  final Product? product;

  @override
  State<BarCodeGenerateScreen> createState() => _BarCodeGenerateScreenState();
}

class _BarCodeGenerateScreenState extends State<BarCodeGenerateScreen> {
  static const int _few = 4;
  static const int _most = 270;

  final TextEditingController quantityController =
      TextEditingController(text: '$_few');
  late final BarcodeController _labels = context.read<BarcodeController>();

  int? get _written => int.tryParse(quantityController.text);

  bool get _isPossible => (_written ?? 0) >= 1 && _written! <= _most;

  bool get _hasACode => widget.product?.code?.isNotEmpty ?? false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _labels.setBarCodeQuantity(_few));
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  void _take(int quantity) {
    quantityController.text = '${quantity.clamp(1, _most)}';
    _generate();
  }

  /// Draws the labels again; a number no sheet is made for is said beside the field and draws nothing.
  void _generate() {
    setState(() {});
    if (_isPossible) _labels.setBarCodeQuantity(_written!);
  }

  Future<void> _download() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_isPossible) return setState(() {});
    final String? sheet =
        await _labels.barCodeDownload(context, widget.product!.id, _written!);
    if (sheet != null && mounted) await openOutside(context, sheet);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: CustomAppBarWidget(
            title: getTranslated('bar_code_generator', context)),
        body: Consumer<BarcodeController>(
          builder: (BuildContext context, BarcodeController labels, _) =>
              Column(children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 4, bottom: 20),
                children: <Widget>[
                  _paper(context, labels.barCodeQuantity),
                  const SizedBox(height: 18),
                  if (_hasACode)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: BarcodeLabelWidget(product: widget.product!),
                    )
                  else
                    LavkooNoticeWidget(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      icon: Icons.info_outline_rounded,
                      color: LavkooPalette.of(context).warning,
                      child: Text(
                          getTranslated('product_has_no_code', context)!),
                    ),
                ],
              ),
            ),
            LavkooBottomBarWidget(
              above: _howMany(context),
              children: <Widget>[
                OutlinedButton(
                  onPressed: () => _take(_few),
                  child: Text(getTranslated('reset', context)!),
                ),
                LavkooBusyButtonWidget(
                  text: getTranslated('download', context)!,
                  icon: Icons.download_rounded,
                  isBusy: labels.isGetting,
                  onPressed: _hasACode ? _download : null,
                ),
              ],
            ),
          ]),
        ),
      );

  Widget _paper(BuildContext context, int quantity) => LavkooStageWidget(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
        child: Builder(
          builder: (BuildContext context) => Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(flex: 6, child: SheetOfLabelsWidget(labels: quantity)),
              const SizedBox(width: 20),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _figure(context, quantity, 'labels_to_print', 56),
                    const SizedBox(height: 18),
                    _figure(context, SheetOfLabelsWidget.sheetsOf(quantity),
                        'printed_sheets', 34),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Widget _figure(BuildContext context, int number, String word, double size) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          LavkooFigureText('$number', size: size, color: palette.text),
          Text(getTranslated(word, context)!,
              style: LavkooType.label.copyWith(color: palette.secondText)),
        ],
      ),
    );
  }

  Widget _wholeSheets(BuildContext context, int written) => Row(
        children: <Widget>[
          Text(getTranslated('whole_sheets', context)!,
              style: LavkooType.label
                  .copyWith(color: LavkooPalette.of(context).secondText)),
          const SizedBox(width: 12),
          Expanded(
            child: LavkooChoicesWidget<int>(
              padding: EdgeInsets.zero,
              choices: <int, String>{
                for (int sheets = 1;
                    sheets * SheetOfLabelsWidget.onASheet <= _most;
                    sheets++)
                  sheets * SheetOfLabelsWidget.onASheet:
                      '${sheets * SheetOfLabelsWidget.onASheet}',
              },
              chosen: written,
              onChosen: _take,
            ),
          ),
        ],
      );

  Widget _howMany(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int written = _written ?? 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(children: <Widget>[
          LavkooRoundButtonWidget(
            icon: Icons.remove_rounded,
            label: getTranslated('decrease', context)!,
            onTap: written > 1 ? () => _take(written - 1) : null,
          ),
          Expanded(
            child: TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              textAlign: TextAlign.center,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly
              ],
              onChanged: (_) => _generate(),
              style: LavkooType.figure(34, color: palette.text),
              decoration: InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isCollapsed: true,
                semanticCounterText: getTranslated('labels_count', context),
              ),
            ),
          ),
          LavkooRoundButtonWidget(
            icon: Icons.add_rounded,
            label: getTranslated('increase', context)!,
            onTap: written < _most ? () => _take(written + 1) : null,
          ),
        ]),
        const SizedBox(height: 4),
        Text(
          getTranslated(
              _isPossible
                  ? 'maximum_quantity_270'
                  : 'please_enter_from_1_to_270',
              context)!,
          textAlign: TextAlign.center,
          style: LavkooType.note.copyWith(
              color: _isPossible ? palette.mutedText : palette.error),
        ),
        const SizedBox(height: 12),
        _wholeSheets(context, written),
        const SizedBox(height: 12),
      ],
    );
  }
}
