import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/show_custom_time_picker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tap_field_widget.dart';

class TimePickerWidget extends StatefulWidget {
  final String title;
  final String? time;
  final Function(String?) onTimeChanged;
  const TimePickerWidget({super.key, required this.title, required this.time, required this.onTimeChanged});

  @override
  State<TimePickerWidget> createState() => _TimePickerWidgetState();
}


class _TimePickerWidgetState extends State<TimePickerWidget> {

  String formatTimeOfDay(TimeOfDay time) {
    final DateTime dateTime = DateTime(0, 1, 1, time.hour, time.minute);

    return DateFormat.jm('en').format(dateTime); // e.g. 4:43 PM
  }

  @override
  Widget build(BuildContext context) {
    return LavkooTapFieldWidget(
      label: widget.title,
      value: widget.time,
      placeholder: getTranslated('pick_time', context)!,
      icon: Icons.schedule_rounded,
      onTap: () async {
        TimeOfDay? time = await showCustomTimePicker();
        if(time != null) {
          widget.onTimeChanged(formatTimeOfDay(time));
        }
      },
    );
  }
}
