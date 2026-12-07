/// The gallery as an overlay above the conversation: a blurred, darkened
/// backdrop; a header naming the picture, its sender and time, with Rotate,
/// Download and Close; the picture between chevrons; and a row of
/// thumbnails with the position under it — all kept in step however the
/// agent moves through the images, in either reading direction and on any
/// phone size.
///
/// Rotation geometry and zoom are pinned in `image_gallery_rotation_test`,
/// the conversation-wide gallery (paging in history, live updates) in
/// `conversation_image_gallery_test`, and saving in
/// `image_save_to_gallery_test`; these pin the layout and what ties it
/// together.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:scenario_mobile/core/api/api_client.dart';
import 'package:scenario_mobile/core/models/message.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/core/utils/attachment_helper.dart';
import 'package:scenario_mobile/core/utils/gallery_saver.dart';
import 'package:scenario_mobile/features/messages/image_gallery.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';

late Directory _dir;

class _Folders extends PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => _dir.path;

  @override
  Future<String?> getApplicationDocumentsPath() async => _dir.path;

  @override
  Future<String?> getApplicationSupportPath() async => _dir.path;
}

/// A [width] × [height] PNG on disk.
Future<File> _png(
  WidgetTester tester,
  String name, {
  int width = 300,
  int height = 200,
}) => tester
    .runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawRect(
        Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        Paint()..color = const Color(0xFF2E7D32),
      );
      final image = await recorder.endRecording().toImage(width, height);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return File('${_dir.path}/$name.png')
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    })
    .then((file) => file!);

final _sent = DateTime(2026, 12, 7, 11, 4);

GalleryImage _image(
  String key,
  File? file, {
  bool fromCustomer = true,
  String senderName = '',
}) => GalleryImage(
  key: key,
  attachment: MessageAttachment(
    type: 'IMAGE',
    fileName: '$key.png',
    mimeType: 'image/png',
    url: 'https://cdn.example.com/${key.replaceAll(':', '_')}.png',
    localFilePath: file?.path,
  ),
  messageId: 7,
  sentAt: _sent,
  fromCustomer: fromCustomer,
  senderName: senderName,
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

/// Lets files decode (real time) and frames build.
Future<void> _settle(WidgetTester tester, [int rounds = 8]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 40));
  }
}

void _screen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _open(
  WidgetTester tester,
  List<GalleryImage> images, {
  String? initialKey,
  Locale locale = const Locale('en'),
  Size size = const Size(400, 820),
}) async {
  _screen(tester, size);
  await tester.pumpWidget(
    _app(
      ImageGalleryViewer(
        images: images,
        initialKey: initialKey ?? images.first.key,
      ),
      locale: locale,
    ),
  );
  await _settle(tester);
}

/// [n] images sharing one file on disk, keyed `1:0` … `n:0`.
Future<List<GalleryImage>> _images(WidgetTester tester, int n) async {
  final file = await _png(tester, 'shared');
  return [for (var i = 1; i <= n; i++) _image('$i:0', file)];
}

/// The key of the page on screen.
String _shown(WidgetTester tester) {
  final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
  for (final e in find
      .byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('galleryPage_'),
      )
      .evaluate()) {
    final center = tester.getCenter(find.byWidget(e.widget));
    if (center.dx > 0 && center.dx < width) {
      return (e.widget.key! as ValueKey<String>).value.substring(
        'galleryPage_'.length,
      );
    }
  }
  return '';
}

String _counter(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('galleryCounter'))).data!;

Finder _thumb(String key) => find.byKey(ValueKey('galleryThumb_$key'));
final _strip = find.byKey(const ValueKey('galleryThumbnails'));

/// Which thumbnails are drawn as selected.
List<String> _selectedThumbs(WidgetTester tester) => [
  for (final e
      in find
          .byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith('galleryThumb_'),
          )
          .evaluate())
    if (tester
            .getSemantics(find.byWidget(e.widget))
            .getSemanticsData()
            .flagsCollection
            .isSelected ==
        ui.Tristate.isTrue)
      (e.widget.key! as ValueKey<String>).value.substring(
        'galleryThumb_'.length,
      ),
];

bool _thumbInView(WidgetTester tester, String key) {
  final strip = tester.getRect(_strip);
  final thumb = tester.getRect(_thumb(key));
  return thumb.left >= strip.left - 0.5 && thumb.right <= strip.right + 0.5;
}

double _x(WidgetTester tester, String key) => tester
    .getCenter(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(IconButton),
      ),
    )
    .dx;

Future<void> _swipe(WidgetTester tester, {required bool towardNext}) async {
  final rtl =
      Directionality.of(
        tester.element(find.byKey(const ValueKey('galleryPages'))),
      ) ==
      TextDirection.rtl;
  await tester.fling(
    find.byKey(const ValueKey('galleryPages')),
    Offset(towardNext != rtl ? -300 : 300, 0),
    1500,
  );
  await _settle(tester);
}

void main() {
  setUp(() {
    _dir = Directory.systemTemp.createTempSync('gallery_redesign');
    PathProviderPlatform.instance = _Folders();
  });
  tearDown(() => _dir.deleteSync(recursive: true));

  group('the overlay', () {
    testWidgets('opens over the conversation, which stays there blurred and '
        'darkened; Close returns to it', (tester) async {
      _screen(tester, const Size(400, 820));
      final file = await _png(tester, 'a');
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    galleryRoute(
                      (_) => ImageGalleryViewer(
                        images: [_image('1:0', file)],
                        initialKey: '1:0',
                      ),
                    ),
                  ),
                  child: const Text('The conversation'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('The conversation'));
      await _settle(tester);

      expect(find.byKey(const ValueKey('imageGallery')), findsOneWidget);
      // Not a separate screen: the conversation is still laid out beneath.
      expect(find.text('The conversation'), findsOneWidget);
      expect(ModalRoute.of(tester.element(find.text('The conversation')))!
          .isCurrent, isFalse);
      final route = ModalRoute.of(
        tester.element(find.byKey(const ValueKey('imageGallery'))),
      )!;
      expect(route.opaque, isFalse);
      final backdrop = tester.widget<BackdropFilter>(
        find.byKey(const ValueKey('galleryBackdrop')),
      );
      expect(backdrop.filter, isNotNull);
      final veil = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byKey(const ValueKey('galleryBackdrop')),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(veil.color.a, inInclusiveRange(0.6, 0.85));
      // Light status bar icons over the dark layer.
      expect(
        tester
            .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
              find
                  .ancestor(
                    of: find.byKey(const ValueKey('imageGallery')),
                    matching: find.byType(
                      AnnotatedRegion<SystemUiOverlayStyle>,
                    ),
                  )
                  .first,
            )
            .value
            .statusBarIconBrightness,
        Brightness.light,
      );

      await tester.tap(find.byKey(const ValueKey('galleryClose')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('imageGallery')), findsNothing);
      expect(find.text('The conversation'), findsOneWidget);
    });

    testWidgets('a single image: the header and the picture, no thumbnails, '
        'arrows or position', (tester) async {
      final file = await _png(tester, 'a');
      await _open(tester, [_image('1:0', file)]);

      expect(find.byKey(const ValueKey('galleryTitle')), findsOneWidget);
      expect(find.text('Image attachment'), findsOneWidget);
      expect(
        find.text('From the customer · 7 Dec 2026, 11:04'),
        findsOneWidget,
      );
      for (final key in ['galleryRotate', 'galleryDownload', 'galleryClose']) {
        expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
      }
      expect(_strip, findsNothing);
      expect(find.byKey(const ValueKey('galleryCounter')), findsNothing);
      expect(find.byKey(const ValueKey('galleryPrevious')), findsNothing);
      expect(find.byKey(const ValueKey('galleryNext')), findsNothing);
      expect(find.byKey(const ValueKey('galleryRotation')), findsOneWidget);
    });

    testWidgets('the sender: the customer, a named colleague, or the team', (
      tester,
    ) async {
      final file = await _png(tester, 'a');
      await _open(tester, [
        _image('1:0', file),
        _image('2:0', file, fromCustomer: false, senderName: 'Sara'),
        _image('3:0', file, fromCustomer: false),
      ]);
      String details() => tester
          .widget<Text>(find.byKey(const ValueKey('galleryDetails')))
          .data!;
      expect(details(), startsWith('From the customer · '));
      await tester.tap(_thumb('2:0'));
      await _settle(tester);
      expect(details(), startsWith('From Sara · '));
      await tester.tap(_thumb('3:0'));
      await _settle(tester);
      expect(details(), startsWith('From the team · '));
    });
  });

  group('moving through the images', () {
    testWidgets('several images: a thumbnail each, the first outlined, the '
        'position under them', (tester) async {
      await _open(tester, await _images(tester, 3));
      expect(_strip, findsOneWidget);
      for (final key in ['1:0', '2:0', '3:0']) {
        expect(_thumb(key), findsOneWidget);
      }
      final handle = tester.ensureSemantics();
      expect(_selectedThumbs(tester), ['1:0']);
      handle.dispose();
      expect(_counter(tester), '1 / 3');
      // Under the strip, as in the reference.
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('galleryCounter'))).dy,
        greaterThan(tester.getBottomLeft(_strip).dy - 0.5),
      );
    });

    testWidgets('the arrows step through, and the strip and position follow',
        (tester) async {
      await _open(tester, await _images(tester, 3));
      final handle = tester.ensureSemantics();

      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('galleryNext')),
          matching: find.byType(IconButton),
        ),
      );
      await _settle(tester);
      expect(_shown(tester), '2:0');
      expect(_counter(tester), '2 / 3');
      expect(_selectedThumbs(tester), ['2:0']);

      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('galleryPrevious')),
          matching: find.byType(IconButton),
        ),
      );
      await _settle(tester);
      expect(_shown(tester), '1:0');
      expect(_selectedThumbs(tester), ['1:0']);
      // No "previous" before the first image.
      expect(find.byKey(const ValueKey('galleryPrevious')), findsNothing);
      handle.dispose();
    });

    testWidgets('a swipe steps through, and the strip follows', (tester) async {
      await _open(tester, await _images(tester, 3));
      final handle = tester.ensureSemantics();
      await _swipe(tester, towardNext: true);
      expect(_shown(tester), '2:0');
      expect(_selectedThumbs(tester), ['2:0']);
      expect(_counter(tester), '2 / 3');
      await _swipe(tester, towardNext: true);
      expect(_shown(tester), '3:0');
      expect(find.byKey(const ValueKey('galleryNext')), findsNothing);
      handle.dispose();
    });

    testWidgets('a thumbnail opens its image at once', (tester) async {
      await _open(tester, await _images(tester, 5));
      final handle = tester.ensureSemantics();
      await tester.tap(_thumb('4:0'));
      await tester.pump();
      expect(_shown(tester), '4:0');
      expect(_counter(tester), '4 / 5');
      await _settle(tester);
      expect(_selectedThumbs(tester), ['4:0']);
      handle.dispose();
    });

    testWidgets('the strip scrolls to keep the selected thumbnail in view', (
      tester,
    ) async {
      final images = await _images(tester, 40);
      await _open(tester, images, initialKey: '40:0');
      // Opened at the last image: the strip starts at its end.
      expect(_counter(tester), '40 / 40');
      expect(_thumbInView(tester, '40:0'), isTrue);
      expect(_thumb('1:0'), findsNothing);

      for (var i = 0; i < 12; i++) {
        await tester.tap(
          find.descendant(
            of: find.byKey(const ValueKey('galleryPrevious')),
            matching: find.byType(IconButton),
          ),
        );
        await _settle(tester, 3);
      }
      await _settle(tester);
      expect(_shown(tester), '28:0');
      expect(_thumbInView(tester, '28:0'), isTrue);

      // A thumbnail picked at the edge of the strip is brought in.
      final scroll = tester.widget<ListView>(
        find.descendant(of: _strip, matching: find.byType(ListView)),
      );
      final before = scroll.controller!.offset;
      await tester.pumpAndSettle();
      expect(_thumbInView(tester, '26:0'), isTrue);
      await tester.tap(_thumb('26:0'));
      await _settle(tester);
      expect(_shown(tester), '26:0');
      // Centred now: room on both sides of it.
      final strip = tester.getRect(_strip);
      expect(
        tester.getCenter(_thumb('26:0')).dx,
        closeTo(strip.center.dx, 1),
      );
      expect(scroll.controller!.offset, lessThan(before));
    });
  });

  group('zoom', () {
    testWidgets('a zoomed image keeps the page; the arrows step aside; a '
        'thumbnail still navigates, to an unzoomed image', (tester) async {
      await _open(tester, await _images(tester, 3));
      final pages = find.byKey(const ValueKey('galleryPages'));
      await tester.tap(pages);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(pages);
      await _settle(tester);
      double scale() => tester
          .widget<InteractiveViewer>(
            find.descendant(
              of: find.byKey(ValueKey('galleryPage_${_shown(tester)}')),
              matching: find.byType(InteractiveViewer),
            ),
          )
          .transformationController!
          .value
          .getMaxScaleOnAxis();
      expect(scale(), greaterThan(2));
      expect(find.byKey(const ValueKey('galleryNext')), findsNothing);

      // A drag pans the picture; it does not page.
      await tester.drag(pages, const Offset(-200, 0));
      await _settle(tester);
      expect(_shown(tester), '1:0');

      await tester.tap(_thumb('3:0'));
      await _settle(tester);
      expect(_shown(tester), '3:0');
      expect(scale(), closeTo(1, 0.01));
      expect(find.byKey(const ValueKey('galleryPrevious')), findsOneWidget);
    });
  });

  group('actions on the image on screen', () {
    testWidgets('Download saves the selected image — not another', (
      tester,
    ) async {
      final calls = <Map<Object?, Object?>>[];
      AttachmentHelper.savesImagesToGallery = () => true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(GallerySaver.channel, (call) async {
            calls.add(call.arguments as Map<Object?, Object?>);
            return {
              'uri': 'content://media/external/images/media/1',
              'name': 'x.png',
              'relativePath': 'Pictures/Scenario',
            };
          });
      addTearDown(() {
        AttachmentHelper.savesImagesToGallery = () => Platform.isAndroid;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(GallerySaver.channel, null);
      });
      final a = await _png(tester, 'a');
      final b = await _png(tester, 'b', width: 200, height: 300);
      await _open(tester, [_image('1:0', a), _image('2:0', b)]);

      await tester.tap(_thumb('2:0'));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('galleryDownload')));
      await _settle(tester);
      await tester.pump(const Duration(milliseconds: 500));

      expect(calls, hasLength(1));
      expect(calls.single['path'], b.path);
      expect(find.text('Image saved to gallery'), findsOneWidget);
    });

    testWidgets('Rotate turns the selected image, and only that one', (
      tester,
    ) async {
      await _open(tester, await _images(tester, 3));
      await tester.tap(_thumb('2:0'));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('galleryRotate')));
      await tester.pumpAndSettle();

      // The turn the page is drawn at, read off its rotation widget.
      double turnsOf(String key) {
        final dynamic rotation = tester.widget(
          find.descendant(
            of: find.byKey(ValueKey('galleryPage_$key')),
            matching: find.byKey(const ValueKey('galleryRotation')),
          ),
        );
        // ignore: avoid_dynamic_calls
        return rotation.quarterTurns.value as double;
      }
      expect(turnsOf('2:0'), 1);

      await tester.tap(_thumb('1:0'));
      await _settle(tester);
      expect(turnsOf('1:0'), 0);
      await tester.tap(_thumb('2:0'));
      await _settle(tester);
      expect(turnsOf('2:0'), 1);
    });
  });

  group('large galleries', () {
    testWidgets('only the thumbnails in view are built, each decoded at '
        'thumbnail size; only the pages in view load', (tester) async {
      final images = await _images(tester, 300);
      await _open(tester, images, initialKey: '150:0');
      expect(_counter(tester), '150 / 300');

      final thumbs = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('galleryThumb_'),
      );
      expect(thumbs.evaluate().length, lessThan(20));
      final pages = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('galleryPage_'),
      );
      expect(pages.evaluate().length, lessThanOrEqualTo(3));

      // A thumbnail asks for a small decode, never the full picture.
      final thumbImage = tester.widget<Image>(
        find.descendant(of: _thumb('150:0'), matching: find.byType(Image)),
      );
      expect(thumbImage.image, isA<ResizeImage>());
      expect((thumbImage.image as ResizeImage).width, lessThanOrEqualTo(208));
    });

    testWidgets('network thumbnails are decoded small too, with a '
        'placeholder while they load', (tester) async {
      await _open(tester, [_image('1:0', null), _image('2:0', null)]);
      final thumbs = tester.widgetList<CachedNetworkImage>(
        find.descendant(of: _strip, matching: find.byType(CachedNetworkImage)),
      );
      expect(thumbs, hasLength(2));
      for (final t in thumbs) {
        expect(t.memCacheWidth, isNotNull);
        expect(t.memCacheWidth, lessThanOrEqualTo(208));
        expect(t.placeholder, isNotNull);
        expect(t.errorWidget, isNotNull);
      }
      // The image cache's cleanup timer runs out with the viewer gone.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 11));
    });
  });

  group('reading direction', () {
    testWidgets('Arabic: the text on the right, the actions on the left with '
        'Close outermost; the strip runs right to left', (tester) async {
      await _open(
        tester,
        await _images(tester, 3),
        locale: const Locale('ar'),
      );
      const width = 400.0;
      expect(find.text('صورة مرفقة'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('galleryDetails'))).data,
        startsWith('من العميل · '),
      );
      expect(
        tester.getCenter(find.byKey(const ValueKey('galleryTitle'))).dx,
        greaterThan(width / 2),
      );
      final close = _x(tester, 'galleryClose');
      final download = _x(tester, 'galleryDownload');
      final rotate = _x(tester, 'galleryRotate');
      expect(close, lessThan(download));
      expect(download, lessThan(rotate));
      expect(rotate, lessThan(width / 2));
      expect(
        tester.getCenter(_thumb('1:0')).dx,
        greaterThan(tester.getCenter(_thumb('2:0')).dx),
      );
      expect(_counter(tester), '1 من 3');
      // "Next" is on the left.
      expect(_x(tester, 'galleryNext'), lessThan(width / 2));
    });

    testWidgets('English: the mirror image', (tester) async {
      await _open(tester, await _images(tester, 3));
      const width = 400.0;
      expect(
        tester.getCenter(find.byKey(const ValueKey('galleryTitle'))).dx,
        lessThan(width / 2),
      );
      final close = _x(tester, 'galleryClose');
      final download = _x(tester, 'galleryDownload');
      final rotate = _x(tester, 'galleryRotate');
      expect(close, greaterThan(download));
      expect(download, greaterThan(rotate));
      expect(
        tester.getCenter(_thumb('1:0')).dx,
        lessThan(tester.getCenter(_thumb('2:0')).dx),
      );
      expect(_x(tester, 'galleryNext'), greaterThan(width / 2));
    });
  });

  group('screen sizes', () {
    for (final (name, size) in [
      ('a small phone', const Size(320, 568)),
      ('a large phone', const Size(430, 932)),
      ('a phone on its side', const Size(844, 390)),
    ]) {
      for (final locale in [const Locale('en'), const Locale('ar')]) {
        testWidgets('$name (${locale.languageCode}): nothing overlaps, the '
            'picture sits whole between the header and the strip', (
          tester,
        ) async {
          final file = await _png(tester, 'wide', width: 1600, height: 900);
          await _open(tester, [
            for (var i = 1; i <= 6; i++) _image('$i:0', file),
          ], size: size, locale: locale);
          expect(tester.takeException(), isNull);

          final header = tester.getRect(
            find.ancestor(
              of: find.byKey(const ValueKey('galleryTitle')),
              matching: find.byType(Row),
            ).first,
          );
          final strip = tester.getRect(_strip);
          final counter = tester.getRect(
            find.byKey(const ValueKey('galleryCounter')),
          );
          final picture = tester.getRect(
            find.descendant(
              of: find.byKey(const ValueKey('galleryPage_1:0')),
              matching: find.byType(RawImage),
            ),
          );
          final rotation = tester.renderObject<RenderBox>(
            find.descendant(
              of: find.byKey(const ValueKey('galleryPage_1:0')),
              matching: find.byKey(const ValueKey('galleryRotation')),
            ),
          );
          final area = rotation.localToGlobal(Offset.zero) & rotation.size;
          expect(area.top, greaterThanOrEqualTo(header.bottom - 0.5));
          expect(area.bottom, lessThanOrEqualTo(strip.top + 0.5));
          expect(counter.bottom, lessThanOrEqualTo(size.height + 0.5));
          expect(area.height, greaterThan(100));
          // Contained, centred, aspect kept (the RawImage lays out at the
          // picture's own size; the fit is a paint transform).
          final fitted = picture.size.aspectRatio;
          expect(fitted, closeTo(1600 / 900, 0.01));
          for (final key in [
            'galleryRotate',
            'galleryDownload',
            'galleryClose',
          ]) {
            final r = tester.getRect(find.byKey(ValueKey(key)));
            expect(r.left, greaterThanOrEqualTo(-0.5), reason: key);
            expect(r.right, lessThanOrEqualTo(size.width + 0.5), reason: key);
            expect(r.width, greaterThanOrEqualTo(40), reason: key);
          }
        });
      }
    }
  });
}
