import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_actions_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/action_center/helper/insight_words.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/action_center_widgets.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/models/control_tower_models.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One matter of the tower as a case on the desk: what it is about, what it is worth, the day it was
/// promised for, and at its foot how far the shop has come with it.
class IssueCardWidget extends StatelessWidget {
  const IssueCardWidget({
    super.key,
    required this.issue,
    this.isUpdating = false,
    this.onTap,
    this.onStatus,
  });

  /// Only what a seller may set. That a matter is solved is for the detector to say; offering it here
  /// would make the list a matter of opinion.
  static const Map<String, IconData> _steps = <String, IconData>{
    'acknowledged': Icons.visibility_outlined,
    'in_progress': Icons.build_outlined,
    'waiting': Icons.hourglass_empty_rounded,
    'open': Icons.radio_button_unchecked_rounded,
  };

  final IssueModel issue;
  final bool isUpdating;
  final VoidCallback? onTap;
  final ValueChanged<String>? onStatus;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final InsightWords words = InsightWords(
        type: issue.type, body: issue.body, facts: issue.actionParams);
    final String about = words.about(context);
    final String? state = words.state(context);

    return LavkooPaneWidget(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(getTranslated(issue.title, context) ?? issue.title,
                    style: LavkooType.label.copyWith(
                        fontSize: 15, height: 1.4, color: palette.text)),
              ),
              if (_worth(context) case final String worth)
                LavkooFigureText(worth, size: 18, weight: 450),
            ],
          ),
          if (about.isNotEmpty)
            Text(lavkooApart(about),
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: LavkooType.note
                    .copyWith(height: 1.5, color: palette.secondText)),
          if (state != null)
            Text(state,
                style: LavkooType.note.copyWith(
                    height: 1.5,
                    color: InsightSeverity.color(context, issue.severity))),
          if (_promised(context) case final String promised)
            _line(context, Icons.calendar_today_outlined, promised),
          // A level that rose by itself has to say so.
          if (issue.wasEscalated)
            _line(context, Icons.north_rounded,
                getTranslated('raised_unanswered', context)!),
          if (onStatus != null) _status(context) else const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _status(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          style: TextButton.styleFrom(
              padding: const EdgeInsetsDirectional.only(end: 10)),
          onPressed: isUpdating ? null : () => _ask(context),
          icon: isUpdating
              ? LavkooBusyMarkWidget(
                  size: 18, color: LavkooPalette.of(context).accent)
              : Icon(_steps[issue.status] ?? Icons.check_rounded, size: 19),
          label: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
            Text(getTranslated('issue_status_${issue.status}', context) ??
                issue.status),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 19),
          ]),
        ),
      );

  Widget _line(BuildContext context, IconData icon, String words) {
    final Color ink = LavkooPalette.of(context).mutedText;

    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(spacing: 7, children: <Widget>[
        Icon(icon, size: 16, color: ink),
        Expanded(
            child: Text(words,
                style: LavkooType.small.copyWith(height: 1.4, color: ink))),
      ]),
    );
  }

  /// In the currency the server names, else in the one of the shop.
  String? _worth(BuildContext context) {
    final double? worth = issue.impact;
    if (worth == null || worth <= 0) return null;
    return issue.impactCurrency == null
        ? PriceConverter.convertPrice(context, worth)
        : PriceConverter.amountOfBalance(
            context, worth, <String>[issue.impactCurrency!]);
  }

  /// The day is said only where nothing over it has said how late it is.
  String? _promised(BuildContext context) {
    if (issue.dueAt == null || issue.type == 'ORDER_SLA') return null;
    return getTranslated(
            issue.isOverdue ? 'promised_day_passed' : 'promised_for', context)!
        .replaceFirst('{day}', DayNames.day(context, issue.dueAt));
  }

  void _ask(BuildContext context) => showLavkooSheet<void>(
        context,
        (BuildContext sheet) => LavkooSheetWidget(
          title: getTranslated('where_it_stands', context)!,
          child: LavkooActionsWidget(actions: <LavkooAction>[
            for (final MapEntry<String, IconData> step in _steps.entries)
              LavkooAction(
                icon: step.value,
                name: getTranslated('issue_status_${step.key}', context) ??
                    step.key,
                onTap: () {
                  Navigator.of(sheet).pop();
                  onStatus!(step.key);
                },
              ),
          ]),
        ),
      );
}
