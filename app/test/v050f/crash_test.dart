import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sls_app/app/app.dart';
import 'package:sls_app/app/router.dart';
import 'package:sls_app/data/repositories/settings_repository.dart';
import 'package:sls_app/shared/crash/crash_reporter.dart';
import 'package:sls_app/shared/crash/crash_scrubber.dart';
import 'package:sls_app/shared/crash/crash_store.dart';
import 'package:sls_app/shared/files/file_access.dart';

import '../phase4/fakes.dart';
import '../widgets/harness.dart';

void main() {
  group('scrubber', () {
    test('removes label text, paths, IPs, e-mails, URLs and long numbers', () {
      const raw =
          'FormatException: bad cell "حليب طازج 1 لتر" in C:\\Users\\Ahmed\\Documents\\SmartLabel\\a.csv '
          "and '/home/sara/x.slabel' at 192.168.1.20:9100 or fe80::1:2:3 for ali@example.com "
          'barcode 6281007031233 file:///data/user/0/x https://example.com/a?b=1 '
          'سعر الرف /storage/emulated/0/Download/p.xlsx';
      final s = scrubCrashText(raw);
      for (final leaked in [
        'حليب',
        'سعر',
        'Ahmed',
        'sara',
        '192.168',
        'fe80',
        'ali@',
        '6281007031233',
        '/data/user',
        'example.com',
        'emulated',
        'Download',
      ]) {
        expect(s, isNot(contains(leaked)), reason: s);
      }
      expect(s, contains('FormatException'));
      expect(s, contains('‹ip›'));
      expect(s, contains('‹path›'));
    });

    test('keeps code locations useful', () {
      const st =
          '#0      Foo.bar (package:sls_app/features/x/y.dart:123:45)\n'
          '#1      _rootRun (dart:async/zone.dart:1525:13)';
      expect(scrubCrashText(st), st);
    });
  });

  group('store', () {
    CrashReport r(int i) => CrashReport(
      at: DateTime.utc(2026, 12, 19, 10, i),
      source: 'zone',
      type: 'StateError',
      message: 'm$i',
      stack: '',
      appVersion: '0.5.0',
      platform: 'test',
    );

    test('file store keeps the newest 20 and survives a damaged file', () {
      final dir = Directory.systemTemp.createTempSync('crash');
      addTearDown(() => dir.deleteSync(recursive: true));
      final f = File('${dir.path}/crash_reports.json');
      final store = FileCrashStore(f);
      for (var i = 0; i < 25; i++) {
        store.add(r(i));
      }
      final all = store.load();
      expect(all, hasLength(CrashStore.capacity));
      expect(all.first.message, 'm24');
      expect(all.last.message, 'm5');
      f.writeAsStringSync('{not json');
      expect(store.load(), isEmpty);
      store.add(r(1));
      expect(store.load().single.message, 'm1');
      store.clear();
      expect(f.existsSync(), isFalse);
    });

    test('memory store rotates too', () {
      final m = MemoryCrashStore();
      for (var i = 0; i < 30; i++) {
        m.add(r(i));
      }
      expect(m.load(), hasLength(20));
    });
  });

  group('reporter', () {
    test('scrubs, caps the stack and respects the opt-out', () {
      final rep = CrashReporter(MemoryCrashStore(), platform: 'test');
      final st = StackTrace.fromString(
        List.generate(100, (i) => '#$i x (package:a/b.dart:$i:1)').join('\n'),
      );
      expect(
        rep.record(StateError('price "١٢٫٥ ريال" for 6281007031233'), st, source: 'zone'),
        isTrue,
      );
      final c = rep.store.load().single;
      expect(c.type, 'StateError');
      expect(c.message, isNot(contains('ريال')));
      expect(c.message, isNot(contains('6281007031233')));
      expect(c.stack.split('\n'), hasLength(CrashReporter.maxStackLines));
      expect(c.toText(), contains('app: 0.5.0'));
      rep.enabled = false;
      expect(rep.record(StateError('x'), null, source: 'zone'), isFalse);
      expect(rep.store.load(), hasLength(1));
    });

    test('install() routes Flutter and platform errors to the store', () {
      final oldFlutter = FlutterError.onError;
      final oldPlatform = PlatformDispatcher.instance.onError;
      addTearDown(() {
        FlutterError.onError = oldFlutter;
        PlatformDispatcher.instance.onError = oldPlatform;
      });
      final seen = <FlutterErrorDetails>[];
      FlutterError.onError = seen.add;
      final rep = CrashReporter(MemoryCrashStore(), platform: 'test')..install();
      FlutterError.onError!(
        FlutterErrorDetails(exception: StateError('a'), stack: StackTrace.current),
      );
      FlutterError.onError!(FlutterErrorDetails(exception: StateError('quiet'), silent: true));
      expect(PlatformDispatcher.instance.onError!(ArgumentError('b'), StackTrace.current), isTrue);
      FlutterError.onError = oldFlutter;
      PlatformDispatcher.instance.onError = oldPlatform;
      expect(seen, hasLength(2), reason: 'previous handler still runs');
      expect(rep.store.load().map((e) => e.source), ['platform', 'flutter']);
    });
  });

  group('UI', () {
    testWidgets('list, expand, copy, save and clear; settings switch persists', (t) async {
      final rep = CrashReporter(MemoryCrashStore(), platform: 'android 14');
      rep.record(StateError('bad "ملصق"'), StackTrace.current, source: 'flutter');
      final files = FakeFileAccess();
      String? copied;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
        if (c.method == 'Clipboard.setData') copied = (c.arguments as Map)['text'] as String;
        return null;
      });
      final db = await pumpApp(
        t,
        size: const Size(412, 915),
        overrides: [
          crashReporterProvider.overrideWithValue(rep),
          fileAccessProvider.overrideWithValue(files),
        ],
      );
      final router = ProviderScope.containerOf(t.element(find.byType(SlsApp))).read(routerProvider);
      router.go(Routes.crashes);
      await settle(t);
      expect(find.text('تقارير الأعطال'), findsWidgets);
      await t.tap(find.byKey(const Key('crash-0')));
      await settle(t);
      await t.tap(find.byKey(const Key('crash-copy-0')));
      await settle(t);
      expect(copied, contains('StateError'));
      expect(copied, isNot(contains('ملصق')));
      await t.tap(find.byKey(const Key('crash-save-0')));
      await settle(t);
      expect(files.saved.single.name, startsWith('sls-crash-'));
      expect(utf8.decode(files.saved.single.bytes), contains('android 14'));
      await t.tap(find.byKey(const Key('crash-clear')));
      await settle(t);
      await t.tap(find.text('حذف كل التقارير').last);
      await settle(t);
      expect(find.text('لا توجد تقارير أعطال.'), findsOneWidget);

      router.go(Routes.settings);
      await settle(t);
      await t.scrollUntilVisible(
        find.byKey(const Key('crash-enabled')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      // The switch may sit under the bottom navigation bar on a phone.
      t.widget<SwitchListTile>(find.byKey(const Key('crash-enabled'))).onChanged!(false);
      await settle(t);
      expect(rep.enabled, isFalse);
      expect(
        await t.runAsync(() => SettingsRepository(db).readBool(CrashReporter.settingsKey)),
        isFalse,
      );
      await disposeApp(t, db);
    });
  });
}
