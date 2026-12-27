import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/controllers/bulk_job_controller.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/models/bulk_job_models.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/screens/bulk_edit_screen.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/screens/bulk_job_receipt_screen.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/bulk_job_widgets.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';

/// Every bulk change this shop has run.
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
        .push(MaterialPageRoute(builder: (_) => const BulkEditScreen()))
        .then((_) => bulk.getBulkJobs());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('bulk_operations', context)),
      body: Column(children: [
        Expanded(
          child: Consumer<BulkJobController>(
            builder: (context, bulk, _) {
              final List<BulkJobModel> jobs = bulk.jobList?.jobs ?? const <BulkJobModel>[];

              if (jobs.isEmpty && bulk.isLoadingJobs) {
                return const LavkooBonesWidget(height: 130, count: 4, padding: EdgeInsets.fromLTRB(16, 8, 16, 0));
              }

              if (jobs.isEmpty && bulk.whyNotRead() != null) {
                return LavkooUnreadWidget(why: bulk.whyNotRead(), again: bulk.getBulkJobs);
              }

              return RefreshIndicator(
                onRefresh: () => bulk.getBulkJobs(),
                child: jobs.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: 96),
                        children: const [NoDataScreen(title: 'bulk_no_changes_yet', scene: LavkooScene.hourglass, padding: EdgeInsets.zero)],
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: jobs.length,
                        itemBuilder: (context, index) => _job(jobs[index]).animateListEntrance(index),
                      ),
              );
            },
          ),
        ),
        LavkooBottomBarWidget(children: [
          FilledButton.icon(
            onPressed: _startNew,
            icon: const Icon(Icons.playlist_add_check_rounded),
            label: Text(getTranslated('bulk_new_change', context) ?? ''),
          ),
        ]),
      ]),
    );
  }

  Widget _job(BulkJobModel job) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => BulkJobReceiptScreen(jobId: job.id, initialJob: job),
      )),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(getTranslated('bulk_type_${job.type}', context) ?? job.type,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 15.5, color: palette.text)),
              if (job.createdAt != null)
                Text(DateConverter.isoStringToLocalDateOnly(job.createdAt!),
                    style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
            ]),
          ),
          const SizedBox(width: 10),
          BulkJobStatusChip(status: job.status),
        ]),
        const SizedBox(height: 14),
        BulkJobProgressWidget(job: job),
      ]),
    );
  }
}
