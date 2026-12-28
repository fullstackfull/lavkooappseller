import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_urgency_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/models/control_tower_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// One floor of the tower, on the way that leads from what burns down to what has settled itself. What
/// is pressing stands open, the others open with a touch.
class TowerFloorWidget extends StatefulWidget {
  const TowerFloorWidget(
      {super.key,
      required this.floor,
      required this.cases,
      required this.isLast});

  final TowerSectionModel floor;
  final List<Widget> cases;
  final bool isLast;

  @override
  State<TowerFloorWidget> createState() => _TowerFloorWidgetState();
}

class _TowerFloorWidgetState extends State<TowerFloorWidget> {
  static const int _atFirst = 3;

  late bool _isOpen = _isPressing;
  bool _isWhole = false;

  bool get _isPressing => const <String>{'critical_now', 'needs_action_today'}
      .contains(widget.floor.key);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TowerSectionModel floor = widget.floor;
    final int notShown = floor.count - floor.issues.length;

    return LavkooWaysideWidget(
      mark: _mark(),
      markSize: 40,
      on: widget.isLast ? LavkooRoadOn.ends : LavkooRoadOn.travelled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooPressWidget(
            onTap: () => setState(() => _isOpen = !_isOpen),
            child: Row(spacing: 10, children: <Widget>[
              Expanded(
                child: Text(
                    getTranslated('tower_${floor.key}', context) ?? floor.key,
                    style: LavkooType.title.copyWith(
                        fontSize: 17, height: 1.3, color: palette.text)),
              ),
              // How many things, where that says more than how many matters.
              Text(
                  floor.affected > floor.count
                      ? '${getTranslated('affected', context)}: ${floor.affected}'
                      : '${floor.count}',
                  style: floor.affected > floor.count
                      ? LavkooType.label.copyWith(color: palette.secondText)
                      : LavkooType.figure(22, color: palette.text)),
              AnimatedRotation(
                turns: _isOpen ? .5 : 0,
                duration: LavkooMotion.of(context).duration,
                child: Icon(Icons.keyboard_arrow_down_rounded,
                    size: 22, color: palette.mutedText),
              ),
            ]),
          ),
          LavkooGrowWidget(
            child: _isOpen
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const SizedBox(height: 10),
                      ..._isWhole ? widget.cases : widget.cases.take(_atFirst),
                      if (!_isWhole && widget.cases.length > _atFirst)
                        TextButton(
                          onPressed: () => setState(() => _isWhole = true),
                          child: Text('${floor.count - _atFirst} '
                              '${getTranslated('more_waiting', context)}'),
                        )
                      else if (notShown > 0)
                        Text(
                            '+$notShown ${getTranslated('more_waiting', context)}',
                            style: LavkooType.small
                                .copyWith(color: palette.mutedText)),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _mark() => LavkooUrgencyMark(
        switch (widget.floor.key) {
          'critical_now' => LavkooUrgency.now,
          'needs_action_today' => LavkooUrgency.soon,
          _ => LavkooUrgency.known,
        },
        size: 40,
        icon: switch (widget.floor.key) {
          'critical_now' => Icons.bolt_outlined,
          'needs_action_today' => Icons.calendar_today_outlined,
          'sla_risk' => Icons.shopping_bag_outlined,
          'fulfillment_exceptions' => Icons.local_shipping_outlined,
          'returns_requiring_action' => Icons.assignment_return_outlined,
          'financial_exceptions' => Icons.account_balance_wallet_outlined,
          'inventory_risk' => Icons.inventory_2_outlined,
          'catalog_and_pricing' => Icons.sell_outlined,
          _ => Icons.check_rounded,
        },
      );
}
