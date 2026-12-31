import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A figure that leads: its whole part large and thin, its fraction and its currency smaller.
///
/// It is given the finished text, from the money writer or the server, and never writes a digit of its
/// own: when the text changes, the digits that differ roll to the new ones and what stands there at the
/// end is exactly the text.
class LavkooCountWidget extends StatefulWidget {
  const LavkooCountWidget(
    this.text, {
    super.key,
    this.size = 58,
    this.weight,
    this.color,
    this.markColor,
    this.semanticsLabel,
    this.isUnderFinger = false,
    this.rollsIn = true,
    this.align = AlignmentDirectional.centerStart,
  });

  final String text;
  final double size;
  final double? weight;
  final Color? color;

  /// The colour of the currency. Without one it has that of the figure.
  final Color? markColor;
  final String? semanticsLabel;

  /// While a finger draws over a chart, the figure keeps up with it.
  final bool isUnderFinger;

  /// Whether the digits roll in when the figure is first seen.
  final bool rollsIn;
  final AlignmentGeometry align;

  @override
  State<LavkooCountWidget> createState() => _LavkooCountWidgetState();
}

class _LavkooCountWidgetState extends State<LavkooCountWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _roll = AnimationController(vsync: this);
  String? _before;
  bool _isFirst = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isFirst) {
      _isFirst = false;
      widget.rollsIn ? _start(null) : _roll.value = 1;
    }
  }

  @override
  void didUpdateWidget(LavkooCountWidget old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _start(old.text);
  }

  void _start(String? before) {
    _before = before;
    if (LavkooMotion.isReducedByDevice(context)) {
      _roll.value = 1;
      return;
    }
    _roll
      ..duration = widget.isUnderFinger ? LavkooMotion.quickRoll : LavkooMotion.roll
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _roll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextSpan figure = lavkooFigureSpan(widget.text,
        size: widget.size,
        weight: widget.weight,
        color: widget.color ?? palette.text,
        markColor: widget.markColor);
    final TextScaler scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: widget.size > 30 ? 1.1 : 1.3);

    return Align(
      alignment: widget.align,
      widthFactor: 1,
      heightFactor: 1,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: widget.align,
        child: AnimatedBuilder(
          animation: _roll,
          builder: (BuildContext context, Widget? child) => CustomPaint(
            foregroundPainter: _roll.isAnimating
                ? _RollingDigits(
                    figure: figure,
                    before: _before,
                    way: _roll.value,
                    scaler: scaler)
                : null,
            child: Opacity(
                opacity: _roll.isAnimating ? 0 : 1,
                alwaysIncludeSemantics: true,
                child: child),
          ),
          child: Text.rich(figure,
              textDirection: TextDirection.ltr,
              textScaler: scaler,
              maxLines: 1,
              softWrap: false,
              semanticsLabel: widget.semanticsLabel ?? widget.text),
        ),
      ),
    );
  }
}

final RegExp _parts = RegExp(r'^([^\d+−-]*)([-+−]?[\d,]+)((?:\.\d+)?)(.*)$');

/// The same where a comma stands before the decimals: "1 234,50 €", "1.234,50 €".
final RegExp _partsWithAComma = RegExp(
    r'^([^\d+−-]*)([-+−]?(?:\d{1,3}(?:[.\u00A0\u202F]\d{3})+|\d+))((?:,\d{1,2})?)(?![\d,.])(.*)$');

/// What tells such an amount from "1,234.50": a comma before the last one or two digits, or a space between the thousands.
final RegExp _hasAComma =
    RegExp(r'\d,\d{1,2}(?!\d)|\d[\u00A0\u202F]\d{3}(?!\d)');

Match? _partsOf(String text) =>
    (_hasAComma.hasMatch(text) ? _partsWithAComma.firstMatch(text) : null) ??
    _parts.firstMatch(text);

/// A sign that was put in front of a finished amount stands before its currency.
final RegExp _signInFront =
    RegExp(r'^([-+−])\s?([\u2066\u200E]*[^\d\s-]{1,4}\s?)(?=\d)');

/// "- SAR 4.53" with the sign at the number it belongs to: "SAR -4.53".
String _withItsSign(String text) => text.replaceFirstMapped(
    _signInFront, (Match found) => '${found[2]}${found[1]}');

/// The finished [text] of a figure, with its fraction and its currency set smaller than its whole part.
TextSpan lavkooFigureSpan(
  String text, {
  required double size,
  double? weight,
  Color? color,
  Color? markColor,
}) {
  final TextStyle whole = LavkooType.figure(size, weight: weight, color: color);
  final Match? parts = _partsOf(_withItsSign(text));
  if (parts == null) return TextSpan(text: text, style: whole);

  final TextStyle small = whole.copyWith(
      fontSize: math.max(size * .46, math.min(size, 12)),
      letterSpacing: size >= 24 ? -size * .01 : 0,
      color: color?.withValues(alpha: color.a * .82));
  final TextStyle mark = LavkooType.figure(
          math.max(size * .3, math.min(size * .8, 12)),
          weight: 600,
          color: markColor ?? color?.withValues(alpha: color.a * .86))
      .copyWith(letterSpacing: .2);

  final double room = math.max(size * .09, 3.5);
  final bool isMarkBefore = parts[1]!.trim().length > 1;
  final bool isMarkAfter = parts[4]!.isNotEmpty &&
      parts[4]!.trim() != '%' &&
      parts[4]![0] != ' ' &&
      parts[4]![0] != '\u00A0';

  return TextSpan(children: <InlineSpan>[
    if (isMarkBefore && !parts[1]!.endsWith(' '))
      ..._apart(parts[1]!, mark, room)
    else if (parts[1]!.isNotEmpty)
      TextSpan(text: parts[1], style: isMarkBefore ? mark : small),
    if (isMarkAfter && parts[3]!.isEmpty)
      ..._apart(parts[2]!, whole, room)
    else
      TextSpan(text: parts[2], style: whole),
    if (isMarkAfter && parts[3]!.isNotEmpty)
      ..._apart(parts[3]!, small, room)
    else if (parts[3]!.isNotEmpty)
      TextSpan(text: parts[3], style: small),
    if (parts[4]!.isNotEmpty)
      TextSpan(text: parts[4], style: parts[4]!.trim() == '%' ? small : mark),
  ]);
}

/// A currency that is written against its digits is drawn a little apart from them. The room is not a
/// letter: the text stays the one that was given.
List<TextSpan> _apart(String text, TextStyle style, double room) => <TextSpan>[
      if (text.length > 1)
        TextSpan(text: text.substring(0, text.length - 1), style: style),
      TextSpan(
          text: text.substring(text.length - 1),
          style: style.copyWith(letterSpacing: room)),
    ];

/// Every digit that differs from the one in its place before rolls up into it, the smallest first.
class _RollingDigits extends CustomPainter {
  _RollingDigits({
    required this.figure,
    required this.before,
    required this.way,
    required this.scaler,
  }) : text = figure.toPlainText();

  final TextSpan figure;
  final String text;
  final String? before;
  final double way;
  final TextScaler scaler;

  static bool _isDigit(String letter) =>
      letter.codeUnitAt(0) >= 48 && letter.codeUnitAt(0) <= 57;

  @override
  void paint(Canvas canvas, Size size) {
    final TextPainter whole = TextPainter(
        text: figure,
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: 1)
      ..layout();
    final int digits = text.split('').where(_isDigit).length;
    int fromTheEnd = 0;

    for (int index = text.length - 1; index >= 0; index--) {
      final String letter = text[index];
      final List<TextBox> boxes = whole.getBoxesForSelection(
          TextSelection(baseOffset: index, extentOffset: index + 1));
      if (boxes.isEmpty) continue;
      final Rect place = boxes.first.toRect();
      final TextStyle style = _styleAt(index);

      if (!_isDigit(letter)) {
        _draw(canvas, whole, index, letter, style, place.topLeft,
            before == null ? way : 1);
        continue;
      }
      final String? was = _digitBefore(fromTheEnd);
      final double start = digits < 2 ? 0 : .36 * fromTheEnd / (digits - 1);
      final double rolled =
          LavkooMotion.curve.transform(((way - start) / .64).clamp(0, 1));
      fromTheEnd++;
      if (was == letter) {
        _draw(canvas, whole, index, letter, style, place.topLeft, 1);
        continue;
      }

      final double step = place.height * .62;
      canvas
        ..save()
        ..clipRect(place.inflate(1));
      if (was != null) {
        _draw(canvas, whole, index, was, style,
            place.topLeft.translate(0, -step * rolled), 1 - rolled);
      }
      _draw(canvas, whole, index, letter, style,
          place.topLeft.translate(0, step * (1 - rolled)), rolled);
      canvas.restore();
    }
    whole.dispose();
  }

  void _draw(Canvas canvas, TextPainter whole, int index, String letter,
      TextStyle style, Offset at, double shown) {
    if (shown <= 0 || letter == ' ') return;
    final TextPainter one = TextPainter(
        text: TextSpan(
            text: letter,
            style: style.copyWith(
                color: style.color
                    ?.withValues(alpha: style.color!.a * shown.clamp(0, 1)))),
        textDirection: TextDirection.ltr,
        textScaler: scaler)
      ..layout();
    // All letters stand on one line, whatever their size.
    final double line =
        whole.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    final double own =
        one.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    final Rect place = whole
        .getBoxesForSelection(
            TextSelection(baseOffset: index, extentOffset: index + 1))
        .first
        .toRect();
    one
      ..paint(canvas, Offset(at.dx, line - own + at.dy - place.top))
      ..dispose();
  }

  TextStyle _styleAt(int index) {
    int from = 0;
    for (final InlineSpan part in figure.children ?? <InlineSpan>[figure]) {
      final int length = part.toPlainText().length;
      if (index < from + length) return part.style!;
      from += length;
    }
    return figure.style ?? const TextStyle();
  }

  String? _digitBefore(int fromTheEnd) {
    final String? before = this.before;
    if (before == null) return null;
    final List<String> digits = before.split('').where(_isDigit).toList();
    return fromTheEnd < digits.length
        ? digits[digits.length - 1 - fromTheEnd]
        : null;
  }

  @override
  bool shouldRepaint(_RollingDigits old) => old.way != way || old.text != text;
}
