import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_list_filter_model.dart';

class ValidationHelper {


  /// Whether [filter] leaves any order out: every order of all time is no filter.
  static bool canOrderFilter(OrderListFilterModel filter) {
    if (filter.filterDateType != null && filter.filterDateType != 'all_time') {
      return true;
    }

    if (filter.onlyPosOrder == 1 || filter.onlyWebsiteOrders == 1) {
      return true;
    }

    if (filter.hasReturnAmount == 1 || filter.hasDueAmount == 1) {
      return true;
    }

    if (filter.orderStatus.isNotEmpty) {
      return true;
    }

    if (filter.paymentStatusPaid == 1 || filter.paymentStatusUnpaid == 1) {
      return true;
    }

    if (filter.selectedCustomerId != null && filter.selectedCustomerId != 'all') {
      return true;
    }

    return false;
  }




}