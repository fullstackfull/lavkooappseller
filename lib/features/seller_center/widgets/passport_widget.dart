import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_two_in_a_row_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/verification_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/status_pill_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_of_a_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The papers of a shop as a page of its passport: every paper the marketplace asks for has a place, and
/// the place holds the stamp of what was decided about it, or waits for the paper.
class PassportWidget extends StatelessWidget {
  const PassportWidget(
      {super.key, required this.verification, required this.onSend});

  final VerificationStatusModel verification;
  final ValueChanged<String> onSend;

  @override
  Widget build(BuildContext context) {
    return LavkooStageWidget(
      litBy: verification.overallStatus,
      child: Builder(builder: (BuildContext context) {
        final LavkooPalette palette = LavkooPalette.of(context);

        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(getTranslated('verification_status', context)!,
                  style: LavkooType.label.copyWith(color: palette.secondText)),
              const SizedBox(height: 4),
              Text(
                  getTranslated(verification.overallStatus, context) ??
                      verification.overallStatus,
                  style: LavkooType.words(
                      32,
                      FontWeight.w800,
                      StatusPillWidget.colorOf(
                          context, verification.overallStatus))),
              const SizedBox(height: 6),
              Text(
                  getTranslated(
                      verification.kycRequiredForPayout
                          ? 'kyc_required_for_payout_note'
                          : 'verification_note',
                      context)!,
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
              if (verification.statusByMarket.length > 1) ...<Widget>[
                const SizedBox(height: 12),
                for (final MapEntry<String, String> standing
                    in verification.statusByMarket.entries)
                  LavkooFactWidget(
                    name: MarketOfARowWidget.nameOf(standing.key, context),
                    valueWidget: StatusPillWidget(status: standing.value),
                  ),
              ],
              if (verification.requiredDocuments.isNotEmpty) ...<Widget>[
                const SizedBox(height: 22),
                LavkooTwoInARowWidget(gap: 10, below: 10, children: <Widget>[
                  for (final String type in verification.requiredDocuments)
                    _Place(
                      type: type,
                      document: _paperOf(type),
                      onSend: () => onSend(type),
                    ),
                ]),
              ],
            ]);
      }),
    );
  }

  /// The approved paper of a kind, else the one that was sent last.
  VerificationDocumentModel? _paperOf(String type) {
    final Iterable<VerificationDocumentModel> papers = verification.documents
        .where((VerificationDocumentModel paper) => paper.documentType == type);

    return papers
            .where(
                (VerificationDocumentModel paper) => paper.status == 'approved')
            .firstOrNull ??
        papers.firstOrNull;
  }
}

/// The name of a paper, also of a kind this app does not know yet.
String nameOfThePaper(BuildContext context, String? type) =>
    getTranslated(
        switch (type) {
          'commercial_registration' => 'business_license',
          _ => type ?? 'document_type',
        },
        context) ??
    (type ?? '').replaceAll('_', ' ');

class _Place extends StatelessWidget {
  const _Place(
      {required this.type, required this.document, required this.onSend});

  final String type;
  final VerificationDocumentModel? document;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? status = document?.status;

    return MergeSemantics(
      child: LavkooPressWidget(
        onTap: status == 'approved' ? null : onSend,
        child: CustomPaint(
          painter: _Frame(palette.strongBorder, isOpen: status == null),
          child: Container(
            constraints: const BoxConstraints(minHeight: 176),
            padding: const EdgeInsets.fromLTRB(10, 16, 10, 14),
            alignment: Alignment.center,
            child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
              if (status == null)
                SizedBox.square(
                  dimension: 88,
                  child: CustomPaint(
                    painter: _WaitingCircle(palette.accent),
                    child: Icon(Icons.add_rounded,
                        size: 28, color: palette.accent),
                  ),
                )
              else
                LavkooStampWidget(
                  words: getTranslated(status, context) ?? status,
                  icon: _markOf(status),
                  color: StatusPillWidget.colorOf(context, status),
                  size: 88,
                ),
              const SizedBox(height: 14),
              Text(nameOfThePaper(context, type),
                  textAlign: TextAlign.center,
                  style: LavkooType.label.copyWith(color: palette.text)),
              if (status == null)
                Text(getTranslated('not_sent_yet', context)!,
                    textAlign: TextAlign.center,
                    style: LavkooType.note.copyWith(color: palette.accent)),
            ]),
          ),
        ),
      ),
    );
  }

  static IconData _markOf(String status) => switch (status) {
        'approved' => Icons.check_rounded,
        'rejected' || 'expired' => Icons.close_rounded,
        _ => Icons.hourglass_empty_rounded,
      };
}

class _Frame extends CustomPainter {
  const _Frame(this.color, {required this.isOpen});

  final Color color;
  final bool isOpen;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect box = RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(.75), const Radius.circular(18));
    canvas.drawRRect(box, Paint()..color = color.withValues(alpha: .1));
    if (isOpen) {
      LavkooTexture.broken(canvas, Path()..addRRect(box), color);
    } else {
      canvas.drawRRect(
          box,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = color);
    }
  }

  @override
  bool shouldRepaint(_Frame old) => old.color != color || old.isOpen != isOpen;
}

class _WaitingCircle extends CustomPainter {
  const _WaitingCircle(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => LavkooTexture.broken(
      canvas,
      Path()
        ..addOval(Rect.fromCircle(
            center: size.center(Offset.zero), radius: size.width / 2 - 2)),
      color);

  @override
  bool shouldRepaint(_WaitingCircle old) => old.color != color;
}
