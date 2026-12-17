import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/helper/version_helper.dart';

/// The minimum seller-app version the backend publishes in
/// `seller_app_version_control` (Admin → Business Settings → App Settings).
///
/// **14.1, and it is cited rather than asserted.** `fullstackfull/lavkoo`
/// `app/Traits/UpdateClass.php:304` seeds the setting as
/// `{for_android: {status: 1, version: "14.1", link: ""}, for_ios: {the same}}`
/// through `businessSettingGetOrInsert`, which inserts when the row is absent.
/// So every fresh install of the platform publishes a floor of 14.1, with the
/// gate switched ON and an EMPTY link — a build below it is held at the update
/// screen with nothing to tap. `MIGRATION.md` and the 2026-08-23 diagnosis in
/// `docs/seller-center-update-study.md` both record 14.1 as well.
///
/// **This constant read `2.0.1` from this repository's first commit until
/// 2026-12-17, and nothing ever cited a backend that published that.** The
/// commit that raised the app to `2.0.1+4` (`40178cb`, 2026-11-23) said in as
/// many words that the minimum "stays at 2.0.1, which is the whole point" — but
/// the floor it cleared was this constant, not the backend's. Against the 14.1
/// the backend actually seeds, `2.0.1` compares as older and a new seller was
/// still locked out before the login form. Raising the app and lowering the
/// constant look identical from inside this file; only the citation tells them
/// apart, which is why the citation is here.
///
/// The direction is the owner's, recorded in `fullstackfull/lavkoo`
/// `docs/gcc/DECISIONS.md` on 2026-11-23: "the shipped version is raised to
/// meet the backend's published minimum, never the minimum lowered to clear the
/// lock." If the backend minimum is ever genuinely lowered, lower this with it
/// AND move the citation above to the change that lowered it. Never lower it to
/// make a shipped version pass.
///
/// What is still unread, and no test here claims otherwise: the value the LIVE
/// production backend publishes, and the versions the two stores hold. Both are
/// a production read the charter reserves to the owner (tracker `axis-k`:316
/// and :317). 14.1 is what this platform's own code publishes, which is the
/// floor a new install has.
const String kBackendPublishedMinimumVersion = '14.1';

/// The version the app shipped against that floor until 2026-12-17, kept so the
/// regression has a name and the comparison below has something real to bite.
const String kVersionThatWasLockedOut = '2.0.1';

/// The gate as the backend seeds it: switched on, a floor of 14.1, no link.
const int kSeededGateStatus = 1;

String _pubspecVersion() {
  final RegExp versionLine = RegExp(r'^version:\s*([0-9][^\s+]*)', multiLine: true);
  final RegExpMatch? match = versionLine.firstMatch(File('pubspec.yaml').readAsStringSync());
  expect(match, isNotNull, reason: 'pubspec.yaml has no parsable version line');
  return match!.group(1)!;
}

String _pubspecBuildNumber() {
  final RegExp buildLine = RegExp(r'^version:\s*[0-9][^\s+]*\+([0-9]+)', multiLine: true);
  final RegExpMatch? match = buildLine.firstMatch(File('pubspec.yaml').readAsStringSync());
  expect(match, isNotNull, reason: 'pubspec.yaml declares no build number after the +');
  return match!.group(1)!;
}

void main() {
  group('force-update gate', () {
    test('the shipped version clears the backend minimum, so login is reachable', () {
      final String shipped = _pubspecVersion();

      expect(
        AppVersion.compare(shipped, kBackendPublishedMinimumVersion),
        greaterThanOrEqualTo(0),
        reason: 'pubspec version $shipped is older than the backend minimum '
            '$kBackendPublishedMinimumVersion — the splash screen would show '
            'UpdateScreen and no seller could reach the login form',
      );
    });

    test('a version below the backend minimum would be force-updated', () {
      // Guards the guard: proves the comparison above actually catches the
      // regression it is written for (this was the shipped state).
      expect(AppVersion.compare('1.1.0', kBackendPublishedMinimumVersion), lessThan(0));
    });

    test('the version this app shipped until 2026-12-17 does not clear the floor', () {
      // The point of the correction. 2.0.1 cleared the old constant and never
      // cleared the backend's own 14.1, so the gate stayed shut on a new
      // install while this file reported it open.
      expect(
        AppVersion.compare(kVersionThatWasLockedOut, kBackendPublishedMinimumVersion),
        lessThan(0),
        reason: 'if 2.0.1 now clears the floor then the floor has been lowered, '
            'which is the one thing the owner decision of 2026-11-23 forbids',
      );
    });

    test('a new seller on the shipped build reaches login, gate on and floor seeded', () {
      // The whole question, asked of the function the splash screen calls
      // rather than of the comparison underneath it: with the backend seeding
      // its floor and switching the gate on, is a seller on THIS build refused
      // the login form? This is the case the owner's instruction asks for.
      expect(
        AppVersion.refusesEntryUntilUpdated(
          minimumVersion: kBackendPublishedMinimumVersion,
          publishedStatus: kSeededGateStatus,
          installedVersion: _pubspecVersion(),
        ),
        isFalse,
        reason: 'a seller on the shipped build is held at the update screen by '
            'the floor the backend seeds, which is the lock-out this file exists '
            'to prevent',
      );
    });

    test('the gate is not weakened: it still refuses the build that was locked out', () {
      // The counterpart, and the reason the case above proves something. If the
      // gate were disabled rather than satisfied, BOTH builds would reach login.
      expect(
        AppVersion.refusesEntryUntilUpdated(
          minimumVersion: kBackendPublishedMinimumVersion,
          publishedStatus: kSeededGateStatus,
          installedVersion: kVersionThatWasLockedOut,
        ),
        isTrue,
        reason: 'the gate no longer refuses a build below the published floor, '
            'so raising the app has turned into disabling the check',
      );
    });

    test('the switch still decides, and an absent switch still keeps the gate on', () {
      // isGateOn is the one place an operator can neutralise a wrong minimum
      // without choosing another. Nothing in this change may move it.
      expect(AppVersion.isGateOn(1), isTrue);
      expect(AppVersion.isGateOn(0), isFalse);
      expect(AppVersion.isGateOn(null), isTrue,
          reason: 'a platform that published no switch has asked for nothing');
    });

    test('the build number only goes up', () {
      // A store rejects a build number at or below one it already holds. The
      // highest this repository has ever declared is 4 (1.0.0+3 -> 2.0.1+4);
      // what the stores actually hold is unread, which pubspec.yaml says.
      expect(
        int.parse(_pubspecBuildNumber()),
        greaterThan(4),
        reason: 'the build number is at or below the highest this repository has '
            'declared, so a submission would be rejected before it was reviewed',
      );
    });
  });
}
