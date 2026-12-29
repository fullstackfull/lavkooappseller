import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/verification_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/passport_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/status_pill_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A paper that was sent: its number, how long it counts and for which market, and the reason why it was
/// turned down, for that is what tells a seller how to send the next one.
class SentPaperWidget extends StatelessWidget {
  const SentPaperWidget({super.key, required this.document, this.market});

  final VerificationDocumentModel document;

  /// The market it was sent for, as the list writes it.
  final String? market;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? number = document.documentNumber;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: PhysicalShape(
        clipper: _FoldedPaper(
            isRtl: Directionality.of(context) == TextDirection.rtl),
        color: palette.surface,
        elevation: 1,
        shadowColor: palette.border,
        child: CustomPaint(
          foregroundPainter: _Fold(palette.surfaceAlt, palette.border,
              isRtl: Directionality.of(context) == TextDirection.rtl),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 18, 34, 18),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(nameOfThePaper(context, document.documentType),
                      style: LavkooType.label.copyWith(color: palette.text)),
                  if (number?.isNotEmpty ?? false) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(lavkooApart(number!),
                        style: LavkooType.figure(21,
                            weight: 380, color: palette.text)),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        StatusPillWidget(status: document.status),
                        if (document.expiresAt != null)
                          Text(
                              '${getTranslated('expires_at', context)}: ${DayNames.day(context, document.expiresAt)}',
                              style: LavkooType.note
                                  .copyWith(color: palette.mutedText)),
                        if (market != null)
                          Text(market!,
                              style: LavkooType.note
                                  .copyWith(color: palette.mutedText)),
                      ]),
                  if (document.status == 'rejected' &&
                      document.rejectionReason != null) ...<Widget>[
                    const SizedBox(height: 12),
                    LavkooNoticeWidget(
                      icon: Icons.info_outline_rounded,
                      color: palette.error,
                      margin: EdgeInsets.zero,
                      child: Text(document.rejectionReason!),
                    ),
                  ],
                ]),
          ),
        ),
      ),
    );
  }
}

const double _foldOfThePaper = 26;

/// A sheet of paper with one corner turned down.
class _FoldedPaper extends CustomClipper<Path> {
  const _FoldedPaper({required this.isRtl});

  final bool isRtl;

  @override
  Path getClip(Size size) {
    const Radius corner = Radius.circular(14);
    final Path paper = Path()
      ..addRRect(RRect.fromRectAndCorners(Offset.zero & size,
          topLeft: isRtl ? Radius.zero : corner,
          topRight: isRtl ? corner : Radius.zero,
          bottomLeft: corner,
          bottomRight: corner));
    final double edge = isRtl ? 0 : size.width;
    final double inner = isRtl ? _foldOfThePaper : size.width - _foldOfThePaper;
    final Path corner1 = Path()
      ..moveTo(edge, 0)
      ..lineTo(inner, 0)
      ..lineTo(edge, _foldOfThePaper)
      ..close();

    return Path.combine(PathOperation.difference, paper, corner1);
  }

  @override
  bool shouldReclip(_FoldedPaper old) => old.isRtl != isRtl;
}

class _Fold extends CustomPainter {
  const _Fold(this.color, this.line, {required this.isRtl});

  final Color color;
  final Color line;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final double edge = isRtl ? 0 : size.width;
    final double inner = isRtl ? _foldOfThePaper : size.width - _foldOfThePaper;
    final Path fold = Path()
      ..moveTo(inner, 0)
      ..lineTo(inner, _foldOfThePaper)
      ..lineTo(edge, _foldOfThePaper)
      ..close();
    canvas
      ..drawPath(fold, Paint()..color = color)
      ..drawPath(
          fold,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = line);
  }

  @override
  bool shouldRepaint(_Fold old) =>
      old.color != color || old.line != line || old.isRtl != isRtl;
}
