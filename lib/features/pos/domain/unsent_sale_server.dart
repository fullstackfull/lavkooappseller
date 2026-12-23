import 'package:dio/dio.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pending_pos_order.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/unsent_sale_authority.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// What the server answered to a write-off.
enum WriteOffAnswer {
  /// The sale is let go and will never be recorded.
  writtenOff,

  /// The sale had reached the server after all: it is an order there.
  recorded,

  /// Anything else, no answer included: the sale stays on the phone.
  refused,
}

/// The two things the outbox asks the server about sales it could not send: who is signed in, and to write one off.
abstract class UnsentSaleServer {
  Future<UnsentSaleAuthority?> authority();

  Future<WriteOffAnswer> writeOff(PendingPosOrder sale,
      {required String reason, required String amountAsShown});
}

class SellerApiUnsentSaleServer implements UnsentSaleServer {
  const SellerApiUnsentSaleServer(this._client);

  final DioClient _client;

  @override
  Future<UnsentSaleAuthority?> authority() async {
    try {
      final Response<dynamic> response =
          await _client.get(AppConstants.sellerPrincipalUri);

      return UnsentSaleAuthority.fromPrincipal(response.data);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<WriteOffAnswer> writeOff(PendingPosOrder sale,
      {required String reason, required String amountAsShown}) async {
    try {
      final Response<dynamic> response = await _client.post(
        AppConstants.unsentSaleWriteOffUri,
        data: requestFor(sale, reason: reason, amountAsShown: amountAsShown),
        options: sale.storefront == null
            ? null
            : Options(headers: <String, dynamic>{
                AppConstants.storefrontHeader: sale.storefront
              }),
      );

      return answerOf(response.statusCode, response.data);
    } on DioException catch (refusal) {
      return answerOf(refusal.response?.statusCode, refusal.response?.data);
    } catch (_) {
      return WriteOffAnswer.refused;
    }
  }

  static Map<String, dynamic> requestFor(PendingPosOrder sale,
          {required String reason, required String amountAsShown}) =>
      <String, dynamic>{
        'sale_key': sale.idempotencyKey,
        'amount': sale.orderAmount,
        'amount_as_shown': amountAsShown,
        'taken_at': sale.createdAt.toUtc().toIso8601String(),
        'taken_by_staff_id': int.tryParse(sale.takenBy ?? ''),
        'reason': reason,
      };

  /// Only the two answers that say what became of the sale let it leave the phone.
  static WriteOffAnswer answerOf(int? status, Object? body) {
    if (body is! Map) {
      return WriteOffAnswer.refused;
    }
    if (status == 200 && body['written_off'] == true) {
      return WriteOffAnswer.writtenOff;
    }

    return status == 409 && body['order_id'] != null
        ? WriteOffAnswer.recorded
        : WriteOffAnswer.refused;
  }
}
