import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/services/vat_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';



class VatController extends ChangeNotifier with TellsWhatWasNotRead {
  VatServiceInterface vatServiceInterface;

  VatController({required this.vatServiceInterface});


  VatReportModel?  _vatReportModel;
  VatReportModel? get vatReportModel => _vatReportModel;

  DateTime? _startDate;
  DateTime? get startDate => _startDate;

  DateTime? _endDate;
  DateTime? get endDate => _endDate;


  bool? _isLoading;
  bool? get isLoading => _isLoading;

  bool? _isFilterActive = false;
  bool? get isFilterActive => _isFilterActive;

  final DateFormat _dateFormat = DateFormat('d MMM yy');
  DateFormat get dateFormat => _dateFormat;






  Future<void> getVatReportList(int offset, {String? startDate, String? endDate}) async {
    if(offset <1 || startDate != null) {
      _isLoading = true;
      notifyListeners();
    }

    readsAgain();
    final ApiResponse apiResponse = await vatServiceInterface.getVatReport(10, offset < 1 ? 1 : offset, startDate, endDate);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      final VatReportModel page = VatReportModel.fromJson(apiResponse.response?.data);
      if (offset > 1) page.orderTransactions = <OrderTransactions>[...?_vatReportModel?.orderTransactions, ...?page.orderTransactions];
      _vatReportModel = page;
    } else {
      wasNotRead(apiResponse);
    }

    _isLoading = false;
    notifyListeners();
  }


  void selectDate(String type, BuildContext context) async {
    pickLavkooDay(
      context,
      day: DateTime.now(),
      first: DateTime(1900),
      last: DateTime(2030),
    ).then((date) async {
      if (date == null) return;

      DateTime combinedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
      );

      if (type == 'start'){
        _startDate = combinedDateTime;
      }else{
        _endDate = combinedDateTime;
      }

      notifyListeners();
    });
  }


  void resetReviewData({bool isUpdate = true}) {
    _vatReportModel = null;
    _startDate = null;
    _endDate = null;
    _isFilterActive = false;

    if(isUpdate) {
      notifyListeners();
    }
  }

  void setFilterActive(bool value) {
    _isFilterActive = value;
    notifyListeners();
  }


}