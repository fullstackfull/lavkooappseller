import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// Where the seller's session token lives: the platform secure store, and not
/// plaintext SharedPreferences (K-268).
///
/// SharedPreferences is an unencrypted XML file in the app's data directory, so
/// a token written there survives device backups and is readable on a rooted or
/// cloned device — and a seller's token opens their whole shop: orders,
/// customers, payouts. It now lives in the Android Keystore / iOS Keychain,
/// beside the saved password that moved there before it
/// ([SecureCredentialStore]), and a value left by an older build is migrated
/// and then erased.
///
/// **Why there is a cached copy.** Every caller of the token reads it
/// synchronously — the Dio client builds its Authorization header in its
/// constructor, and `isLoggedIn()` is asked while a frame is being built — and
/// the secure store is async only. So the value is read once, at launch, and
/// held in memory for the life of the process, exactly as the saved password
/// is.
///
/// **Why an unprimed store still reads the old place.** Until [prime] has run,
/// and in a build or a test that never wires it, the legacy key is still
/// consulted. A session is never lost because a migration had not got round to
/// it yet; once primed, the secure store is the only source and the legacy key
/// is gone.
///
/// **Why a failed write keeps the legacy value.** If the keystore cannot be
/// written to, the old plaintext value is left where it is rather than deleted.
/// A seller is never locked out by a device whose secure storage is
/// unavailable, and on a device where it works nothing is left behind.
class SellerSessionToken {
  SellerSessionToken(
      {required SharedPreferences? preferences, FlutterSecureStorage? storage})
      : _preferences = preferences,
        _storage = storage ??
            const FlutterSecureStorage(
              // NO `encryptedSharedPreferences`, and the reason is read out of the plugin rather than taken from its deprecation text.
              //
              // `flutter_secure_storage` 10.3.1 deprecates that option with "Remove this parameter - it will be ignored", and the Dart
              // side still SENDS it to the platform, so "ignored" had to be checked on the Android side. Every use of it there
              // (`FlutterSecureStorage.java`: the read, the read-all, the write, and the two branches of the start-up migration) is
              // guarded by `&& !config.shouldMigrateOnAlgorithmChange()`, and `migrateOnAlgorithmChange` DEFAULTS TO TRUE in both the Dart
              // options and the Java config. So with the default in force -- which this app never overrides -- the flag changes nothing
              // but log lines: data already in the Jetpack-encrypted preferences of an older build is migrated to the plugin's own ciphers
              // on first access either way, and reads and writes go through the cipher either way.
              //
              // What the safety rests on is that default, and `TheSecureStoreNeverTurnsOffTheMigrationTest` pins it: the day somebody
              // passes `migrateOnAlgorithmChange: false` the flag stops being inert -- without it the store ERRORS when it finds old data
              // ("EncryptedSharedPreferences data found but migration is disabled"), which would sign a seller out rather than read their
              // token -- and that test goes red before anybody ships it.
              iOptions:
                  IOSOptions(accessibility: KeychainAccessibility.first_unlock),
            );

  final SharedPreferences? _preferences;
  final FlutterSecureStorage _storage;

  String _cached = '';
  bool _primed = false;

  bool get isPrimed => _primed;

  /// The token to sign a request with, or empty when there is no session.
  ///
  /// A primed store with NO session in hand still consults the legacy key, for
  /// the same reason an unprimed one does: a session that exists must never be
  /// lost because of where it happens to be written. [prime] erases that key and
  /// so does [clear], so on a real device the fallback finds nothing after the
  /// first launch — it only ever answers when something has written a token
  /// there since, which is a writer that has not been moved across yet.
  ///
  /// It is not a way back to plaintext: nothing here WRITES the legacy key
  /// except [save]'s last resort, when the keystore itself refused the write and
  /// the alternative is locking the seller out.
  String get value => _primed && _cached.isNotEmpty
      ? _cached
      : (_preferences?.getString(AppConstants.token) ?? '');

  bool get exists => value.isNotEmpty;

  /// Reads the token into the cache and migrates any value an older build left
  /// in plaintext. Safe to call repeatedly; call it before anything reads the
  /// token, which on this app means inside the dependency setup.
  Future<void> prime() async {
    final String legacy = _preferences?.getString(AppConstants.token) ?? '';

    try {
      if (legacy.isNotEmpty) {
        await _storage.write(key: AppConstants.token, value: legacy);
        if (await _storage.read(key: AppConstants.token) != legacy) {
          throw StateError('the secure store did not give the token back');
        }
        await _preferences?.remove(AppConstants.token);
        _cached = legacy;
      } else {
        _cached = await _storage.read(key: AppConstants.token) ?? '';
      }
      _primed = true;
    } catch (e) {
      debugPrint('SellerSessionToken: prime failed --- $e');
      // Not primed: the reads above keep consulting the legacy key, so a device
      // whose secure storage is unavailable keeps the session it already had.
      _cached = '';
    }
  }

  /// Keeps a token the server has just issued. The legacy key is removed as
  /// well, so a session never lands back in plaintext.
  Future<void> save(String token) async {
    if (token.trim().isEmpty) {
      return;
    }

    try {
      await _storage.write(key: AppConstants.token, value: token);
      _cached = token;
      _primed = true;
      await _preferences?.remove(AppConstants.token);
    } catch (e) {
      debugPrint('SellerSessionToken: write failed --- $e');
      // The session must survive a device that cannot be written to securely,
      // so it is kept where this app has always kept it and the cache is not
      // claimed to be authoritative.
      await _preferences?.setString(AppConstants.token, token);
    }
  }

  /// Ends the session. The cache is emptied BEFORE the first `await`, so by the
  /// time this returns to its caller — none of which await it — no synchronous
  /// reader can still be handed the token that was just abandoned.
  Future<void> clear() async {
    _cached = '';
    _primed = true;

    try {
      await _storage.delete(key: AppConstants.token);
    } catch (e) {
      debugPrint('SellerSessionToken: delete failed --- $e');
    }

    await _preferences?.remove(AppConstants.token);
  }
}
