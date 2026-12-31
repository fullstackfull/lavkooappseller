import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class MemberTokenStore {
  Future<String?> read();

  Future<void> write(String token);

  Future<void> clear();
}

/// The member's own corner of the Keystore and the Keychain, beside those of the seller and of the platform: a store that is
/// emptied empties no other. A phone whose store fails keeps no session, so its owner signs in again.
class SecureMemberTokenStore implements MemberTokenStore {
  SecureMemberTokenStore({FlutterSecureStorage storage = _own})
      : _storage = storage;

  static const String key = 'member.session.v1';

  static const FlutterSecureStorage _own = FlutterSecureStorage(
    aOptions: AndroidOptions(storageNamespace: 'lavkoo_member'),
    iOptions: IOSOptions(
        accountName: 'lavkoo.member',
        accessibility: KeychainAccessibility.unlocked_this_device),
    mOptions: MacOsOptions(
        accountName: 'lavkoo.member',
        accessibility: KeychainAccessibility.unlocked_this_device),
  );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _guarded(() => _storage.read(key: key));

  @override
  Future<void> write(String token) =>
      _guarded(() => _storage.write(key: key, value: token));

  @override
  Future<void> clear() => _guarded(() => _storage.delete(key: key));

  static Future<T?> _guarded<T>(Future<T?> Function() act) async {
    try {
      return await act();
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
