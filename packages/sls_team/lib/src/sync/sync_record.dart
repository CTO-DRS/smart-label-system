import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';

/// JSON with map keys sorted at every level, so equal data hashes equally.
String canonicalJson(Object? v) => jsonEncode(_sorted(v));

Object? _sorted(Object? v) => switch (v) {
  final Map<dynamic, dynamic> m => {
    for (final k in (m.keys.map((k) => '$k').toList()..sort())) k: _sorted(m[k]),
  },
  final List<dynamic> l => [for (final x in l) _sorted(x)],
  _ => v,
};

/// SHA-256 (hex) of the canonical JSON of [data]; tombstones hash `null`.
String dataHash(Map<String, Object?>? data) =>
    sha256.convert(utf8.encode(canonicalJson(data))).toString();

/// One synced record: a design, a product, a batch or an allowed setting.
/// [version] grows by one on every change on any device (it continues from
/// the highest version seen), [updatedAt] and [deviceId] break ties. A
/// delete is a tombstone ([deleted], no [data]) so it spreads like an edit.
@immutable
class SyncRecord {
  SyncRecord({
    required this.kind,
    required this.id,
    required this.version,
    required DateTime updatedAt,
    required this.deviceId,
    this.data,
    String? hash,
  }) : updatedAt = updatedAt.toUtc(),
       hash = hash ?? dataHash(data);

  final String kind;
  final String id;
  final int version;
  final DateTime updatedAt;
  final String deviceId;

  /// `null` = deleted (tombstone).
  final Map<String, Object?>? data;
  final String hash;

  bool get deleted => data == null;
  String get key => '$kind/$id';

  /// Last-writer-wins order: higher version, then later [updatedAt], then the
  /// larger device id, then the larger hash. Total and the same on every
  /// device, so all devices pick the same winner.
  int compareTo(SyncRecord o) {
    var c = version.compareTo(o.version);
    if (c != 0) return c;
    c = updatedAt.compareTo(o.updatedAt);
    if (c != 0) return c;
    c = deviceId.compareTo(o.deviceId);
    if (c != 0) return c;
    return hash.compareTo(o.hash);
  }

  /// Same change (same writer, version and content).
  bool sameAs(SyncRecord o) =>
      version == o.version && deviceId == o.deviceId && hash == o.hash && updatedAt == o.updatedAt;

  Map<String, Object?> toJson() => {
    'kind': kind,
    'id': id,
    'v': version,
    'at': updatedAt.toIso8601String(),
    'dev': deviceId,
    'data': data,
  };

  /// The hash is recomputed from the data, never trusted from the sender.
  static SyncRecord fromJson(Map<String, Object?> j) {
    final data = j['data'];
    if (data != null && data is! Map) throw const FormatException('data');
    final kind = j['kind'], id = j['id'], v = j['v'], at = j['at'], dev = j['dev'];
    if (kind is! String || id is! String || v is! num || at is! String || dev is! String) {
      throw const FormatException('record');
    }
    if (v < 1 || kind.isEmpty || id.isEmpty) throw const FormatException('record');
    return SyncRecord(
      kind: kind,
      id: id,
      version: v.toInt(),
      updatedAt: DateTime.parse(at),
      deviceId: dev,
      data: (data as Map?)?.cast<String, Object?>(),
    );
  }

  @override
  bool operator ==(Object other) => other is SyncRecord && other.key == key && sameAs(other);
  @override
  int get hashCode => Object.hash(key, version, deviceId, hash);
}
