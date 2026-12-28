import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/models/bulk_job_models.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/bottles_of_a_job_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/widgets/words_of_a_job.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One change on the spike of receipts: what was changed and when, and its products as bottles.
class SlipOfAJobWidget extends StatelessWidget {
  const SlipOfAJobWidget({super.key, required this.job, required this.onTap});

  final BulkJobModel job;
  final VoidCallback onTap;

  /// From the edge of the list to the spike, and from the edge of a slip to what is written on it.
  static const double _spike = 22;
  static const double _writing = 46;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String when = DayNames.dayAndHour(context, job.createdAt);

    return Stack(children: <Widget>[
      const PositionedDirectional(
          start: _spike - .75, top: 0, bottom: 0, child: _Spike()),
      LavkooPaperWidget(
        corner: 10,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsetsDirectional.fromSTEB(_writing, 16, 16, 16),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(WordsOfAJob.kindOf(context, job),
                            style: LavkooType.words(
                                16, FontWeight.w700, palette.text)),
                        if (when.isNotEmpty)
                          Text(when,
                              style: LavkooType.note
                                  .copyWith(color: palette.mutedText)),
                      ],
                    ),
                  ),
                  if (job.status != 'completed') ...<Widget>[
                    const SizedBox(width: 10),
                    LavkooPillWidget(
                        text: WordsOfAJob.stateOf(context, job),
                        color: WordsOfAJob.colorOf(context, job)),
                  ],
                ]),
            const SizedBox(height: 14),
            BottlesOfAJobWidget(job: job),
            const SizedBox(height: 10),
            Text(WordsOfAJob.countOf(context, job),
                style: LavkooType.small.copyWith(color: palette.secondText)),
          ],
        ),
      ),
      const PositionedDirectional(
          start: _spike - _Hole.size / 2, top: 18, child: _Hole()),
    ]);
  }
}

class _Spike extends StatelessWidget {
  const _Spike();

  @override
  Widget build(BuildContext context) => SizedBox(
      width: 1.5, child: ColoredBox(color: LavkooPalette.of(context).accent));
}

/// Where the spike goes through the paper: one sees the ground behind it and a piece of the spike.
class _Hole extends StatelessWidget {
  const _Hole();

  static const double size = 15;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: LavkooPalette.of(context).background,
              border: Border.all(color: LavkooPalette.of(context).border)),
          child: const SizedBox(height: size, child: _Spike()),
        ),
      );
}

/// The point of the spike over the newest slip.
class PointOfTheSpikeWidget extends StatelessWidget {
  const PointOfTheSpikeWidget({super.key});

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.topStart,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
              start: SlipOfAJobWidget._spike - 2.25),
          child: CustomPaint(
              size: const Size(4.5, 22),
              painter: _Point(LavkooPalette.of(context).accent)),
        ),
      );
}

class _Point extends CustomPainter {
  const _Point(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double middle = size.width / 2;
    canvas.drawPath(
        Path()
          ..moveTo(middle, 0)
          ..lineTo(middle + .75, 9)
          ..lineTo(middle + .75, size.height)
          ..lineTo(middle - .75, size.height)
          ..lineTo(middle - .75, 9)
          ..close(),
        Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Point old) => old.color != color;
}

/// The foot the spike stands on, under the last slip.
class FootOfTheSpikeWidget extends StatelessWidget {
  const FootOfTheSpikeWidget({super.key});

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.topStart,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: SizedBox(
            width: 28,
            child: Column(children: <Widget>[
              const SizedBox(height: 14, child: _Spike()),
              DecoratedBox(
                decoration: BoxDecoration(
                    color: LavkooPalette.of(context).accent,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8), bottom: Radius.circular(2))),
                child: const SizedBox(width: 28, height: 6),
              ),
            ]),
          ),
        ),
      );
}
