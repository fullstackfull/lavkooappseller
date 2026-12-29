import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/invoice_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/receipt_sum.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/receipt_printer.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/invoice_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where a receipt leaves the app for the paper: the printer with its rolls above, and out of its slot exactly what will be
/// printed.
class InVoicePrintScreen extends StatefulWidget {
  const InVoicePrintScreen({
    super.key,
    required this.sale,
    this.shop,
    this.orderId,
    this.printer = const ReceiptPrinter(),
  });

  final InvoiceModel sale;
  final ShopModel? shop;
  final int? orderId;
  final ReceiptPrinter printer;

  static Future<void> show(BuildContext context,
          {required InvoiceModel sale, ShopModel? shop, int? orderId}) =>
      showLavkooSheet<void>(
          context,
          (_) =>
              InVoicePrintScreen(sale: sale, shop: shop, orderId: orderId));

  @override
  State<InVoicePrintScreen> createState() => _InVoicePrintScreenState();
}

class _InVoicePrintScreenState extends State<InVoicePrintScreen> {
  final ScreenshotController _camera = ScreenshotController();

  /// Nothing while they are being looked for.
  List<BluetoothInfo>? _paired;
  String? _connected;
  String? _connecting;
  ReceiptPaper _paper = ReceiptPaper.wide;
  bool _isPrinting = false;
  ({String word, bool isGood})? _news;

  CartController get _till => context.read<CartController>();

  @override
  void initState() {
    super.initState();
    _lookForPrinters();
  }

  Future<void> _lookForPrinters() async {
    setState(() {
      _paired = null;
      _news = null;
    });
    await widget.printer.askForLeave();
    final List<BluetoothInfo> paired = await widget.printer.paired;
    final bool isConnected = await widget.printer.isConnected;
    if (!mounted) return;
    if (!isConnected) _till.setBluetoothMacAddress('');
    setState(() {
      _paired = paired;
      _connected = isConnected ? _till.getBluetoothMacAddress() : null;
    });
  }

  Future<void> _connect(BluetoothInfo printer) async {
    setState(() {
      _connecting = printer.macAdress;
      _news = null;
    });
    final bool isThere = await widget.printer.connect(printer.macAdress);
    if (!mounted) return;
    _till.setBluetoothMacAddress(isThere ? printer.macAdress : '');
    setState(() {
      _connecting = null;
      _connected = isThere ? printer.macAdress : null;
    });
    if (!isThere) _tell('printer_not_reached');
  }

  Future<void> _print() async {
    if (!await widget.printer.isConnected) {
      _tell('no_thermal_printer_connected');
      return;
    }
    setState(() {
      _isPrinting = true;
      _news = null;
    });
    bool isOut = false;
    try {
      final Uint8List? picture = await _camera.capture(
          pixelRatio: ReceiptPaper.dotsToThePoint,
          delay: const Duration(milliseconds: 10));
      isOut = picture != null && await widget.printer.print(picture, _paper);
    } finally {
      if (mounted) {
        setState(() => _isPrinting = false);
        _tell(isOut ? 'the_receipt_is_printed' : 'the_receipt_was_not_printed',
            isGood: isOut);
      }
    }
  }

  void _tell(String word, {bool isGood = false}) {
    if (!mounted) return;
    isGood ? LavkooHaptics.success() : LavkooHaptics.warning();
    setState(() => _news = (word: word, isGood: isGood));
  }

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: getTranslated('print_invoice', context)!,
        above: _news == null
            ? null
            : _News(word: _news!.word, isGood: _news!.isGood),
        actions: <Widget>[
          LavkooBusyButtonWidget(
            text: getTranslated('print_invoice', context)!,
            icon: Icons.print_outlined,
            isBusy: _isPrinting,
            onPressed: _print,
          ),
        ],
        child: Column(children: <Widget>[
          _machine(context),
          const SizedBox(height: 10),
          _Slot(paper: _paper, child: _receipt()),
        ]),
      );

  Widget _machine(BuildContext context) => LavkooStageWidget(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        buttons: <Widget>[
          LavkooRoundButtonWidget(
            icon: Icons.refresh_rounded,
            label: getTranslated('look_for_printers_again', context)!,
            look: LavkooRoundLook.dark,
            size: LavkooShape.touch,
            isBusy: _paired == null,
            onTap: _lookForPrinters,
          ),
        ],
        child: Builder(
          builder: (BuildContext context) {
            final LavkooPalette palette = LavkooPalette.of(context);
            final List<BluetoothInfo> paired =
                _paired ?? const <BluetoothInfo>[];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 56),
                  child: Text(getTranslated('paired_bluetooth', context)!,
                      style: LavkooType.title.copyWith(color: palette.text)),
                ),
                const SizedBox(height: 10),
                for (final BluetoothInfo printer in paired)
                  _PrinterRow(
                    name: printer.name,
                    isConnected: printer.macAdress == _connected,
                    isBusy: printer.macAdress == _connecting,
                    onTap: () => _connect(printer),
                  ),
                if (paired.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                        getTranslated(
                            _paired == null
                                ? 'looking_for_printers'
                                : 'no_printer_is_paired',
                            context)!,
                        style: LavkooType.note.copyWith(
                            height: 1.6, color: palette.secondText)),
                  ),
                const SizedBox(height: 12),
                Text(getTranslated('paper_width', context)!,
                    style: LavkooType.small.copyWith(color: palette.mutedText)),
                const SizedBox(height: 8),
                LavkooSegmentsWidget<ReceiptPaper>(
                  segments: <ReceiptPaper, String>{
                    for (final ReceiptPaper paper in ReceiptPaper.values)
                      paper:
                          '${paper.millimetres} ${getTranslated('millimetres_short', context)}',
                  },
                  chosen: _paper,
                  onChosen: (ReceiptPaper paper) =>
                      setState(() => _paper = paper),
                ),
              ],
            );
          },
        ),
      );

  Widget _receipt() {
    final ReceiptSum sum = ReceiptSum.of(widget.sale);

    return AmountsInWidget(
      currencyCode: widget.sale.currencyCode,
      child: InvoiceDialogWidget(
        shopModel: widget.shop,
        orderId: widget.orderId,
        invoice: widget.sale,
        subTotal: sum.goods,
        discountProduct: sum.discount,
        couponDiscountProduct: sum.coupon,
        extraDiscountAmount: sum.extraDiscount,
        tax: sum.tax,
        total: sum.total,
        screenshotController: _camera,
      ),
    );
  }
}

/// One printer the device knows. Touched, it is connected to.
class _PrinterRow extends StatelessWidget {
  const _PrinterRow({
    required this.name,
    required this.isConnected,
    required this.isBusy,
    required this.onTap,
  });

  final String name;
  final bool isConnected;
  final bool isBusy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);

    return LavkooPressWidget(
      onTap: isBusy ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(spacing: 12, children: <Widget>[
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isConnected ? light.lampGradient : null,
              color: isConnected ? null : palette.strongFill,
            ),
            child: isBusy
                ? const LavkooBusyMarkWidget()
                : Icon(Icons.print_outlined,
                    size: 21,
                    color: isConnected ? light.onLamp : palette.text),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LavkooType.words(16, FontWeight.w700, palette.text)),
                Text(
                    getTranslated(
                        isConnected ? 'connected' : 'click_to_connect',
                        context)!,
                    style: LavkooType.note.copyWith(
                        color: isConnected
                            ? palette.successMark
                            : palette.mutedText)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

/// The paper as it hangs from the machine, as wide as the roll that was chosen.
class _Slot extends StatelessWidget {
  const _Slot({required this.paper, required this.child});

  final ReceiptPaper paper;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooReceiptBorder torn =
        LavkooReceiptBorder(side: BorderSide(color: palette.border));

    return Stack(alignment: Alignment.topCenter, children: <Widget>[
      Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Container(
          width: paper.widthOnTheScreen,
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(color: Colors.white, shape: torn),
          child: child,
        ),
      ),
      Container(
        height: 10,
        decoration: BoxDecoration(
          color: palette.surfaceOver,
          border: Border.all(color: palette.strongBorder),
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    ]);
  }
}

class _News extends StatelessWidget {
  const _News({required this.word, required this.isGood});

  final String word;
  final bool isGood;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      liveRegion: true,
      child: Row(spacing: 10, children: <Widget>[
        Icon(isGood ? Icons.check_circle_rounded : Icons.error_outline_rounded,
            size: 20, color: isGood ? palette.success : palette.warning),
        Expanded(
          child: Text(getTranslated(word, context)!,
              style: LavkooType.note
                  .copyWith(height: 1.5, color: palette.text)),
        ),
      ]),
    );
  }
}
