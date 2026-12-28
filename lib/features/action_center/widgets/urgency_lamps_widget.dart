import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_urgency_mark.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/action_center_widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// How much waits, and four lamps that say how pressing it is. A touch on a lamp leaves only what hangs
/// under it, a second one lights them all again.
class UrgencyLampsWidget extends StatelessWidget {
  const UrgencyLampsWidget(
      {super.key,
      required this.chosen,
      required this.counts,
      required this.onChosen});

  final String? chosen;
  final Map<String, int> counts;
  final ValueChanged<String?> onChosen;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        litBy: counts['total'],
        margin: EdgeInsets.zero,
        child: Builder(
          builder: (BuildContext context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooStageNameWidget(getTranslated('all_levels', context)!),
              const SizedBox(height: 6),
              LavkooCountWidget('${counts['total'] ?? 0}', size: 60),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final String severity in InsightSeverity.order)
                    Expanded(
                      child: _Lamp(
                        severity: severity,
                        count: counts[severity] ?? 0,
                        isChosen: severity == chosen,
                        isDim: chosen != null && severity != chosen,
                        onTap: () =>
                            onChosen(severity == chosen ? null : severity),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
}

class _Lamp extends StatelessWidget {
  const _Lamp(
      {required this.severity,
      required this.count,
      required this.isChosen,
      required this.isDim,
      required this.onTap});

  static const double _size = 56;

  final String severity;
  final int count;
  final bool isChosen;
  final bool isDim;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name =
        getTranslated('severity_$severity', context) ?? severity;

    return Semantics(
      button: true,
      selected: isChosen,
      label: '$name $count',
      excludeSemantics: true,
      onTap: onTap,
      child: InkResponse(
        radius: 44,
        onTap: () {
          LavkooHaptics.selection();
          onTap();
        },
        child: AnimatedOpacity(
          opacity: isDim ? .45 : 1,
          duration: LavkooMotion.of(context).duration,
          child: Column(children: <Widget>[
            AnimatedContainer(
              duration: LavkooMotion.of(context).duration,
              curve: LavkooMotion.curve,
              width: _size + 10,
              height: _size + 10,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      width: 1.6,
                      color: isChosen ? palette.accent : Colors.transparent)),
              child: DecoratedBox(
                decoration: _light(palette),
                child: Center(
                  child: Text('$count',
                      style: LavkooType.figure(22,
                          weight: 500, color: _ink(palette))),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(name,
                style: LavkooType.words(
                    13,
                    isChosen ? FontWeight.w700 : FontWeight.w500,
                    isChosen ? palette.text : palette.secondText)),
          ]),
        ),
      ),
    );
  }

  LavkooUrgency get _urgency => InsightSeverity.urgency(severity);

  bool get _isLit => count > 0 && _urgency == LavkooUrgency.now;

  Color _ink(LavkooPalette palette) => _isLit
      ? LavkooLight.onSandLamp
      : count == 0
          ? palette.mutedText
          : palette.text;

  BoxDecoration _light(LavkooPalette palette) => BoxDecoration(
        shape: BoxShape.circle,
        gradient: _isLit ? LavkooLight.lampOf(LavkooLight.sandLamp) : null,
        color: _isLit
            ? null
            : palette.accent.withValues(
                alpha: count == 0
                    ? 0
                    : switch (_urgency) {
                        LavkooUrgency.soon => .3,
                        LavkooUrgency.later => .15,
                        _ => .06,
                      }),
        border: _isLit
            ? null
            : Border.all(
                color: count == 0
                    ? palette.border
                    : palette.accent.withValues(alpha: .6)),
      );
}
