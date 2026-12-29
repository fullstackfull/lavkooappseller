import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/controllers/bulk_job_controller.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/models/bulk_job_models.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/screens/bulk_edit_screen.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/screens/bulk_job_receipt_screen.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/slip_of_a_job_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Every bulk change this shop has run, put on a spike like the slips of a day at a counter, the newest on top.
///
/// Kept as a list rather than shown once and forgotten, because the receipt is
/// what makes a partial result workable: a seller comes back to the job from a
/// week ago to see which twenty products still need attention.
class BulkJobsScreen extends StatefulWidget {
  const BulkJobsScreen({super.key});

  @override
  State<BulkJobsScreen> createState() => _BulkJobsScreenState();
}

class _BulkJobsScreenState extends State<BulkJobsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Provider.of<BulkJobController>(context, listen: false).getBulkJobs();
    });
  }

  void _startNew() {
    // Held before the push rather than read after it: the list refreshes when the
    // edit screen closes, and by then this context may be gone.
    final BulkJobController bulk = Provider.of<BulkJobController>(context, listen: false);
    bulk.clearSelection();
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const BulkEditScreen()))
        .then((_) => bulk.getBulkJobs());
  }

  void _open(BulkJobModel job) => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => BulkJobReceiptScreen(jobId: job.id, initialJob: job),
      ));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('bulk_operations', context)),
      body: Column(children: <Widget>[
        Expanded(
          child: Consumer<BulkJobController>(builder: (_, BulkJobController bulk, __) => _changes(bulk)),
        ),
        LavkooBottomBarWidget(children: <Widget>[
          FilledButton.icon(
            onPressed: _startNew,
            icon: const Icon(Icons.playlist_add_check_rounded),
            label: Text(getTranslated('bulk_new_change', context) ?? ''),
          ),
        ]),
      ]),
    );
  }

  Widget _changes(BulkJobController bulk) {
    final List<BulkJobModel> jobs = bulk.jobList?.jobs ?? const <BulkJobModel>[];

    if (jobs.isEmpty && bulk.isLoadingJobs) {
      return const LavkooBonesWidget(height: 130, count: 4, padding: EdgeInsets.fromLTRB(16, 8, 16, 0));
    }
    if (jobs.isEmpty && bulk.whyNotRead() != null) {
      return LavkooUnreadWidget(why: bulk.whyNotRead(), again: bulk.getBulkJobs);
    }
    if (jobs.isEmpty) {
      return LavkooEmptyWidget(
        scene: LavkooScene.shelf,
        title: getTranslated('bulk_many_at_once', context) ?? '',
        note: getTranslated('bulk_no_changes_yet', context),
      );
    }

    return RefreshIndicator(
      onRefresh: () => bulk.getBulkJobs(),
      child: NotificationListener<ScrollEndNotification>(
        onNotification: (ScrollEndNotification end) {
          if (end.metrics.extentAfter < 300) bulk.getOlderBulkJobs();
          return false;
        },
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: jobs.length + 2,
          itemBuilder: (_, int at) {
            if (at == 0) return const PointOfTheSpikeWidget();
            if (at <= jobs.length) return SlipOfAJobWidget(job: jobs[at - 1], onTap: () => _open(jobs[at - 1]));

            return bulk.isLoadingJobs
                ? const Padding(padding: EdgeInsets.all(16), child: Center(child: LavkooBusyMarkWidget(size: 24)))
                : const FootOfTheSpikeWidget();
          },
        ),
      ),
    );
  }
}
