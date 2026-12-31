import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ticket_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_support_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_name.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_server_words.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_severity_style.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A support issue as the number that was drawn at the counter: the number and how long it waits on the stub, what it is about
/// beside it, and at its foot the name of whoever took it, or the empty place for it.
class PlatformSupportTicket extends StatelessWidget {
  const PlatformSupportTicket(
      {super.key,
      required this.issue,
      required this.isBusy,
      this.onAssign,
      this.onOpenOrClose,
      this.onRead});

  final PlatformSupportIssueModel issue;
  final bool isBusy;
  final VoidCallback? onAssign;
  final VoidCallback? onOpenOrClose;

  /// Opens what was written about it, for whoever may answer the customer.
  final VoidCallback? onRead;

  static const double _stub = 98;

  /// Whether an issue still waits: one nobody has looked at yet, or one that was opened.
  static bool waits(PlatformSupportIssueModel issue) =>
      issue.status == 'open' || issue.status == 'pending';

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: LavkooTicketWidget(
          stub: _stub,
          isSpent: !waits(issue),
          worth: _number(context),
          child: _about(context),
        ),
      );

  Widget _number(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime? raised = issue.createdAt;

    return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          LavkooFigureText('#${issue.id}', size: 25, weight: 400),
          if (raised != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(DayNames.ago(context, raised),
                textAlign: TextAlign.center,
                style: LavkooType.small
                    .copyWith(height: 1.35, color: palette.accent)),
          ],
        ]);
  }

  Widget _about(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime? raised = issue.createdAt;
    final bool isOpen = waits(issue);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooNameText(
              issue.subject ??
                  '${getTranslated('platform_admin_support_issue', context)!} #${issue.id}',
              style: LavkooType.words(16, FontWeight.w800, palette.text)
                  .copyWith(height: 1.4)),
          const SizedBox(height: 7),
          _Words(issue),
          if (raised != null) ...<Widget>[
            const SizedBox(height: 7),
            Text(PlatformAdminTexts.moment(raised),
                style: LavkooType.small.copyWith(
                    fontWeight: FontWeight.w500, color: palette.mutedText)),
          ],
          const SizedBox(height: 11),
          const LavkooDottedLineWidget(),
          const SizedBox(height: 10),
          _Badge(takenBy: issue.assignedTo, isBusy: isBusy, onAssign: onAssign),
          if (onRead != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, LavkooShape.touch)),
                onPressed: onRead,
                child: Text(getTranslated(
                    'platform_admin_read_conversation', context)!),
              ),
            ),
          if (onOpenOrClose != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, LavkooShape.touch)),
                onPressed: onOpenOrClose,
                child: Text(getTranslated(
                    isOpen
                        ? 'platform_admin_close_issue'
                        : 'platform_admin_open_issue_again',
                    context)!),
              ),
            ),
        ]);
  }
}

/// What the server says of an issue: how it stands, how much it presses, of which kind it is, and in which market.
///
/// Status and type are the server's own words and this app reads neither, so neither is coloured as though it had been judged. The
/// priority goes through the reader of the alerts, which knows three severities and leaves every other word quiet: the app must
/// not invent an urgency out of a word it has never seen.
class _Words extends StatelessWidget {
  const _Words(this.issue);

  final PlatformSupportIssueModel issue;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Wrap(spacing: 7, runSpacing: 6, children: <Widget>[
      if (issue.status != null)
        PlatformAdminTag(
            label: PlatformServerWords.issueStatus(context, issue.status!),
            color: palette.success),
      if (issue.priority != null)
        PlatformAdminTag(
            label: PlatformServerWords.issuePriority(context, issue.priority!),
            color: PlatformSeverityStyle.color(context, issue.priority!)),
      if (issue.type != null)
        PlatformAdminTag(
            label: PlatformServerWords.issueType(context, issue.type!),
            color: palette.secondText),
      PlatformMarketNameWidget(issue.market,
          style: LavkooType.small.copyWith(color: palette.secondText)),
    ]);
  }
}

/// The name badge of whoever has the issue, or the place where one will be pinned.
class _Badge extends StatelessWidget {
  const _Badge(
      {required this.takenBy, required this.isBusy, required this.onAssign});

  final int? takenBy;
  final bool isBusy;
  final VoidCallback? onAssign;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int? takenBy = this.takenBy;

    return Wrap(
        spacing: 10,
        runSpacing: 6,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
            Icon(Icons.badge_outlined,
                size: 21,
                color: takenBy == null ? palette.mutedText : palette.accent),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                  takenBy == null
                      ? getTranslated(
                          'platform_admin_support_issue_unassigned', context)!
                      : '${getTranslated('platform_admin_support_issue_assigned_to', context)!} #$takenBy',
                  style: LavkooType.words(
                          14,
                          takenBy == null ? FontWeight.w500 : FontWeight.w700,
                          takenBy == null ? palette.secondText : palette.text)
                      .copyWith(height: 1.4)),
            ),
          ]),
          if (isBusy)
            const Padding(
                padding: EdgeInsets.all(12), child: LavkooBusyMarkWidget())
          else
            TextButton(
              style: platformActionStyle(context),
              onPressed: onAssign,
              child: Text(getTranslated(
                  takenBy == null
                      ? 'platform_admin_assign'
                      : 'platform_admin_reassign',
                  context)!),
            ),
        ]);
  }
}
