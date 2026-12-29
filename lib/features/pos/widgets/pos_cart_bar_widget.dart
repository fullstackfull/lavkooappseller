import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_stack_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/controller/tutorial_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/barcode_scan_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/till_sum.dart';
import 'package:syriacosmeticsmanger/features/pos/screens/pos_screen.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_page_transitions.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// The torn upper edge of the bill, which lies under the goods and comes out behind the bar of the app: the scanner, what
/// is on the bill so far and what it comes to. A touch or a pull upwards opens the bill. It makes itself small while the
/// goods are looked through.
class PosCartBarWidget extends StatefulWidget {
  const PosCartBarWidget({super.key});

  /// What it covers of the page behind it, over the bar of the app.
  static const double height = 92;

  /// How far it can be pulled out, and how much of it is therefore kept under the edge of the screen.
  static const double farthest = 40;

  @override
  State<PosCartBarWidget> createState() => _PosCartBarWidgetState();
}

class _PosCartBarWidgetState extends State<PosCartBarWidget> {
  static const double _button = 48;
  static const double _photo = 40;

  /// A sum with more signs than this needs the room of the photographs.
  static const int _longSum = 13;

  double _pulled = 0;
  bool _isHeld = false;

  void _open() {
    LavkooOpening.touched(context);
    Navigator.push(
        context, MaterialPageRoute<void>(builder: (_) => const PosScreen()));
  }

  void _scan() => Provider.of<BarcodeScanController>(context, listen: false)
      .scanProductBarCode(context);

  void _follow(DragUpdateDetails finger) => setState(() {
        _isHeld = true;
        _pulled =
            (_pulled - finger.delta.dy).clamp(0, PosCartBarWidget.farthest);
      });

  void _letGo(DragEndDetails finger) {
    final bool isPulled = _pulled > PosCartBarWidget.farthest / 2 ||
        finger.velocity.pixelsPerSecond.dy < -300;
    setState(() {
      _isHeld = false;
      _pulled = 0;
    });
    if (isPulled) _open();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _follow,
      onVerticalDragEnd: _letGo,
      child: AnimatedContainer(
        duration: _isHeld ? Duration.zero : LavkooMotion.of(context).duration,
        curve: LavkooMotion.curve,
        transform: Matrix4.translationValues(0, -_pulled, 0),
        child: _paper(context),
      ),
    );
  }

  Widget _paper(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooReceiptBorder torn = LavkooReceiptBorder(
        isTornAbove: true, side: BorderSide(color: palette.strongBorder));

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: palette.surface,
        shape: torn,
        shadows: const <BoxShadow>[
          BoxShadow(
              color: Color(0x40000000), blurRadius: 22, offset: Offset(0, -4)),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: torn,
          highlightColor: Colors.transparent,
          onTap: () {
            LavkooHaptics.light();
            _open();
          },
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12,
                Dimensions.floatingNavClearance + PosCartBarWidget.farthest),
            child: _edge(context),
          ),
        ),
      ),
    );
  }

  Widget _edge(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final CartController till = context.watch<CartController>();
    final bool isSmall = !context.watch<TutorialController>().isVisible;

    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      LavkooGrowWidget(
        child: isSmall
            ? const SizedBox(width: double.infinity)
            : Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                    color: palette.strongBorder,
                    borderRadius: BorderRadius.circular(2)),
              ),
      ),
      Row(spacing: 8, children: <Widget>[
        Expanded(
            child: till.lines.isEmpty
                ? _invitation()
                : _soFar(till, isSmall: isSmall)),
        LavkooRoundButtonWidget(
          icon: Icons.qr_code_scanner_rounded,
          label: getTranslated('scan_a_barcode', context)!,
          look:
              till.lines.isEmpty ? LavkooRoundLook.lamp : LavkooRoundLook.quiet,
          size: _button,
          onTap: _scan,
        ),
        if (till.lines.isNotEmpty)
          LavkooRoundButtonWidget(
            icon: Icons.keyboard_arrow_up_rounded,
            label: getTranslated('open_the_bill', context)!,
            look: LavkooRoundLook.lamp,
            size: _button,
            onTap: _open,
          ),
      ]),
    ]);
  }

  Widget _invitation() =>
      Text(getTranslated('touch_or_scan_a_product', context)!,
          style: LavkooType.label
              .copyWith(height: 1.45, color: LavkooPalette.of(context).text));

  Widget _soFar(CartController till, {required bool isSmall}) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String sum =
        PriceConverter.convertPrice(context, TillSum.of(context, till).total);
    final List<String> photos = <String>[
      for (final CartModel line in till.lines.reversed)
        line.product?.thumbnailFullUrl?.path ?? '',
    ];

    return Row(spacing: 12, children: <Widget>[
      if (sum.length <= _longSum)
        LavkooPhotoStackWidget(
            urls: photos.take(2).toList(), shown: 2, size: _photo),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LavkooGrowWidget(
              child: isSmall
                  ? const SizedBox(width: double.infinity)
                  : Text(Counted.pieces.inWords(context, till.pieces),
                      maxLines: 1,
                      style:
                          LavkooType.small.copyWith(color: palette.secondText)),
            ),
            LavkooCountWidget(
              sum,
              size: 26,
              rollsIn: false,
              semanticsLabel: '${getTranslated('total', context)}: $sum',
              color: palette.text,
            ),
          ],
        ),
      ),
    ]);
  }
}
