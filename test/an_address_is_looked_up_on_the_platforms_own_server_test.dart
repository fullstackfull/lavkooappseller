import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/location_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/geo_point.dart';
import 'package:syriacosmeticsmanger/features/order/domain/repositories/location_repository.dart';
import 'package:syriacosmeticsmanger/features/order/domain/services/location_service.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

class _RecordedServer implements HttpClientAdapter {
  _RecordedServer(this.answers);

  final Map<String, String> answers;
  final List<Uri> asked = [];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    asked.add(options.uri);

    return ResponseBody.fromString(
      answers[options.uri.path] ?? '{}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

/// The address a seller corrects on an order belongs to a customer, so the app looks it up on the platform's own server
/// and hands it to no map service itself.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const String address = '12 King Street, Block 4 & 5';
  late _RecordedServer server;

  Future<GeoPoint?> look(Map<String, String> answers) async {
    SharedPreferences.setMockInitialValues({});
    server = _RecordedServer(answers);
    final Dio dio = Dio()..httpClientAdapter = server;
    final DioClient client = DioClient(
      AppConstants.baseUrl,
      dio,
      loggingInterceptor: LoggingInterceptor(),
      sharedPreferences: await SharedPreferences.getInstance(),
    );

    return LocationController(
      locationServiceInterface: LocationService(
        locationRepositoryInterface: LocationRepository(dioClient: client),
      ),
    ).findAddress(address);
  }

  test(
    'the point of an address comes from two routes of the platform',
    () async {
      final GeoPoint? found = await look({
        AppConstants.searchLocationUri:
            '{"suggestions":[{"placePrediction":{"placeId":"place-7","types":[]}}]}',
        AppConstants.placeDetailsUri:
            '{"types":[],"location":{"latitude":29.37,"longitude":47.97}}',
      });

      expect(found, const GeoPoint(latitude: 29.37, longitude: 47.97));
      expect(server.asked.map((uri) => uri.origin).toSet(), {
        Uri.parse(AppConstants.baseUrl).origin,
      });
      expect(server.asked.map((uri) => uri.path), [
        AppConstants.searchLocationUri,
        AppConstants.placeDetailsUri,
      ]);
      expect(server.asked.first.queryParameters, {'search_text': address});
      expect(server.asked.last.queryParameters, {'placeid': 'place-7'});
    },
  );

  test('an address the platform does not find has no point', () async {
    expect(await look({}), isNull);
    expect(server.asked, hasLength(1));
  });

  test('no file of the app names an outside service that finds addresses', () {
    final List<String> files = [
      for (final file
          in Directory('lib').listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('.dart') &&
            RegExp(
              r'nominatim|maps\.googleapis|places\.googleapis',
            ).hasMatch(file.readAsStringSync()))
          file.path,
    ];

    expect(files, isEmpty);
  });
}
