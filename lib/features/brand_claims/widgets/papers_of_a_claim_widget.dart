import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/domain/models/brand_claim_models.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The papers that go into the letter: a place for each kind, empty until a file lies in it. A kind may hold more than one.
class PapersOfAClaimWidget extends StatelessWidget {
  const PapersOfAClaimWidget({
    super.key,
    required this.claim,
    required this.isBusy,
    required this.onAdd,
    required this.onRemove,
  });

  /// Without a saved request there is nothing a paper could be put into.
  final BrandClaimModel? claim;
  final bool isBusy;
  final ValueChanged<String> onAdd;
  final ValueChanged<BrandClaimDocumentModel> onRemove;

  static const List<String> _kinds = <String>[
    'trademark_certificate',
    'authorization_letter',
    'invoice'
  ];

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(getTranslated('evidence', context) ?? '',
            style: LavkooType.label.copyWith(color: palette.text)),
        const SizedBox(height: 2),
        if (claim == null)
          Text(getTranslated('claim_save_then_papers', context) ?? '',
              style: LavkooType.note.copyWith(color: palette.mutedText))
        else
          MediaGuidanceWidget(
              of: 'brand_document',
              style: LavkooType.note.copyWith(color: palette.mutedText)),
        const SizedBox(height: 12),
        for (final String kind in _kinds)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Place(
              kind: kind,
              papers: <BrandClaimDocumentModel>[
                ...?claim?.documents.where((BrandClaimDocumentModel paper) =>
                    paper.documentType == kind),
              ],
              onAdd: claim == null || isBusy ? null : () => onAdd(kind),
              onRemove: isBusy ? null : onRemove,
            ),
          ),
      ],
    );
  }
}

class _Place extends StatelessWidget {
  const _Place(
      {required this.kind,
      required this.papers,
      required this.onAdd,
      required this.onRemove});

  final String kind;
  final List<BrandClaimDocumentModel> papers;
  final VoidCallback? onAdd;
  final ValueChanged<BrandClaimDocumentModel>? onRemove;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isFilled = papers.isNotEmpty;

    return AnimatedOpacity(
      duration: LavkooMotion.of(context).duration,
      opacity: onAdd == null && !isFilled ? .5 : 1,
      child: CustomPaint(
        painter: isFilled ? null : _EmptyPlace(palette.strongBorder),
        child: Container(
          decoration: BoxDecoration(
            color: isFilled ? palette.fill : null,
            borderRadius: BorderRadius.circular(LavkooShape.inner),
            border: isFilled ? Border.all(color: palette.border) : null,
          ),
          padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
          child: Column(children: <Widget>[
            Row(children: <Widget>[
              Icon(isFilled ? Icons.description_outlined : Icons.add_rounded,
                  size: 20,
                  color: isFilled ? palette.success : palette.mutedText),
              const SizedBox(width: 12),
              Expanded(
                child: Text(getTranslated(kind, context) ?? kind,
                    style: LavkooType.words(14, FontWeight.w600, palette.text)),
              ),
              TextButton(
                onPressed: onAdd,
                child: Text(getTranslated(
                        isFilled ? 'claim_add_another' : 'claim_choose_file',
                        context) ??
                    ''),
              ),
            ]),
            for (final BrandClaimDocumentModel paper in papers)
              Row(children: <Widget>[
                const SizedBox(width: 32),
                Expanded(
                  child: LavkooNameText(paper.originalName ?? '',
                      style:
                          LavkooType.note.copyWith(color: palette.secondText)),
                ),
                IconButton(
                  tooltip: getTranslated('delete', context),
                  icon: Icon(Icons.close_rounded,
                      size: 20, color: palette.mutedText),
                  onPressed: onRemove == null ? null : () => onRemove!(paper),
                ),
              ]),
          ]),
        ),
      ),
    );
  }
}

/// Where a paper is still missing.
class _EmptyPlace extends CustomPainter {
  const _EmptyPlace(this.line);

  final Color line;

  @override
  void paint(Canvas canvas, Size size) => LavkooTexture.broken(
      canvas,
      Path()
        ..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(1),
            const Radius.circular(LavkooShape.inner))),
      line);

  @override
  bool shouldRepaint(_EmptyPlace old) => old.line != line;
}
