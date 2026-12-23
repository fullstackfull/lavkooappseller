// Says whether the version in pubspec.yaml would be let in by the minimum a
// platform publishes for the seller app (K-V1).
//
// Started by hand, with the address of the platform:
//   dart run tool/check_published_minimum.dart https://shop.example
//
// It reads GET /api/v1/config and nothing else, sends no credential, and
// exits with 0 when this version is let in on both platforms, 1 when it is
// refused on one of them, and 2 when the answer could not be read.
import 'dart:convert';
import 'dart:io';

import 'package:syriacosmeticsmanger/helper/version_comparison.dart';

const Map<String, String> _platforms = <String, String>{
  'Android': 'for_android',
  'iOS': 'for_ios'
};

Future<void> main(List<String> arguments) async {
  final Uri? address =
      arguments.length == 1 ? Uri.tryParse(arguments.single) : null;
  if (address == null || !address.hasScheme || address.host.isEmpty) {
    stderr.writeln(
        'Give the address of the platform: dart run tool/check_published_minimum.dart https://shop.example');
    exitCode = 2;
    return;
  }

  final String shipped =
      shippedVersion(File('pubspec.yaml').readAsStringSync());
  final HttpClient client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 20);
  try {
    final HttpClientRequest request =
        await client.getUrl(address.resolve('/api/v1/config'));
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final HttpClientResponse response = await request.close();
    final String body = await response.transform(utf8.decoder).join();
    if (response.statusCode != 200) {
      throw FormatException('the platform answered ${response.statusCode}');
    }

    final MinimumReading reading =
        readPublishedMinimum(jsonDecode(body), shipped: shipped);
    stdout
        .writeln('${DateTime.now().toUtc().toIso8601String()} ${address.host}');
    reading.lines.forEach(stdout.writeln);
    exitCode = reading.letIn ? 0 : 1;
  } on Exception catch (error) {
    stderr.writeln('Not read: $error');
    exitCode = 2;
  } finally {
    client.close();
  }
}

/// The version of pubspec.yaml without its build number.
String shippedVersion(String pubspec) =>
    RegExp(r'^version:\s*([0-9.]+)', multiLine: true)
        .firstMatch(pubspec)
        ?.group(1) ??
    (throw const FormatException('pubspec.yaml names no version'));

class MinimumReading {
  const MinimumReading({required this.letIn, required this.lines});

  final bool letIn;
  final List<String> lines;
}

/// The rule of the login screen (`AppVersion.refusesEntryUntilUpdated`): a
/// switch that is not published counts as on, and a minimum that is not
/// published refuses nobody.
MinimumReading readPublishedMinimum(Object? config, {required String shipped}) {
  final Object? control =
      config is Map ? config['seller_app_version_control'] : null;
  if (control is! Map) {
    throw const FormatException('the answer has no seller_app_version_control');
  }

  bool letIn = true;
  final List<String> lines = <String>[];
  for (final MapEntry<String, String> platform in _platforms.entries) {
    final Object? published = control[platform.value];
    final String minimum =
        published is Map ? '${published['version'] ?? ''}'.trim() : '';
    final bool gateIsOff =
        published is Map && int.tryParse('${published['status']}') == 0;
    final bool isOlder =
        minimum.isNotEmpty && compareVersions(minimum, shipped) == 1;
    final bool refused = isOlder && !gateIsOff;
    letIn = letIn && !refused;
    lines.add(
        '${platform.key}: this version $shipped, published minimum ${minimum.isEmpty ? 'none' : minimum}, '
        'switch ${gateIsOff ? 'off' : 'on'}: ${refused ? 'REFUSED' : 'let in'}');
  }

  return MinimumReading(letIn: letIn, lines: lines);
}
