import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/automation/domain/models/automation_models.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';

/// The colours a rule's state is allowed to use.
///
/// Suspended is not a warmer shade of paused. A paused rule is one the seller
/// switched off and nothing is wrong; a suspended one was stopped by the
/// marketplace and needs reading. Giving them the same colour family would put
/// the two most different states side by side looking alike.
class RuleStatusStyle {
  static Color color(BuildContext context, String status) {
    switch (status) {
      case 'active':
        return LavkooPalette.of(context).success;
      case 'paused':
        return LavkooPalette.of(context).mutedText;
      case 'suspended':
        return LavkooPalette.of(context).error;
      default:
        return LavkooPalette.of(context).mutedText;
    }
  }
}

/// One rule, with what it has actually done.
class AutomationRuleCardWidget extends StatelessWidget {
  final AutomationRuleModel rule;
  final VoidCallback? onTap;
  final VoidCallback? onPreview;
  final VoidCallback? onRun;
  final ValueChanged<String>? onStatus;
  final bool isBusy;

  const AutomationRuleCardWidget({
    super.key,
    required this.rule,
    this.onTap,
    this.onPreview,
    this.onRun,
    this.onStatus,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text(rule.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(fontSize: 16, height: 1.4, color: palette.text)),
          ),
          const SizedBox(width: 10),
          LavkooPillWidget(
            text: getTranslated('rule_status_${rule.status}', context) ?? rule.status,
            color: RuleStatusStyle.color(context, rule.status),
          ),
        ]),
        const SizedBox(height: 10),
        _part(palette, 'when', getTranslated('trigger_${rule.trigger}', context) ?? rule.trigger, context),
        _part(palette, 'then', getTranslated('action_${rule.action}', context) ?? rule.action, context),
        _part(palette, 'scope',
            getTranslated(rule.isNarrowed ? 'limited_to_part_of_the_catalogue' : 'whole_catalogue', context) ?? '', context),

        if (rule.isSuspended && rule.suspensionReason != null)
          LavkooNoticeWidget(
            icon: Icons.report_gmailerrorred_outlined,
            color: palette.error,
            margin: const EdgeInsets.only(top: 10),
            child: Text(getTranslated(rule.suspensionReason!, context) ?? rule.suspensionReason!),
          ),
        if (rule.isStoppedByMarketplace)
          LavkooNoticeWidget(
            icon: Icons.info_outline_rounded,
            margin: const EdgeInsets.only(top: 10),
            child: Text(getTranslated('only_the_marketplace_can_start_this_rule_again', context) ?? ''),
          ),
        if (rule.hasNeverActed)
          LavkooNoticeWidget(
            icon: Icons.info_outline_rounded,
            margin: const EdgeInsets.only(top: 10),
            child: Text(getTranslated('rule_has_never_changed_anything', context) ?? ''),
          ),

        const SizedBox(height: 12),
        Wrap(spacing: 18, runSpacing: 4, children: [
          _stat(palette, getTranslated('times_run', context) ?? '', '${rule.runCount}'),
          _stat(palette, getTranslated('changes_made', context) ?? '', '${rule.appliedCount}'),
          if (rule.lastRunAt != null)
            _stat(palette, getTranslated('last_run', context) ?? '',
                DateConverter.isoStringToLocalDateOnly(rule.lastRunAt!)),
        ]),

        const Divider(height: 25),
        Wrap(alignment: WrapAlignment.spaceBetween, children: [
          if (onPreview != null)
            TextButton.icon(
              style: _small,
              onPressed: isBusy ? null : onPreview,
              icon: const Icon(Icons.visibility_outlined, size: 18),
              label: Text(getTranslated('preview', context) ?? ''),
            ),
          if (onRun != null && !rule.isSuspended)
            TextButton.icon(
              style: _small,
              onPressed: isBusy ? null : onRun,
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: Text(getTranslated('run_now', context) ?? ''),
            ),
          if (onStatus != null && !rule.isStoppedByMarketplace)
            TextButton.icon(
              style: _small,
              onPressed: isBusy ? null : () => onStatus!(rule.isActive ? 'paused' : 'active'),
              icon: Icon(rule.isActive ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 18),
              label: Text(rule.isActive
                  ? (getTranslated('pause', context) ?? '')
                  : (getTranslated(rule.isSuspended ? 'restart_rule' : 'resume', context) ?? '')),
            ),
        ]),
      ]),
    );
  }

  static final ButtonStyle _small = TextButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    textStyle: robotoBold.copyWith(fontSize: 13),
  );

  Widget _part(LavkooPalette palette, String name, String words, BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text.rich(
      TextSpan(children: [
        TextSpan(text: '${getTranslated(name, context) ?? ''}: ', style: TextStyle(color: palette.mutedText)),
        TextSpan(text: words),
      ]),
      style: robotoRegular.copyWith(fontSize: 14, height: 1.5, color: palette.text),
    ),
  );

  Widget _stat(LavkooPalette palette, String label, String value) => Text(
    '$label: $value',
    style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText),
  );
}

/// What a rule would do right now, listed row by row.
///
/// Shows the rows it would decline as well as the ones it would change. A
/// preview that only listed the changes would let a seller think a rule covers
/// forty products when it can only act on six of them.
class AutomationPreviewWidget extends StatelessWidget {
  final AutomationPreviewModel preview;

  const AutomationPreviewWidget({super.key, required this.preview});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    if (preview.matched == 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(getTranslated('nothing_matches_this_rule_right_now', context) ?? '',
            style: robotoRegular.copyWith(fontSize: 14, color: palette.mutedText)),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (preview.capped)
        LavkooNoticeWidget(
          icon: Icons.block_rounded,
          color: palette.error,
          margin: const EdgeInsets.only(bottom: 14),
          child: Text(getTranslated('this_would_stop_instead_of_running', context) ?? ''),
        ),
      Text('${getTranslated('would_match', context) ?? ''}: ${preview.matched}',
          style: robotoBold.copyWith(fontSize: 16, color: palette.text)),
      const SizedBox(height: 8),
      for (final subject in preview.subjects)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(
              subject.willApply ? Icons.check_circle_outline_rounded : Icons.remove_circle_outline_rounded,
              size: 20,
              color: subject.willApply ? palette.success : palette.mutedText,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(subject.label ?? '#${subject.subjectId}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(fontSize: 14, color: palette.text)),
                if (subject.reason != null)
                  Text(getTranslated(subject.reason!, context) ?? subject.reason!,
                      style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
              ]),
            ),
          ]),
        ),
    ]);
  }
}

/// One thing a rule did, with the value it replaced and a way to put it back.
class AutomationActivityTileWidget extends StatelessWidget {
  final AutomationActivityModel activity;
  final VoidCallback? onRevert;
  final bool isBusy;

  const AutomationActivityTileWidget({
    super.key,
    required this.activity,
    this.onRevert,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool applied = activity.status == 'applied';
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.mutedText);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(applied ? Icons.check_circle_outline_rounded : Icons.remove_circle_outline_rounded,
            size: 22, color: applied ? palette.success : palette.mutedText),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(activity.subjectLabel ?? '#${activity.subjectId}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: 14.5, color: palette.text)),
            Text(getTranslated('action_${activity.action}', context) ?? activity.action, style: quiet),

            if (!applied && activity.reason != null)
              Text(getTranslated(activity.reason!, context) ?? activity.reason!,
                  style: quiet.copyWith(color: palette.warning)),

            // The value before and after is the whole point of the trail: a seller
            // who disagrees with an automated change has to be able to see exactly
            // what it was.
            if (applied && activity.before.isNotEmpty)
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: _describe(context, activity.before)),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(Icons.arrow_forward_rounded, size: 15, color: palette.mutedText),
                    ),
                  ),
                  TextSpan(text: _describe(context, activity.after)),
                ]),
                style: quiet.copyWith(color: palette.text),
              ),

            if (activity.createdAt != null)
              Text(DateConverter.isoStringToLocalDateOnly(activity.createdAt!), style: quiet),
          ]),
        ),
        const SizedBox(width: 8),
        if (activity.revertedAt != null)
          LavkooPillWidget(text: getTranslated('undone', context) ?? '', color: palette.mutedText)
        else if (activity.revertible && onRevert != null)
          TextButton.icon(
            onPressed: isBusy ? null : onRevert,
            icon: const Icon(Icons.undo_rounded, size: 18),
            label: Text(getTranslated('undo', context) ?? ''),
          ),
      ]),
    );
  }

  /// What the rule changed, in the words of the shop: whether the product is shown, or the discount it carries.
  String _describe(BuildContext context, Map<String, dynamic> values) {
    if (values.isEmpty) return '—';

    if (values.containsKey('discount')) {
      final double discount = double.tryParse('${values['discount']}') ?? 0;
      if (discount == 0) return getTranslated('without_a_discount', context) ?? '';

      return values['discount_type'] == 'percent'
          ? '${discount == discount.roundToDouble() ? discount.toInt() : discount} %'
          : PriceConverter.convertPrice(context, discount);
    }

    if (values.containsKey('status')) {
      return getTranslated('${values['status']}' == '1' ? 'shown_in_the_shop' : 'hidden_from_the_shop', context) ?? '';
    }

    return values.values.join(', ');
  }
}
