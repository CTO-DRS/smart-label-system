import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';

import 'filter.dart';
import 'sync_record.dart';

class SyncBundleException implements Exception {
  const SyncBundleException(this.code);

  /// not_bundle | version | checksum | too_large | bad_record
  final String code;
  @override
  String toString() => 'SyncBundleException($code)';
}

/// A folder/USB sync file (`*.slsync`): JSON with every record of one device
/// and a SHA-256 over the canonical records, which catches a damaged or
/// half-copied file. It is **not signed**: anyone who can write to the
/// shared folder can make one, so importing asks the user and needs the
/// settings permission, and the [SyncFilter] drops anything that may not
/// sync (users, PINs, LAN secrets) whatever the file says.
@immutable
class SyncBundle {
  const SyncBundle({
    required this.deviceId,
    required this.deviceName,
    required this.createdAt,
    required this.records,
  });

  static const format = 'sls-sync';
  static const version = 1;
  static const maxBytes = 64 * 1024 * 1024;
  static const extension = 'slsync';

  final String deviceId, deviceName;
  final DateTime createdAt;
  final List<SyncRecord> records;

  /// File name for the shared folder: one file per device, replaced on each
  /// export, so the folder holds the newest state of every device.
  String get fileName => 'sls-$deviceId.$extension';

  List<int> encode() {
    final recs = [for (final r in records) r.toJson()];
    return utf8.encode(
      jsonEncode({
        'format': format,
        'version': version,
        'device': deviceId,
        'deviceName': deviceName,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'sha256': _sum(recs),
        'records': recs,
      }),
    );
  }

  static SyncBundle decode(List<int> bytes, SyncFilter filter) {
    if (bytes.length > maxBytes) throw const SyncBundleException('too_large');
    final Object? j;
    try {
      j = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw const SyncBundleException('not_bundle');
    }
    if (j is! Map || j['format'] != format) throw const SyncBundleException('not_bundle');
    if (j['version'] != version) throw const SyncBundleException('version');
    final recs = j['records'], dev = j['device'];
    if (recs is! List || dev is! String) throw const SyncBundleException('not_bundle');
    if (j['sha256'] != _sum(recs)) throw const SyncBundleException('checksum');
    final out = <SyncRecord>[];
    for (final r in recs) {
      if (r is! Map) throw const SyncBundleException('bad_record');
      final SyncRecord rec;
      try {
        rec = SyncRecord.fromJson(r.cast());
      } on Object {
        throw const SyncBundleException('bad_record');
      }
      if (filter.allows(rec.kind, rec.id)) out.add(rec);
    }
    return SyncBundle(
      deviceId: dev,
      deviceName: j['deviceName'] is String ? j['deviceName'] as String : dev,
      createdAt: DateTime.tryParse('${j['createdAt']}') ?? DateTime.fromMillisecondsSinceEpoch(0),
      records: out,
    );
  }

  static String _sum(List<Object?> recs) =>
      sha256.convert(utf8.encode(canonicalJson(recs))).toString();
}
