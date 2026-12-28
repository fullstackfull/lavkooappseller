import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/analytics_models.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// From a look to an order, as one stream: it is as wide as many came that far, and it ends in the bottle
/// that holds what they paid.
class LookToOrderWidget extends StatelessWidget {
  const LookToOrderWidget({super.key, required this.summary});

  final AnalyticsSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<(String, int)> stations = <(String, int)>[
      ('product_views', summary.productViews),
      ('cart_adds', summary.cartAdds),
      ('orders', summary.orders),
    ];

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(getTranslated('from_a_look_to_an_order', context)!,
              style: LavkooType.label.copyWith(color: palette.secondText)),
          const SizedBox(height: 12),
          ExcludeSemantics(
            child: LavkooGrown(
              data:
                  stations.map(((String, int) station) => station.$2).join(' '),
              painted: (LavkooGrowth growth) => _Stream(
                amounts: <int>[for (final (_, int amount) in stations) amount],
                isRtl: Directionality.of(context) == TextDirection.rtl,
                palette: palette,
                growth: growth,
              ),
              child: const SizedBox(height: 128, width: double.infinity),
            ),
          ),
          const SizedBox(height: 12),
          Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: <Widget>[
                for (final (String name, int amount) in stations)
                  Expanded(
                    child: MergeSemantics(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            LavkooFigureText(amount.grouped,
                                size: 24, color: palette.text),
                            Text(getTranslated(name, context)!,
                                style: LavkooType.note
                                    .copyWith(color: palette.mutedText)),
                          ]),
                    ),
                  ),
              ]),
        ]);
  }
}

class _Stream extends CustomPainter {
  _Stream({
    required this.amounts,
    required this.isRtl,
    required this.palette,
    required this.growth,
  }) : super(repaint: growth.way);

  final List<int> amounts;
  final bool isRtl;
  final LavkooPalette palette;
  final LavkooGrowth growth;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final int most = amounts.reduce(math.max);
    final double part = size.width / amounts.length;
    final List<double> widths = <double>[
      for (final int amount in amounts)
        most == 0 ? 1 : math.max(3, size.height * amount / most)
    ];
    final double come = growth.of(0);
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, size.width * come, size.height));

    _drawBed(canvas, size, part);
    final Path stream = _between(widths, part, size);
    canvas
      ..drawPath(
          stream,
          Paint()
            ..shader = LinearGradient(colors: <Color>[
              palette.accentBright,
              palette.accent,
              palette.successMark,
            ], stops: const <double>[
              0,
              .45,
              1
            ]).createShader(Offset.zero & size))
      ..drawPath(
          _between(<double>[for (final double width in widths) width * .34],
              part, size),
          Paint()..color = Colors.white.withValues(alpha: .13))
      ..restore();
  }

  /// Where a station begins.
  void _drawBed(Canvas canvas, Size size, double part) {
    final Paint line = Paint()
      ..color = palette.border
      ..strokeWidth = 1;
    for (int at = 0; at < amounts.length; at++) {
      canvas.drawLine(
          Offset(part * at + .5, 0), Offset(part * at + .5, size.height), line);
    }
  }

  /// It runs level through a station and narrows on the way to the next.
  static Path _between(List<double> widths, double part, Size size) {
    final double middle = size.height / 2;
    final Path path = Path()..moveTo(0, middle - widths.first / 2);
    for (int at = 0; at < widths.length; at++) {
      final double level = middle - widths[at] / 2;
      path.lineTo(part * at + part * .42, level);
      if (at + 1 == widths.length) {
        path.lineTo(size.width, level);
      } else {
        path.cubicTo(
            part * at + part * .8,
            level,
            part * (at + 1) - part * .28,
            middle - widths[at + 1] / 2,
            part * (at + 1),
            middle - widths[at + 1] / 2);
      }
    }
    for (int at = widths.length - 1; at >= 0; at--) {
      final double level = middle + widths[at] / 2;
      if (at + 1 == widths.length) {
        path.lineTo(size.width, level);
      } else {
        path.cubicTo(part * (at + 1) - part * .28, middle + widths[at + 1] / 2,
            part * at + part * .8, level, part * at + part * .42, level);
      }
      path.lineTo(part * at, level);
    }

    return path..close();
  }

  @override
  bool shouldRepaint(_Stream old) =>
      old.amounts != amounts || old.palette != palette || old.isRtl != isRtl;
}
