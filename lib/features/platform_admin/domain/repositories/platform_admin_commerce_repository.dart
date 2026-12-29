import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_commerce_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_trend_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_api_client.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_commerce_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_session_holder.dart';

/// Asks for the sales over time, the prices, the stock, the offers, the coupons and the sets of products (F-048). It keeps nothing.
class PlatformAdminCommerceRepository
    implements PlatformAdminCommerceRepositoryInterface {
  final PlatformAdminApiClient apiClient;
  final PlatformAdminSessionHolder session;

  const PlatformAdminCommerceRepository(
      {required this.apiClient, required this.session});

  /// The window is asked for as the overview's is, so that both count the same days.
  @override
  Future<PlatformAdminResult<PlatformTrends>> trends(
          {required String market, String? from}) =>
      _one('/figures', PlatformTrends.fromJson, query: <String, String>{
        'market': market,
        'period': 'custom_date',
        if (from != null) 'from': from,
      });

  @override
  Future<PlatformAdminResult<PlatformProductFigures>> figures(
          {required int productId}) =>
      _one('/own-products/$productId/figures', PlatformProductFigures.fromJson);

  @override
  Future<PlatformAdminResult<PlatformProductFigures>> setPrice(
          {required int productId, required Map<String, Object?> body}) =>
      _write('/own-products/$productId/price', body,
          PlatformProductFigures.fromJson);

  @override
  Future<PlatformAdminResult<PlatformProductFigures>> setStock(
          {required int productId, required Map<String, Object?> body}) =>
      _write('/own-products/$productId/stock', body,
          PlatformProductFigures.fromJson);

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformOffer>>> offers(
          {required String market, required int page, required int perPage}) =>
      _list('/offers', _pageOf(market, page, perPage), PlatformOffer.fromJson);

  @override
  Future<PlatformAdminResult<PlatformOffer>> offer(
          {required String market, required int offerId, String? search}) =>
      _one('/offers/$offerId', PlatformOffer.fromJson, query: <String, String>{
        'market': market,
        if (search != null) 'search': search
      });

  @override
  Future<PlatformAdminResult<PlatformOffer>> writeOffer({
    required String market,
    required Map<String, String?> fields,
    int? offerId,
    PlatformPickedPicture? picture,
  }) =>
      session.asTheOperator<PlatformOffer>(
        (String token) => apiClient.postForm(
          offerId == null ? '/offers' : '/offers/$offerId',
          bearerToken: token,
          query: <String, String>{'market': market},
          fields: fields,
          pictures: <String, PlatformPickedPicture?>{'picture': picture},
        ),
        _row(PlatformOffer.fromJson),
      );

  @override
  Future<PlatformAdminResult<PlatformOffer>> writeOfferProducts(
          {required String market,
          required int offerId,
          required Map<String, Object?> body}) =>
      _write('/offers/$offerId/products', body, PlatformOffer.fromJson,
          market: market);

  @override
  Future<PlatformAdminResult<PlatformOffer>> switchOffer(
          {required String market,
          required int offerId,
          required String stamp,
          required String state}) =>
      _write('/offers/$offerId/state', _state(stamp, state),
          PlatformOffer.fromJson,
          market: market);

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformCoupon>>> coupons(
          {required String market,
          required int page,
          required int perPage,
          String? state}) =>
      _list(
          '/coupons',
          <String, String>{
            ..._pageOf(market, page, perPage),
            if (state != null) 'state': state
          },
          PlatformCoupon.fromJson);

  @override
  Future<PlatformAdminResult<PlatformCoupon>> writeCoupon(
          {required String market,
          required int couponId,
          required Map<String, Object?> body}) =>
      _write('/coupons/$couponId', body, PlatformCoupon.fromJson,
          market: market);

  @override
  Future<PlatformAdminResult<PlatformCoupon>> switchCoupon(
          {required String market,
          required int couponId,
          required String stamp,
          required String state}) =>
      _write('/coupons/$couponId/state', _state(stamp, state),
          PlatformCoupon.fromJson,
          market: market);

  @override
  Future<PlatformAdminResult<PlatformManagedPage<PlatformProductSet>>>
      productSets(
              {required String market,
              required int page,
              required int perPage}) =>
          _list('/product-sets', _pageOf(market, page, perPage),
              PlatformProductSet.fromJson);

  @override
  Future<PlatformAdminResult<PlatformProductSet>> productSet(
          {required String market, required int setId}) =>
      _one('/product-sets/$setId', PlatformProductSet.fromJson,
          query: <String, String>{'market': market});

  @override
  Future<PlatformAdminResult<PlatformProductSet>> writeProductSet(
          {required String market,
          required Map<String, Object?> body,
          int? setId}) =>
      _write(setId == null ? '/product-sets' : '/product-sets/$setId', body,
          PlatformProductSet.fromJson,
          market: market);

  @override
  Future<PlatformAdminResult<PlatformProductSet>> switchProductSet(
          {required String market,
          required int setId,
          required String stamp,
          required String state}) =>
      _write('/product-sets/$setId/state', _state(stamp, state),
          PlatformProductSet.fromJson,
          market: market);

  Future<PlatformAdminResult<T>> _one<T>(
          String path, T Function(Map<String, dynamic> json) read,
          {Map<String, String>? query}) =>
      session.asTheOperator<T>(
          (String token) =>
              apiClient.get(path, bearerToken: token, query: query),
          _row(read));

  Future<PlatformAdminResult<PlatformManagedPage<T>>> _list<T>(
          String path,
          Map<String, String> query,
          T Function(Map<String, dynamic> row) read) =>
      session.asTheOperator<PlatformManagedPage<T>>(
        (String token) => apiClient.get(path, bearerToken: token, query: query),
        (PlatformAdminReply reply) => reply.data is List
            ? PlatformManagedPage<T>.fromJson(reply.data, reply.meta, read)
            : null,
      );

  Future<PlatformAdminResult<T>> _write<T>(String path,
          Map<String, Object?> body, T Function(Map<String, dynamic> json) read,
          {String? market}) =>
      session.asTheOperator<T>(
        (String token) => apiClient.post(
          path,
          bearerToken: token,
          query: market == null ? null : <String, String>{'market': market},
          body: body,
        ),
        _row(read),
      );

  static Map<String, String> _pageOf(String market, int page, int perPage) =>
      <String, String>{
        'market': market,
        'page': '$page',
        'per_page': '$perPage'
      };

  static Map<String, Object?> _state(String stamp, String state) =>
      <String, Object?>{'stamp': stamp, 'state': state};

  static T? Function(PlatformAdminReply reply) _row<T>(
          T Function(Map<String, dynamic> json) read) =>
      (PlatformAdminReply reply) =>
          reply.data is Map ? read(PlatformJson.map(reply.data)) : null;
}
