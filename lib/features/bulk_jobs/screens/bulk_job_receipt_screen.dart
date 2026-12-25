import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/controllers/bulk_job_controller.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/models/bulk_job_models.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/bulk_job_widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';

/// What the bulk change actually did.
///
/// The refused rows are the reason this screen exists. A seller who is told
/// "done" and finds out from a customer that a price never changed has been
/// misled by their own tools, so every row the job would not change is listed
/// with its reason, and the whole list downloads as a file for a catalogue too
/// large to work through on a phone.
class BulkJobReceiptScreen extends StatefulWidget {
  final int jobId;

  /// The job as it was already known, so the screen has something to show
  /// immediately instead of a spinner over a result the caller already has.
  final BulkJobModel? initialJob;

  const BulkJobReceiptScreen({super.key, required this.jobId, this.initialJob});

  @override
  State<BulkJobReceiptScreen> createState() => _BulkJobReceiptScreenState();
}

class _BulkJobReceiptScreenState extends State<BulkJobReceiptScreen> {
  @override
  void initState() {
    super.initState();
    // Always re-read: the caller's copy may predate the last rows, and the
    // failure list only comes back on the single-job endpoint.
    Provider.of<BulkJobController>(context, listen: false).getBulkJob(widget.jobId);
  }

  Future<void> _download(BulkJobController bulk) async {
    final String? path = await bulk.downloadFailures(widget.jobId);
    if (!mounted) return;

    showCustomSnackBarWidget(
      path != null
          ? '${getTranslated('saved_to', context) ?? ''} $path'
          : getTranslated('download_failed', context),
      context,
      sanckBarType: path != null ? SnackBarType.success : SnackBarType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('bulk_result', context)),
      body: Consumer<BulkJobController>(
        builder: (context, bulk, _) {
          final BulkJobModel? job = bulk.job ?? widget.initialJob;

          if (job == null) {
            return const LavkooBonesWidget(height: 150, count: 3, padding: EdgeInsets.fromLTRB(16, 8, 16, 0));
          }

          return RefreshIndicator(
            onRefresh: () => bulk.getBulkJob(widget.jobId).then((_) {}),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                LavkooCardWidget(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Text(getTranslated('bulk_type_${job.type}', context) ?? job.type,
                            style: robotoBold.copyWith(fontSize: 17, color: palette.text)),
                      ),
                      const SizedBox(width: 10),
                      BulkJobStatusChip(status: job.status),
                    ]),
                    const SizedBox(height: 18),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _count(job.total, 'bulk_selected', palette.text),
                      _count(job.succeeded, 'bulk_changed', job.succeeded > 0 ? palette.success : palette.text),
                      _count(job.failed, 'bulk_not_changed', job.failed > 0 ? palette.error : palette.text),
                    ]),
                    const SizedBox(height: 16),
                    BulkJobProgressWidget(job: job, isBarAlone: true),
                  ]),
                ),

                if (job.error != null && job.error!.isNotEmpty)
                  LavkooNoticeWidget(
                    icon: Icons.error_outline_rounded,
                    color: palette.error,
                    margin: const EdgeInsets.only(top: 12),
                    child: Text(getTranslated(job.error!, context) ?? job.error!),
                  ),

                if (job.isRunning)
                  LavkooNoticeWidget(
                    icon: Icons.hourglass_top_rounded,
                    margin: const EdgeInsets.only(top: 12),
                    child: Text(getTranslated('bulk_still_running', context) ?? ''),
                  ),

                if (job.failures.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  LavkooGroupWidget(
                    title: getTranslated('bulk_products_not_changed', context) ?? '',
                    trailing: TextButton.icon(
                      onPressed: bulk.isExporting ? null : () => _download(bulk),
                      icon: bulk.isExporting
                          ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.download_rounded, size: 18),
                      label: Text(getTranslated('download_csv', context) ?? ''),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      for (final (int index, failure) in job.failures.indexed) ...[
                        if (index > 0) const Divider(height: 21),
                        Text(failure.name ?? '#${failure.productId}',
                            maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: robotoMedium.copyWith(fontSize: 14, color: palette.text)),
                        const SizedBox(height: 2),
                        Text(failure.message, style: robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.error)),
                      ],
                    ]),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _count(int number, String name, Color color) => Expanded(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$number', style: robotoBold.copyWith(fontSize: 26, height: 1.2, color: color)),
      Text(getTranslated(name, context) ?? '',
          style: robotoRegular.copyWith(fontSize: 13, color: LavkooPalette.of(context).mutedText)),
    ]),
  );
}
