import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/features/action_center/domain/models/seller_insight_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Why a listing was refused: the article with the stamp on it, each reason on a line of its own, and
/// what the reviewer wrote. It answers true when the seller goes on to put it right.
class RefusedListingWidget extends StatelessWidget {
  const RefusedListingWidget({super.key, required this.insight});

  final SellerInsightModel insight;

  List<String> get _codes => insight.actionParams['reason_codes'] is List
      ? <String>[
          for (final Object? code
              in insight.actionParams['reason_codes'] as List<dynamic>)
            '$code'
        ]
      : const <String>[];

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String note = insight.actionParams['note']?.toString() ?? '';

    return LavkooSheetWidget(
      title: getTranslated('insight_product_rejected', context)!,
      actions: <Widget>[
        OutlinedButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(getTranslated('close', context)!)),
        FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(getTranslated('fix_listing', context)!)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(spacing: 16, children: <Widget>[
            Expanded(
              child: Text(lavkooQuotesApart(insight.body ?? ''),
                  style: LavkooType.title.copyWith(
                      fontSize: 18, height: 1.4, color: palette.text)),
            ),
            LavkooStampWidget(
                words: getTranslated('rejected', context)!,
                icon: Icons.close_rounded,
                color: palette.errorMark),
          ]),
          const SizedBox(height: 18),
          if (_codes.isNotEmpty)
            Text(getTranslated('why_it_was_refused', context)!,
                style: LavkooType.label.copyWith(color: palette.mutedText)),
          for (final String code in _codes) _reason(context, code),
          if (note.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Text(getTranslated('note_of_the_reviewer', context)!,
                style: LavkooType.label.copyWith(color: palette.mutedText)),
            const SizedBox(height: 6),
            Text(lavkooApart(note),
                style:
                    LavkooType.note.copyWith(height: 1.6, color: palette.text)),
          ],
          if (_codes.isEmpty && note.isEmpty)
            Text(getTranslated('no_rejection_reason_recorded', context)!,
                style: LavkooType.note
                    .copyWith(height: 1.6, color: palette.secondText)),
        ],
      ),
    );
  }

  Widget _reason(BuildContext context, String code) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Row(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Icon(Icons.close_rounded,
                  size: 18, color: LavkooPalette.of(context).errorMark),
            ),
            Expanded(
              child: Text(getTranslated(code, context) ?? code,
                  style: LavkooType.note.copyWith(
                      fontSize: 15,
                      height: 1.5,
                      color: LavkooPalette.of(context).text)),
            ),
          ],
        ),
      );
}
