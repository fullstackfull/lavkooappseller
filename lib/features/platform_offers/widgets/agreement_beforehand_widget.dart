import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/controllers/platform_offers_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/models/platform_offer_models.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/agree_beforehand_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/clause_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/widgets/platform_offer_words.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the shop agreed to beforehand for offers to come, as the sheet it was written on: three clauses, blank until the account holder
/// fills them, and under them who signed. Everyone who answers offers reads it; the account holder writes it and ends it.
class AgreementBeforehandWidget extends StatelessWidget {
  const AgreementBeforehandWidget(
      {super.key,
      required this.controller,
      required this.mayChange,
      required this.onAnswered});

  final PlatformOffersController controller;
  final bool mayChange;
  final ValueChanged<OfferOutcome> onAnswered;

  String _said(BuildContext context, String key) =>
      getTranslated(key, context) ?? '';

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final StandingAgreementModel? agreed = controller.offers?.agreedBeforehand;
    final TextStyle quiet =
        LavkooType.note.copyWith(height: 1.55, color: palette.mutedText);

    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 18),
      child: Stack(children: <Widget>[
        LavkooPaneWidget(
          outline: const _FoldedSheet(),
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding:
                      const EdgeInsetsDirectional.only(end: _FoldedSheet.fold),
                  child: Semantics(
                    header: true,
                    child: Text(_said(context, 'agree_beforehand'),
                        style: LavkooType.title.copyWith(color: palette.text)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(_said(context, 'agree_beforehand_what_it_means'),
                    style: quiet),
                const SizedBox(height: 10),
                ClauseWidget(
                  number: 1,
                  words:
                      _said(context, 'the_most_your_shop_pays_of_a_discount'),
                  child: WordOfAClauseWidget(
                      word: agreed == null
                          ? null
                          : AmountInWords.percent(plainNumber(agreed.shopPercentUpTo), language: AmountInWords.languageOf(context))),
                ),
                ClauseWidget(
                  number: 2,
                  words: _said(context, 'the_largest_discount'),
                  child: WordOfAClauseWidget(
                      word: agreed == null
                          ? null
                          : AmountInWords.percent(plainNumber(agreed.discountPercentUpTo), language: AmountInWords.languageOf(context))),
                ),
                ClauseWidget(
                  number: 3,
                  words: _said(context, 'offer_agreement_last_day'),
                  child: WordOfAClauseWidget(
                      word: DayNames.day(context, agreed?.until),
                      isFigure: false),
                ),
                if (agreed != null) ...<Widget>[
                  const LavkooDottedLineWidget(height: 25),
                  Text(PlatformOfferWords.whoAnswered(context, agreed.answered),
                      style: quiet),
                ],
                const SizedBox(height: 14),
                ..._whatToDo(context, agreed, quiet),
              ]),
        ),
        PositionedDirectional(
          top: 0,
          end: 0,
          child: CustomPaint(
            size: const Size.square(_FoldedSheet.fold),
            painter: _Fold(
                back: palette.fill,
                line: palette.strongBorder,
                isRtl: Directionality.of(context) == TextDirection.rtl),
          ),
        ),
      ]),
    );
  }

  List<Widget> _whatToDo(
      BuildContext context, StandingAgreementModel? agreed, TextStyle quiet) {
    final bool isBusy = controller.busyWith != null;
    if (!mayChange)
      return <Widget>[
        Text(_said(context, 'only_the_account_holder_can_do_this'),
            style: quiet)
      ];

    return <Widget>[
      OutlinedButton(
        onPressed: isBusy ? null : () => _agree(context, agreed),
        child: Text(_said(
            context, agreed == null ? 'set_the_bounds' : 'change_the_bounds')),
      ),
      if (agreed != null)
        TextButton(
          style: TextButton.styleFrom(
              foregroundColor: LavkooPalette.of(context).error,
              minimumSize: const Size.fromHeight(LavkooShape.touch)),
          onPressed: isBusy ? null : () => _end(context),
          child: Text(_said(context, 'end_this_agreement')),
        ),
    ];
  }

  Future<void> _agree(
      BuildContext context, StandingAgreementModel? agreed) async {
    final OfferOutcome? outcome = await showLavkooSheet<OfferOutcome>(
        context,
        (_) =>
            AgreeBeforehandSheetWidget(controller: controller, agreed: agreed));
    if (outcome != null) onAnswered(outcome);
  }

  void _end(BuildContext context) => LavkooAskWidget.show(
        context,
        title: _said(context, 'end_this_agreement'),
        note: _said(context, 'end_this_agreement_what_it_means'),
        action: _said(context, 'end_this_agreement'),
        onYes: () async => onAnswered(await controller.endTheAgreement()),
      );
}

/// A sheet whose upper corner at the end of the line is turned down.
class _FoldedSheet extends OutlinedBorder {
  const _FoldedSheet({super.side});

  static const double fold = 34;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    const Radius corner = Radius.circular(14);
    final Path sheet = Path()
      ..moveTo(rect.left + 14, rect.top)
      ..lineTo(rect.right - fold, rect.top)
      ..lineTo(rect.right, rect.top + fold)
      ..lineTo(rect.right, rect.bottom - 14)
      ..arcToPoint(Offset(rect.right - 14, rect.bottom), radius: corner)
      ..lineTo(rect.left + 14, rect.bottom)
      ..arcToPoint(Offset(rect.left, rect.bottom - 14), radius: corner)
      ..lineTo(rect.left, rect.top + 14)
      ..arcToPoint(Offset(rect.left + 14, rect.top), radius: corner)
      ..close();
    if (textDirection != TextDirection.rtl) return sheet;

    final Matrix4 turned = Matrix4.diagonal3Values(-1, 1, 1)
      ..setTranslationRaw(rect.left + rect.right, 0, 0);

    return sheet.transform(turned.storage);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(
        getOuterPath(rect, textDirection: textDirection), side.toPaint());
  }

  @override
  _FoldedSheet copyWith({BorderSide? side}) =>
      _FoldedSheet(side: side ?? this.side);

  @override
  _FoldedSheet scale(double t) => _FoldedSheet(side: side.scale(t));

  @override
  bool operator ==(Object other) => other is _FoldedSheet && other.side == side;

  @override
  int get hashCode => side.hashCode;
}

/// The back of the sheet, seen where its corner is turned down.
class _Fold extends CustomPainter {
  const _Fold({required this.back, required this.line, required this.isRtl});

  final Color back;
  final Color line;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final double from = isRtl ? size.width : 0;
    final double to = isRtl ? 0 : size.width;
    final Path fold = Path()
      ..moveTo(from, 0)
      ..lineTo(to, size.height)
      ..lineTo(from, size.height)
      ..close();
    canvas
      ..drawPath(fold, Paint()..color = back)
      ..drawPath(
          fold,
          Paint()
            ..color = line
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(_Fold old) =>
      old.back != back || old.line != line || old.isRtl != isRtl;
}
