import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_leaves_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_off_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/day_hours_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/time_picker_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What has to be right before the terms of the sale are kept.
enum _Part { start, end, discount, hours }

/// The terms of the sale: what comes off, from when until when, and at which hours of the day.
class ClearanceTermsScreen extends StatefulWidget {
  const ClearanceTermsScreen({super.key});

  @override
  State<ClearanceTermsScreen> createState() => _ClearanceTermsScreenState();
}

class _ClearanceTermsScreenState extends State<ClearanceTermsScreen> {
  Map<_Part, String> _faults = const <_Part, String>{};

  Map<_Part, String> _look(ClearanceSaleController sale) {
    final DateTime? start = sale.startDate;
    final DateTime? end = sale.endDate;
    final bool hasHours = sale.selectedOfferActiveType == 2;
    final String? opens = sale.offerStartTime;
    final String? closes = sale.offerEndTime;

    return <_Part, String>{
      if (start == null) _Part.start: 'start_date_is_required',
      if (end == null)
        _Part.end: 'end_date_is_required'
      else if (start != null && !sale.isEndDateValid(start, end))
        _Part.end: 'end_date_should_not_before_start_date',
      if (sale.selectedDiscountType == 1 &&
          sale.discountController.text.trim().isEmpty)
        _Part.discount: 'discount_amount_is',
      if (hasHours && (opens == null || closes == null))
        _Part.hours: 'select_start_and_end_time'
      else if (hasHours && !sale.isEndTimeValid(opens!, closes!))
        _Part.hours: 'end_time_cannot_be',
    };
  }

  Future<void> _save(ClearanceSaleController sale) async {
    setState(() => _faults = _look(sale));
    if (_faults.isNotEmpty) return;
    final bool isKept = await sale.saveClearanceConfigData();
    if (isKept && mounted) Navigator.pop(context);
  }

  String? _faultOf(_Part part) =>
      _faults[part] == null ? null : getTranslated(_faults[part], context);

  /// What [change] makes right is no longer called wrong.
  void _change(ClearanceSaleController sale, VoidCallback change) {
    change();
    if (_faults.isNotEmpty) setState(() => _faults = _look(sale));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ClearanceSaleController>(
      builder: (BuildContext context, ClearanceSaleController sale, _) =>
          Scaffold(
        appBar: CustomAppBarWidget(
            title: getTranslated('setup_offer_logic', context)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: <Widget>[
            _discount(sale),
            const SizedBox(height: 32),
            LavkooLeavesWidget(
              from: sale.startDate,
              to: sale.endDate,
              isWithHour: true,
              fromFault: _faultOf(_Part.start),
              toFault: _faultOf(_Part.end),
              onFrom: () => sale.selectDate('start', context),
              onTo: () => sale.selectDate('end', context),
            ),
            const SizedBox(height: 32),
            _hours(sale),
          ],
        ),
        bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
          if (sale.clearanceConfigModel?.id != null)
            OutlinedButton(
              onPressed: () {
                sale.resetConfig();
                setState(() => _faults = const <_Part, String>{});
              },
              child: Text(getTranslated('reset', context)!),
            ),
          LavkooBusyButtonWidget(
            text: getTranslated('save', context)!,
            isBusy: sale.isConfigLoading,
            onPressed: () => _save(sale),
          ),
        ]),
      ),
    );
  }

  Widget _discount(ClearanceSaleController sale) => LavkooFieldWidget(
        name: getTranslated('discount', context)!,
        margin: EdgeInsets.zero,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooSegmentsWidget<int>(
                segments: <int, String>{
                  1: getTranslated('flat_discount', context)!,
                  2: getTranslated('product_wise_discount', context)!,
                },
                chosen: sale.selectedDiscountType,
                onChosen: (int type) =>
                    _change(sale, () => sale.setSelectedDiscountType(type)),
              ),
              if (sale.selectedDiscountType == 1)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: LavkooOffFieldWidget(
                    controller: sale.discountController,
                    currencyMark: '%',
                    digits: 2,
                    fault: _faultOf(_Part.discount),
                    onChanged: (_) => _change(sale, () {}),
                  ),
                ),
            ]),
      );

  Widget _hours(ClearanceSaleController sale) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool hasHours = sale.selectedOfferActiveType == 2;

    return LavkooFieldWidget(
      name: getTranslated('offer_active_time', context)!,
      margin: EdgeInsets.zero,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooSegmentsWidget<int>(
              segments: <int, String>{
                1: getTranslated('always_active', context)!,
                2: getTranslated('specific_time_in_a_day', context)!,
              },
              chosen: sale.selectedOfferActiveType,
              onChosen: (int type) =>
                  _change(sale, () => sale.setSelectedOfferActiveType(type)),
            ),
            const SizedBox(height: 20),
            DayHoursWidget(
                from: hasHours ? sale.offerStartTime : null,
                to: hasHours ? sale.offerEndTime : null),
            if (hasHours)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Row(children: <Widget>[
                  Expanded(
                    child: TimePickerWidget(
                      title: getTranslated('open_time', context)!,
                      time: sale.offerStartTime,
                      onTimeChanged: (String? time) =>
                          _change(sale, () => sale.setOfferStartTime = time),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TimePickerWidget(
                      title: getTranslated('close_time', context)!,
                      time: sale.offerEndTime,
                      onTimeChanged: (String? time) =>
                          _change(sale, () => sale.setServiceEndTime = time),
                    ),
                  ),
                ]),
              ),
            if (_faultOf(_Part.hours) != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_faultOf(_Part.hours)!,
                    style: LavkooType.note.copyWith(color: palette.error)),
              ),
          ]),
    );
  }
}
