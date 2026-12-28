import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_journey_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/domain/models/brand_claim_models.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/widgets/seal_of_a_claim_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The request to sell a brand as the letter it is: the flap with its seal, what the brand asks of the shop, how far the letter has come,
/// and the next thing to do with it. A brand that needs a letter and has none shows it still open.
class LetterOfAClaimWidget extends StatelessWidget {
  const LetterOfAClaimWidget({
    super.key,
    required this.brand,
    required this.claim,
    required this.isHeldBack,
    required this.isBusy,
    required this.onWrite,
    required this.onSend,
    required this.onTakeBack,
  });

  final BrandExposureModel brand;
  final BrandClaimModel? claim;

  /// Whether the platform keeps the products of the brand from the customers until the right is proved.
  final bool isHeldBack;
  final bool isBusy;
  final VoidCallback onWrite;
  final VoidCallback onSend;
  final VoidCallback onTakeBack;

  static const double _flap = 46;

  String _said(BuildContext context, String key) =>
      getTranslated(key, context) ?? '';

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final BrandClaimModel? claim = this.claim;

    return LavkooPaperWidget(
      corner: 14,
      margin: const EdgeInsets.only(bottom: 16),
      child: Stack(children: <Widget>[
        Positioned.fill(
          child: IgnorePointer(
              child: CustomPaint(
                  painter:
                      _Flap(fill: palette.fill, line: palette.strongBorder))),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
              18, _flap - SealOfAClaimWidget.size / 2, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(child: SealOfAClaimWidget(status: claim?.status)),
              const SizedBox(height: 10),
              Center(
                child: LavkooNameText(brand.nameOrNumber,
                    style: LavkooType.words(21, FontWeight.w800, palette.text)
                        .copyWith(height: 1.25)),
              ),
              Text('${_said(context, 'products')}: ${brand.products}',
                  textAlign: TextAlign.center,
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
              const SizedBox(height: 12),
              _whereItStands(context, palette),
              if (claim != null) ..._written(context, palette, claim),
              ..._whatToDo(context, claim),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _whereItStands(BuildContext context, LavkooPalette palette) => Text(
        _said(
            context,
            brand.needsAction
                ? (isHeldBack
                    ? 'these_listings_are_blocked'
                    : 'somebody_else_holds_this_brand')
                : 'you_may_list_under_this_brand'),
        textAlign: TextAlign.center,
        style: LavkooType.words(14.5, FontWeight.w600,
                brand.needsAction ? palette.warning : palette.success)
            .copyWith(height: 1.45),
      );

  List<Widget> _written(
      BuildContext context, LavkooPalette palette, BrandClaimModel claim) {
    final String until = DayNames.day(context, claim.expiresAt);

    return <Widget>[
      const SizedBox(height: 18),
      _road(context, claim),
      const SizedBox(height: 14),
      LavkooFactWidget(
        name: _said(context, 'you_are_the'),
        valueWidget: Text(
            getTranslated('claim_type_${claim.claimType}', context) ??
                claim.claimType,
            textAlign: TextAlign.end,
            style: LavkooType.words(14.5, FontWeight.w700, palette.text)),
      ),
      LavkooFactWidget(
          name: _said(context, 'documents_attached'),
          value: '${claim.documents.length}'),
      if (until.isNotEmpty)
        LavkooFactWidget(
          name: _said(context, 'brand_valid_until'),
          valueWidget: Text(until,
              style: LavkooType.words(14.5, FontWeight.w700, palette.text)),
        ),
      if (claim.reviewNote?.isNotEmpty ?? false)
        LavkooNoticeWidget(
          icon: Icons.chat_bubble_outline_rounded,
          title: _said(context, 'brand_platform_answers'),
          color: claim.entitles ? null : palette.error,
          margin: const EdgeInsets.only(top: 10),
          child: LavkooNameText(claim.reviewNote!, style: LavkooType.note),
        ),
    ];
  }

  Widget _road(BuildContext context, BrandClaimModel claim) {
    LavkooStep step(IconData icon, String words) =>
        LavkooStep(icon: icon, name: _said(context, words));
    final bool isLost =
        const <String>{'rejected', 'revoked', 'expired'}.contains(claim.status);

    return LavkooJourneyWidget(
      steps: <LavkooStep>[
        step(Icons.description_outlined, 'evidence'),
        step(Icons.visibility_outlined, 'claim_status_under_review'),
        step(Icons.verified_user_outlined, 'claim_status_approved'),
      ],
      at: claim.status == 'approved'
          ? 2
          : claim.isPending || isLost
              ? 1
              : 0,
      left: isLost
          ? step(Icons.close_rounded, 'claim_status_${claim.status}')
          : null,
    );
  }

  List<Widget> _whatToDo(BuildContext context, BrandClaimModel? claim) {
    final bool isReady =
        claim != null && claim.isEditable && claim.documents.isNotEmpty;
    final List<Widget> buttons = <Widget>[
      if (claim == null)
        FilledButton(
            onPressed: isBusy ? null : onWrite,
            child: Text(_said(context, 'claim_this_brand')))
      else if (claim.isEditable)
        OutlinedButton(
            onPressed: isBusy ? null : onWrite,
            child: Text(_said(context, 'edit_claim'))),
      if (isReady)
        FilledButton(
            style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10)),
            onPressed: isBusy ? null : onSend,
            child: Text(_said(context, 'send_for_review'))),
      if (claim != null && claim.isPending)
        OutlinedButton(
            onPressed: isBusy ? null : onTakeBack,
            child: Text(_said(context, 'take_it_back'))),
    ];
    if (buttons.isEmpty) return const <Widget>[];

    return <Widget>[
      const SizedBox(height: 18),
      Row(spacing: 10, children: <Widget>[
        for (final Widget button in buttons)
          Expanded(flex: button is FilledButton ? 3 : 2, child: button),
      ]),
    ];
  }
}

/// The flap of the envelope: two folds from its corners to the place of the seal.
class _Flap extends CustomPainter {
  const _Flap({required this.fill, required this.line});

  final Color fill;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    const double corner = 14;
    final Path flap = Path()
      ..moveTo(0, corner)
      ..arcToPoint(const Offset(corner, 0),
          radius: const Radius.circular(corner))
      ..lineTo(size.width - corner, 0)
      ..arcToPoint(Offset(size.width, corner),
          radius: const Radius.circular(corner))
      ..lineTo(size.width / 2 + 14, LetterOfAClaimWidget._flap)
      ..quadraticBezierTo(size.width / 2, LetterOfAClaimWidget._flap + 8,
          size.width / 2 - 14, LetterOfAClaimWidget._flap)
      ..close();
    canvas
      ..drawPath(flap, Paint()..color = fill)
      ..drawPath(
          flap,
          Paint()
            ..color = line
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(_Flap old) => old.fill != fill || old.line != line;
}
