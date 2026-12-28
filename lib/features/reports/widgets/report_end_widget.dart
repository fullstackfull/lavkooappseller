import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_rings_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The end of a list that is read piece by piece: how much of it is here, and that more is on its way.
class ReportEndWidget extends StatelessWidget {
  const ReportEndWidget(
      {super.key,
      required this.shown,
      required this.total,
      required this.isReading});

  final int shown;
  final int total;
  final bool isReading;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        child: Center(
          child: isReading
              ? const LavkooRingsWidget(width: 40)
              : Text('\u2066$shown / $total\u2069',
                  style: LavkooType.figure(14,
                      weight: 500, color: LavkooPalette.of(context).mutedText)),
        ),
      );
}
