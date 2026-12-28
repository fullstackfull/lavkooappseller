abstract class SellerAnalyticsServiceInterface {
  Future<dynamic> getEarningStatistics(String? type);

  Future<dynamic> getOrderStatistics(String? type);

  /// What the shop sold in a period: `period` is a name the server knows, or `custom_date` with `from` and `to`.
  Future<dynamic> getFigures(Map<String, String> period);
}
