import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/features/action_center/domain/models/seller_insight_model.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/action_center_widgets.dart';
import 'package:syriacosmeticsmanger/features/action_center/widgets/insight_action_handler.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// One leaf of the block of what has to be done: the same deed for several orders or goods, a line for
/// each. A line leads to what it is about; one that may be put away leaves the leaf.
class WorkToDoWidget extends StatefulWidget {
  const WorkToDoWidget({super.key, required this.lines, required this.onHide});

  /// All of one kind, the most pressing first.
  final List<SellerInsightModel> lines;
  final Future<bool> Function(SellerInsightModel line) onHide;

  @override
  State<WorkToDoWidget> createState() => _WorkToDoWidgetState();
}

class _WorkToDoWidgetState extends State<WorkToDoWidget> {
  static const int _atFirst = 4;

  bool _isOpen = false;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final SellerInsightModel first = widget.lines.first;
    final int more = widget.lines.length - _atFirst;

    return LavkooPaneWidget(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 8, 8),
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(spacing: 12, children: <Widget>[
            SeverityMarkWidget(severity: first.severity, type: first.type),
            Expanded(
              child: Text(getTranslated(first.title, context) ?? first.title,
                  style: LavkooType.title.copyWith(
                      fontSize: 16.5, height: 1.35, color: palette.text)),
            ),
            if (widget.lines.length > 1)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Text('${widget.lines.length}',
                    style: LavkooType.figure(26, color: palette.text)),
              ),
          ]),
          const Padding(
            padding: EdgeInsetsDirectional.only(top: 14, end: 8),
            child: LavkooDottedLineWidget(),
          ),
          LavkooGrowWidget(
            child: Column(children: <Widget>[
              for (final SellerInsightModel line
                  in _isOpen ? widget.lines : widget.lines.take(_atFirst))
                _Line(
                    key: ValueKey<int>(line.id),
                    line: line,
                    onHide: () => widget.onHide(line)),
            ]),
          ),
          if (more > 0)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => _isOpen = !_isOpen),
                icon: Icon(
                    _isOpen
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20),
                label: Text(_isOpen
                    ? getTranslated('show_less', context)!
                    : '$more ${getTranslated('more_waiting', context)}'),
              ),
            ),
        ],
      ),
    );
  }
}

class _Line extends StatefulWidget {
  const _Line({super.key, required this.line, required this.onHide});

  final SellerInsightModel line;
  final Future<bool> Function() onHide;

  @override
  State<_Line> createState() => _LineState();
}

class _LineState extends State<_Line> {
  bool _isLeaving = false;

  Future<void> _hide() async {
    setState(() => _isLeaving = true);
    final bool isGone = await widget.onHide();
    if (!isGone && mounted) setState(() => _isLeaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final Duration takes = LavkooMotion.of(context).duration;

    return AnimatedOpacity(
      opacity: _isLeaving ? 0 : 1,
      duration: takes,
      child: LavkooGrowWidget(
        child: _isLeaving
            ? const SizedBox(width: double.infinity)
            : InsightRowWidget(
                insight: widget.line,
                isNamed: false,
                onTap: () => InsightActionHandler.open(context, widget.line),
                onDismiss: widget.line.dismissible ? _hide : null,
              ),
      ),
    );
  }
}
