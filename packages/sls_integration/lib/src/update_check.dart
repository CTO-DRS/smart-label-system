import 'dart:convert';

import 'package:meta/meta.dart';

/// `major.minor.patch[-pre]` from a tag such as `v0.5.0` or `v0.3.0-phase3`.
@immutable
class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.major, this.minor, this.patch, [this.pre = '']);
  final int major, minor, patch;

  /// Pre-release text; a pre-release sorts before the same release.
  final String pre;

  static AppVersion? tryParse(String s) {
    final m = RegExp(
      r'^v?(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z.-]+))?(?:\+.*)?$',
    ).firstMatch(s.trim());
    if (m == null) return null;
    return AppVersion(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!), m[4] ?? '');
  }

  @override
  int compareTo(AppVersion o) {
    for (final d in [major - o.major, minor - o.minor, patch - o.patch]) {
      if (d != 0) return d.sign;
    }
    if (pre == o.pre) return 0;
    if (pre.isEmpty) return 1;
    if (o.pre.isEmpty) return -1;
    return pre.compareTo(o.pre).sign;
  }

  bool operator >(AppVersion o) => compareTo(o) > 0;

  @override
  bool operator ==(Object other) => other is AppVersion && compareTo(other) == 0;
  @override
  int get hashCode => Object.hash(major, minor, patch, pre);
  @override
  String toString() => '$major.$minor.$patch${pre.isEmpty ? '' : '-$pre'}';
}

/// Which download fits this install.
enum UpdateTarget { androidArm64, androidArm32, androidX64, windows, other }

/// A newer release, with the file for this device when there is one.
@immutable
class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.tag,
    required this.notes,
    required this.pageUrl,
    this.assetName,
    this.assetUrl,
    this.assetSize,
    this.prerelease = false,
  });
  final AppVersion version;
  final String tag;

  /// Release body (Markdown; the project writes it in Arabic).
  final String notes;
  final String pageUrl;
  final String? assetName, assetUrl;
  final int? assetSize;
  final bool prerelease;

  /// Where «تنزيل» goes: the matching file, else the release page.
  String get downloadUrl => assetUrl ?? pageUrl;
}

/// The outcome of one check.
enum UpdateStatus { available, upToDate, failed }

@immutable
class UpdateResult {
  const UpdateResult(this.status, [this.info]);
  final UpdateStatus status;

  /// Set when [status] is [UpdateStatus.available].
  final UpdateInfo? info;
}

/// GET [uri] → (status, body). Injected: dart:io in the app, fakes in tests.
typedef HttpGet = Future<(int, String)> Function(Uri uri, Map<String, String> headers);

/// Opt-in update check against the GitHub releases API (no key, no install).
///
/// Uses `GET /repos/{owner}/{repo}/releases`, because `/releases/latest`
/// skips pre-releases and every release of this project is one so far
/// (GitHub REST docs, "Get the latest release"). Drafts are ignored. At most
/// one check a day; any failure (offline, rate limit, bad JSON) is silent.
class UpdateChecker {
  UpdateChecker({
    required this.current,
    required this.target,
    required this.get,
    this.owner = 'CTO-DRS',
    this.repo = 'smart-label-system',
    this.interval = const Duration(days: 1),
  }) : assert(repo != 'fatoora');

  final AppVersion current;
  final UpdateTarget target;
  final HttpGet get;
  final String owner, repo;
  final Duration interval;

  Uri get releasesUri =>
      Uri.https('api.github.com', '/repos/$owner/$repo/releases', {'per_page': '10'});

  /// False when the last attempt (successful or not) was under [interval] ago.
  bool due(DateTime now, DateTime? lastAttempt) =>
      lastAttempt == null || now.difference(lastAttempt) >= interval;

  /// The newest release above [current]; [UpdateStatus.failed] when offline,
  /// rate limited or the answer is not a releases list. Never throws.
  Future<UpdateResult> check() async {
    final (int, String) res;
    try {
      res = await get(releasesUri, const {
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
        'User-Agent': 'SmartLabelSystem-update-check',
      });
    } on Object {
      return const UpdateResult(UpdateStatus.failed);
    }
    if (res.$1 != 200) return const UpdateResult(UpdateStatus.failed);
    final Object? json;
    try {
      json = jsonDecode(res.$2);
    } on FormatException {
      return const UpdateResult(UpdateStatus.failed);
    }
    if (json is! List) return const UpdateResult(UpdateStatus.failed);
    final info = newest(json);
    return info == null
        ? const UpdateResult(UpdateStatus.upToDate)
        : UpdateResult(UpdateStatus.available, info);
  }

  /// Picks from a decoded releases list (public for tests).
  UpdateInfo? newest(Object? json) {
    if (json is! List) return null;
    UpdateInfo? best;
    for (final r in json) {
      if (r is! Map || r['draft'] == true) continue;
      final tag = r['tag_name'];
      final v = tag is String ? AppVersion.tryParse(tag) : null;
      if (v == null || !(v > current) || (best != null && !(v > best.version))) continue;
      final asset = _assetFor(r['assets']);
      best = UpdateInfo(
        version: v,
        tag: tag as String,
        notes: (r['body'] as String? ?? '').trim(),
        pageUrl: r['html_url'] as String? ?? 'https://github.com/$owner/$repo/releases',
        assetName: asset?['name'] as String?,
        assetUrl: asset?['browser_download_url'] as String?,
        assetSize: (asset?['size'] as num?)?.toInt(),
        prerelease: r['prerelease'] == true,
      );
    }
    return best;
  }

  /// Per-ABI APK on Android (universal or any APK as a fallback for older
  /// releases), the Setup exe on Windows.
  Map<Object?, Object?>? _assetFor(Object? assets) {
    if (assets is! List) return null;
    final list = [
      for (final a in assets)
        if (a is Map && a['name'] is String && a['browser_download_url'] is String) a,
    ];
    Map<Object?, Object?>? named(bool Function(String n) f) =>
        list.where((a) => f((a['name'] as String).toLowerCase())).firstOrNull;
    return switch (target) {
      UpdateTarget.androidArm64 => named((n) => n.endsWith('arm64-v8a.apk')) ?? _anyApk(named),
      UpdateTarget.androidArm32 => named((n) => n.endsWith('armeabi-v7a.apk')) ?? _anyApk(named),
      UpdateTarget.androidX64 => named((n) => n.endsWith('x86_64.apk')) ?? _anyApk(named),
      UpdateTarget.windows => named((n) => n.contains('setup') && n.endsWith('.exe')),
      UpdateTarget.other => null,
    };
  }

  static Map<Object?, Object?>? _anyApk(Map<Object?, Object?>? Function(bool Function(String)) f) =>
      f((n) => n.endsWith('universal.apk')) ??
      f((n) => n.endsWith('.apk') && !RegExp(r'(arm|x86)').hasMatch(n));
}
