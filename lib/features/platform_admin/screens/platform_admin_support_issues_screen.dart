import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_operations_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_parts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_act_flow.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_support_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/screens/platform_admin_overview_screen.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_severity_style.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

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
/// who takes it needs.
///
/// A refusal for want of a recent second factor is the one the screen can clear:
/// it offers the same dialog the export offers, and asks again with the code the
/// operator typed. Every other refusal is said as what it is and nothing is
/// retried, because a grant is changed by the platform's operator and never from
/// a phone.
class PlatformAdminSupportIssuesScreen extends StatelessWidget {
  const PlatformAdminSupportIssuesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PlatformAdminController>(
      builder: (BuildContext context, PlatformAdminController controller, _) {
        final PlatformAdminFailure? failure = controller.supportIssuesFailure;
        final List<PlatformSupportIssueModel>? issues =
            controller.supportIssues;

        return ListenableBuilder(
          listenable: _operationsOf(context) ?? controller,
          builder: (BuildContext context, _) {
            final PlatformAdminFailure? refusal = _operationsOf(context)?.refusal;

            return RefreshIndicator(
          onRefresh: () => controller.loadSupportIssues(force: true),
          color: Theme.of(context).cardColor,
          backgroundColor: Theme.of(context).primaryColor,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              PlatformMarketSelector(
                  controller: controller,
                  onChanged: () => controller.loadSupportIssues()),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              if (failure != null && issues != null) ...[
                PlatformAdminFailureBanner(failure: failure),
                const SizedBox(height: Dimensions.paddingSizeSmall),
              ],
              if (refusal != null && issues != null) ...[
                PlatformAdminFailureBanner(failure: refusal),
                const SizedBox(height: Dimensions.paddingSizeSmall),
              ],
              ..._body(context, controller, failure, issues),
            ],
          ),
            );
          },
        );
      },
    );
  }

  List<Widget> _body(
    BuildContext context,
    PlatformAdminController controller,
    PlatformAdminFailure? failure,
    List<PlatformSupportIssueModel>? issues,
  ) {
    if (controller.supportIssuesNeedOneMarket) {
      return [
        PlatformAdminEmpty(text: getTranslated(
                'platform_admin_support_issues_choose_market', context)!),
      ];
    }

    if (issues == null && failure != null) {
      return [
        SizedBox(
          height: 320,
          child: PlatformAdminFailureView(
            failure: failure,
            onRetry: () => controller.loadSupportIssues(force: true),
            onBackToAllMarkets: () {
              controller.selectMarket(PlatformMarketCode.all);
              controller.loadSupportIssues();
            },
          ),
        ),
      ];
    }

    if (issues == null) {
      return const [SizedBox(height: 320, child: PlatformAdminLoader())];
    }

    if (issues.isEmpty) {
      return [
        PlatformAdminEmpty(text: getTranslated('platform_admin_no_support_issues', context)!),
      ];
    }

    return [
      Padding(
        padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
        child: Text(
          '${getTranslated('platform_admin_support_issues_waiting', context)!}: ${controller.supportIssuesTotal}',
          style: robotoMedium.copyWith(fontSize: 13.5),
        ),
      ),
      for (final PlatformSupportIssueModel issue in issues)
        Padding(
          padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
          child: _SupportIssueTile(
            issue: issue,
            busy: controller.assigningIssueId == issue.id,
            onAssign: controller.assigningIssueId == null
                ? () => _assign(context, controller, issue)
                : null,
            onOpenOrClose: _openOrCloseOf(context, controller, issue),
          ),
        ),
      if (controller.supportIssuesHaveMore)
        Center(
          child: controller.isLoadingMoreSupportIssues
              ? const Padding(
                  padding: EdgeInsets.all(Dimensions.paddingSizeDefault),
                  child: SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(strokeWidth: 2)),
                )
              : TextButton(
                  onPressed: controller.loadMoreSupportIssues,
                  child: Text(getTranslated('see_more', context)!),
                ),
        ),
    ];
  }

  static PlatformAdminOperationsController? _operationsOf(BuildContext context) =>
      context.read<PlatformAdminParts?>()?.operations;

  /// Closing an issue or opening it again, where this operator may: the two states the panel's own switch has. An issue
  /// in a state the app has not heard of is left as it is.
  VoidCallback? _openOrCloseOf(
      BuildContext context, PlatformAdminController controller, PlatformSupportIssueModel issue) {
    final PlatformAdminOperationsController? operations = _operationsOf(context);
    if (operations == null ||
        !operations.may(PlatformCapability.supportStatus) ||
        !(_isWaiting(issue) || issue.status == 'close') ||
        operations.isWriting ||
        controller.assigningIssueId != null) {
      return null;
    }

    final bool isOpen = _isWaiting(issue);
    return () => carryOutPlatformAct(
          context,
          part: operations,
          title: getTranslated(isOpen ? 'platform_admin_close_issue' : 'platform_admin_open_issue_again', context)!,
          question:
              '${getTranslated(isOpen ? 'platform_admin_close_issue_question' : 'platform_admin_open_issue_again_question', context)!}\n${getTranslated('platform_admin_support_issue', context)!} #${issue.id}',
          act: () => operations.openOrCloseSupportIssue(issue.id, isOpen: !isOpen),
          done: getTranslated('platform_admin_saved', context)!,
        );
  }

  /// Asks which employee is to take the issue, assigns it, and -- where the
  /// server asked for the second factor again -- offers the same dialog the
  /// export offers and asks once more with what was typed.
  Future<void> _assign(
    BuildContext context,
    PlatformAdminController controller,
    PlatformSupportIssueModel issue,
  ) async {
    final int? assignee = await _askWhichEmployee(context, issue);
    if (assignee == null || !context.mounted) return;

    final PlatformAdminFailure? failure = await controller.assignSupportIssue(
        issueId: issue.id, assigneeId: assignee);

    if (failure?.kind != PlatformAdminFailureKind.stepUpRequired ||
        !context.mounted) {
      return;
    }

    final bool? proved = await showPlatformStepUpDialog(context, controller);
    if (proved != true || !context.mounted) return;

    await controller.assignSupportIssue(
        issueId: issue.id, assigneeId: assignee);
  }

  /// The employee an issue is to be given to, by the id the platform knows them
  /// by, or null where the operator closed the dialog.
  ///
  /// A number and nothing else: the server refuses anything that is not the id of
  /// a row with a 422 naming the field, and the keyboard is asked for digits so
  /// that the refusal is the server's answer to a real mistake rather than to a
  /// stray character.
  Future<int?> _askWhichEmployee(
      BuildContext context, PlatformSupportIssueModel issue) {
    final TextEditingController typed = TextEditingController();

    return showDialog<int>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(getTranslated(
            'platform_admin_assign_support_issue', dialogContext)!),
        content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${getTranslated('platform_admin_support_issue', dialogContext)!} #${issue.id}'
                ' · ${PlatformAdminTexts.marketName(dialogContext, issue.market)}',
                style:
                    robotoRegular.copyWith(fontSize: 13.5),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              TextField(
                controller: typed,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly
                ],
                decoration: InputDecoration(
                  labelText: getTranslated(
                      'platform_admin_assignee_id', dialogContext)!,
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Text(
                getTranslated(
                    'platform_admin_assignee_id_hint', dialogContext)!,
                style: robotoRegular.copyWith(
                    fontSize: 13.5,
                    color: Theme.of(dialogContext).hintColor),
              ),
            ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(getTranslated('cancel', dialogContext)!),
          ),
          TextButton(
            onPressed: () {
              final int? given = int.tryParse(typed.text.trim());
              Navigator.of(dialogContext)
                  .pop(given != null && given > 0 ? given : null);
            },
            child: Text(getTranslated('platform_admin_assign', dialogContext)!),
          ),
        ],
      ),
    ).whenComplete(typed.dispose);
  }
}

/// Whether an issue still waits: one nobody has looked at yet, or one that was opened.
bool _isWaiting(PlatformSupportIssueModel issue) => issue.status == 'open' || issue.status == 'pending';

/// One support issue: what kind it is, how long it has waited, and who has it.
class _SupportIssueTile extends StatelessWidget {
  final PlatformSupportIssueModel issue;
  final bool busy;
  final VoidCallback? onAssign;
  final VoidCallback? onOpenOrClose;

  const _SupportIssueTile(
      {required this.issue, required this.busy, this.onAssign, this.onOpenOrClose});

  @override
  Widget build(BuildContext context) {
    final DateTime? raised = issue.createdAt;
    final int? assignedTo = issue.assignedTo;
    final bool isOpen = _isWaiting(issue);

    return PlatformAdminPanel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(
              issue.subject ?? '#${issue.id}',
              style:
                  robotoMedium.copyWith(fontSize: 15),
            ),
          ),
          PlatformAdminTag(
            label: PlatformAdminTexts.marketName(context, issue.market),
            color: Theme.of(context).hintColor,
          ),
        ]),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Wrap(
            spacing: Dimensions.paddingSizeExtraSmall,
            runSpacing: Dimensions.paddingSizeExtraSmall,
            children: [
              // Status and type are the server's own words and this app reads neither,
              // so neither is coloured as though it had been judged. The priority goes
              // through the alert tile's reader, which colours the three severities it
              // knows and leaves every other word at the quiet default -- the app must
              // not invent an urgency out of a word it has never seen.
              if (issue.status != null)
                PlatformAdminTag(
                    label: PlatformAdminTexts.named(context, 'platform_admin_issue_status_', issue.status!),
                    color: Theme.of(context).primaryColor),
              if (issue.priority != null)
                PlatformAdminTag(
                  label: PlatformAdminTexts.named(context, 'platform_admin_issue_priority_', issue.priority!),
                  color: PlatformSeverityStyle.color(context, issue.priority!),
                ),
              if (issue.type != null)
                PlatformAdminTag(
                    label: PlatformAdminTexts.named(context, 'platform_admin_issue_type_', issue.type!), color: Theme.of(context).hintColor),
            ]),
        if (raised != null) ...[
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Text(
            PlatformAdminTexts.moment(raised),
            style: robotoRegular.copyWith(
                fontSize: 13.5,
                color: Theme.of(context).hintColor),
          ),
        ],
        const SizedBox(height: Dimensions.paddingSizeSmall),
        Row(children: [
          Expanded(
            child: Text(
              assignedTo == null
                  ? getTranslated(
                      'platform_admin_support_issue_unassigned', context)!
                  : '${getTranslated('platform_admin_support_issue_assigned_to', context)!} #$assignedTo',
              style: robotoRegular.copyWith(fontSize: 13.5),
            ),
          ),
          if (busy)
            const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2))
          else
            TextButton(
              style: platformActionStyle(context),
                    onPressed: onAssign,
              child: Text(getTranslated(
                assignedTo == null
                    ? 'platform_admin_assign'
                    : 'platform_admin_reassign',
                context,
              )!),
            ),
        ]),
        if (onOpenOrClose != null)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: onOpenOrClose,
              child: Text(getTranslated(
                  isOpen ? 'platform_admin_close_issue' : 'platform_admin_open_issue_again',
                  context)!),
            ),
          ),
      ]),
    );
  }
}
