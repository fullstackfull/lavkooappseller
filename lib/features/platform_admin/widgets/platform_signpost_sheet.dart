import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A signpost with one board for every way an alert leads. It answers the way that was taken, or nothing.
class PlatformSignpostSheet extends StatelessWidget {
  const PlatformSignpostSheet({super.key, required this.ways});

  final List<PlatformDeepLink> ways;

  static Future<PlatformDeepLink?> show(
          BuildContext context, List<PlatformDeepLink> ways) =>
      showLavkooSheet<PlatformDeepLink>(
          context, (BuildContext context) => PlatformSignpostSheet(ways: ways));

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: getTranslated('platform_admin_choose_what_to_open', context)!,
        child: CustomPaint(
          painter: _Post(colour: LavkooPalette.of(context).accent),
          child: Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 34),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: <Widget>[
                  for (final (int at, PlatformDeepLink way) in ways.indexed)
                    PlatformSignBoard(way: way, isShort: at.isOdd),
                ]),
          ),
        ),
      );
}

/// One board of the signpost, pointing where it leads.
class PlatformSignBoard extends StatelessWidget {
  const PlatformSignBoard({super.key, required this.way, this.isShort = false});

  final PlatformDeepLink way;
  final bool isShort;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String place = PlatformAdminTexts.place(context, way.place);
    final int? id = way.narrowing.id;

    return Padding(
      padding: EdgeInsetsDirectional.only(
          start: isShort ? 26 : 0, end: isShort ? 0 : 26),
      child: Material(
        color: palette.surface,
        shape: _Board(side: BorderSide(color: palette.strongBorder)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.pop(context, way),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 34, 10),
              child: Row(spacing: 14, children: <Widget>[
                Icon(_icon(way.place), size: 24, color: palette.accent),
                Expanded(
                  child: Text(id == null ? place : '$place #$id',
                      style: LavkooType.words(16, FontWeight.w700, palette.text)
                          .copyWith(height: 1.35)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  static IconData _icon(PlatformAlertPlace place) => switch (place) {
        PlatformAlertPlace.market => Icons.public_rounded,
        PlatformAlertPlace.orders => Icons.receipt_long_outlined,
        PlatformAlertPlace.returns => Icons.assignment_return_outlined,
        PlatformAlertPlace.products => Icons.sell_outlined,
        PlatformAlertPlace.inventory => Icons.inventory_2_outlined,
        PlatformAlertPlace.sellers => Icons.storefront_outlined,
      };
}

/// A board that ends in a point.
class _Board extends OutlinedBorder {
  const _Board({super.side});

  static const double _point = 22;
  static const double _round = 8;

  @override
  _Board copyWith({BorderSide? side}) => _Board(side: side ?? this.side);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final Path board = Path()
      ..moveTo(rect.left + _round, rect.top)
      ..lineTo(rect.right - _point, rect.top)
      ..lineTo(rect.right, rect.center.dy)
      ..lineTo(rect.right - _point, rect.bottom)
      ..lineTo(rect.left + _round, rect.bottom)
      ..quadraticBezierTo(
          rect.left, rect.bottom, rect.left, rect.bottom - _round)
      ..lineTo(rect.left, rect.top + _round)
      ..quadraticBezierTo(rect.left, rect.top, rect.left + _round, rect.top)
      ..close();
    if (textDirection != TextDirection.rtl) return board;

    return board.transform((Matrix4.diagonal3Values(-1, 1, 1)
          ..setTranslationRaw(rect.left + rect.right, 0, 0))
        .storage);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      canvas.drawPath(getOuterPath(rect, textDirection: textDirection),
          side.toPaint()..style = PaintingStyle.stroke);

  @override
  ShapeBorder scale(double t) => _Board(side: side.scale(t));
}

class _Post extends CustomPainter {
  const _Post({required this.colour});

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final double middle = size.width / 2;
    final Paint paint = Paint()..color = colour.withValues(alpha: .55);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTRB(middle - 5, 0, middle + 5, size.height - 5),
            const Radius.circular(5)),
        paint);
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(middle, size.height - 5), width: 74, height: 9),
        Paint()..color = colour.withValues(alpha: .25));
  }

  @override
  bool shouldRepaint(_Post old) => old.colour != colour;
}
