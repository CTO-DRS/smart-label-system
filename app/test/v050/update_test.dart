import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sls_app/app/version.dart';
import 'package:sls_app/features/update/update_providers.dart';
import 'package:sls_app/features/update/update_section.dart';
import 'package:sls_integration/sls_integration.dart';

import '../smart/smart_test_utils.dart';
import '../widgets/harness.dart';

final releases = [
  {
    'tag_name': 'v0.6.0',
    'draft': false,
    'prerelease': true,
    'html_url': 'https://github.com/CTO-DRS/smart-label-system/releases/tag/v0.6.0',
    'body':
        '## الجديد في 0.6.0\n- ربط القوالب بمكتبة المنتجات\n- باركود GS1 لتاريخ الانتهاء والدفعة',
    'assets': [
      for (final f in ['SmartLabel-arm64-v8a.apk', 'SmartLabel-Setup-0.6.0.exe'])
        {
          'name': f,
          'size': 53537273,
          'browser_download_url':
              'https://github.com/CTO-DRS/smart-label-system/releases/download/v0.6.0/$f',
        },
    ],
  },
];

class FakeHttp {
  int calls = 0;
  bool offline = false;
  Future<(int, String)> call(Uri uri, Map<String, String> h) async {
    calls++;
    if (offline) throw const SocketException('offline');
    return (200, jsonEncode(releases));
  }
}

void main() {
  test('appVersion matches pubspec.yaml', () {
    final v = RegExp(
      r'^version:\s*([\d.]+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())![1];
    expect(appVersion, v);
  });

  test('release notes lose their Markdown marks', () {
    expect(plainNotes('## الجديد\n- طابور **الطباعة**\n* `x`'), 'الجديد\n• طابور الطباعة\n• x');
  });

  testWidgets('off by default; on checks once, shows notes and the Windows Setup link', (t) async {
    final http = FakeHttp();
    final opened = <Uri>[];
    var now = DateTime(2026, 12, 18, 10);
    final db = await pumpApp(
      t,
      overrides: [
        updateHttpProvider.overrideWithValue(http.call),
        updateCheckerProvider.overrideWith(
          (ref) => UpdateChecker(
            current: AppVersion.tryParse(appVersion)!,
            target: UpdateTarget.windows,
            get: ref.watch(updateHttpProvider),
          ),
        ),
        updateClockProvider.overrideWithValue(() => now),
        urlOpenerProvider.overrideWithValue((u) async {
          opened.add(u);
          return true;
        }),
      ],
    );
    go(t, '/settings');
    await settle(t);
    await t.ensureVisible(find.byKey(const Key('update-switch')));
    expect(t.widget<SwitchListTile>(find.byKey(const Key('update-switch'))).value, isFalse);
    expect(http.calls, 0, reason: 'never contacts GitHub unless turned on');
    await tapKey(t, 'update-switch');
    await settle(t);
    expect(http.calls, 1);
    expect(find.textContaining('إصدار جديد: \u20660.6.0\u2069 · تجريبي'), findsOneWidget);
    expect(find.textContaining('باركود GS1'), findsOneWidget);
    await tapKey(t, 'update-download');
    expect(opened.single.path, endsWith('/v0.6.0/SmartLabel-Setup-0.6.0.exe'));
    // Turning it off and on again the same day does not ask again.
    await tapKey(t, 'update-switch');
    await tapKey(t, 'update-switch');
    expect(http.calls, 1);
    now = now.add(const Duration(days: 1));
    http.offline = true;
    await tapKey(t, 'update-check');
    await settle(t);
    expect(http.calls, 2);
    expect(find.byKey(const Key('update-failed')), findsOneWidget);
    await disposeApp(t, db);
  });
}
