import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/features/automation/domain/models/automation_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Whether a rule is at work: it works, rests because the seller switched it off, or was stopped because
/// something went wrong.
enum RuleState {
  working,
  resting,
  stopped;

  static RuleState of(AutomationRuleModel rule) => rule.isSuspended
      ? stopped
      : rule.isActive
          ? working
          : resting;
}

/// What a rule watches and what it does, as two niches with a wire between them and the words of each end
/// under it. The wire shines while the rule works, is dotted while it rests and torn once it was stopped;
/// each time the rule ran, a spark goes from the first niche to the second.
class RuleMachineWidget extends StatefulWidget {
  const RuleMachineWidget({
    super.key,
    required this.trigger,
    required this.action,
    this.state = RuleState.working,
    this.runs = 0,
    this.heart,
    this.triggerNotes = const <String>[],
    this.actionNotes = const <String>[],
  });

  /// Its key, or nothing while it is not chosen. So for the [action].
  final String? trigger;
  final String? action;
  final RuleState state;

  /// What the two ends are set to.
  final List<String> triggerNotes;
  final List<String> actionNotes;

  /// How often the rule ran. The spark answers when it grows.
  final int runs;

  /// The button in the middle of the wire.
  final Widget? heart;

  static const double height = 84;

  @override
  State<RuleMachineWidget> createState() => _RuleMachineWidgetState();
}

class _RuleMachineWidgetState extends State<RuleMachineWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spark = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900), value: 1);

  @override
  void didUpdateWidget(RuleMachineWidget old) {
    super.didUpdateWidget(old);
    if (widget.runs > old.runs && !LavkooMotion.isReducedByDevice(context)) {
      _spark.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _spark.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(children: <Widget>[
      SizedBox(
        height: RuleMachineWidget.height,
        child: Row(children: <Widget>[
          RuleNicheWidget(of: widget.trigger),
          Expanded(
            child: Stack(alignment: Alignment.center, children: <Widget>[
              Positioned.fill(
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: _Wire(
                      state: widget.state,
                      spark: _spark,
                      isRtl: Directionality.of(context) == TextDirection.rtl,
                      isWithHeart: widget.heart != null,
                      lit: palette.accent,
                      resting: palette.mutedText,
                      torn: palette.errorMark,
                    ),
                  ),
                ),
              ),
              if (widget.heart != null) widget.heart!,
            ]),
          ),
          RuleNicheWidget(of: widget.action),
        ]),
      ),
      const SizedBox(height: 10),
      Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 24,
          children: <Widget>[
            Expanded(
                child: _End(
                    words: widget.trigger == null
                        ? null
                        : 'trigger_${widget.trigger}',
                    otherwise: 'rule_watches',
                    notes: widget.triggerNotes)),
            Expanded(
                child: _End(
                    words: widget.action == null
                        ? null
                        : 'action_${widget.action}',
                    otherwise: 'rule_does',
                    notes: widget.actionNotes,
                    isLast: true)),
          ]),
    ]);
  }
}

/// What stands under one end of the wire: what is chosen there, or the question it answers.
class _End extends StatelessWidget {
  const _End(
      {required this.words,
      required this.otherwise,
      required this.notes,
      this.isLast = false});

  final String? words;
  final String otherwise;
  final List<String> notes;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextAlign align = isLast ? TextAlign.end : TextAlign.start;

    return Column(
        crossAxisAlignment:
            isLast ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: <Widget>[
          Text(getTranslated(words ?? otherwise, context)!,
              textAlign: align,
              style: LavkooType.label.copyWith(
                  height: 1.4,
                  color: words == null ? palette.mutedText : palette.text)),
          for (final String note in notes)
            Text(note,
                textAlign: align,
                style: LavkooType.note.copyWith(
                    fontSize: 13, height: 1.5, color: palette.mutedText)),
        ]);
  }
}

/// One end of a rule in its niche: a bottle as full as the stock it watches, or the mark of what is done.
class RuleNicheWidget extends StatelessWidget {
  const RuleNicheWidget({super.key, required this.of, this.isChosen = false});

  /// The key of a trigger or of an action, or nothing while it is not chosen.
  final String? of;
  final bool isChosen;

  static const double _width = 66;

  /// How full the bottle of a trigger is, and how that is to be read.
  static const Map<String, (double, LavkooLevel)> _bottles =
      <String, (double, LavkooLevel)>{
    'out_of_stock': (0, LavkooLevel.gone),
    'low_stock': (.22, LavkooLevel.low),
    'restocked_after_automation_hid_it': (.86, LavkooLevel.plenty),
  };

  static const Map<String, IconData> _marks = <String, IconData>{
    'stale_stock': Icons.hourglass_empty_rounded,
    'hide_listing': Icons.visibility_off_outlined,
    'publish_listing': Icons.visibility_outlined,
    'set_discount': Icons.sell_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final (double level, LavkooLevel state)? stock = _bottles[of];

    return ExcludeSemantics(
      child: LavkooNicheWidget(
        width: _width,
        height: RuleMachineWidget.height,
        foot: 16,
        isChosen: isChosen,
        glow: stock?.$2 == LavkooLevel.gone ? palette.mutedText : null,
        child: Padding(
          padding: EdgeInsets.only(bottom: stock == null ? 24 : 9),
          child: stock == null
              ? Icon(_marks[of] ?? Icons.auto_mode_outlined,
                  size: 28,
                  color: of == null ? palette.mutedText : palette.text)
              : LavkooBottleWidget(
                  bottle: LavkooBottle.square,
                  level: stock.$1,
                  state: stock.$2,
                  height: 58),
        ),
      ),
    );
  }
}

class _Wire extends CustomPainter {
  _Wire({
    required this.state,
    required this.spark,
    required this.isRtl,
    required this.isWithHeart,
    required this.lit,
    required this.resting,
    required this.torn,
  }) : super(repaint: spark);

  final RuleState state;
  final Animation<double> spark;
  final bool isRtl;
  final bool isWithHeart;
  final Color lit;
  final Color resting;
  final Color torn;

  static const double _heart = 30;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final double y = size.height / 2;
    final double middle = size.width / 2;
    final double gap = isWithHeart ? _heart : 0;
    final Paint paint = Paint()
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    switch (state) {
      case RuleState.working:
        paint.color = lit;
        canvas
          ..drawLine(Offset(4, y), Offset(middle - gap, y), paint)
          ..drawLine(Offset(middle + gap, y), Offset(size.width - 9, y), paint);
      case RuleState.resting:
        paint.color = resting;
        for (double x = 6; x < size.width - 8; x += 8) {
          if ((x - middle).abs() < gap) continue;
          canvas.drawLine(Offset(x, y), Offset(x + .1, y), paint);
        }
      case RuleState.stopped:
        paint.color = torn;
        final double end = size.width - 9;
        canvas
          ..drawLine(Offset(4, y), Offset(middle - gap, y), paint)
          ..drawPath(
              Path()
                ..moveTo(middle + gap, y - 7)
                ..quadraticBezierTo(
                    middle + gap + 6, y + 3, middle + gap + 14, y)
                ..lineTo(end, y),
              paint);
    }
    _drawPoint(canvas, Offset(size.width - 6, y), paint.color);
    if (state == RuleState.working && spark.value < 1) {
      final double x = 4 + (size.width - 13) * spark.value;
      canvas
        ..drawCircle(
            Offset(x, y), 11, Paint()..color = lit.withValues(alpha: .25))
        ..drawCircle(Offset(x, y), 5, Paint()..color = lit);
    }
  }

  /// The arrow that points at what is done.
  void _drawPoint(Canvas canvas, Offset tip, Color color) {
    const double wide = 6;
    canvas.drawPath(
        Path()
          ..moveTo(tip.dx + 2, tip.dy)
          ..lineTo(tip.dx + 2 - wide * math.sqrt(3) * .9, tip.dy - wide)
          ..lineTo(tip.dx + 2 - wide * math.sqrt(3) * .9, tip.dy + wide)
          ..close(),
        Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Wire old) =>
      old.state != state ||
      old.isRtl != isRtl ||
      old.isWithHeart != isWithHeart ||
      old.lit != lit;
}
