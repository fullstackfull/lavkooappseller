import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// What the seller's session token is stored with, and the one condition that keeps it safe (K-268, K-15.6).
///
/// `flutter_secure_storage` 10.3.1 deprecates `encryptedSharedPreferences` with "Remove this parameter - it will be ignored", and the
/// Dart side still SENDS it to the platform -- `AndroidOptions.toMap()` includes the key -- so "ignored" is a statement about the Android
/// plugin and had to be read there rather than believed. It was: every use of it in
/// `android/src/main/java/com/it_nomads/fluttersecurestorage/FlutterSecureStorage.java` -- the read, the read-all, the write, and the two
/// branches of the start-up migration -- is guarded by `&& !config.shouldMigrateOnAlgorithmChange()`, and `migrateOnAlgorithmChange`
/// **defaults to true** in the Dart options and in the Java config alike. With that default in force the flag changes nothing but log
/// lines, so the parameter is gone from this app's call site and the analyzer is back at main's count.
///
/// **The safety rests on that default, and this is what pins it.** Set `migrateOnAlgorithmChange: false` and the flag stops being inert:
/// without it, a store that finds data in the old Jetpack-encrypted preferences ERRORS --
/// "EncryptedSharedPreferences data found but migration is disabled" -- which signs a seller out instead of reading their token, and with
/// it, the app keeps writing to a store Google has deprecated. Neither is a thing to discover in production.
///
/// So two facts are asserted: no secure-storage call site in this app turns the migration off, and the plugin is still a version whose
/// option behaves this way. Version 11 REMOVES the option, and when somebody bumps to it this test is the red one that says the reasoning
/// above has to be read again.
void main() {
  /// A file's CODE, with its comments taken out.
  ///
  /// Comments have to go before a scan like this means anything: the file that no longer passes the deprecated option EXPLAINS why in a
  /// comment that names the option and the setting, and a scan that read prose as code found the explanation and called it a call site.
  /// That is how the first run of this test failed.
  String codeOf(String text) => text
          .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), ' ')
          .split('\n')
          .map((String line) {
        final int at = line.indexOf('//');

        return at == -1 ? line : line.substring(0, at);
      }).join('\n');

  /// Every Dart file of the app, read once, comments stripped.
  final Map<String, String> source = <String, String>{
    for (final File file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((File f) => f.path.endsWith('.dart')))
      file.path: codeOf(file.readAsStringSync()),
  };

  group('the secure store', () {
    test(
        'is asked for by more than one file, so this scan has something to scan',
        () {
      final Iterable<String> callers = source.entries
          .where((MapEntry<String, String> entry) =>
              entry.value.contains('FlutterSecureStorage('))
          .map((MapEntry<String, String> entry) => entry.key);

      expect(callers.length, greaterThanOrEqualTo(2),
          reason:
              'the scan found almost no secure-storage call site, so it is scanning the wrong thing');
    });

    test(
        'is never told to stop migrating, which is what would make the deprecated option matter again',
        () {
      final List<String> turnItOff = source.entries
          .where((MapEntry<String, String> entry) =>
              entry.value.contains('migrateOnAlgorithmChange: false'))
          .map((MapEntry<String, String> entry) => entry.key)
          .toList()
        ..sort();

      expect(
        turnItOff,
        isEmpty,
        reason:
            'a call site turns the migration off: the deprecated `encryptedSharedPreferences` option is then load-bearing again, and '
            'without it the store errors on data an older build left in the Jetpack-encrypted preferences',
      );
    });

    test(
        'does not name the deprecated option in the seller session token, which is why the analyzer is back at main\'s count',
        () {
      expect(
        source['lib/data/datasource/local/seller_session_token.dart'],
        isNot(contains('encryptedSharedPreferences:')),
        reason:
            'the option is back: read the reasoning in that file before putting it there, and record the analyzer count that comes with it',
      );
    });

    /// `secure_credential_store.dart` still passes it, and that is deliberate rather than forgotten: the file is `origin/main`'s, its
    /// finding is one of main's own 39, and changing a file this branch does not own to lower a number would be a change nobody asked
    /// for. It is recorded here so the next reader does not take the asymmetry for an oversight.
    test(
        'still passes it where main passes it, and that asymmetry is on the record',
        () {
      expect(source['lib/data/datasource/local/secure_credential_store.dart'],
          contains('encryptedSharedPreferences:'));
    });
  });

  group('the plugin', () {
    test(
        'is a version whose Android side behaves the way the reasoning above describes',
        () {
      final String lock = File('pubspec.lock').readAsStringSync();
      final int at = lock.indexOf('\n  flutter_secure_storage:\n');

      expect(at, greaterThan(-1),
          reason:
              'the lock file does not pin flutter_secure_storage, so the reasoning rests on nothing');

      final RegExp version = RegExp(r'version: "(\d+)\.(\d+)\.(\d+)"');
      final RegExpMatch? pinned = version.firstMatch(lock.substring(at));

      expect(pinned, isNotNull);
      expect(
        int.parse(pinned!.group(1)!),
        10,
        reason:
            'the plugin has moved off version 10: version 11 REMOVES `encryptedSharedPreferences`, so read the file\'s reasoning and '
            'this test again rather than taking either on trust',
      );
    });
  });
}
