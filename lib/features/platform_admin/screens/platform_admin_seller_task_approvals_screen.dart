import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_task_approval_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_seller_task_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_server_words.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_two_keys.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_watched_page.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// ONE market's decisions about its shops' DELEGATED tasks (GCC-20 level 2, L2-6).
///
/// **THE SCREEN SAYS, FIRST, THAT A DECISION GRANTS NOTHING.** "Approve a task"
/// could otherwise be read as handing one out, and it is the opposite: the tasks
/// are already keys of a shop's own permission catalogue, an approval lets a
/// permission the shop's OWNER already delegated go on applying, and withholding
/// one only narrows. The shop's owner is never held to it at all.
///
/// The tasks, their sentences and the list of what this action deliberately CANNOT
/// decide about are the SERVER's, not hard-coded here, so a scope that changes on
/// the server changes on the screen with it. So is [PlatformSellerTaskApprovalPage.enforced]:
/// the platform ships with the enforcement off, and a screen that did not say so
/// would be promising something it does not do.
///
/// The log is append-only, so there is no edit and no delete here -- there is none
/// in the API either. A reversal is a new decision.
class PlatformAdminSellerTaskApprovalsScreen extends StatelessWidget {
  const PlatformAdminSellerTaskApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer<PlatformAdminController>(
        builder: (BuildContext context, PlatformAdminController controller, _) {
          final List<PlatformSellerTaskApprovalModel>? approvals =
              controller.sellerTaskApprovals;
          final PlatformSellerTaskApprovalPage? scope =
              controller.sellerTaskApprovalScope;

          return PlatformWatchedPage(
            controller: controller,
            load: controller.loadSellerTaskApprovals,
            isRead: approvals != null,
            failure: controller.sellerTaskApprovalsFailure,
            chooseOneMarket: controller.sellerTaskApprovalsNeedOneMarket
                ? getTranslated(
                    'platform_admin_seller_tasks_choose_market', context)
                : null,
            above: <Widget>[
              _TheLock(
                isEnforced: scope?.enforced ?? true,
                onDecide: scope != null && controller.canDecideSellerTasks
                    ? () => PlatformSellerTaskSheet.show(context,
                        tasks: scope.tasksInScope)
                    : null,
              ),
              const SizedBox(height: 22),
            ],
            children: <Widget>[
              if (approvals != null && approvals.isEmpty)
                PlatformAdminEmpty(
                    scene: LavkooScene.lock,
                    text: getTranslated(
                        'platform_admin_no_seller_task_decisions', context)!),
              for (final PlatformSellerTaskApprovalModel approval
                  in approvals ?? const <PlatformSellerTaskApprovalModel>[])
                _Decision(approval),
              if (controller.sellerTaskApprovalsHaveMore)
                PlatformMoreWidget(
                    isLoading: controller.isLoadingMoreSellerTaskApprovals,
                    onMore: controller.loadMoreSellerTaskApprovals),
              if (scope != null && scope.notInScope.isNotEmpty) ...<Widget>[
                const SizedBox(height: 16),
                _NotOurs(scope.notInScope),
              ],
            ],
          );
        },
      );
}

/// What the two keys are, and the way to turn the second.
class _TheLock extends StatelessWidget {
  const _TheLock({required this.isEnforced, required this.onDecide});

  final bool isEnforced;
  final VoidCallback? onDecide;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaneWidget(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Center(
                child: PlatformTwoKeys(
                    second: PlatformSecondKey.waiting, width: 172)),
            const SizedBox(height: 8),
            Center(
              child: SizedBox(
                width: 214,
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      for (final String owner in <String>[
                        getTranslated('platform_admin_key_of_the_owner', context)!,
                        getTranslated('platform_admin_key_of_the_platform', context)!,
                      ])
                        Expanded(
                          child: Text(owner,
                              textAlign: TextAlign.center,
                              style: LavkooType.small.copyWith(
                                  height: 1.4, color: palette.accent)),
                        ),
                    ]),
              ),
            ),
            const SizedBox(height: 14),
            Text(getTranslated('platform_admin_seller_tasks_explainer', context)!,
                style: LavkooType.note
                    .copyWith(height: 1.6, color: palette.secondText)),
            if (!isEnforced) ...<Widget>[
              const SizedBox(height: 10),
              PlatformAdminNote(
                  icon: Icons.info_outline_rounded,
                  text: getTranslated(
                      'platform_admin_seller_tasks_not_enforced', context)!),
            ],
            if (onDecide != null) ...<Widget>[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onDecide,
                icon: const Icon(Icons.key_rounded, size: 20),
                label: Text(getTranslated(
                    'platform_admin_decide_seller_task', context)!),
              ),
            ],
          ]),
    );
  }
}

/// A decision: whose task it is, whether the second key is in the lock, and who turned it or took it out.
class _Decision extends StatelessWidget {
  const _Decision(this.approval);

  final PlatformSellerTaskApprovalModel approval;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isApproved = approval.isApproved;
    final String? note = approval.note;

    return LavkooPaneWidget(
      margin: const EdgeInsets.only(bottom: 12),
      child:
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        SizedBox(
          width: 84,
          child: Column(children: <Widget>[
            PlatformTwoKeys(
                second: isApproved
                    ? PlatformSecondKey.turned
                    : PlatformSecondKey.takenOut,
                width: 78),
            const SizedBox(height: 6),
            Text(
              getTranslated(
                  isApproved
                      ? 'platform_admin_seller_task_approved'
                      : 'platform_admin_seller_task_withheld',
                  context)!,
              textAlign: TextAlign.center,
              style: LavkooType.small.copyWith(
                  height: 1.35,
                  color: isApproved ? palette.success : palette.error),
            ),
          ]),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(PlatformServerWords.task(context, approval.task),
                    style: LavkooType.words(16, FontWeight.w800, palette.text)
                        .copyWith(height: 1.4)),
                Text(
                    '${getTranslated('platform_admin_seller_task_shop', context)!}: ${approval.sellerId}',
                    style: LavkooType.words(
                            14, FontWeight.w600, palette.secondText)
                        .copyWith(height: 1.5)),
                if (approval.means.isNotEmpty)
                  Text(
                      PlatformServerWords.taskMeans(
                          context, approval.task, approval.means),
                      style: LavkooType.note
                          .copyWith(height: 1.5, color: palette.secondText)),
                if (note != null && note.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 6),
                  LavkooNameText(lavkooQuotesApart('“$note”'),
                      style: LavkooType.note
                          .copyWith(height: 1.5, color: palette.text)),
                ],
                const SizedBox(height: 5),
                Text(
                    listed(context, <String?>[
                      '${getTranslated('platform_admin_decided_by', context)!} #${approval.decidedBy}',
                      if (approval.decidedAt != null)
                        PlatformAdminTexts.moment(approval.decidedAt!),
                    ]),
                    style: LavkooType.small.copyWith(
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                        color: palette.mutedText)),
              ]),
        ),
      ]),
    );
  }
}

/// The tasks the platform has no key for, and why.
class _NotOurs extends StatelessWidget {
  const _NotOurs(this.notInScope);

  final Map<String, String> notInScope;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(getTranslated('platform_admin_seller_tasks_not_in_scope', context)!,
              style: LavkooType.title.copyWith(color: palette.text)),
          for (final MapEntry<String, String> entry in notInScope.entries)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(PlatformServerWords.task(context, entry.key),
                        style:
                            LavkooType.words(14.5, FontWeight.w700, palette.text)
                                .copyWith(height: 1.4)),
                    Text(
                        PlatformServerWords.taskWhyNot(
                            context, entry.key, entry.value),
                        style: LavkooType.note.copyWith(
                            height: 1.5, color: palette.secondText)),
                  ]),
            ),
        ]);
  }
}
