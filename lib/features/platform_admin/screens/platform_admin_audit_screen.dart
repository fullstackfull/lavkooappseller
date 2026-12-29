import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_audit_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_audit_tile.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The book of the house: what the platform admin API did and who asked, day under day, newest first, a page at a time.
///
/// The platform owner reads every line; a restricted viewer only their own. The server decides which, and the screen draws
/// what it was given.
class PlatformAdminAuditScreen extends StatelessWidget {
  const PlatformAdminAuditScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer<PlatformAdminController>(
        builder: (BuildContext context, PlatformAdminController controller, _) {
          final LavkooPalette palette = LavkooPalette.of(context);

          return RefreshIndicator(
            onRefresh: () => controller.loadAuditLog(force: true),
            color: palette.onPrimary,
            backgroundColor: palette.primary,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              children: _pages(context, controller),
            ),
          );
        },
      );

  List<Widget> _pages(
      BuildContext context, PlatformAdminController controller) {
    final List<PlatformAuditLine>? lines = controller.auditLines;
    final PlatformAdminFailure? failure = controller.auditFailure;
    if (lines == null) {
      return <Widget>[
        SizedBox(
          height: 340,
          child: failure == null
              ? const PlatformAdminLoader()
              : PlatformAdminFailureView(
                  failure: failure,
                  onRetry: () => controller.loadAuditLog(force: true)),
        ),
      ];
    }

    return <Widget>[
      if (failure != null) ...<Widget>[
        PlatformAdminFailureBanner(failure: failure),
        const SizedBox(height: 14),
      ],
      if (lines.isEmpty)
        PlatformAdminEmpty(
            scene: LavkooScene.receipt,
            text: getTranslated('platform_admin_audit_empty', context)!),
      for (final (int at, PlatformAuditLine line) in lines.indexed) ...<Widget>[
        if (_beginsADay(lines, at)) _Day(line.createdAt!),
        PlatformAuditTile(
            line: line,
            me: controller.profile?.adminId,
            isLastOfItsDay:
                at == lines.length - 1 || _beginsADay(lines, at + 1)),
      ],
      if (controller.auditHasMore)
        Center(
          child: controller.isLoadingMoreAudit
              ? const Padding(
                  padding: EdgeInsets.all(12), child: PlatformAdminLoader())
              : TextButton(
                  style: platformActionStyle(context),
                  onPressed: controller.loadMoreAuditLog,
                  child: Text(
                      getTranslated('platform_admin_load_more', context)!)),
        ),
      const SizedBox(height: 20),
    ];
  }

  /// Whether the line is the first of its day. One without a time stays with the one above it.
  static bool _beginsADay(List<PlatformAuditLine> lines, int at) {
    final DateTime? day = DayNames.dateOnly(lines[at].createdAt?.toLocal());
    if (day == null) return false;

    return at == 0 ||
        DayNames.dateOnly(lines[at - 1].createdAt?.toLocal()) != day;
  }
}

class _Day extends StatelessWidget {
  const _Day(this.moment);

  final DateTime moment;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 16),
        child: Text(DayNames.near(context, moment.toLocal()),
            style: LavkooType.title
                .copyWith(color: LavkooPalette.of(context).text)),
      );
}
