// Check for updates in Profile (Ken, 2026-12-26).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:d_garments_app/features/update/app_update.dart';
import 'package:d_garments_app/features/update/update_controller.dart';
import 'package:d_garments_app/features/update/update_popup.dart';
import 'package:d_garments_app/core/theme/app_theme.dart';
import 'package:d_garments_app/core/widgets/skeleton.dart';
import 'package:d_garments_app/l10n/generated/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'admin_test.dart' as a;
import 'output_test.dart' as o;

const _file =
    'https://github.com/pitarde/dinas-garments/releases/download/v1.0.2/dinas-garments.apk';

Map<String, dynamic> release({
  String tag = 'v1.0.2',
  String url = _file,
  String name = 'dinas-garments.apk',
}) => {
  'tag_name': tag,
  'body':
      '- Faster Home\r\n- Bigger text\r\n\r\n---\r\n\r\n- Mas mabilis na Home',
  'assets': [
    {'name': name, 'browser_download_url': url},
  ],
};

/// Only remembers what should be downloaded.
class _Started extends UpdateController {
  _Started(this.opened);
  final List<Uri> opened;
  @override
  Future<void> download(AppUpdate update) async => opened.add(update.url);
}

Future<List<Uri>> openPopup(
  WidgetTester t,
  http.Client client, {
  Locale locale = const Locale('en'),
  Size size = const Size(360, 640),
  bool settle = true,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final opened = <Uri>[];
  await t.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        installedVersionProvider.overrideWith((ref) async => '1.0.1'),
        updateHttpProvider.overrideWithValue(client),
        updateControllerProvider.overrideWith(() => _Started(opened)),
      ],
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
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showUpdateCheck(context),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await t.pump();
  await t.tap(find.text('open'));
  if (settle) {
    await t.pumpAndSettle();
  } else {
    await t.pump();
    await t.pump(const Duration(seconds: 1));
  }
  return opened;
}

http.Client answers(Object body, {int status = 200}) => MockClient(
  (r) async => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  ),
);

void main() {
  test('Newer means a higher number, part by part', () {
    bool newer(String v, String than) =>
        AppUpdate.fromJson(release(tag: v))!.newerThan(than);
    expect(newer('v1.0.2', '1.0.1'), isTrue);
    expect(newer('v1.0.10', '1.0.9'), isTrue);
    expect(newer('v2.0.0', '1.9.9'), isTrue);
    expect(newer('v1.0.1', '1.0.1'), isFalse);
    expect(newer('v1.0.0', '1.0.1'), isFalse);
  });

  test('Only the app file of our own repository is ever opened', () {
    for (final bad in [
      release(url: 'https://evil.example/dinas-garments.apk'),
      release(
        url: 'https://github.com/someone/else/releases/download/v1/dinas-garments.apk',
      ),
      release(url: _file.replaceFirst('https', 'http')),
      release(name: 'other.apk'),
      release(tag: 'test'),
      release(tag: 'v1.0.2/../x'),
      {...release(), 'assets': <Object>[]},
    ]) {
      expect(AppUpdate.fromJson(bad), isNull);
    }
  });

  for (final size in const [Size(360, 640), Size(640, 360)]) {
    testWidgets('A new version: both numbers, what is new, Download ($size)', (
      t,
    ) async {
      final opened = await openPopup(t, answers(release()), size: size);
      expect(find.text('New version available'), findsOneWidget);
      expect(find.text('1.0.2'), findsOneWidget);
      expect(find.text('1.0.1'), findsOneWidget);
      expect(find.text('Faster Home'), findsOneWidget);
      expect(find.text('Mas mabilis na Home'), findsNothing);
      expect(find.textContaining('while you keep working'), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.tap(find.text('Download'));
      await t.pumpAndSettle();
      expect(opened.single.toString(), _file);
      expect(find.byType(Dialog), findsNothing);
    });
  }

  testWidgets('While it checks: a loading circle, no grey shapes', (t) async {
    final answer = Completer<http.Response>();
    await openPopup(t, MockClient((r) => answer.future), settle: false);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(Skeleton), findsNothing);
    answer.complete(http.Response(jsonEncode(release()), 200));
    await t.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('New version available'), findsOneWidget);
  });

  testWidgets('In Filipino, with the Filipino notes', (t) async {
    await openPopup(t, answers(release()), locale: const Locale('fil'));
    expect(find.text('May bagong bersyon'), findsOneWidget);
    expect(find.text('Mas mabilis na Home'), findsOneWidget);
    expect(find.text('Faster Home'), findsNothing);
  });

  testWidgets('Already the newest', (t) async {
    await openPopup(t, answers(release(tag: 'v1.0.1')));
    expect(find.text('You have the newest version (1.0.1).'), findsOneWidget);
    expect(find.text('Download'), findsNothing);
  });

  testWidgets('No internet: says so, and Try again works', (t) async {
    var online = false;
    await openPopup(
      t,
      MockClient((r) async {
        if (!online) throw const SocketException('no internet');
        return http.Response(jsonEncode(release()), 200);
      }),
    );
    expect(find.text('Check for updates'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    online = true;
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();
    expect(find.text('New version available'), findsOneWidget);
  });

  testWidgets('The website can not answer: a plain message, never "newest"', (
    t,
  ) async {
    await openPopup(t, answers({'message': 'limit'}, status: 403));
    expect(find.textContaining('Could not check'), findsOneWidget);
    expect(find.textContaining('newest version'), findsNothing);
  });

  testWidgets('Profile has it, for employees and Dina', (t) async {
    await o.pumpShell(t);
    await t.tap(find.text('Profile'));
    await t.pumpAndSettle();
    expect(find.text('Check for updates'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await a.pumpAdmin(t);
    await t.tap(find.byTooltip('Profile').first);
    await t.pumpAndSettle();
    expect(find.text('Check for updates'), findsOneWidget);
  });
}
