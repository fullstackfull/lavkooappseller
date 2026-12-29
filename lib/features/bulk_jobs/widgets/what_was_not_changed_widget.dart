import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/models/bulk_job_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The products a change did not reach, put together by what was in the way: one reason, and everything that waits for it.
class WhatWasNotChangedWidget extends StatelessWidget {
  const WhatWasNotChangedWidget(
      {super.key,
      required this.failures,
      required this.isSaving,
      required this.onSave});

  final List<BulkJobFailure> failures;
  final bool isSaving;
  final VoidCallback onSave;

  Map<String, List<BulkJobFailure>> get _byReason {
    final Map<String, List<BulkJobFailure>> grouped =
        <String, List<BulkJobFailure>>{};
    for (final BulkJobFailure failure in failures) {
      grouped
          .putIfAbsent(failure.message, () => <BulkJobFailure>[])
          .add(failure);
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooSectionTitleWidget(
            title: getTranslated('bulk_products_not_changed', context) ?? '',
            padding: const EdgeInsets.only(top: 26, bottom: 4),
            trailing: TextButton.icon(
              onPressed: isSaving ? null : onSave,
              icon: isSaving
                  ? const LavkooBusyMarkWidget(size: 18)
                  : const Icon(Icons.download_rounded, size: 18),
              label: Text(getTranslated('bulk_save_as_file', context) ?? ''),
            ),
          ),
          for (final MapEntry<String, List<BulkJobFailure>> reason
              in _byReason.entries)
            _OneReason(why: reason.key, failures: reason.value),
        ],
      );
}

class _OneReason extends StatelessWidget {
  const _OneReason({required this.why, required this.failures});

  final String why;
  final List<BulkJobFailure> failures;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: IntrinsicHeight(
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // The reason holds what stands beside it together.
              DecoratedBox(
                decoration: BoxDecoration(
                    color: palette.errorMark,
                    borderRadius: BorderRadius.circular(2)),
                child: const SizedBox(width: 3),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(why,
                        style:
                            LavkooType.words(15, FontWeight.w700, palette.error)
                                .copyWith(height: 1.4)),
                    for (final BulkJobFailure failure in failures)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: LavkooNameText(
                            failure.name ??
                                (getTranslated(
                                            'bulk_product_number', context) ??
                                        '')
                                    .replaceAll(
                                        '{number}', '${failure.productId}'),
                            style: LavkooType.words(
                                14, FontWeight.w500, palette.text)),
                      ),
                  ],
                ),
              ),
            ]),
      ),
    );
  }
}
