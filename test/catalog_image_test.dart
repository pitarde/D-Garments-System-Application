// Images of styles and operations: View, zoom, move, "No image yet"
// (Ken, 2026-12-26).
import 'dart:io';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:d_garments_app/core/theme/app_theme.dart';
import 'package:d_garments_app/features/auth/data/models.dart';
import 'package:d_garments_app/features/catalog_image/catalog_image_store.dart';
import 'package:d_garments_app/features/catalog_image/catalog_image_view.dart';
import 'package:d_garments_app/features/output/data/output_models.dart';
import 'package:d_garments_app/features/output/data/output_repository.dart';
import 'package:d_garments_app/features/output/widgets/entry_form.dart';
import 'package:d_garments_app/l10n/generated/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const id = '10000000-0000-0000-0000-000000000001';
String path(int n) => '$id/20000000-0000-0000-0000-00000000000$n.jpg';

/// A real picture for the screen: the app's own logo.
final logo = File('assets/images/logo_mark.png').readAsBytesSync();

class FakeStore extends CatalogImageStore {
  FakeStore(this.answer)
    : super(
        folder: () async => Directory.systemTemp,
        download: (_) async => Uint8List(0),
      );
  Future<Uint8List> Function() answer;
  final asked = <(String, bool)>[];
  @override
  Future<Uint8List> read(String path, {bool again = false}) {
    asked.add((path, again));
    return answer();
  }
}

final catalog = catalogFromJson([
  {
    'style': 'Polo Straight',
    'style_image': path(1),
    'operation_id': 'a',
    'operation': 'Attach Sleeve',
    'image': path(2),
    'rate': 1,
  },
  {
    'style': 'Polo Straight',
    'style_image': path(1),
    'operation_id': 'b',
    'operation': 'Collar Prep to Body and Neck Band',
    'image': null,
    'rate': 1,
  },
  {
    'style': 'Polo Jack',
    'style_image': null,
    'operation_id': 'c',
    'operation': 'Hemming',
    'rate': 1,
  },
]);

Future<List<EntryFormResult?>> openForm(
  WidgetTester t,
  FakeStore store, {
  Size size = const Size(360, 640),
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final results = <EntryFormResult?>[];
  await t.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [catalogImageStoreProvider.overrideWithValue(store)],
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
          child: child!,
        ),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                results.add(await showEntryForm(context, catalog: catalog)),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
  return results;
}

Future<void> tapAndSettle(WidgetTester t, Finder f) async {
  await t.tap(f);
  await t.pumpAndSettle();
}

Finder view(String name) => find.bySemanticsLabel('View image of $name');
double zoomOf(WidgetTester t) => t
    .widget<InteractiveViewer>(find.byType(InteractiveViewer))
    .transformationController!
    .value
    .getMaxScaleOnAxis();
Offset moved(WidgetTester t) {
  final v = t
      .widget<InteractiveViewer>(find.byType(InteractiveViewer))
      .transformationController!
      .value
      .getTranslation();
  return Offset(v.x, v.y);
}

void main() {
  test('The server list brings the images; the newest list wins', () {
    expect(catalog.styleImages, {'Polo Straight': path(1), 'Polo Jack': null});
    expect(catalog.images['Polo Straight']!['Attach Sleeve'], path(2));
    final removed = catalogFromJson([
      {
        'style': 'Polo Straight',
        'style_image': null,
        'operation_id': 'a',
        'operation': 'Attach Sleeve',
        'image': null,
        'rate': 1,
      },
    ]);
    final now = const OutputCatalog({}).merge(catalog).merge(removed);
    expect(now.styleImages['Polo Straight'], isNull);
    expect(now.images['Polo Straight']!['Attach Sleeve'], isNull);
  });

  testWidgets('View opens the image; choosing still works beside it', (
    t,
  ) async {
    final store = FakeStore(() async => logo);
    final results = await openForm(t, store);
    await tapAndSettle(t, find.text('Choose a style').first);
    expect(view('Polo Straight'), findsOneWidget);
    await tapAndSettle(t, view('Polo Straight'));
    expect(store.asked, [(path(1), false)]);
    expect(find.byType(ZoomableImage), findsOneWidget);
    expect(find.text('Polo Straight'), findsOneWidget);
    // The phone's Back goes back to the same list, nothing was chosen.
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(ZoomableImage), findsNothing);
    expect(find.byKey(const ValueKey('pick-list')), findsOneWidget);
    await tapAndSettle(t, find.text('Polo Straight'));
    await tapAndSettle(t, find.text('Choose an operation').first);
    await tapAndSettle(t, view('Attach Sleeve'));
    expect(store.asked.last, (path(2), false));
    await tapAndSettle(t, find.byTooltip('Close'));
    await tapAndSettle(t, find.text('Attach Sleeve'));
    await t.enterText(find.byKey(const ValueKey('pieces-field')), '5');
    await t.pumpAndSettle();
    await tapAndSettle(t, find.text('Save output'));
    expect((results.single as EntrySaved).operation, 'Attach Sleeve');
  });

  testWidgets('View: green with an image, grey without; only names are bold', (
    t,
  ) async {
    await openForm(t, FakeStore(() async => logo));
    await tapAndSettle(t, find.text('Choose a style').first);
    TextStyle look(Finder f) => t
        .widget<RichText>(
          find.descendant(of: f, matching: find.byType(RichText)).first,
        )
        .text
        .style!;
    // Polo Jack (no image) comes first.
    final views = find.byType(ViewImageButton);
    expect(look(views.at(0)).color, Brand.muted);
    expect(look(views.at(1)).color, Brand.tealInk);
    expect(look(views.at(1)).fontSize, 13);
    expect(look(find.text('Polo Jack')).fontWeight, FontWeight.w700);
    expect(look(find.text('1.')).fontWeight, isNot(FontWeight.w700));
  });

  testWidgets('Without an image: "No image yet", nothing is downloaded', (
    t,
  ) async {
    final store = FakeStore(() async => logo);
    await openForm(t, store);
    await tapAndSettle(t, find.text('Choose a style').first);
    await tapAndSettle(t, view('Polo Jack'));
    expect(find.text('No image yet.'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(store.asked, isEmpty);
  });

  testWidgets('Zoom with the buttons, a double tap and a pinch; move it', (
    t,
  ) async {
    await openForm(t, FakeStore(() async => logo));
    await tapAndSettle(t, find.text('Choose a style').first);
    await tapAndSettle(t, view('Polo Straight'));
    final box = find.byType(InteractiveViewer);
    expect(zoomOf(t), 1);
    await tapAndSettle(t, find.byTooltip('Zoom in'));
    expect(zoomOf(t), closeTo(1.6, .01));
    // Around the middle, also the first time.
    final frame = t.getSize(box);
    expect(moved(t).dx, closeTo(-frame.width * .3, .5));
    expect(moved(t).dy, closeTo(-frame.height * .3, .5));
    // Moving: with a finger, and never outside its frame.
    final before = moved(t);
    await t.drag(box, const Offset(-60, -40));
    await t.pumpAndSettle();
    expect(moved(t).dx, lessThan(before.dx));
    expect(moved(t).dy, lessThan(before.dy));
    await t.drag(box, const Offset(3000, 3000));
    await t.pumpAndSettle();
    expect(moved(t).distance, closeTo(0, .001));
    for (var i = 0; i < 6; i++) {
      await t.tap(find.byTooltip('Zoom in'));
      await t.pumpAndSettle();
    }
    expect(zoomOf(t), ZoomableImage.maxZoom);
    for (var i = 0; i < 6; i++) {
      await t.tap(find.byTooltip('Zoom out'));
      await t.pumpAndSettle();
    }
    expect(zoomOf(t), 1);
    expect(moved(t).distance, closeTo(0, .001));
    final middle = t.getCenter(box);
    Future<void> doubleTap() async {
      await t.tapAt(middle);
      await t.pump(const Duration(milliseconds: 80));
      await t.tapAt(middle);
      await t.pumpAndSettle();
    }

    await doubleTap();
    expect(zoomOf(t), 2.5);
    await doubleTap();
    expect(zoomOf(t), 1);
    final one = await t.startGesture(middle - const Offset(20, 0));
    final two = await t.startGesture(middle + const Offset(20, 0));
    await one.moveBy(const Offset(-60, 0));
    await two.moveBy(const Offset(60, 0));
    await t.pump();
    await one.up();
    await two.up();
    await t.pumpAndSettle();
    expect(zoomOf(t), greaterThan(1.5));
  });

  testWidgets('No internet the first time: says so, Try again works', (
    t,
  ) async {
    final store = FakeStore(
      () async => throw const AppException(AppError.noInternet),
    );
    await openForm(t, store);
    await tapAndSettle(t, find.text('Choose a style').first);
    await tapAndSettle(t, view('Polo Straight'));
    expect(find.textContaining('Connect to the internet'), findsOneWidget);
    store.answer = () async => logo;
    await tapAndSettle(t, find.text('Try again'));
    expect(find.byType(ZoomableImage), findsOneWidget);
    expect(store.asked.last, (path(1), true));
  });

  for (final size in const [Size(320, 568), Size(360, 640), Size(640, 360)]) {
    for (final locale in const [Locale('en'), Locale('fil')]) {
      testWidgets('Fits $size $locale, also with large text', (t) async {
        final store = FakeStore(() async => logo);
        await openForm(t, store, size: size, locale: locale, textScale: 1.5);
        final fil = locale.languageCode == 'fil';
        await t.tap(
          find.bySemanticsLabel(RegExp(r'^(Style|Istilo|Estilo): ')).first,
        );
        await t.pumpAndSettle();
        expect(find.byType(ViewImageButton), findsNWidgets(2));
        final button = t.getSize(find.byType(ViewImageButton).first);
        expect(button.height, greaterThanOrEqualTo(48));
        expect(button.width, greaterThanOrEqualTo(48));
        // At the right of the name, and only the green word.
        expect(
          t.getTopLeft(find.byType(ViewImageButton).first).dx,
          greaterThan(t.getTopLeft(find.text('Polo Jack')).dx),
        );
        expect(
          find.descendant(
            of: find.byType(ViewImageButton),
            matching: find.byType(Icon),
          ),
          findsNothing,
        );
        await tapAndSettle(
          t,
          find.bySemanticsLabel(
            fil
                ? 'Tingnan ang larawan ng Polo Straight'
                : 'View image of Polo Straight',
          ),
        );
        expect(find.byType(ZoomableImage), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }
  }

  group('The copy on the phone', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('dg_images'));
    tearDown(() => dir.deleteSync(recursive: true));

    test(
      'downloaded once, then from the phone; a new image replaces it',
      () async {
        final got = <String>[];
        var online = true;
        final store = CatalogImageStore(
          folder: () async => Directory('${dir.path}/images'),
          download: (p) async {
            if (!online) throw const SocketException('offline');
            got.add(p);
            return Uint8List.fromList([got.length]);
          },
        );
        expect(await store.read(path(1)), [1]);
        online = false;
        expect(await store.read(path(1)), [1]);
        await expectLater(
          store.read(path(2)),
          throwsA(
            isA<AppException>().having(
              (e) => e.error,
              'error',
              AppError.noInternet,
            ),
          ),
        );
        online = true;
        expect(await store.read(path(2)), [2]);
        expect(got, [path(1), path(2)]);
        final kept = Directory('${dir.path}/images').listSync();
        expect(kept, hasLength(1)); // the old image is gone
        expect(await store.read(path(2), again: true), [3]);
      },
    );

    test('a strange path is never opened', () async {
      final store = CatalogImageStore(
        folder: () async => dir,
        download: (_) async => Uint8List(1),
      );
      for (final bad in ['../x.jpg', 'x', '$id/../../a.jpg']) {
        await expectLater(store.read(bad), throwsA(isA<AppException>()));
      }
      expect(dir.listSync(), isEmpty);
    });
  });
}
