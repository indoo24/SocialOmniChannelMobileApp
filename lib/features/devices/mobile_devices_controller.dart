/// One employee's registered mobile devices, and signing one out.
///
/// Keyed by whose devices they are: `null` is the signed-in employee's own
/// (`GET /devices/mine/`, Profile), an id is that employee's
/// (`GET /devices/employee/{id}/`, their settings). The two are separate
/// entries even when an administrator opens their own record, so neither
/// screen ever shows the other's answer.
///
/// Auto-disposed: the list is read fresh each time a screen shows it, and
/// none of it outlives the screen (or the session — see `session_reset.dart`).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/mobile_device.dart';
import '../../core/providers.dart';

class MobileDevicesController extends AsyncNotifier<MobileDeviceList> {
  MobileDevicesController(this.employeeId);

  /// Whose devices: null — the signed-in employee's.
  final int? employeeId;

  /// Revokes in flight, by device row id — a second request for the same
  /// device joins the first rather than being sent.
  final _revoking = <int, Future<int>>{};

  @override
  Future<MobileDeviceList> build() {
    ref.watch(deviceRepositoryProvider);
    return _fetch();
  }

  Future<MobileDeviceList> _fetch() {
    final repository = ref.read(deviceRepositoryProvider);
    final id = employeeId;
    return id == null ? repository.mine() : repository.forEmployee(id);
  }

  /// Signs [device] out (`DELETE /devices/{id}/`) and returns how many
  /// mobile sessions that ended. Throws what the request throws, leaving the
  /// list as it was.
  ///
  /// On success the device shows as revoked and stops counting against the
  /// limit at once; the list is then read again quietly for the server's
  /// own figures. When [device] is the one this app runs on, that read is
  /// the request the server answers 401 — the app's usual expired-session
  /// path then signs it out, as any revoked session is.
  Future<int> revoke(MobileDevice device) =>
      _revoking[device.id] ??= _revoke(device).whenComplete(() {
        // A block, not `=> remove(...)`: remove returns this very future,
        // and whenComplete would wait for it — that is, for itself.
        _revoking.remove(device.id);
      });

  Future<int> _revoke(MobileDevice device) async {
    final ended = await ref.read(deviceRepositoryProvider).revoke(device.id);
    if (!ref.mounted) return ended;
    if (state.value case final list?) {
      state = AsyncData(list.withRevoked(device.id, DateTime.now()));
    }
    unawaited(refreshQuietly());
    return ended;
  }

  /// Reads the list again and replaces it — or, on failure, keeps the one
  /// shown. Never shows a loading or error state over a list.
  Future<void> refreshQuietly() async {
    try {
      final fresh = await _fetch();
      if (ref.mounted) state = AsyncData(fresh);
    } on Object {
      // The list on screen stays. An ended session is handled app-wide.
    }
  }
}

final mobileDevicesProvider = AsyncNotifierProvider.autoDispose
    .family<MobileDevicesController, MobileDeviceList, int?>(
      MobileDevicesController.new,
    );
