import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/day_hours_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/show_custom_time_picker.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// An hour of the day, written as large as a clock on the wall; pressed, it is set anew.
class TimePickerWidget extends StatelessWidget {
  const TimePickerWidget(
      {super.key,
      required this.title,
      required this.time,
      required this.onTimeChanged});

  final String title;

  /// As the server writes it, such as "9:00 AM".
  final String? time;
  final ValueChanged<String?> onTimeChanged;

  Future<void> _set() async {
    final TimeOfDay? chosen =
        await showCustomTimePicker(dateTime: DayHoursWidget.read(time));
    if (chosen == null) return;
    onTimeChanged(DateFormat.jm('en')
        .format(DateTime(0, 1, 1, chosen.hour, chosen.minute)));
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime? hour = DayHoursWidget.read(time);

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: LavkooPressWidget(
          onTap: _set,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: LavkooShape.paper(context, corner: LavkooShape.inner),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title,
                      style: LavkooType.note.copyWith(color: palette.mutedText)),
                  const SizedBox(height: 2),
                  if (hour == null)
                    Text(getTranslated('pick_time', context)!,
                        style: LavkooType.words(
                                17, FontWeight.w700, palette.accent)
                            .copyWith(height: 1.65))
                  else
                    LavkooFigureText(DayNames.hour(context, hour),
                        size: 24, weight: 300, color: palette.text),
                ]),
          ),
        ),
      ),
    );
  }
}
