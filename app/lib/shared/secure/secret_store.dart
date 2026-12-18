import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Small secrets (LAN pairing keys) kept in the OS key store: Android
/// Keystore-wrapped AES-GCM, Windows Credential Manager via the
/// `flutter_secure_storage` plugin (BSD-3-Clause). Never in the database.
abstract interface class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class OsSecretStore implements SecretStore {
  const OsSecretStore([this._s = const FlutterSecureStorage()]);
  final FlutterSecureStorage _s;

  // A key store that cannot be read (restored backup on another phone,
  // missing plugin in tests) behaves as empty: the user pairs again.
  @override
  Future<String?> read(String key) async {
    try {
      return await _s.read(key: key);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) => _s.write(key: key, value: value);

  @override
  Future<void> delete(String key) async {
    try {
      await _s.delete(key: key);
    } on PlatformException {
      // Already gone.
    } on MissingPluginException {
      // Tests without the plugin.
    }
  }
}

/// In memory (tests and screenshots).
class MemorySecretStore implements SecretStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
}

final secretStoreProvider = Provider<SecretStore>((ref) => const OsSecretStore());
