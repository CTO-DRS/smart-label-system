import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';

/// One language file of an OCR pack, pinned by size and SHA-256.
@immutable
class OcrPackFile {
  const OcrPackFile({
    required this.name,
    required this.url,
    required this.bytes,
    required this.sha256,
  });
  final String name, url, sha256;
  final int bytes;
}

/// A set of Tesseract language files that are downloaded together.
@immutable
class OcrPack {
  const OcrPack({required this.id, required this.languages, required this.files});
  final String id;

  /// Tesseract `init` language string, e.g. `ara+eng`.
  final String languages;
  final List<OcrPackFile> files;
  int get totalBytes => files.fold(0, (a, f) => a + f.bytes);
}

/// tessdata_fast commit the files are pinned to (Apache-2.0,
/// https://github.com/tesseract-ocr/tessdata_fast). Sizes and hashes were
/// measured on the downloaded files (17 Dec 2026).
const tessdataFastCommit = '87416418657359cb625c412a48b6e1d6d41c29bd';
const _raw = 'https://raw.githubusercontent.com/tesseract-ocr/tessdata_fast/$tessdataFastCommit';

/// Arabic + English (Latin digits, prices, codes) for Tesseract 5 LSTM.
const arabicOcrPack = OcrPack(
  id: 'tessdata_fast-ara-eng',
  languages: 'ara+eng',
  files: [
    OcrPackFile(
      name: 'ara.traineddata',
      url: '$_raw/ara.traineddata',
      bytes: 1432056,
      sha256: 'e3206d3dc87fd50c24a0fb9f01838615911d25168f4e64415244b67d2bb3e729',
    ),
    OcrPackFile(
      name: 'eng.traineddata',
      url: '$_raw/eng.traineddata',
      bytes: 4113088,
      sha256: '7d4322bd2a7749724879683fc3912cb542f19906c83bcc1a52132556427170b2',
    ),
  ],
);

/// A response body with its status, as [PackHttp] returns it.
class PackHttpResponse {
  PackHttpResponse(this.statusCode, this.body);
  final int statusCode;
  final Stream<List<int>> body;
}

/// The only network call the pack manager makes (a fake in tests).
abstract interface class PackHttp {
  Future<PackHttpResponse> get(Uri url);
}

/// `dart:io` [HttpClient]; follows redirects.
class IoPackHttp implements PackHttp {
  IoPackHttp({this.timeout = const Duration(seconds: 30)});
  final Duration timeout;
  @override
  Future<PackHttpResponse> get(Uri url) async {
    final c = HttpClient()..connectionTimeout = timeout;
    final res = await (await c.getUrl(url)).close();
    return PackHttpResponse(res.statusCode, res.timeout(timeout).transform(_closing(c)));
  }

  static StreamTransformer<List<int>, List<int>> _closing(HttpClient c) =>
      StreamTransformer.fromHandlers(
        handleDone: (sink) {
          c.close();
          sink.close();
        },
      );
}

enum OcrPackState { notInstalled, partial, installed }

/// Why an install failed: `http_<status>`, `size`, `checksum`, `cancelled`.
class OcrPackException implements Exception {
  OcrPackException(this.code, [this.detail = '']);
  final String code, detail;
  @override
  String toString() => 'OcrPackException($code) $detail';
}

/// Set [cancelled] to stop an install between chunks.
class OcrCancel {
  bool cancelled = false;
}

/// Downloads an [OcrPack] on request into `<root>/tessdata/`, which is the
/// layout Tesseract's `init(dataPath)` expects ([dataPath] = root). Each file
/// is streamed to `<name>.part` while it is hashed, checked against the
/// pinned size and SHA-256, and only then renamed; a `<name>.sha256` marker
/// records the verified hash. Nothing is downloaded unless [install] is
/// called, and nothing is bundled in the app. Pure Dart (`dart:io`).
class OcrPackManager {
  OcrPackManager({required this.root, required this.http, this.pack = arabicOcrPack});
  final Directory root;
  final PackHttp http;
  final OcrPack pack;

  String get dataPath => root.path;
  Directory get tessdata => Directory('${root.path}/tessdata');
  File _file(OcrPackFile f) => File('${tessdata.path}/${f.name}');
  File _marker(OcrPackFile f) => File('${tessdata.path}/${f.name}.sha256');

  Future<bool> _ok(OcrPackFile f) async {
    final file = _file(f), m = _marker(f);
    if (!await file.exists() || !await m.exists()) return false;
    return await file.length() == f.bytes && (await m.readAsString()).trim() == f.sha256;
  }

  Future<OcrPackState> state() async {
    var n = 0;
    for (final f in pack.files) {
      if (await _ok(f)) n++;
    }
    if (n == pack.files.length) return OcrPackState.installed;
    return n == 0 ? OcrPackState.notInstalled : OcrPackState.partial;
  }

  /// Downloads the missing files. [onProgress] gets bytes done / total for
  /// the whole pack (files already installed count as done).
  Future<void> install({void Function(int done, int total)? onProgress, OcrCancel? cancel}) async {
    await tessdata.create(recursive: true);
    var done = 0;
    for (final f in pack.files) {
      if (await _ok(f)) {
        done += f.bytes;
        onProgress?.call(done, pack.totalBytes);
        continue;
      }
      final part = File('${_file(f).path}.part');
      final res = await http.get(Uri.parse(f.url));
      if (res.statusCode != 200) {
        await res.body.drain<void>().catchError((_) {});
        throw OcrPackException('http_${res.statusCode}', f.name);
      }
      final out = part.openWrite();
      final digest = _DigestSink();
      final hasher = sha256.startChunkedConversion(digest);
      var got = 0;
      try {
        await for (final chunk in res.body) {
          if (cancel?.cancelled ?? false) throw OcrPackException('cancelled');
          got += chunk.length;
          if (got > f.bytes) throw OcrPackException('size', '${f.name}: > ${f.bytes}');
          hasher.add(chunk);
          out.add(chunk);
          onProgress?.call(done + got, pack.totalBytes);
        }
        hasher.close();
        await out.close();
      } on Object {
        await out.close().catchError((_) {});
        if (await part.exists()) await part.delete();
        rethrow;
      }
      if (got != f.bytes) {
        await part.delete();
        throw OcrPackException('size', '${f.name}: $got != ${f.bytes}');
      }
      final hex = digest.value.toString();
      if (hex != f.sha256) {
        await part.delete();
        throw OcrPackException('checksum', f.name);
      }
      await part.rename(_file(f).path);
      await _marker(f).writeAsString(hex);
      done += f.bytes;
    }
  }

  /// Re-hashes the installed files; drops any that no longer match.
  Future<bool> verify() async {
    var all = true;
    for (final f in pack.files) {
      final file = _file(f);
      final ok =
          await file.exists() && (await sha256.bind(file.openRead()).first).toString() == f.sha256;
      if (!ok) {
        all = false;
        if (await file.exists()) await file.delete();
        if (await _marker(f).exists()) await _marker(f).delete();
      }
    }
    return all;
  }

  Future<void> remove() async {
    if (await tessdata.exists()) await tessdata.delete(recursive: true);
  }
}

class _DigestSink implements Sink<Digest> {
  late Digest value;
  @override
  void add(Digest data) => value = data;
  @override
  void close() {}
}
