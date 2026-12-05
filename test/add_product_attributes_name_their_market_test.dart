import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/repository/add_product_repository.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// B-12, the fifth product form: the seller app's Add Product screen NAMES the country it is authoring for when it asks
/// for the attributes a product may carry.
///
/// **The question the form was asking was the wrong one, and the backend already takes the right one.**
/// `GET /api/v1/attributes` carries no storefront middleware, so a request of this app falls through and is narrowed by
/// the market its `X-Storefront` header names — which answers "what does my storefront SHOW". A product form has to ask
/// "what does this country OFFER", because an attribute an operator defined for a market is the set a product of that
/// market may be authored WITH, and the two answers are not the same set. Four of the five forms (the admin and vendor
/// add and update screens) were wired to the second question by the backend's own slice; this app's form was the fifth
/// and nobody had grepped the apps.
///
/// `AttributeController::get_attributes()` reads an optional `storefront_country` and answers through
/// `AttributeRepository::getListOfferedIn()`, which drops the request's own scope and asks for the NAMED country; only a
/// storefront the caller could already be served from may be named, so a stale or unopened code answers the unnamed
/// question rather than an empty list. So the whole of this change is the app naming its market, and the whole of this
/// suite is whether it does.
///
/// Both passes, as this repository's storefront suites run: with the flag OFF — every build today — the address is the
/// one this screen has always asked for, and that is the first case rather than a claim in a comment.
class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);

    return ResponseBody.fromString('[]', 200, headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

Future<({AddProductRepository repository, _RecordingAdapter adapter})>
    _repository({
  String? storedCountry,
  required bool storefrontsEnabled,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    AppConstants.token: 'a-real-looking-session-token-value',
    if (storedCountry != null) AppConstants.storefrontCountry: storedCountry,
  });
  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final _RecordingAdapter adapter = _RecordingAdapter();
  final DioClient client = DioClient(
    AppConstants.baseUrl,
    Dio(),
    loggingInterceptor: LoggingInterceptor(),
    sharedPreferences: preferences,
    storefrontsEnabled: storefrontsEnabled,
  );
  client.dio!.httpClientAdapter = adapter;

  return (
    repository: AddProductRepository(
      dioClient: client,
      sharedPreferences: preferences,
      storefrontsEnabled: storefrontsEnabled,
    ),
    adapter: adapter,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
      'with storefronts off the form asks for the attributes exactly as it always has',
      () async {
    final ({AddProductRepository repository, _RecordingAdapter adapter}) world =
        await _repository(storedCountry: 'KW', storefrontsEnabled: false);

    await world.repository.getAttributeList('en');

    expect(world.adapter.requests, hasLength(1));
    expect(world.adapter.requests.single.uri.path, AppConstants.attributeUri);
    expect(world.adapter.requests.single.uri.queryParameters, isEmpty,
        reason:
            'a build with storefronts off named a country, so the answer is no longer the one this screen has always had');
  });

  test('the form names the market the seller is authoring in', () async {
    final ({AddProductRepository repository, _RecordingAdapter adapter}) world =
        await _repository(storedCountry: 'KW', storefrontsEnabled: true);

    await world.repository.getAttributeList('en');

    expect(
        world.adapter.requests.single.uri.queryParameters['storefront_country'],
        'KW',
        reason:
            'the form asked what the storefront SHOWS rather than what this country OFFERS');
  });

  test('a seller working in another market names that one', () async {
    final ({AddProductRepository repository, _RecordingAdapter adapter}) world =
        await _repository(storedCountry: 'AE', storefrontsEnabled: true);

    await world.repository.getAttributeList('en');

    expect(
        world.adapter.requests.single.uri.queryParameters['storefront_country'],
        'AE');
  });

  test('a seller who has chosen no market names the default one, never nothing',
      () async {
    final ({AddProductRepository repository, _RecordingAdapter adapter}) world =
        await _repository(storefrontsEnabled: true);

    await world.repository.getAttributeList('en');

    expect(
        world.adapter.requests.single.uri.queryParameters['storefront_country'],
        isNotNull,
        reason:
            'a form that names no country gets the request-scoped answer, which is the question this change exists to stop asking');
  });

  test('the language header the screen depends on is still sent', () async {
    final ({AddProductRepository repository, _RecordingAdapter adapter}) world =
        await _repository(storedCountry: 'KW', storefrontsEnabled: true);

    await world.repository.getAttributeList('sa');

    expect(world.adapter.requests.single.headers[AppConstants.langKey], 'sa',
        reason:
            'naming the country dropped the localization header, so every attribute name comes back in the wrong language');
  });
}
