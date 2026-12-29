import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/models/bulk_job_models.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What a change was and what became of it, in the words of the seller and the same on every page that names it.
abstract final class WordsOfAJob {
  static String kindOf(BuildContext context, BulkJobModel job) =>
      getTranslated('bulk_type_${job.type}', context) ?? job.type;

  static String stateOf(BuildContext context, BulkJobModel job) =>
      getTranslated('bulk_status_${job.status}', context) ?? job.status;

  /// Partly done has a colour of its own: the change went through, and a short list is left to be looked at.
  static Color colorOf(BuildContext context, BulkJobModel job) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return switch (job.status) {
      'completed' => palette.success,
      'partial' => palette.warning,
      'failed' => palette.error,
      _ => palette.secondText,
    };
  }

  static IconData iconOf(BulkJobModel job) => switch (job.status) {
        'completed' => Icons.check_rounded,
        'partial' => Icons.checklist_rounded,
        'failed' => Icons.close_rounded,
        _ => Icons.hourglass_top_rounded,
      };

  /// "Changed: 8 of 10".
  static String countOf(BuildContext context, BulkJobModel job) =>
      (getTranslated('bulk_changed_of', context) ?? '')
          .replaceAll('{changed}', '${job.succeeded}')
          .replaceAll('{all}', '${job.total}');

  /// What was asked for, as far as the receipt says it. An amount of money is not named: the receipt does not say in which currency it was
  /// typed.
  static String askedOf(BuildContext context, BulkJobModel job) {
    final String? mode = job.mode;
    if (mode == null) return kindOf(context, job);
    final String what = job.type == 'price_update' ? 'price' : 'stock';

    return (getTranslated('bulk_did_${what}_$mode', context) ?? '')
        .replaceAll('{value}', plainNumber(job.value?.toDouble()));
  }
}
