import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';

Future<TimeOfDay?> showCustomTimePicker({DateTime? dateTime}) =>
    pickLavkooHour(Get.context!,
        hour: TimeOfDay.fromDateTime(dateTime ?? DateTime.now()));
