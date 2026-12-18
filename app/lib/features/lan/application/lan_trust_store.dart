import 'package:sls_lan/sls_lan.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../shared/secure/secret_store.dart';

/// Saves the PC's trusted phones: names and dates in settings, each secret
/// in the OS key store (never in the database or a backup file).
class LanTrustStore {
  LanTrustStore(this.settings, this.secrets);
  final SettingsRepository settings;
  final SecretStore secrets;

  static const listKey = 'lan.trusted_devices';
  static String secretKey(String id) => 'sls.lan.device.$id';

  Future<void> loadInto(DeviceRegistry r) async {
    final raw = await settings.read(listKey);
    final devices = <TrustedDevice>[];
    if (raw is List) {
      for (final j in raw) {
        if (j is Map) {
          try {
            devices.add(TrustedDevice.fromJson(j.cast<String, Object?>()));
          } on Object {
            // A damaged entry is dropped; that phone pairs again.
          }
        }
      }
    }
    final keys = <String, String>{};
    for (final d in devices) {
      final s = await secrets.read(secretKey(d.id));
      if (s != null) keys[d.id] = s;
    }
    r.load(devices, keys);
  }

  /// Writes the list and secrets; deletes secrets of revoked devices.
  Future<void> save(DeviceRegistry r, Set<String> before) async {
    final now = {for (final d in r.devices) d.id};
    for (final id in before.difference(now)) {
      await secrets.delete(secretKey(id));
    }
    for (final e in r.secrets.entries) {
      await secrets.write(secretKey(e.key), e.value);
    }
    await settings.write(listKey, [for (final d in r.devices) d.toJson()]);
  }
}
