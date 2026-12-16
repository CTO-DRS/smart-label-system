/// Strict, path-aware readers for untrusted JSON maps.
///
/// Every failure throws a [FormatException] whose message names the JSON
/// path, so corrupt files are rejected with a precise reason instead of
/// producing half-initialized objects.
class JsonReader {
  JsonReader(this.map, [this.path = r'$']);

  factory JsonReader.of(Object? value, String path) {
    if (value is Map<String, Object?>) return JsonReader(value, path);
    if (value is Map) {
      return JsonReader(value.map((k, v) => MapEntry(k.toString(), v)), path);
    }
    throw FormatException('$path: expected object');
  }

  final Map<String, Object?> map;
  final String path;

  Never _fail(String key, String what) => throw FormatException('$path.$key: $what');

  bool has(String key) => map.containsKey(key) && map[key] != null;

  String str(String key, {int maxLength = 100000}) {
    final v = map[key];
    if (v is! String) _fail(key, 'expected string');
    if (v.length > maxLength) _fail(key, 'string too long');
    return v;
  }

  String? strOrNull(String key, {int maxLength = 100000}) =>
      has(key) ? str(key, maxLength: maxLength) : null;

  int integer(String key) {
    final v = map[key];
    if (v is int) return v;
    if (v is double && v.isFinite && v == v.roundToDouble()) return v.toInt();
    _fail(key, 'expected integer');
  }

  int intOr(String key, int fallback) => has(key) ? integer(key) : fallback;

  int? intOrNull(String key) => has(key) ? integer(key) : null;

  double number(String key) {
    final v = map[key];
    if (v is num && v.isFinite) return v.toDouble();
    _fail(key, 'expected finite number');
  }

  double numOr(String key, double fallback) => has(key) ? number(key) : fallback;

  bool boolean(String key, {bool fallback = false}) {
    if (!has(key)) return fallback;
    final v = map[key];
    if (v is! bool) _fail(key, 'expected boolean');
    return v;
  }

  T enumValue<T extends Enum>(String key, List<T> values, {T? fallback}) {
    if (!has(key) && fallback != null) return fallback;
    final name = str(key, maxLength: 64);
    for (final v in values) {
      if (v.name == name) return v;
    }
    _fail(key, 'unknown value "$name"');
  }

  JsonReader object(String key) => JsonReader.of(map[key], '$path.$key');

  JsonReader? objectOrNull(String key) => has(key) ? object(key) : null;

  List<Object?> list(String key, {int maxLength = 100000}) {
    final v = map[key];
    if (v is! List) _fail(key, 'expected array');
    if (v.length > maxLength) _fail(key, 'array too long');
    return v;
  }

  List<Object?> listOrEmpty(String key, {int maxLength = 100000}) =>
      has(key) ? list(key, maxLength: maxLength) : const [];
}
