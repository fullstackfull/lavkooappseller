import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class RestockCalenderWidget extends StatefulWidget {
  const RestockCalenderWidget({super.key});


  @override
  State<RestockCalenderWidget> createState() => RestockCalenderWidgetState();
}

class RestockCalenderWidgetState extends State<RestockCalenderWidget> {

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle text = robotoRegular.copyWith(fontSize: 14, color: palette.text);

    return Consumer<RestockController>(builder: (context, restockController, _) {
      final String? from = restockController.startDate;
      final String? to = restockController.endDate;

      return Dialog(
        backgroundColor: palette.surface,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 400,
          child: SfDateRangePicker(
            backgroundColor: palette.surface,
            headerStyle: DateRangePickerHeaderStyle(
              backgroundColor: palette.surface,
              textStyle: robotoBold.copyWith(fontSize: 16, color: palette.text),
            ),
            monthViewSettings: DateRangePickerMonthViewSettings(
              dayFormat: 'EEEEE',
              viewHeaderStyle: DateRangePickerViewHeaderStyle(
                textStyle: robotoMedium.copyWith(fontSize: 13, color: palette.mutedText),
              ),
            ),
            monthCellStyle: DateRangePickerMonthCellStyle(
              textStyle: text,
              todayTextStyle: text.copyWith(fontWeight: FontWeight.w700),
            ),
            confirmText: getTranslated('ok', context)!,
            cancelText: getTranslated('cancel', context)!,
            showActionButtons: true,
            onCancel: () => Navigator.pop(context),
            onSubmit: (Object? value) {
              if (value is! PickerDateRange || value.startDate == null) {
                showCustomSnackBarWidget(getTranslated('select_date', context), context);
                return;
              }
              restockController.selectDate(
                context,
                DateFormat('yyyy-MM-dd').format(value.startDate!),
                DateFormat('yyyy-MM-dd').format(value.endDate ?? value.startDate!),
              );
              Navigator.pop(context);
            },
            view: DateRangePickerView.month,
            selectionMode: DateRangePickerSelectionMode.range,
            todayHighlightColor: palette.primary,
            startRangeSelectionColor: palette.primary,
            endRangeSelectionColor: palette.primary,
            rangeSelectionColor: palette.primary.withValues(alpha: .15),
            selectionTextStyle: robotoMedium.copyWith(fontSize: 14, color: palette.onPrimary),
            rangeTextStyle: text,
            initialSelectedRange: from == null
                ? null
                : PickerDateRange(DateTime.parse(from), DateTime.parse(to ?? from)),
          ),
        ),
      );
    });
  }
}
