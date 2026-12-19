/// What may travel in a sync (ADR 0018). Settings go only when their key is
/// on the app's allow list **and** matches none of the hard deny patterns;
/// the deny list wins, so a mistake in the allow list cannot leak a secret.
/// Users, PIN hashes, the recovery code, LAN pairing (device secrets, host
/// switch) and any key that looks like a secret never sync, in either
/// direction (a received bundle is filtered the same way).
class SyncFilter {
  const SyncFilter({this.kinds = defaultKinds, this.settingPrefixes = const []});

  static const defaultKinds = {'design', 'product', 'batch', 'setting'};
  static final deny = RegExp(
    r'(^team\.|^lan\.|^sync\.|secret|token|(^|[._])pins?([._]|$)|password|passwd|key_?store|credential|recovery)',
    caseSensitive: false,
  );

  final Set<String> kinds;

  /// Setting keys that may sync, by prefix (e.g. `ui.`, `editor.`).
  final List<String> settingPrefixes;

  bool settingAllowed(String key) => !deny.hasMatch(key) && settingPrefixes.any(key.startsWith);

  bool allows(String kind, String id) {
    if (!kinds.contains(kind)) return false;
    if (kind == 'setting') return settingAllowed(id);
    return !deny.hasMatch(kind);
  }
}
