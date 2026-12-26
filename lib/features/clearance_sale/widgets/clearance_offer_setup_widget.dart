import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/time_picker_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tap_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The terms of the sale: read in a few lines, and open for changes on demand.
class ClearanceOfferSetupWidget extends StatefulWidget {
  const ClearanceOfferSetupWidget({super.key});

  @override
  State<ClearanceOfferSetupWidget> createState() => _ClearanceOfferSetupWidgetState();
}

class _ClearanceOfferSetupWidgetState extends State<ClearanceOfferSetupWidget> {
  bool _isOpen = false;

  void _save(ClearanceSaleController clearanceController) {
    if(clearanceController.startDate == null) {
      showCustomSnackBarWidget(getTranslated('start_date_is_required', context), sanckBarType: SnackBarType.warning, context, isError: false);
    } else if (clearanceController.endDate == null) {
      showCustomSnackBarWidget(getTranslated('end_date_is_required', context), sanckBarType: SnackBarType.warning, context, isError: false);
    } else if (!clearanceController.isEndDateValid(clearanceController.startDate!, clearanceController.endDate!)) {
      showCustomSnackBarWidget(getTranslated('end_date_should_not_before_start_date', context), sanckBarType: SnackBarType.warning, context, isError: false);
    } else if (clearanceController.selectedOfferActiveType == 2 && (clearanceController.offerStartTime == null || clearanceController.offerStartTime == null)) {
      showCustomSnackBarWidget(getTranslated('select_start_and_end_time', context), sanckBarType: SnackBarType.warning, context, isError: false);
    } else if (clearanceController.selectedOfferActiveType == 2 && !clearanceController.isEndTimeValid(clearanceController.offerStartTime!, clearanceController.offerEndTime!)) {
      showCustomSnackBarWidget(getTranslated('end_time_cannot_be', context), sanckBarType: SnackBarType.warning, context, isError: false);
    }  else {
      clearanceController.saveClearanceConfigData();
    }
  }

  String? _day(DateTime? date) => date == null ? null : DateConverter.localDateToIsoStringAMPMOrder(date);

  @override
  Widget build(BuildContext context) {
    return Consumer<ClearanceSaleController>(
      builder: (context, clearanceController, child) {
        final bool isNew = clearanceController.clearanceConfigModel?.id == null;

        return LavkooGroupWidget(
          title: getTranslated('setup_offer_logic', context)!,
          trailing: isNew ? null : TextButton.icon(
            onPressed: () => setState(() => _isOpen = !_isOpen),
            icon: Icon(_isOpen ? Icons.expand_less_rounded : Icons.edit_outlined, size: 18),
            label: Text(getTranslated(_isOpen ? 'close' : 'edit', context)!),
          ),
          child: isNew || _isOpen ? _form(clearanceController) : _terms(clearanceController),
        );
      },
    );
  }

  Widget _terms(ClearanceSaleController clearanceController) {
    final config = clearanceController.clearanceConfigModel!;

    return Column(children: [
      LavkooFactWidget(name: getTranslated('start_date', context)!, value: _day(clearanceController.startDate) ?? '—'),
      LavkooFactWidget(name: getTranslated('end_date', context)!, value: _day(clearanceController.endDate) ?? '—'),
      LavkooFactWidget(
        name: getTranslated('discount', context)!,
        value: config.discountType == 'product_wise'
            ? getTranslated('product_wise_discount', context)
            : '${getTranslated('flat_discount', context)} ${plainNumber(config.discountAmount?.toDouble())}%',
      ),
      LavkooFactWidget(
        name: getTranslated('offer_active_time', context)!,
        value: config.offerActiveTime == 'specific_time'
            ? '${getTranslated('from', context)} ${clearanceController.offerStartTime ?? '—'} ${getTranslated('till', context)} ${clearanceController.offerEndTime ?? '—'}'
            : getTranslated('always_active', context),
      ),
    ]);
  }

  Widget _form(ClearanceSaleController clearanceController) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LavkooTapFieldWidget(
        label: getTranslated('start_date', context)!,
        value: _day(clearanceController.startDate),
        placeholder: getTranslated('select_date', context)!,
        icon: Icons.calendar_today_outlined,
        onTap: () => clearanceController.selectDate("start", context),
      ),
      const SizedBox(height: 12),
      LavkooTapFieldWidget(
        label: getTranslated('end_date', context)!,
        value: _day(clearanceController.endDate),
        placeholder: getTranslated('select_date', context)!,
        icon: Icons.event_available_outlined,
        onTap: () => clearanceController.selectDate("end", context),
      ),

      _name('discount_type'),
      LavkooChoicesWidget<int>(
        padding: EdgeInsets.zero,
        choices: {1: getTranslated('flat_discount', context)!, 2: getTranslated('product_wise_discount', context)!},
        chosen: clearanceController.selectedDiscountType,
        onChosen: clearanceController.setSelectedDiscountType,
      ),
      if (clearanceController.selectedDiscountType == 1)
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: TextField(
            controller: clearanceController.discountController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              LengthLimitingTextInputFormatter(2),
            ],
            decoration: InputDecoration(
              labelText: getTranslated('discount_amount', context)!,
              suffixText: '%',
            ),
          ),
        ),

      _name('offer_active_time'),
      LavkooChoicesWidget<int>(
        padding: EdgeInsets.zero,
        choices: {1: getTranslated('always_active', context)!, 2: getTranslated('specific_time_in_a_day', context)!},
        chosen: clearanceController.selectedOfferActiveType,
        onChosen: clearanceController.setSelectedOfferActiveType,
      ),
      if (clearanceController.selectedOfferActiveType == 2)
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Row(children: [
            Expanded(
              child: TimePickerWidget(
                title: getTranslated('open_time', context)!,
                time: clearanceController.offerStartTime,
                onTimeChanged: (time) => clearanceController.setOfferStartTime = time,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TimePickerWidget(
                title: getTranslated('close_time', context)!,
                time: clearanceController.offerEndTime,
                onTimeChanged: (time) => clearanceController.setServiceEndTime = time,
              ),
            ),
          ]),
        ),

      const SizedBox(height: 20),
      Row(children: [
        Expanded(
          child: OutlinedButton(
            onPressed: clearanceController.resetConfig,
            child: Text('${getTranslated('reset', context)}'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: LavkooBusyButtonWidget(
            text: getTranslated('save', context)!,
            isBusy: clearanceController.isConfigLoading,
            onPressed: () => _save(clearanceController),
          ),
        ),
      ]),
    ]);
  }

  Widget _name(String name) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Text(getTranslated(name, context)!, style: robotoBold.copyWith(fontSize: 14, color: LavkooPalette.of(context).text)),
  );
}
