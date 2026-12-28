import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The periods a report can cover. The one that was tapped is lit at once, before its answer has come.
class ReportPeriodPickerWidget extends StatelessWidget {
  final ReportPeriodModel period;
  final String selected;
  final ValueChanged<String> onChanged;
  final VoidCallback? onPickRange;

  const ReportPeriodPickerWidget({
    super.key,
    required this.period,
    required this.selected,
    required this.onChanged,
    this.onPickRange,
  });

  static const List<String> _known = <String>[
    'today',
    'this_week',
    'this_month',
    'this_year',
    'custom_date'
  ];

  /// The days the server counted, in the words of the reader.
  static String? daysOf(BuildContext context, ReportPeriodModel period) {
    final DateTime? from = DateTime.tryParse(period.from ?? '');
    final DateTime? to = DateTime.tryParse(period.to ?? '');
    if (from == null || to == null) return null;

    return from == to
        ? DayNames.day(context, period.from)
        : DayNames.range(context, from, to);
  }

  @override
  Widget build(BuildContext context) {
    return LavkooChoicesWidget<String>(
      choices: <String, String>{
        for (final String type
            in period.dateTypes.isNotEmpty ? period.dateTypes : _known)
          type: getTranslated('period_$type', context) ?? type,
      },
      chosen: selected,
      onChosen: (String type) => type == 'custom_date' && onPickRange != null
          ? onPickRange!()
          : onChanged(type),
    );
  }
}
