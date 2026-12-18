import 'dart:convert';
import 'dart:io';

import 'package:sls_integration/sls_integration.dart';
import 'package:test/test.dart';

Map<String, Object?> release(
  String tag, {
  bool draft = false,
  bool pre = true,
  List<String>? files,
}) => {
  'tag_name': tag,
  'draft': draft,
  'prerelease': pre,
  'html_url': 'https://github.com/CTO-DRS/smart-label-system/releases/tag/$tag',
  'body': '## الجديد\n- طابور الطباعة',
  'assets': [
    for (final f
        in files ??
            [
              'SmartLabel-arm64-v8a.apk',
              'SmartLabel-armeabi-v7a.apk',
              'SmartLabel-x86_64.apk',
              'SmartLabel-Setup-${tag.substring(1)}.exe',
              'SHA256SUMS.txt',
            ])
      {
        'name': f,
        'size': 1000,
        'browser_download_url':
            'https://github.com/CTO-DRS/smart-label-system/releases/download/$tag/$f',
      },
  ],
};

UpdateChecker checker(UpdateTarget t, HttpGet get, {String current = '0.5.0'}) =>
    UpdateChecker(current: AppVersion.tryParse(current)!, target: t, get: get);

HttpGet serve(Object json, {int status = 200}) => (uri, headers) async {
  expect(
    uri.toString(),
    'https://api.github.com/repos/CTO-DRS/smart-label-system/releases?per_page=10',
  );
  expect(headers['User-Agent'], isNotEmpty);
  return (status, jsonEncode(json));
};

void main() {
  test('versions: numeric order, pre-release before release, tags with v', () {
    AppVersion v(String s) => AppVersion.tryParse(s)!;
    expect(v('v0.10.0') > v('v0.9.9'), isTrue);
    expect(v('0.5.0') > v('0.5.0-rc1'), isTrue);
    expect(v('v0.3.0-phase3').toString(), '0.3.0-phase3');
    expect(v('0.5.0+5'), v('0.5.0'));
    expect(AppVersion.tryParse('latest'), isNull);
  });

  test('newest release above the current one, with the per-ABI APK', () async {
    final list = [
      release('v0.6.0-beta'),
      release('v0.7.0', draft: true),
      release('v0.5.1'),
      release('v0.4.0', files: ['app-release.apk']),
    ];
    final u = (await checker(UpdateTarget.androidArm64, serve(list)).check()).info!;
    expect(u.version.toString(), '0.6.0-beta', reason: 'drafts ignored, pre-releases count');
    expect(u.assetName, 'SmartLabel-arm64-v8a.apk');
    expect(u.downloadUrl, endsWith('/v0.6.0-beta/SmartLabel-arm64-v8a.apk'));
    expect(u.notes, contains('طابور الطباعة'));
    final w = (await checker(UpdateTarget.windows, serve(list)).check()).info!;
    expect(w.assetName, 'SmartLabel-Setup-0.6.0-beta.exe');
    final x = (await checker(UpdateTarget.androidX64, serve(list)).check()).info!;
    expect(x.assetName, 'SmartLabel-x86_64.apk');
    final arm = (await checker(UpdateTarget.androidArm32, serve(list)).check()).info!;
    expect(arm.assetName, 'SmartLabel-armeabi-v7a.apk');
  });

  test('older releases: universal APK fallback, else the release page', () async {
    final list = [
      release('v0.6.0', files: ['app-release.apk', 'notes.txt']),
    ];
    final a = (await checker(UpdateTarget.androidArm64, serve(list)).check()).info!;
    expect(a.assetName, 'app-release.apk');
    final w = (await checker(UpdateTarget.windows, serve(list)).check()).info!;
    expect(w.assetUrl, isNull);
    expect(w.downloadUrl, 'https://github.com/CTO-DRS/smart-label-system/releases/tag/v0.6.0');
  });

  test('up to date, offline, rate limited or bad JSON: a status, never a throw', () async {
    Future<UpdateStatus> st(HttpGet g) async =>
        (await checker(UpdateTarget.windows, g).check()).status;
    expect(await st(serve([release('v0.5.0')])), UpdateStatus.upToDate);
    expect(await st(serve([], status: 403)), UpdateStatus.failed);
    expect(await st((u, h) async => throw const SocketException('offline')), UpdateStatus.failed);
    expect(await st((u, h) async => (200, '{not json')), UpdateStatus.failed);
    expect(await st((u, h) async => (200, '{}')), UpdateStatus.failed);
  });

  test('at most once a day', () {
    final c = checker(UpdateTarget.windows, serve([]));
    final now = DateTime.utc(2026, 12, 18, 12);
    expect(c.due(now, null), isTrue);
    expect(c.due(now, now.subtract(const Duration(hours: 23))), isFalse);
    expect(c.due(now, now.subtract(const Duration(hours: 24))), isTrue);
  });
}
