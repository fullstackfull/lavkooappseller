import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/home/domain/services/seller_analytics_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/business_analytics_filter_data.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';

/// Home-dashboard analytics: order statistics and the earning-statistics chart.
///
/// This state used to live in [BankInfoController] for historical reasons; it
/// has nothing to do with bank information, so it now has its own controller.
class SellerAnalyticsController extends ChangeNotifier with TellsWhatWasNotRead {
  final SellerAnalyticsServiceInterface sellerAnalyticsServiceInterface;
  SellerAnalyticsController({required this.sellerAnalyticsServiceInterface});

  /// The two things that are read here, each with its own reason when it could not be.
  static const String ordersPart = 'orders';
  static const String earningsPart = 'earnings';

  /// Of two periods asked for one after the other only the last is shown, whichever answer comes first.
  int _ordersAsked = 0;
  int _earningsAsked = 0;

  BusinessAnalyticsFilterDataModel? _businessAnalyticsFilterData;
  BusinessAnalyticsFilterDataModel? get businessAnalyticsFilterData => _businessAnalyticsFilterData;

  /// How many orders stand where now, whatever period is being looked at.
  BusinessAnalyticsFilterDataModel? _standing;
  BusinessAnalyticsFilterDataModel? get standing => _standing;

  int _analyticsIndex = 0;
  int get analyticsIndex => _analyticsIndex;

  int _revenueFilterTypeIndex = 0;
  int get revenueFilterTypeIndex => _revenueFilterTypeIndex;

  List<double?>? _userEarnings;
  List<double?>? get userEarnings => _userEarnings;

  List<double?>? _userCommissions;
  List<double?>? get userCommissions => _userCommissions;

  /// The server does not add two currencies: the key of the words it says so with, and then there are no amounts.
  String? _earningsRefusedBecause;
  String? get earningsRefusedBecause => _earningsRefusedBecause;

  bool _isEarningStatisticsLoading = false;
  bool get isEarningStatisticsLoading => _isEarningStatisticsLoading;

  void setAnalyticsFilterName(String? filterName, {bool notify = true}) {
    getAnalyticsFilterData(filterName);
    if (notify) {
      notifyListeners();
    }
  }

  void setAnalyticsFilterType(int index, {bool notify = true}) {
    _analyticsIndex = index;
    if (notify) {
      _businessAnalyticsFilterData = null;
      notifyListeners();
    }
  }

  Future<void> getAnalyticsFilterData(String? type) async {
    final int asked = ++_ordersAsked;
    readsAgain(ordersPart);
    final ApiResponse answer = await sellerAnalyticsServiceInterface.getOrderStatistics(type);
    final bool isStillAsked = asked == _ordersAsked;
    if (answer.response?.statusCode == 200) {
      final BusinessAnalyticsFilterDataModel counts = BusinessAnalyticsFilterDataModel.fromJson(answer.response!.data);
      if (type == 'overall') _standing = counts;
      if (isStillAsked) _businessAnalyticsFilterData = counts;
    } else if (isStillAsked) {
      wasNotRead(answer, ordersPart);
    }
    notifyListeners();
  }

  /// How many orders wait may have changed: an order was moved on, or the page is pulled.
  Future<void> readStanding() async {
    final ApiResponse answer = await sellerAnalyticsServiceInterface.getOrderStatistics('overall');
    if (answer.response?.statusCode != 200) return;

    _standing = BusinessAnalyticsFilterDataModel.fromJson(answer.response!.data);
    notifyListeners();
  }

  void setRevenueFilterName(String? filterName, {bool notify = true}) {
    String? callingString;
    if (filterName == 'this_year') {
      callingString = 'yearEarn';
    } else if (filterName == 'this_month') {
      callingString = 'MonthEarn';
    } else if (filterName == 'this_week') {
      callingString = 'WeekEarn';
    }
    getDashboardRevenueData(callingString);
    if (notify) {
      notifyListeners();
    }
  }

  void setRevenueFilterType(int index, {bool notify = true}) {
    // What was earned in one period does not stand under the name of another until its own answer comes.
    if (index != _revenueFilterTypeIndex) _forgetEarnings();
    _revenueFilterTypeIndex = index;
    if (notify) {
      notifyListeners();
    }
  }

  Future<void> getDashboardRevenueData(String? filterType) async {
    final int asked = ++_earningsAsked;
    readsAgain(earningsPart);
    _isEarningStatisticsLoading = true;
    ApiResponse apiResponse = await sellerAnalyticsServiceInterface.getEarningStatistics(filterType);
    if (asked != _earningsAsked) return;

    _isEarningStatisticsLoading = false;
    if (apiResponse.response != null && apiResponse.response!.data != null && apiResponse.response!.statusCode == 200) {
      _userEarnings = _parseAmounts(apiResponse.response!.data['seller_earn']);
      _userCommissions = _parseAmounts(apiResponse.response!.data['commission_earn']);
      _earningsRefusedBecause = apiResponse.response!.data['totals_refused_because']?.toString();
    } else {
      _forgetEarnings();
      wasNotRead(apiResponse, earningsPart);
    }
    notifyListeners();
  }

  void clearEarningStatistics() {
    _forgetEarnings();
    _standing = null;
    notifyListeners();
  }

  void _forgetEarnings() {
    _userEarnings = null;
    _userCommissions = null;
    _earningsRefusedBecause = null;
  }

  /// The API mixes ints and numeric strings in one array. What is no amount stays null: it is not a zero.
  static List<double?> _parseAmounts(dynamic amounts) => <double?>[
        for (final dynamic amount in amounts is List ? amounts : const <dynamic>[]) double.tryParse('$amount'),
      ];
}
