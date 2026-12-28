import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A count of pieces that is changed with the hand: the liquid of the bottle is drawn up or down, one
/// piece is taken or added, or the number is typed.
///
/// It keeps nothing: it tells every new count and shows the [amount] it is given back. The sheet it stands
/// in has the button that saves.
class LavkooAmountWidget extends StatefulWidget {
  const LavkooAmountWidget({
    super.key,
    required this.amount,
    required this.onChanged,
    required this.words,
    this.bottle = LavkooBottle.square,
    this.full = 40,
    this.low = 5,
    this.least = 0,
  });

  final int amount;
  final ValueChanged<int> onChanged;

  /// What is counted, over the number.
  final String words;
  final LavkooBottle bottle;

  /// How many pieces fill the bottle. Where more than that stand there already, it leaves room above them.
  final int full;

  /// From this count down the liquid is the sand of what runs out.
  final int low;
  final int least;

  @override
  State<LavkooAmountWidget> createState() => _LavkooAmountWidgetState();
}

class _LavkooAmountWidgetState extends State<LavkooAmountWidget>
    with SingleTickerProviderStateMixin {
  /// How far the finger goes from an empty bottle to a full one.
  static const double _pull = 118;
  static const int _most = 999999;

  late final int _full = math.max(widget.full, (widget.amount * 1.25).ceil());
  late final AnimationController _level = AnimationController.unbounded(
      vsync: this, value: _levelOf(widget.amount));
  late final TextEditingController _typed =
      TextEditingController(text: '${widget.amount}');
  bool _isHeld = false;

  double _levelOf(int amount) => (amount / _full).clamp(0, 1);

  @override
  void didUpdateWidget(LavkooAmountWidget old) {
    super.didUpdateWidget(old);
    if (old.amount == widget.amount) return;
    if (int.tryParse(_typed.text) != widget.amount) {
      _typed.text = '${widget.amount}';
    }
    if (!_isHeld) _settle();
  }

  @override
  void dispose() {
    _level.dispose();
    _typed.dispose();
    super.dispose();
  }

  void _settle() {
    final double goal = _levelOf(widget.amount);
    if (LavkooMotion.isReducedByDevice(context)) {
      _level.value = goal;
    } else {
      _level.follow(goal, LavkooMotion.following(20));
    }
  }

  void _change(int amount) {
    final int kept = amount.clamp(widget.least, _most);
    if (kept == widget.amount) return;
    LavkooHaptics.selection();
    widget.onChanged(kept);
  }

  void _hold(DragStartDetails _) {
    _level.stop();
    _isHeld = true;
  }

  void _draw(DragUpdateDetails finger) {
    _level.value = (_level.value - finger.primaryDelta! / _pull).clamp(0, 1);
    _change((_level.value * _full).round());
  }

  void _letGo([DragEndDetails? _]) {
    _isHeld = false;
    _settle();
  }

  void _type(String text) {
    final int? amount = int.tryParse(text);
    if (amount != null) _change(amount);
  }

  void _leaveTheNumber() {
    _typed.text = '${widget.amount}';
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final bool isInLargeLetters =
        MediaQuery.textScalerOf(context).scale(1) > 1.4;
    final Widget number = _number(context);

    return isInLargeLetters
        ? Column(spacing: 16, children: <Widget>[_vessel(context), number])
        : Row(spacing: 18, children: <Widget>[
            _vessel(context),
            Expanded(child: number),
          ]);
  }

  Widget _vessel(BuildContext context) {
    final int amount = widget.amount;
    final LavkooLevel state = amount <= 0
        ? LavkooLevel.gone
        : amount <= widget.low
            ? LavkooLevel.low
            : LavkooLevel.plenty;

    return Semantics(
      container: true,
      slider: true,
      label: widget.words,
      value: '$amount',
      increasedValue: '${amount + 1}',
      decreasedValue: amount > widget.least ? '${amount - 1}' : null,
      onIncrease: () => _change(amount + 1),
      onDecrease: amount > widget.least ? () => _change(amount - 1) : null,
      child: GestureDetector(
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: _hold,
        onVerticalDragUpdate: _draw,
        onVerticalDragEnd: _letGo,
        onVerticalDragCancel: _letGo,
        child: LavkooNicheWidget(
          width: 132,
          height: 212,
          foot: 26,
          glow: state == LavkooLevel.plenty
              ? null
              : LavkooPalette.of(context).accent,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LavkooBottleWidget(
                bottle: widget.bottle,
                level: _levelOf(amount),
                state: state,
                height: 178,
                follow: _level),
          ),
        ),
      ),
    );
  }

  Widget _number(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int digits = '${widget.amount}'.length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(widget.words,
            style: LavkooType.label.copyWith(color: palette.text)),
        const SizedBox(height: 10),
        Container(
          height: 60,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: palette.fill, borderRadius: BorderRadius.circular(30)),
          child: Row(children: <Widget>[
            LavkooRoundButtonWidget(
              icon: Icons.remove_rounded,
              label: getTranslated('decrease', context)!,
              size: 48,
              onTap: widget.amount > widget.least
                  ? () => _change(widget.amount - 1)
                  : null,
            ),
            Expanded(
              child: TextField(
                controller: _typed,
                onChanged: _type,
                onEditingComplete: _leaveTheNumber,
                onTapOutside: (_) => _leaveTheNumber(),
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                maxLength: '$_most'.length,
                inputFormatters: <TextInputFormatter>[
                  _LatinDigits(),
                  FilteringTextInputFormatter.digitsOnly,
                ],
                cursorColor: palette.accent,
                style: LavkooType.figure(
                    digits > 4 ? 20 : (digits > 2 ? 25 : 31),
                    weight: 300,
                    color: palette.text),
                decoration: InputDecoration(
                  counterText: '',
                  filled: false,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: '0',
                  hintStyle: LavkooType.figure(31,
                      weight: 300, color: palette.mutedText),
                ),
              ),
            ),
            LavkooRoundButtonWidget(
              icon: Icons.add_rounded,
              label: getTranslated('increase', context)!,
              size: 48,
              onTap: () => _change(widget.amount + 1),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Text(getTranslated('draw_the_liquid_or_type', context)!,
            style: LavkooType.note
                .copyWith(height: 1.45, color: palette.secondText)),
      ],
    );
  }
}

/// A keyboard in Arabic writes its own digits; the app counts in the others.
class _LatinDigits extends TextInputFormatter {
  static const int _arabicZero = 0x0660;
  static const int _persianZero = 0x06F0;

  static int _latin(int letter) {
    for (final int zero in const <int>[_arabicZero, _persianZero]) {
      if (letter >= zero && letter <= zero + 9) return letter - zero + 48;
    }
    return letter;
  }

  @override
  TextEditingValue formatEditUpdate(
          TextEditingValue before, TextEditingValue now) =>
      now.copyWith(text: String.fromCharCodes(now.text.runes.map(_latin)));
}
