import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_name_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// One way the shop is paid, as the card of that account. The one paid first is lit; its number shows
/// no more than its end until it is asked for.
class PaymentCardWidget extends StatefulWidget {
  const PaymentCardWidget({
    super.key,
    required this.name,
    required this.facts,
    this.way,
    this.market,
    this.isOfAMarket = false,
    this.isFirst = false,
    this.isTagged = true,
    this.isResting = false,
    this.isWaitingForANumber = false,
    this.menu,
    this.foot,
    this.margin = const EdgeInsets.only(bottom: 14),
  });

  /// What the seller calls it.
  final String name;

  /// What was given for it, each fact under its name.
  final List<(String name, String value)> facts;

  /// The kind of account, as the platform calls it.
  final String? way;

  /// The country whose payouts go there; none for all of them.
  final String? market;

  /// Whether accounts name their market in this shop at all.
  final bool isOfAMarket;
  final bool isFirst;

  /// Whether a lit card says that it is the one paid first.
  final bool isTagged;

  /// Kept, but not offered when money is asked for.
  final bool isResting;

  /// Whether the place of the number is kept free for one that is still being typed.
  final bool isWaitingForANumber;
  final Widget? menu;
  final Widget? foot;
  final EdgeInsetsGeometry margin;

  @override
  State<PaymentCardWidget> createState() => _PaymentCardWidgetState();
}

class _PaymentCardWidgetState extends State<PaymentCardWidget> {
  static const int _shownDigits = 4;

  bool _isOpen = false;

  /// The first fact that is a number long enough to be the one money is sent to.
  int get _numberAt => widget.facts.indexWhere(((String, String) fact) =>
      RegExp(r'\d').allMatches(fact.$2).length > _shownDigits);

  @override
  Widget build(BuildContext context) {
    const EdgeInsets padding = EdgeInsets.fromLTRB(18, 12, 18, 12);
    final Widget card = Builder(builder: _card);

    return widget.isFirst
        ? LavkooStageWidget(
            margin: widget.margin, padding: padding, child: card)
        : LavkooPaneWidget(
            margin: widget.margin, padding: padding, child: card);
  }

  Widget _card(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int numberAt = _numberAt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AnimatedOpacity(
          duration: LavkooMotion.of(context).duration,
          opacity: widget.isResting ? .82 : 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _head(palette),
              if (numberAt >= 0)
                _number(palette, widget.facts[numberAt])
              else if (widget.isWaitingForANumber)
                Padding(
                  padding: const EdgeInsets.only(top: 34, bottom: 8),
                  child: Text('••••  ••••  ••••',
                      textDirection: TextDirection.ltr,
                      style: LavkooType.figure(25,
                          weight: 400, color: palette.mutedText)),
                ),
              for (final (int at, (String, String) fact)
                  in widget.facts.indexed)
                if (at != numberAt) _fact(palette, fact),
            ],
          ),
        ),
        if (widget.foot != null) ...<Widget>[
          const LavkooDottedLineWidget(height: 22),
          widget.foot!,
        ],
      ],
    );
  }

  Widget _head(LavkooPalette palette) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LavkooNameText(widget.name,
                      maxLines: 2,
                      style: LavkooType.words(19, FontWeight.w800, palette.text)
                          .copyWith(height: 1.3)),
                  if (widget.way?.isNotEmpty ?? false)
                    Text(widget.way!,
                        style: LavkooType.note
                            .copyWith(color: palette.secondText)),
                  if (widget.isOfAMarket)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: MarketNameWidget(code: widget.market),
                    ),
                ],
              ),
            ),
          ),
          if (widget.isFirst && widget.isTagged)
            Container(
              margin: const EdgeInsetsDirectional.only(top: 10, start: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  gradient: LavkooLight.lampOf(LavkooLight.sandLamp)),
              child: Text(getTranslated('default', context)!,
                  style:
                      LavkooType.label.copyWith(color: LavkooLight.onSandLamp)),
            ),
          if (widget.menu != null) widget.menu!,
        ],
      );

  Widget _number(LavkooPalette palette, (String, String) fact) {
    final String number = fact.$2;
    final String shown = _isOpen
        ? number
        : '•••• ${number.substring(number.length - _shownDigits)}';

    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 4),
      child: Row(children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(fact.$1,
                  style: LavkooType.note.copyWith(color: palette.secondText)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(shown,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    style:
                        LavkooType.figure(25, weight: 400, color: palette.text)
                            .copyWith(letterSpacing: 1.6)),
              ),
            ],
          ),
        ),
        LavkooRoundButtonWidget(
          icon: _isOpen
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          label: getTranslated(
              _isOpen ? 'hide_the_number' : 'show_the_number', context)!,
          size: LavkooShape.touch,
          onTap: () => setState(() => _isOpen = !_isOpen),
        ),
      ]),
    );
  }

  Widget _fact(LavkooPalette palette, (String, String) fact) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(fact.$1,
                style: LavkooType.note.copyWith(color: palette.secondText)),
            const SizedBox(width: 16),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: LavkooNameText(fact.$2,
                    maxLines: 2,
                    style: LavkooType.label.copyWith(color: palette.text)),
              ),
            ),
          ],
        ),
      );
}
