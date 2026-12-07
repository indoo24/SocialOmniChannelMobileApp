/// Download in the image gallery saves the picture to the device's shared
/// gallery — Android's `Pictures/Scenario`, through the `scenario/gallery`
/// channel (`GallerySaver.kt`, MediaStore) — instead of the app's own
/// storage.
///
/// The platform side is a fake here that behaves as MediaStore does (a taken
/// name gets " (1)") and records exactly what it was handed, so these pin the
/// Dart side: what is saved (the complete original bytes, under a name and
/// type that match them), what is refused, one save per tap, and what the
/// agent is told. The native write itself needs a device — see the report.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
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

/// A real 1 × 1 PNG.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
  'WjR9awAAAABJRU5ErkJggg==',
);

/// JPEG's signature, then filler: enough for the type to be read from it.
final _jpeg = Uint8List.fromList([
  0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, //
  for (var i = 0; i < 200; i++) i % 251,
]);

/// What an expired link or a proxy error page sends instead of an image.
final _html = utf8.encode('<!doctype html><html><body>Not found</body></html>');

/// The device's gallery as MediaStore keeps it: `Pictures/Scenario`, by
/// name, with the bytes each entry was written with.
class _FakeGallery {
  final saved = <String, Uint8List>{};
  final calls = <Map<String, Object?>>[];

  /// Holds each save until completed.
  Completer<void>? gate;

  /// Fails each save with this platform error code.
  String? failWith;

  Future<Object?> handle(MethodCall call) async {
    if (call.method != 'saveImage') throw MissingPluginException();
    final args = Map<String, Object?>.from(call.arguments as Map);
    calls.add(args);
    // Read now, as the platform would: what was in the file when handed over.
    final bytes = File(args['path']! as String).readAsBytesSync();
    if (gate case final gate?) await gate.future;
    if (failWith case final code?) {
      throw PlatformException(code: code, message: 'Refused.');
    }
    // MediaStore's own rule: a name already in the folder gets " (n)".
    final requested = args['name']! as String;
    var name = requested;
    final dot = requested.lastIndexOf('.');
    for (var n = 1; saved.containsKey(name); n++) {
      name = '${requested.substring(0, dot)} ($n)${requested.substring(dot)}';
    }
    saved[name] = bytes;
    return {
      'uri': 'content://media/external/images/media/${saved.length}',
      'name': name,
      'relativePath': 'Pictures/Scenario',
    };
  }
}

/// Keeps the app's own folders (download cache, the old save path) inside
/// the test's temp directory.
class _Folders extends PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async => _dir.path;

  @override
  Future<String?> getApplicationDocumentsPath() async => _dir.path;

  @override
  Future<String?> getApplicationSupportPath() async => _dir.path;

  @override
  Future<String?> getDownloadsPath() async => _dir.path;
}

late _FakeGallery _gallery;
late Directory _dir;

File _file(String name, List<int> bytes) =>
    File('${_dir.path}/$name')..writeAsBytesSync(bytes);

MessageAttachment _attachment(
  File file, {
  String fileName = 'photo.png',
  String id = '',
}) => MessageAttachment(
  type: 'IMAGE',
  attachmentId: id,
  fileName: fileName,
  mimeType: 'image/png',
  url: 'https://cdn.example.com/a.png',
  localFilePath: file.path,
);

/// Serves attachment downloads: [bytes], or a 404 when null.
class _Downloads implements HttpClientAdapter {
  _Downloads(this.bytes);

  final List<int>? bytes;
  var requests = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests++;
    final body = bytes;
    if (body == null) {
      return ResponseBody.fromString(
        '{"error": {"code": "not_found", "message": "Gone."}}',
        404,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromBytes(body, 200);
  }

  @override
  void close({bool force = false}) {}
}

Future<void> _openGallery(
  WidgetTester tester,
  MessageAttachment attachment, {
  Locale locale = const Locale('en'),
  HttpClientAdapter? downloads,
}) async {
  final client = ApiClient.create(cookieJar: CookieJar());
  if (downloads != null) client.raw.httpClientAdapter = downloads;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [apiClientProvider.overrideWithValue(client)],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ImageGalleryViewer(
          images: [GalleryImage(key: '5:0', attachment: attachment)],
          initialKey: '5:0',
        ),
      ),
    ),
  );
  await tester.pump();
}

/// Lets file reads, the download and the fake platform answer (real time),
/// and the clock move on (the download's own timers), then frames.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
}

Finder get _download => find.byKey(const ValueKey('galleryDownload'));

IconButton _downloadButton(WidgetTester tester) => tester.widget<IconButton>(
  find.descendant(of: _download, matching: find.byType(IconButton)),
);

Future<void> _tapDownload(WidgetTester tester) async {
  await tester.tap(_download);
  await _settle(tester);
  // A message replacing another waits for that one to slide away.
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUp(() {
    _gallery = _FakeGallery();
    _dir = Directory.systemTemp.createTempSync('gallery_save');
    PathProviderPlatform.instance = _Folders();
    AttachmentHelper.savesImagesToGallery = () => true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(GallerySaver.channel, _gallery.handle);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(GallerySaver.channel, null);
    AttachmentHelper.savesImagesToGallery = () => Platform.isAndroid;
    _dir.deleteSync(recursive: true);
  });

  group('saving', () {
    testWidgets('Download saves the picture to the gallery and says so', (
      tester,
    ) async {
      final file = _file('received.png', _png);
      await _openGallery(tester, _attachment(file));
      await _tapDownload(tester);

      expect(_gallery.calls, [
        {'path': file.path, 'name': 'photo.png', 'mimeType': 'image/png'},
      ]);
      expect(_gallery.saved.keys, ['photo.png']);
      expect(find.text('Image saved to gallery'), findsOneWidget);
    });

    testWidgets('into Pictures/Scenario — the shared collection, not the '
        "app's storage", (tester) async {
      expect(GallerySaver.relativePath, 'Pictures/Scenario');
      final file = _file('received.png', _png);
      final result = await tester.runAsync(
        () => GallerySaver.saveImage(
          path: file.path,
          name: 'photo.png',
          mimeType: 'image/png',
        ),
      );
      expect(result!.relativePath, 'Pictures/Scenario');
      // A MediaStore entry, which is what makes gallery apps list it.
      expect(result.uri, startsWith('content://media/'));
      expect(_gallery.saved.containsKey(result.name), isTrue);
    });

    testWidgets('the original bytes, whole: downloaded once, copied as they '
        'are, nothing left half-written', (tester) async {
      final downloads = _Downloads(_jpeg);
      final id = 'att-${DateTime.now().microsecondsSinceEpoch}';
      final attachment = MessageAttachment(
        type: 'IMAGE',
        attachmentId: id,
        fileName: 'IMG_2041.jpg',
        mimeType: 'image/jpeg',
        url: 'https://cdn.example.com/IMG_2041.jpg',
      );
      await _openGallery(tester, attachment, downloads: downloads);
      await _tapDownload(tester);
      await _settle(tester);

      expect(downloads.requests, 1);
      expect(_gallery.calls.single['mimeType'], 'image/jpeg');
      expect(_gallery.calls.single['name'], 'IMG_2041.jpg');
      expect(_gallery.saved['IMG_2041.jpg'], _jpeg);
      // The file handed over was the finished download, not its .part.
      expect(_gallery.calls.single['path'] as String, isNot(endsWith('.part')));
      expect(find.text('Image saved to gallery'), findsOneWidget);

      // The viewer showed it from the network: let the image cache's
      // cleanup timer run out.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 11));
    });

    testWidgets('the same picture twice: two images, neither overwritten', (
      tester,
    ) async {
      final file = _file('received.png', _png);
      await _openGallery(tester, _attachment(file));
      await _tapDownload(tester);
      await _tapDownload(tester);

      expect(_gallery.saved.keys, ['photo.png', 'photo (1).png']);
      expect(_gallery.saved['photo.png'], _png);
      expect(_gallery.saved['photo (1).png'], _png);
    });
  });

  group('one save at a time', () {
    testWidgets('a spinner meanwhile, and further taps save nothing more', (
      tester,
    ) async {
      final file = _file('received.png', _png);
      final attachment = _attachment(file);
      _gallery.gate = Completer();
      await _openGallery(tester, attachment);

      await tester.tap(_download);
      await _settle(tester);
      expect(
        find.descendant(
          of: _download,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      expect(_downloadButton(tester).onPressed, isNull);
      expect(AttachmentHelper.isSavingImage(attachment), isTrue);

      await tester.tap(_download, warnIfMissed: false);
      // From anywhere else too: joins the save under way.
      final context = tester.element(_download);
      unawaited(
        AttachmentHelper.saveImageToGallery(
          context: context,
          attachment: attachment,
          api: ApiClient.create(cookieJar: CookieJar()),
        ),
      );
      await _settle(tester);
      expect(_gallery.calls, hasLength(1));

      _gallery.gate!.complete();
      await _settle(tester);
      expect(_gallery.saved, hasLength(1));
      expect(find.byIcon(Icons.file_download_outlined), findsOneWidget);
      expect(AttachmentHelper.isSavingImage(attachment), isFalse);
    });
  });

  group('refusals and failures', () {
    testWidgets('not an image (an error page saved as .png): refused, '
        'nothing saved', (tester) async {
      final file = _file('received.png', _html);
      await _openGallery(tester, _attachment(file));
      await _tapDownload(tester);
      expect(_gallery.calls, isEmpty);
      expect(
        find.text("This file isn't an image that can be saved to the gallery."),
        findsOneWidget,
      );
    });

    testWidgets('a download that fails says so, and nothing is saved', (
      tester,
    ) async {
      final attachment = MessageAttachment(
        type: 'IMAGE',
        attachmentId: 'att-gone-${DateTime.now().microsecondsSinceEpoch}',
        fileName: 'gone.jpg',
        url: 'https://cdn.example.com/gone.jpg',
      );
      await _openGallery(tester, attachment, downloads: _Downloads(null));
      await _tapDownload(tester);
      await _settle(tester);
      expect(_gallery.calls, isEmpty);
      expect(
        find.text("Couldn't download the image. Please try again."),
        findsOneWidget,
      );
    });

    testWidgets('the platform failing to write says so', (tester) async {
      _gallery.failWith = 'save_failed';
      final file = _file('received.png', _png);
      await _openGallery(tester, _attachment(file));
      await _tapDownload(tester);
      expect(_gallery.saved, isEmpty);
      expect(
        find.text("Couldn't save the image to the gallery. Please try again."),
        findsOneWidget,
      );
      // And Download is offered again.
      expect(_downloadButton(tester).onPressed, isNotNull);
    });

    testWidgets('storage access refused (Android 9 and earlier) says what '
        'to allow', (tester) async {
      _gallery.failWith = 'permission_denied';
      final file = _file('received.png', _png);
      await _openGallery(tester, _attachment(file));
      await _tapDownload(tester);
      expect(
        find.text('Allow storage access to save images to the gallery.'),
        findsOneWidget,
      );
    });
  });

  group('names and types', () {
    test('the type comes from the bytes; only gallery formats pass', () {
      expect(AttachmentHelper.galleryImageType(_png), 'image/png');
      expect(AttachmentHelper.galleryImageType(_jpeg), 'image/jpeg');
      expect(AttachmentHelper.galleryImageType(utf8.encode('GIF89a....')),
          'image/gif');
      expect(
        AttachmentHelper.galleryImageType(
          utf8.encode('RIFF\x00\x00\x00\x00WEBPVP8 '),
        ),
        'image/webp',
      );
      expect(AttachmentHelper.galleryImageType([0x42, 0x4D, 0, 0]), 'image/bmp');
      expect(AttachmentHelper.galleryImageType(_html), isNull);
      expect(AttachmentHelper.galleryImageType(utf8.encode('%PDF-1.7')), isNull);
      // TIFF: a real image, but not one the gallery or this app shows.
      expect(
        AttachmentHelper.galleryImageType([0x49, 0x49, 0x2A, 0x00, 0, 0]),
        isNull,
      );
      expect(AttachmentHelper.galleryImageType(const []), isNull);
    });

    test('the extension follows the bytes; a nameless image gets a safe '
        'one', () {
      MessageAttachment named(String name, {String id = ''}) =>
          MessageAttachment(type: 'IMAGE', fileName: name, attachmentId: id);

      expect(
        AttachmentHelper.galleryFileName(named('photo.jpg'), 'image/png'),
        'photo.png',
      );
      expect(
        AttachmentHelper.galleryFileName(named('scan.JPEG'), 'image/jpeg'),
        'scan.JPEG',
      );
      expect(
        AttachmentHelper.galleryFileName(named('invoice.v2'), 'image/webp'),
        'invoice.v2.webp',
      );
      expect(
        AttachmentHelper.galleryFileName(named('a/b:c?.png'), 'image/png'),
        'a_b_c_.png',
      );
      expect(
        AttachmentHelper.galleryFileName(named('', id: '991'), 'image/jpeg'),
        'photo991.jpg',
      );
      expect(
        AttachmentHelper.galleryFileName(named(''), 'image/png'),
        matches(RegExp(r'^photo\d+\.png$')),
      );
    });
  });

  group('messages', () {
    testWidgets('in Arabic', (tester) async {
      final file = _file('received.png', _png);
      await _openGallery(tester, _attachment(file), locale: const Locale('ar'));
      await _tapDownload(tester);
      expect(find.text('تم حفظ الصورة في المعرض'), findsOneWidget);

      _gallery.failWith = 'save_failed';
      await _tapDownload(tester);
      expect(
        find.text('تعذّر حفظ الصورة في المعرض. يرجى المحاولة مرة أخرى.'),
        findsOneWidget,
      );
    });
  });

  group('other platforms', () {
    testWidgets('where there is no shared gallery (iOS), Download behaves as '
        'before and the channel is never used', (tester) async {
      AttachmentHelper.savesImagesToGallery = () => false;
      final file = _file('received.png', _png);
      await _openGallery(tester, _attachment(file));
      await _tapDownload(tester);
      expect(_gallery.calls, isEmpty);
      expect(find.textContaining('Saved to '), findsOneWidget);
    });
  });
}
