import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/controllers/bulk_job_controller.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/models/bulk_job_models.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/screens/bulk_edit_screen.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/receipt_of_a_job_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/what_was_not_changed_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the bulk change actually did, on a torn-off receipt.
///
/// The refused rows are the reason this screen exists. A seller who is told
/// "done" and finds out from a customer that a price never changed has been
/// misled by their own tools, so every row the job would not change is listed
/// under its reason, can be chosen again for another try, and downloads as a
/// file for a catalogue too large to work through on a phone.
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _read());
  }

  Future<void> _read() async {
    if (mounted) await Provider.of<BulkJobController>(context, listen: false).getBulkJob(widget.jobId);
  }

  Future<void> _download(BulkJobController bulk) async {
    final String? path = await bulk.downloadFailures(widget.jobId);
    if (!mounted) return;

    showCustomSnackBarWidget(
      path != null ? '${getTranslated('saved_to', context) ?? ''} $path' : getTranslated('download_failed', context),
      context,
      sanckBarType: path != null ? SnackBarType.success : SnackBarType.error,
    );
  }

  void _tryThemAgain(BulkJobController bulk, BulkJobModel job) {
    bulk.chooseTheRefused(job);
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const BulkEditScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BulkJobController>(
      builder: (_, BulkJobController bulk, __) {
        // The controller may still hold the job of another receipt.
        final BulkJobModel? job = bulk.job?.id == widget.jobId ? bulk.job : widget.initialJob;

        return Scaffold(
          appBar: CustomAppBarWidget(title: getTranslated('bulk_result', context)),
          body: job == null ? _notRead(bulk) : _receipt(bulk, job),
          bottomNavigationBar: job == null || job.isRunning || job.failures.isEmpty
              ? null
              : LavkooBottomBarWidget(children: <Widget>[
                  FilledButton(
                    onPressed: () => _tryThemAgain(bulk, job),
                    child: Text(getTranslated('bulk_try_these_again', context) ?? ''),
                  ),
                ]),
        );
      },
    );
  }

  Widget _notRead(BulkJobController bulk) => bulk.whyNotRead('job') == null
      ? const LavkooBonesWidget(height: 150, count: 3, padding: EdgeInsets.fromLTRB(16, 8, 16, 0))
      : LavkooUnreadWidget(why: bulk.whyNotRead('job'), again: _read);

  Widget _receipt(BulkJobController bulk, BulkJobModel job) => RefreshIndicator(
        onRefresh: _read,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: <Widget>[
            ReceiptOfAJobWidget(job: job),
            if (job.error?.isNotEmpty ?? false)
              LavkooNoticeWidget(
                icon: Icons.error_outline_rounded,
                color: LavkooPalette.of(context).error,
                margin: const EdgeInsets.only(top: 16),
                child: Text(getTranslated(job.error!, context) ?? job.error!),
              ),
            if (job.isRunning)
              LavkooNoticeWidget(
                icon: Icons.hourglass_top_rounded,
                margin: const EdgeInsets.only(top: 16),
                child: Text(getTranslated('bulk_still_running', context) ?? ''),
              ),
            if (job.failures.isNotEmpty)
              WhatWasNotChangedWidget(
                  failures: job.failures, isSaving: bulk.isExporting, onSave: () => _download(bulk)),
          ],
        ),
      );
}
