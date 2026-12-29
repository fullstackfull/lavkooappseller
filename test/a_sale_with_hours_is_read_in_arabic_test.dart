import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/domain/services/clearance_sale_service_interface.dart';

/// A server whose sale is open from ten in the morning until half past eleven at night.
class _Server implements ClearanceSaleServiceInterface {
  static ApiResponse _answer(Object data) =>
      ApiResponse.withSuccess(Response<dynamic>(
          requestOptions: RequestOptions(path: '/clearance'),
          statusCode: 200,
          data: data));

  @override
  Future<dynamic> getConfigData() async => _answer(<String, dynamic>{
        'id': 1,
        'is_active': 1,
        'discount_type': 'flat',
        'discount_amount': 20,
        'offer_active_time': 'specific_time',
        'offer_active_range_start': '10:00:00 AM',
        'offer_active_range_end': '11:30:00 PM',
        'duration_start_date': '2026-12-20T07:00:00.000000Z',
        'duration_end_date': '2027-01-14T20:00:00.000000Z',
      });

  @override
  Future<dynamic> getClearanceSaleProductList(int offset) async =>
      _answer(<String, dynamic>{
        'total_size': 0,
        'limit': 10,
        'offset': 1,
        'products': <Object>[],
      });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The server writes the hours of a sale in English. The app reads and compares them so, and not in
/// the language of the person, in which "AM" is no word.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => Intl.defaultLocale = null);

  for (final String language in <String>['ar', 'en']) {
    test('the hours of the sale are read while the app speaks $language',
        () async {
      await initializeDateFormatting(language);
      Intl.defaultLocale = language;
      final ClearanceSaleController sale =
          ClearanceSaleController(chatServiceInterface: _Server());

      await sale.getClearanceConfigData();

      expect(sale.offerStartTime, '10:00 AM');
      expect(sale.offerEndTime, '11:30 PM');
      expect(sale.clearanceSaleProductModel?.products, isEmpty);
      expect(sale.isEndTimeValid('10:00 AM', '11:30 PM'), isTrue);
      expect(sale.isEndTimeValid('11:30 PM', '10:00 AM'), isFalse);
    });
  }
}
