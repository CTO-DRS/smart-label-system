import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_integration/sls_integration.dart';

/// Reads one product from Open Food Facts (free, no key). Called only when
/// the user turned the lookup on in settings; sends nothing but the code.
/// Docs: https://openfoodfacts.github.io/openfoodfacts-server/api/
abstract class OffClient {
  /// `null` when not found; throws on network errors.
  Future<OffProduct?> lookup(String code);
}

class HttpOffClient implements OffClient {
  HttpOffClient({this.timeout = const Duration(seconds: 8)});
  final Duration timeout;

  @override
  Future<OffProduct?> lookup(String code) async {
    final uri = OpenFoodFacts.productUri(code);
    if (uri == null) return null;
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final req = await client.getUrl(uri).timeout(timeout);
      req.headers.set(HttpHeaders.userAgentHeader, OpenFoodFacts.userAgent);
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final res = await req.close().timeout(timeout);
      final body = await res.transform(utf8.decoder).join().timeout(timeout);
      if (res.statusCode == 404) return null;
      if (res.statusCode != 200) throw HttpException('OFF ${res.statusCode}');
      final json = jsonDecode(body);
      return json is Map ? OpenFoodFacts.parse(json.cast<String, Object?>()) : null;
    } finally {
      client.close(force: true);
    }
  }
}

final offClientProvider = Provider<OffClient>((ref) => HttpOffClient());
