/// Mobile devices. `POST /api/devices/*` registers this installation for
/// push — see `NOTIFICATIONS_INTEGRATION.md` §3 — and is fire-and-forget
/// from the app's point of view. The reads and the revoke below back the
/// Mobile devices section (Profile, and an employee's settings): the backend
/// row (`EmployeeDevice`) read back as [MobileDevice], which never carries
/// the install identifier.
library;

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../logging/app_log.dart';
import '../models/mobile_device.dart';
import '../utils/json_safe.dart';

class DeviceRepository {
  DeviceRepository(this._api);

  final ApiClient _api;

  static void _log(String message) => AppLog.debug('DeviceRepository', message);

  /// Idempotent on `deviceIdentifier` — safe to call on every launch and
  /// again whenever the FCM token rotates.
  Future<void> register({
    required String deviceIdentifier,
    required String platform,
    String? pushToken,
  }) async {
    _log(
      'register() start — device: ${AppLog.redact(deviceIdentifier)}, platform: $platform, '
      'hasToken: ${pushToken != null && pushToken.isNotEmpty}',
    );
    try {
      await _api.post<dynamic>(
        '/devices/register/',
        body: {
          'device_identifier': deviceIdentifier,
          'platform': platform,
          if (pushToken != null && pushToken.isNotEmpty)
            'push_token': pushToken,
        },
      );
      _log('register() succeeded — device: ${AppLog.redact(deviceIdentifier)}');
    } on ApiException catch (error) {
      _log(
        'register() failed — device: ${AppLog.redact(deviceIdentifier)}, '
        '${error.runtimeType}(status: ${error.statusCode}, code: '
        '${error.code}): ${error.message}',
      );
      rethrow;
    }
  }

  /// Cheap "still alive" ping. A `not_registered` error means the row is
  /// gone (e.g. the backend pruned a dead token) — the caller should
  /// [register] again.
  Future<void> heartbeat({
    required String deviceIdentifier,
    String? pushToken,
  }) async {
    _log('heartbeat() start — device: ${AppLog.redact(deviceIdentifier)}');
    try {
      await _api.post<dynamic>(
        '/devices/heartbeat/',
        body: {
          'device_identifier': deviceIdentifier,
          if (pushToken != null && pushToken.isNotEmpty)
            'push_token': pushToken,
        },
      );
      _log(
        'heartbeat() succeeded — device: ${AppLog.redact(deviceIdentifier)}',
      );
    } on ApiException catch (error) {
      _log(
        'heartbeat() failed — device: ${AppLog.redact(deviceIdentifier)}, '
        '${error.runtimeType}(status: ${error.statusCode}, code: '
        '${error.code}): ${error.message}',
      );
      rethrow;
    }
  }

  /// The signed-in employee's devices — `GET /devices/mine/`. Every role.
  Future<MobileDeviceList> mine() async {
    final data = await _api.get<Map<String, dynamic>>('/devices/mine/');
    return MobileDeviceList.fromJson(data);
  }

  /// [employeeId]'s devices — `GET /devices/employee/{id}/`. The server
  /// requires `employee.manage` and an employee of the caller's
  /// organization (another organization's answers 404).
  Future<MobileDeviceList> forEmployee(int employeeId) async {
    final data = await _api.get<Map<String, dynamic>>(
      '/devices/employee/$employeeId/',
    );
    return MobileDeviceList.fromJson(data);
  }

  /// Signs device [deviceId] out — `DELETE /devices/{id}/`: every mobile
  /// session bound to it ends, its push token is cleared and its slot is
  /// freed; it is signed out on its next request. Web sessions are
  /// untouched. Allowed for the owner or an `employee.manage` holder.
  ///
  /// Returns how many sessions ended (`sessions_ended`).
  Future<int> revoke(int deviceId) async {
    _log('revoke() start — device row $deviceId');
    final data = await _api.delete<dynamic>('/devices/$deviceId/');
    final ended = JsonSafe.asInt(JsonSafe.asMap(data)['sessions_ended']);
    _log('revoke() succeeded — device row $deviceId, sessions ended: $ended');
    return ended;
  }

  /// Deactivates the device row so push stops. Never errors on an unknown
  /// device, so this is always safe to call from logout cleanup.
  Future<void> unregister(String deviceIdentifier) async {
    _log('unregister() start — device: ${AppLog.redact(deviceIdentifier)}');
    try {
      await _api.post<dynamic>(
        '/devices/unregister/',
        body: {'device_identifier': deviceIdentifier},
      );
      _log(
        'unregister() succeeded — device: ${AppLog.redact(deviceIdentifier)}',
      );
    } on ApiException catch (error) {
      _log(
        'unregister() failed — device: ${AppLog.redact(deviceIdentifier)}, '
        '${error.runtimeType}(status: ${error.statusCode}, code: '
        '${error.code}): ${error.message}',
      );
      rethrow;
    }
  }
}
