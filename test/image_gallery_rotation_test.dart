/// Rotating an image in the full-screen gallery: 90° clockwise per tap,
/// animated, refitted to the screen, inside the zoom — and only ever a way of
/// looking at the picture.
///
/// Uses real decoded images (PNG files written for the test) so every
/// assertion is about where the picture is actually painted: its on-screen
/// bounds and angle, read from the image's own render transform.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scenario_mobile/core/api/api_client.dart';
import 'package:scenario_mobile/core/models/message.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/features/messages/image_gallery.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';

/// The test screen.
const _screen = Size(400, 800);

late Directory _dir;

/// A [width] × [height] PNG on disk: red left half, blue right half.
Future<File> _png(WidgetTester tester, String name, int width, int height) =>
    tester
        .runAsync(() async {
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder);
          canvas
            ..drawRect(
              Rect.fromLTWH(0, 0, width / 2, height.toDouble()),
              Paint()..color = const Color(0xFFFF0000),
            )
            ..drawRect(
              Rect.fromLTWH(width / 2, 0, width / 2, height.toDouble()),
              Paint()..color = const Color(0xFF0000FF),
            );
          final image = await recorder.endRecording().toImage(width, height);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          return File('${_dir.path}/$name.png')
            ..writeAsBytesSync(bytes!.buffer.asUint8List());
        })
        .then((file) => file!);

GalleryImage _image(String key, File file) => GalleryImage(
  key: key,
  attachment: MessageAttachment(
    type: 'IMAGE',
    fileName: file.uri.pathSegments.last,
    mimeType: 'image/png',
    url: 'https://cdn.example.com/${file.uri.pathSegments.last}',
    localFilePath: file.path,
  ),
  messageId: 7,
);

Widget _app(Widget home, {Locale locale = const Locale('en')}) => ProviderScope(
  overrides: [
    apiClientProvider.overrideWithValue(
      ApiClient.create(cookieJar: CookieJar()),
    ),
  ],
  child: MaterialApp(
    theme: AppTheme.light,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

/// Lets the file decode (real time) and the frames build.
Future<void> _decode(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

Future<void> _openViewer(
  WidgetTester tester,
  List<GalleryImage> images, {
  String? initialKey,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = _screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _app(
      ImageGalleryViewer(
        images: images,
        initialKey: initialKey ?? images.first.key,
      ),
      locale: locale,
    ),
  );
  await _decode(tester);
}

/// The picture on page [key] as painted: its on-screen bounds and its angle
/// in degrees (0–360, clockwise).
({Rect rect, double degrees}) _painted(WidgetTester tester, String key) {
  final image = tester.renderObject<RenderImage>(
    find.descendant(
      of: find.byKey(ValueKey('galleryPage_$key')),
      matching: find.byType(RawImage),
    ),
  );
  final m = image.getTransformTo(null);
  final s = image.size;
  final corners = [
    for (final p in [
      Offset.zero,
      Offset(s.width, 0),
      Offset(0, s.height),
      Offset(s.width, s.height),
    ])
      MatrixUtils.transformPoint(m, p),
  ];
  final xs = corners.map((p) => p.dx);
  final ys = corners.map((p) => p.dy);
  final rect = Rect.fromLTRB(
    xs.reduce(math.min),
    ys.reduce(math.min),
    xs.reduce(math.max),
    ys.reduce(math.max),
  );
  // The direction the image's own x axis points on screen. Screen y grows
  // downward, so a positive angle here is clockwise.
  final degrees =
      (math.atan2(m.entry(1, 0), m.entry(0, 0)) * 180 / math.pi + 360) % 360;
  return (rect: rect, degrees: degrees);
}

Matcher _rectNear(Rect expected) => isA<Rect>()
    .having((r) => r.left, 'left', closeTo(expected.left, 0.5))
    .having((r) => r.top, 'top', closeTo(expected.top, 0.5))
    .having((r) => r.width, 'width', closeTo(expected.width, 0.5))
    .having((r) => r.height, 'height', closeTo(expected.height, 0.5));

Matcher _degrees(double expected) => closeTo(expected, 0.5);

/// The room page [key]'s picture is fitted into — the image area between
/// the header and the bottom, less the margins beside the picture — as the
/// layout makes it. Read at rest (unzoomed).
Rect _body(WidgetTester tester, [String key = '1:0']) {
  final box = tester.renderObject<RenderBox>(
    find.descendant(
      of: find.byKey(ValueKey('galleryPage_$key')),
      matching: find.byKey(const ValueKey('galleryRotation')),
    ),
  );
  return box.localToGlobal(Offset.zero) & box.size;
}

/// A [picture] fitted into [body] as the gallery fits it: whole, never
/// enlarged.
Size _fit(Size picture, Rect body) {
  final scale = math.min(
    1.0,
    math.min(body.width / picture.width, body.height / picture.height),
  );
  return picture * scale;
}

/// [picture], fitted, centred in [body].
Rect _centred(Size picture, Rect body) {
  final size = _fit(picture, body);
  return Rect.fromCenter(
    center: body.center,
    width: size.width,
    height: size.height,
  );
}

Future<void> _rotate(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('galleryRotate')));
  await tester.pumpAndSettle();
}

TransformationController _zoom(WidgetTester tester, String key) => tester
    .widget<InteractiveViewer>(
      find.descendant(
        of: find.byKey(ValueKey('galleryPage_$key')),
        matching: find.byType(InteractiveViewer),
      ),
    )
    .transformationController!;

Future<void> _doubleTap(WidgetTester tester) async {
  final at = tester.getCenter(find.byKey(const ValueKey('galleryPages')));
  await tester.tapAt(at);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tapAt(at);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => _dir = Directory.systemTemp.createTempSync('rotation'));
  tearDown(() => _dir.deleteSync(recursive: true));

  group('turning', () {
    testWidgets('starts upright, exactly where it always was', (tester) async {
      final file = await _png(tester, 'wide', 800, 400);
      await _openViewer(tester, [_image('1:0', file)]);

      final shown = _painted(tester, '1:0');
      final body = _body(tester);
      expect(shown.degrees, _degrees(0));
      // Fitted to the width, as large as the image area allows.
      expect(body.width, lessThan(_screen.width));
      expect(shown.rect, _rectNear(_centred(const Size(800, 400), body)));
      expect(shown.rect.width, closeTo(body.width, 0.5));
      expect(find.byTooltip('Rotate image'), findsOneWidget);
    });

    testWidgets('one tap: 90° clockwise, animated, then refitted', (
      tester,
    ) async {
      final file = await _png(tester, 'wide', 800, 400);
      await _openViewer(tester, [_image('1:0', file)]);
      final body = _body(tester);

      await tester.tap(find.byKey(const ValueKey('galleryRotate')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      // Mid-turn: on its way clockwise, and still inside its area.
      final mid = _painted(tester, '1:0');
      expect(mid.degrees, inExclusiveRange(10, 80));
      expect(body.inflate(0.5).contains(mid.rect.topLeft), isTrue);
      expect(body.inflate(0.5).contains(mid.rect.bottomRight), isTrue);

      await tester.pumpAndSettle();
      final turned = _painted(tester, '1:0');
      expect(turned.degrees, _degrees(90));
      // Now upright and tall: it grows to the height it has room for.
      expect(turned.rect, _rectNear(_centred(const Size(400, 800), body)));
      expect(turned.rect.height, greaterThan(body.width));
    });

    testWidgets('four taps: every orientation, and back to upright — always '
        'clockwise', (tester) async {
      final file = await _png(tester, 'wide', 800, 400);
      await _openViewer(tester, [_image('1:0', file)]);
      final upright = _painted(tester, '1:0').rect;

      for (final expected in [90.0, 180.0, 270.0]) {
        await _rotate(tester);
        expect(_painted(tester, '1:0').degrees, _degrees(expected));
        // Upside down it is as wide as upright; on its side, as tall as at 90°.
        if (expected == 180) {
          expect(_painted(tester, '1:0').rect, _rectNear(upright));
        }
      }

      await tester.tap(find.byKey(const ValueKey('galleryRotate')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 125));
      // 270° on to 360°, not back through 180°.
      expect(_painted(tester, '1:0').degrees, inExclusiveRange(275, 355));
      await tester.pumpAndSettle();
      expect(_painted(tester, '1:0').degrees, _degrees(0));
      expect(_painted(tester, '1:0').rect, _rectNear(upright));
    });

    testWidgets('portrait: fitted to the height upright, to the width turned', (
      tester,
    ) async {
      final file = await _png(tester, 'tall', 400, 800);
      await _openViewer(tester, [_image('1:0', file)]);
      final body = _body(tester);
      expect(
        _painted(tester, '1:0').rect,
        _rectNear(_centred(const Size(400, 800), body)),
      );

      await _rotate(tester);
      final turned = _painted(tester, '1:0');
      expect(turned.degrees, _degrees(90));
      expect(turned.rect, _rectNear(_centred(const Size(800, 400), body)));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a small picture is never blown up, in any orientation', (
      tester,
    ) async {
      final file = await _png(tester, 'small', 120, 60);
      await _openViewer(tester, [_image('1:0', file)]);
      final body = _body(tester);
      expect(
        _painted(tester, '1:0').rect,
        _rectNear(_centred(const Size(120, 60), body)),
      );
      await _rotate(tester);
      expect(
        _painted(tester, '1:0').rect,
        _rectNear(_centred(const Size(60, 120), body)),
      );
    });
  });

  group('with zoom and pan', () {
    testWidgets('a turned image still zooms and pans, and stays turned', (
      tester,
    ) async {
      final file = await _png(tester, 'wide', 800, 400);
      await _openViewer(tester, [_image('1:0', file)]);
      await _rotate(tester);
      final turned = _painted(tester, '1:0').rect;

      await _doubleTap(tester);
      final zoom = _zoom(tester, '1:0');
      expect(zoom.value.getMaxScaleOnAxis(), greaterThan(2));
      final zoomed = _painted(tester, '1:0');
      expect(zoomed.degrees, _degrees(90));
      expect(zoomed.rect.height, greaterThan(turned.height * 2));

      final before = zoom.value.getTranslation();
      await tester.drag(
        find.byKey(const ValueKey('galleryPages')),
        const Offset(80, 60),
      );
      await tester.pumpAndSettle();
      final after = zoom.value.getTranslation();
      expect((after - before).length, greaterThan(10));
      expect(_painted(tester, '1:0').degrees, _degrees(90));

      await _doubleTap(tester);
      expect(zoom.value.getMaxScaleOnAxis(), closeTo(1, 0.01));
      expect(_painted(tester, '1:0').rect, _rectNear(turned));
    });

    testWidgets('turning while zoomed keeps the zoom', (tester) async {
      final file = await _png(tester, 'wide', 800, 400);
      await _openViewer(tester, [_image('1:0', file)]);
      await _doubleTap(tester);
      final zoom = _zoom(tester, '1:0');
      final scale = zoom.value.getMaxScaleOnAxis();

      await _rotate(tester);
      expect(zoom.value.getMaxScaleOnAxis(), closeTo(scale, 0.001));
      expect(_painted(tester, '1:0').degrees, _degrees(90));
    });
  });

  group('scope', () {
    testWidgets('closing forgets the turn; reopening starts upright', (
      tester,
    ) async {
      final file = await _png(tester, 'wide', 800, 400);
      final images = [_image('1:0', file)];
      tester.view.physicalSize = _screen;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ImageGalleryViewer(images: images, initialKey: '1:0'),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await _decode(tester);
      await tester.pumpAndSettle();
      await _rotate(tester);
      expect(_painted(tester, '1:0').degrees, _degrees(90));

      await tester.tap(find.byKey(const ValueKey('galleryClose')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('imageGallery')), findsNothing);

      await tester.tap(find.text('Open'));
      await _decode(tester);
      await tester.pumpAndSettle();
      expect(_painted(tester, '1:0').degrees, _degrees(0));
    });

    testWidgets('each image keeps its own turn while the gallery is open', (
      tester,
    ) async {
      final wide = await _png(tester, 'wide', 800, 400);
      final tall = await _png(tester, 'tall', 400, 800);
      await _openViewer(tester, [_image('1:0', wide), _image('2:0', tall)]);

      await _rotate(tester);
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('galleryNext')),
          matching: find.byType(IconButton),
        ),
      );
      await tester.pumpAndSettle();
      await _decode(tester);
      await tester.pumpAndSettle();
      // The next image is not turned by the first one's taps.
      expect(_painted(tester, '2:0').degrees, _degrees(0));

      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('galleryPrevious')),
          matching: find.byType(IconButton),
        ),
      );
      await tester.pumpAndSettle();
      await _decode(tester);
      await tester.pumpAndSettle();
      expect(_painted(tester, '1:0').degrees, _degrees(90));
    });

    testWidgets('only a way of looking: the file, the attachment and the URL '
        'are untouched, and nothing new is written', (tester) async {
      final file = await _png(tester, 'wide', 800, 400);
      final bytes = file.readAsBytesSync();
      final image = _image('1:0', file);
      final attachment = image.attachment;
      await _openViewer(tester, [image]);

      for (var i = 0; i < 3; i++) {
        await _rotate(tester);
      }

      expect(file.readAsBytesSync(), bytes);
      expect(_dir.listSync().map((e) => e.uri.pathSegments.last), ['wide.png']);
      expect(identical(image.attachment, attachment), isTrue);
      expect(attachment.localFilePath, file.path);
      expect(attachment.url, 'https://cdn.example.com/wide.png');
      expect(attachment.resolvedUrl, 'https://cdn.example.com/wide.png');
    });

    testWidgets('a picture that cannot load is not turned', (tester) async {
      final broken = File('${_dir.path}/broken.jpg')
        ..writeAsBytesSync(List.filled(64, 7));
      await _openViewer(tester, [_image('9:0', broken)]);
      expect(find.byKey(const ValueKey('galleryImageFailed')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('galleryRotate')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const ValueKey('galleryRotation')), findsNothing);
      expect(find.byKey(const ValueKey('galleryImageFailed')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('the rest of the viewer', () {
    testWidgets('close and download are still there; Arabic names the action', (
      tester,
    ) async {
      final file = await _png(tester, 'wide', 800, 400);
      await _openViewer(tester, [
        _image('1:0', file),
      ], locale: const Locale('ar'));
      expect(find.byTooltip('تدوير الصورة'), findsOneWidget);
      expect(find.byKey(const ValueKey('galleryClose')), findsOneWidget);
      expect(find.byIcon(Icons.file_download_outlined), findsOneWidget);

      final semantics = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.byKey(const ValueKey('galleryRotate'))),
        matchesSemantics(
          tooltip: 'تدوير الصورة',
          isButton: true,
          hasTapAction: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });
  });
}
