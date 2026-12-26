// The update inside the app (Ken, 2026-12-26): it downloads while the person
// works, goes on where it stopped, and installs after a tap on Update.
import 'dart:async';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:d_garments_app/core/theme/app_theme.dart';
import 'package:d_garments_app/features/auth/data/models.dart';
import 'package:d_garments_app/features/update/app_update.dart';
import 'package:d_garments_app/features/update/update_controller.dart';
import 'package:d_garments_app/features/update/update_installer.dart';
import 'package:d_garments_app/features/update/update_strip.dart';
import 'package:d_garments_app/l10n/generated/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

final update = AppUpdate(
  version: '1.0.4',
  notes: '',
  url: Uri.parse(
    'https://github.com/pitarde/dinas-garments/releases/download/v1.0.4/dinas-garments.apk',
  ),
);

class FakeInstaller extends UpdateInstaller {
  bool allow = true;
  int settings = 0;
  final installed = <String>[];
  Completer<InstallResult> answer = Completer();
  @override
  Future<bool> allowed() async => allow;
  @override
  Future<void> openSetting() async => settings++;
  @override
  Future<InstallResult> install(String path) {
    installed.add(path);
    return answer.future;
  }
}

/// Holds a state for the strip.
class Fixed extends UpdateController {
  Fixed(this.first);
  final UpdateState first;
  @override
  UpdateState build() {
    super.build();
    return first;
  }

  void put(UpdateState s) => state = s;
}

void main() {
  group('Download', () {
    late Directory dir;
    late List<Map<String, String>> asked;
    late Stream<List<int>> Function(int from) body;
    late FakeInstaller installer;
    final file = List.generate(1000, (i) => i % 251);
    setUp(() {
      dir = Directory.systemTemp.createTempSync('dg_update');
      asked = [];
      installer = FakeInstaller();
      body = (from) => Stream.fromIterable([
        for (var i = from; i < 1000; i += 100)
          file.sublist(i, (i + 100).clamp(0, 1000)),
      ]);
    });
    tearDown(() => dir.deleteSync(recursive: true));

    ProviderContainer open({bool ranges = true}) {
      final c = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          installedVersionProvider.overrideWith((ref) async => '1.0.3'),
          updateFolderProvider.overrideWithValue(() async => dir),
          updateInstallerProvider.overrideWithValue(installer),
          updateHttpProvider.overrideWithValue(
            MockClient.streaming((r, _) async {
              asked.add(r.headers);
              final range = ranges ? r.headers['Range'] : null;
              final from = range == null
                  ? 0
                  : int.parse(range.replaceAll(RegExp(r'\D'), ''));
              return http.StreamedResponse(
                body(from),
                range == null ? 200 : 206,
                contentLength: 1000 - from,
              );
            }),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    List<String> names() =>
        [for (final f in dir.listSync()) f.uri.pathSegments.last]..sort();

    test('counts up, then it is ready with the whole file', () async {
      final c = open();
      final seen = <int?>[];
      c.listen(updateControllerProvider, (_, s) {
        if (s is UpdateDownloading) seen.add(s.percent);
      });
      await c.read(updateControllerProvider.notifier).download(update);
      final s = c.read(updateControllerProvider) as UpdateReady;
      expect(s.version, '1.0.4');
      expect(File(s.path).readAsBytesSync(), file);
      expect(seen, [0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100]);
      expect(names(), ['dinas-garments-1.0.4.apk']);
    });

    for (final ranges in [true, false]) {
      test(
        'internet gone: Try again gets the rest (ranges: $ranges)',
        () async {
          final c = open(ranges: ranges);
          final whole = body;
          body = (from) async* {
            yield file.sublist(0, 400);
            throw const SocketException('gone');
          };
          final ctrl = c.read(updateControllerProvider.notifier);
          await ctrl.download(update);
          final s = c.read(updateControllerProvider) as UpdateStopped;
          expect(s.error, AppError.noInternet);
          body = whole;
          await ctrl.tryAgain();
          expect(asked.last['Range'], 'bytes=400-');
          final ready = c.read(updateControllerProvider) as UpdateReady;
          expect(File(ready.path).readAsBytesSync(), file);
        },
      );
    }

    test('a file that ends too early is never offered', () async {
      final c = open();
      body = (_) => Stream.value(file.sublist(0, 999));
      await c.read(updateControllerProvider.notifier).download(update);
      expect(c.read(updateControllerProvider), isA<UpdateStopped>());
      expect(names(), ['dinas-garments-1.0.4.apk.part']);
    });

    test('stopped by the person: quiet, and nothing goes on', () async {
      final c = open();
      final gate = StreamController<List<int>>();
      body = (_) => gate.stream;
      final ctrl = c.read(updateControllerProvider.notifier);
      final done = ctrl.download(update);
      gate.add(file.sublist(0, 100));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      ctrl.hide();
      gate.add(file.sublist(100, 200));
      await done;
      expect(c.read(updateControllerProvider), isA<UpdateIdle>());
      unawaited(gate.close());
    });

    test(
      'opened again: a downloaded update is offered, old files go',
      () async {
        for (final n in [
          'dinas-garments-1.0.3.apk',
          'dinas-garments-1.0.4.apk',
          'dinas-garments-1.0.2.apk.part',
          'dinas-garments-1.0.5.apk.part',
        ]) {
          File('${dir.path}/$n').writeAsBytesSync([1]);
        }
        final c = open();
        await c.read(updateControllerProvider.notifier).restore();
        expect(
          (c.read(updateControllerProvider) as UpdateReady).version,
          '1.0.4',
        );
        expect(names(), [
          'dinas-garments-1.0.4.apk',
          'dinas-garments-1.0.5.apk.part',
        ]);
      },
    );

    test('Update: allow once, back in the app it installs by itself', () async {
      installer.allow = false;
      final c = open();
      final ctrl = c.read(updateControllerProvider.notifier);
      await ctrl.download(update);
      await ctrl.install();
      expect((c.read(updateControllerProvider) as UpdateReady).mustAllow, true);
      expect(installer.settings, 0); // first the reason, then the setting
      await ctrl.install();
      expect(installer.settings, 1);
      await ctrl.resumed(); // came back without allowing
      expect(installer.installed, isEmpty);
      installer.allow = true;
      unawaited(ctrl.resumed());
      await Future<void>.delayed(Duration.zero);
      expect(c.read(updateControllerProvider), isA<UpdateInstalling>());
      expect(installer.installed.single, endsWith('dinas-garments-1.0.4.apk'));
      installer.answer.complete(InstallResult.cancelled);
      await Future<void>.delayed(Duration.zero);
      final s = c.read(updateControllerProvider) as UpdateReady;
      expect((s.problem, s.mustAllow), (null, false));
    });
  });

  Future<Fixed> pumpStrip(
    WidgetTester t,
    UpdateState state, {
    Size size = const Size(360, 640),
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.view.padding = const FakeViewPadding(top: 24);
    addTearDown(t.view.reset);
    final fixed = Fixed(state);
    await t.pumpWidget(
      ProviderScope(
        overrides: [updateControllerProvider.overrideWith(() => fixed)],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: UpdateStrip(child: child!),
          ),
          home: Scaffold(
            appBar: AppBar(title: const Text('Page')),
            body: const TextField(),
            bottomNavigationBar: const SizedBox(
              height: 60,
              child: Text('tabs'),
            ),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 400));
    return fixed;
  }

  testWidgets(
    'The page stays usable, keeps what was typed, nothing is covered',
    (t) async {
      final c = await pumpStrip(t, const UpdateIdle());
      final tabs = t.getRect(find.text('tabs'));
      final before = t.getRect(find.byType(AppBar));
      expect(before.top, 0);
      await t.enterText(find.byType(TextField), 'typed');
      c.put(const UpdateDownloading('1.0.4', 45));
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Downloading update 1.0.4 · 45%'), findsOneWidget);
      expect(
        t
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        .45,
      );
      expect(find.text('typed'), findsOneWidget);
      expect(t.getRect(find.text('tabs')), tabs);
      expect(
        t.getRect(find.byType(AppBar)).top,
        greaterThanOrEqualTo(
          t.getRect(find.byType(LinearProgressIndicator)).bottom,
        ),
      );
      await t.enterText(find.byType(TextField), 'more');
      await t.tap(find.bySemanticsLabel('Stop the download'));
      await t.pumpAndSettle();
      expect(t.getRect(find.byType(AppBar)), before);
      expect(find.text('more'), findsOneWidget);
    },
  );

  for (final size in const [Size(320, 568), Size(640, 360)]) {
    for (final locale in const [Locale('en'), Locale('fil')]) {
      testWidgets('Every message fits $size $locale with large text', (
        t,
      ) async {
        final c = await pumpStrip(
          t,
          const UpdateReady('1.0.4', 'x'),
          size: size,
          locale: locale,
          textScale: 1.5,
        );
        for (final s in const [
          UpdateDownloading('1.0.4', null),
          UpdateStopped('1.0.4', AppError.noInternet),
          UpdateStopped('1.0.4', AppError.generic),
          UpdateReady('1.0.4', 'x', mustAllow: true),
          UpdateReady('1.0.4', 'x', problem: InstallResult.noSpace),
          UpdateReady('1.0.4', 'x', problem: InstallResult.failed),
          UpdateInstalling('1.0.4'),
        ]) {
          c.put(s);
          await t.pump();
          await t.pump(const Duration(milliseconds: 400));
          expect(t.takeException(), isNull, reason: '$s');
        }
      });
    }
  }
}
