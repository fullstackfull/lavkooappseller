import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final String gradle = File('android/app/build.gradle.kts').readAsStringSync();

  test('a release without the key of the shop stops and says why', () {
    expect(
        gradle,
        matches(RegExp(
            r'if \(!keystorePropertiesFile\.exists\(\) && !isTestSigning\)[\s\S]*?it\.name == "preReleaseBuild"[\s\S]*?throw GradleException\([\s\S]*?key\.properties')));
  });

  test('the test key signs a release only when a build is named a test', () {
    expect(gradle,
        contains('providers.gradleProperty("testSigning").orNull == "true"'));
    final int test = gradle.indexOf('isTestSigning ->');
    expect(test, isNonNegative);
    expect(
        RegExp(r'signingConfigs\.getByName\("debug"\)')
            .allMatches(gradle)
            .single
            .start,
        inInclusiveRange(test, test + 80));
  });

  test('no build of the shop itself is named a test', () {
    for (final String path in <String>[
      'android/gradle.properties',
      '.github/workflows/ci.yml',
    ]) {
      expect(File(path).readAsStringSync(), isNot(contains('testSigning')));
    }
  });

  test(
      'a debug build reaches the server on the table of a developer, a release does not',
      () {
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
        contains('android:usesCleartextTraffic="false"'));
    expect(
        File('android/app/src/debug/AndroidManifest.xml').readAsStringSync(),
        matches(RegExp(
            r'android:usesCleartextTraffic="true"\s+tools:replace="android:usesCleartextTraffic"')));
  });

  test('nothing the app keeps leaves with a backup or a move to a new phone',
      () {
    expect(
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
        allOf(
            contains('android:allowBackup="false"'),
            contains(
                'android:dataExtractionRules="@xml/data_extraction_rules"')));
    final String rules =
        File('android/app/src/main/res/xml/data_extraction_rules.xml')
            .readAsStringSync();
    for (final String way in <String>['cloud-backup', 'device-transfer']) {
      for (final String part in <String>['root', 'sharedpref', 'database']) {
        expect(
            rules,
            matches(RegExp(
                '<$way>(?:(?!</$way>)[\\s\\S])*<exclude domain="$part"')));
      }
    }
  });

  test('the app carries its own privacy manifest', () {
    expect(File('ios/Runner/PrivacyInfo.xcprivacy').readAsStringSync(),
        contains('NSPrivacyAccessedAPICategoryUserDefaults'));
    expect(
        File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync(),
        matches(RegExp(
            r'isa = PBXResourcesBuildPhase;[\s\S]*?PrivacyInfo\.xcprivacy in Resources[\s\S]*?End PBXResourcesBuildPhase')));
  });
}
