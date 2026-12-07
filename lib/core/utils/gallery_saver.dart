/// Saving a picture to the device's shared gallery — Android's
/// `Pictures/Scenario`, through `MainActivity`'s `scenario/gallery` channel
/// (`GallerySaver.kt`): a MediaStore insert on Android 10+, the public folder
/// plus the media scanner on Android 7–9.
library;

import 'package:flutter/services.dart';

/// Where a saved image went.
class GallerySaveResult {
  const GallerySaveResult({
    required this.uri,
    required this.name,
    required this.relativePath,
  });

  /// Its MediaStore entry (`content://media/…`).
  final String uri;

  /// The name it was saved under — the requested one, or that with " (1)"…
  /// when the folder already had it.
  final String name;

  /// `Pictures/Scenario`.
  final String relativePath;
}

/// The platform refused or failed. [code] is `permission_denied` (Android 9
/// and earlier, storage access refused), `save_failed`, `busy` or
/// `invalid_args`.
class GallerySaveException implements Exception {
  const GallerySaveException(this.code, [this.message]);

  final String code;
  final String? message;

  bool get permissionDenied => code == 'permission_denied';

  @override
  String toString() => 'GallerySaveException($code): $message';
}

class GallerySaver {
  const GallerySaver._();

  static const channel = MethodChannel('scenario/gallery');

  /// The folder images are saved to, under the shared Pictures directory.
  static const album = 'Scenario';
  static const relativePath = 'Pictures/$album';

  /// Copies the complete image file at [path] into the gallery as [name]
  /// ([mimeType]), byte for byte. Completes once the image is written and
  /// published; throws [GallerySaveException] otherwise.
  static Future<GallerySaveResult> saveImage({
    required String path,
    required String name,
    required String mimeType,
  }) async {
    final Map<String, dynamic>? saved;
    try {
      saved = await channel.invokeMapMethod<String, dynamic>('saveImage', {
        'path': path,
        'name': name,
        'mimeType': mimeType,
      });
    } on PlatformException catch (error) {
      throw GallerySaveException(error.code, error.message);
    } on MissingPluginException {
      throw const GallerySaveException('unavailable');
    }
    if (saved == null) throw const GallerySaveException('save_failed');
    return GallerySaveResult(
      uri: '${saved['uri'] ?? ''}',
      name: '${saved['name'] ?? name}',
      relativePath: '${saved['relativePath'] ?? relativePath}',
    );
  }
}
