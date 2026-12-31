import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_operations_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_parts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_support_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_assignee_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_conversation_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_support_ticket.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_watched_page.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// ONE market's support issues, and the assignment of one of them to a named
/// employee (GCC-20 level 2, L2-1).
///
/// The first screen of this shell that CHANGES anything but the session itself.
/// What it may change is bounded by the server and not by this screen: the
/// capability, the daily-operations level and a second factor proved minutes
/// ago are all asked for there, and the market of an issue is the issue's own,
/// so this screen never sends one with an assignment and has nothing to get
/// wrong about which market it is acting in.
///
/// **There is no customer in what it shows and nothing a customer wrote.** The
/// server does not send either, so there is nothing here to hide: an operator
/// reads the kind of issue and how long it has waited, which is what choosing
/// who takes it needs. The words of one issue are a page of their own, behind a
/// key of their own ([PlatformCapability.customerAnswers]).
///
/// A refusal for want of a recent second factor is the one the screen can clear:
/// it offers the same dialog the export offers, and asks again with the code the
/// operator typed. Every other refusal is said as what it is and nothing is
/// retried, because a grant is changed by the platform's operator and never from
/// a phone.
class PlatformAdminSupportIssuesScreen extends StatelessWidget {
  const PlatformAdminSupportIssuesScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer<PlatformAdminController>(
        builder: (BuildContext context, PlatformAdminController controller, _) {
          final PlatformAdminOperationsController? operations =
              _operationsOf(context);

          return ListenableBuilder(
            listenable: operations ?? controller,
            builder: (BuildContext context, _) =>
                _page(context, controller, operations),
          );
        },
      );

  Widget _page(BuildContext context, PlatformAdminController controller,
      PlatformAdminOperationsController? operations) {
    final List<PlatformSupportIssueModel>? issues = controller.supportIssues;

    return PlatformWatchedPage(
      controller: controller,
      load: controller.loadSupportIssues,
      isRead: issues != null,
      failure: controller.supportIssuesFailure,
      refusals: <PlatformAdminFailure>[
        if (issues != null && operations?.refusal != null) operations!.refusal!,
      ],
      chooseOneMarket: controller.supportIssuesNeedOneMarket
          ? getTranslated('platform_admin_support_issues_choose_market', context)
          : null,
      children: <Widget>[
        if (issues != null && issues.isEmpty)
          PlatformAdminEmpty(
              scene: LavkooScene.chat,
              text: getTranslated('platform_admin_no_support_issues', context)!)
        else if (issues != null) ...<Widget>[
          _Counter(waiting: controller.supportIssuesTotal),
          const SizedBox(height: 16),
          for (final PlatformSupportIssueModel issue in issues)
            PlatformSupportTicket(
              issue: issue,
              isBusy: controller.assigningIssueId == issue.id,
              onAssign: controller.assigningIssueId == null
                  ? () => _assign(context, controller, issue)
                  : null,
              onOpenOrClose: _openOrCloseOf(context, controller, issue),
              onRead:
                  operations?.may(PlatformCapability.customerAnswers) ?? false
                      ? () => showPlatformConversation(context,
                          part: operations!, issue: issue)
                      : null,
            ),
        ],
        if (controller.supportIssuesHaveMore)
          PlatformMoreWidget(
              isLoading: controller.isLoadingMoreSupportIssues,
              onMore: controller.loadMoreSupportIssues,
              words: getTranslated('see_more', context)),
      ],
    );
  }

  static PlatformAdminOperationsController? _operationsOf(
          BuildContext context) =>
      context.read<PlatformAdminParts?>()?.operations;

  /// Closing an issue or opening it again, where this operator may: the two states the panel's own switch has. An issue
  /// in a state the app has not heard of is left as it is.
  VoidCallback? _openOrCloseOf(BuildContext context,
      PlatformAdminController controller, PlatformSupportIssueModel issue) {
    final PlatformAdminOperationsController? operations =
        _operationsOf(context);
    if (operations == null ||
        !operations.may(PlatformCapability.supportStatus) ||
        !(PlatformSupportTicket.waits(issue) || issue.status == 'close') ||
        operations.isWriting ||
        controller.assigningIssueId != null) {
      return null;
    }

    final bool isOpen = PlatformSupportTicket.waits(issue);
    return () => carryOutPlatformAct(
          context,
          part: operations,
          title: getTranslated(
              isOpen
                  ? 'platform_admin_close_issue'
                  : 'platform_admin_open_issue_again',
              context)!,
          question:
              '${getTranslated(isOpen ? 'platform_admin_close_issue_question' : 'platform_admin_open_issue_again_question', context)!}\n${getTranslated('platform_admin_support_issue', context)!} #${issue.id}',
          act: () =>
              operations.openOrCloseSupportIssue(issue.id, isOpen: !isOpen),
          done: getTranslated('platform_admin_saved', context)!,
        );
  }

  /// Asks which employee is to take the issue and gives it to him. Where the server asks for the second factor again, the same
  /// lock stands before it as before an export.
  Future<void> _assign(
    BuildContext context,
    PlatformAdminController controller,
    PlatformSupportIssueModel issue,
  ) =>
      showLavkooSheet<void>(
        context,
        (_) => PlatformAssigneeSheet(
          issue: issue,
          onChosen: (int assignee) => withAFreshProof(
              context,
              controller,
              () => controller.assignSupportIssue(
                  issueId: issue.id, assigneeId: assignee),
              title:
                  getTranslated('platform_admin_assign_support_issue', context)),
        ),
      );
}

/// The board over the counter: how many numbers were drawn.
class _Counter extends StatelessWidget {
  const _Counter({required this.waiting});

  final int waiting;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        margin: EdgeInsets.zero,
        child: Builder(builder: (BuildContext context) {
          final LavkooPalette palette = LavkooPalette.of(context);

          return Row(children: <Widget>[
            const LavkooSceneWidget(LavkooScene.chat, size: 74),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    LavkooFigureText(waiting.grouped, size: 44, weight: 200),
                    Text(
                        getTranslated(
                            'platform_admin_support_issues_waiting', context)!,
                        style: LavkooType.label
                            .copyWith(height: 1.4, color: palette.secondText)),
                  ]),
            ),
          ]);
        }),
      );
}
