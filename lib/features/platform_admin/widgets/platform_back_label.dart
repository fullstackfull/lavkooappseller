import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The label on the back of a product: its name, what is said about it, and its code under a row of bars. It is written
/// anew with every letter that is typed.
class PlatformBackLabel extends StatelessWidget {
  const PlatformBackLabel(
      {super.key, required this.name, required this.code, required this.facts});

  final String name;
  final String code;
  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaperWidget(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooNameText(name,
                style: LavkooType.words(18, FontWeight.w800, palette.text)
                    .copyWith(height: 1.35)),
            const SizedBox(height: 10),
            for (final (String what, String value) in facts)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Wrap(spacing: 8, children: <Widget>[
                  Text('$what:',
                      style:
                          LavkooType.note.copyWith(color: palette.mutedText)),
                  Text(value.isEmpty ? '—' : value,
                      style:
                          LavkooType.words(14, FontWeight.w700, palette.text)),
                ]),
              ),
            const SizedBox(height: 12),
            ExcludeSemantics(
              child: SizedBox(
                height: 34,
                child:
                    CustomPaint(painter: _Bars(code: code, ink: palette.text)),
              ),
            ),
            const SizedBox(height: 5),
            Text(code.isEmpty ? '— — — — — —' : code,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: LavkooType.words(14, FontWeight.w600, palette.text)
                    .copyWith(letterSpacing: 3)),
          ]),
    );
  }
}

/// Bars that stand for the letters of the code. They are a drawing, not a code a reader could scan.
class _Bars extends CustomPainter {
  const _Bars({required this.code, required this.ink});

  final String code;
  final Color ink;

  static const int _bits = 7;

  @override
  void paint(Canvas canvas, Size size) {
    if (code.isEmpty) return;
    final double step = size.width / (code.length * (_bits + 1));
    final Paint bar = Paint()..color = ink;
    for (final (int at, int letter) in code.codeUnits.indexed) {
      for (int bit = 0; bit < _bits; bit++) {
        if ((letter * 5 + bit * 3) >> (bit % 3) & 1 == 0) continue;
        canvas.drawRect(
            Rect.fromLTWH((at * (_bits + 1) + bit) * step, 0,
                step * (bit.isEven ? .95 : .55), size.height),
            bar);
      }
    }
  }

  @override
  bool shouldRepaint(_Bars old) => old.code != code || old.ink != ink;
}
