/// Registered mobile devices — `EmployeeDeviceList` / `EmployeeDevice`, as
/// `GET /devices/mine/` and `GET /devices/employee/{id}/` return them.
///
/// Only what the server sends, and the server deliberately sends no install
/// identifier, session key, push token or IP address: nothing here can be
/// used to take a device over, so nothing here needs redacting.
library;

import '../utils/json_safe.dart';

/// One installation of the app, as its owner or an administrator sees it.
class MobileDevice {
  const MobileDevice({
    required this.id,
    this.label = '',
    this.platform = '',
    this.appVersion = '',
    this.deviceModel = '',
    this.authorized = false,
    this.authorizedAt,
    this.revokedAt,
    this.revokedReason = '',
    this.lastActiveAt,
    this.notificationsEnabled = false,
    this.activeSessions = 0,
    this.isCurrentDevice = false,
  });

  factory MobileDevice.fromJson(Map<String, dynamic> json) => MobileDevice(
    id: JsonSafe.asInt(json['id']),
    label: JsonSafe.asString(json['label']).trim(),
    platform: JsonSafe.asString(json['platform']).trim(),
    appVersion: JsonSafe.asString(json['app_version']).trim(),
    deviceModel: JsonSafe.asString(json['device_model']).trim(),
    authorized: JsonSafe.asBool(json['authorized']),
    authorizedAt: _parseDate(json['authorized_at']),
    revokedAt: _parseDate(json['revoked_at']),
    revokedReason: JsonSafe.asString(json['revoked_reason']),
    lastActiveAt: _parseDate(json['last_active_at']),
    notificationsEnabled: JsonSafe.asBool(json['notifications_enabled']),
    activeSessions: JsonSafe.asInt(json['active_sessions']),
    isCurrentDevice: JsonSafe.asBool(json['is_current_device']),
  );

  /// The server's row id — the handle `DELETE /devices/{id}/` takes. Not the
  /// install identifier.
  final int id;

  /// The name the device was given (renaming is `PATCH …/label/`).
  final String label;

  /// `ANDROID`, `IOS` or `WEB`, as sent.
  final String platform;
  final String appVersion;
  final String deviceModel;

  /// Counts against the limit and may sign in. False once revoked.
  final bool authorized;
  final DateTime? authorizedAt;
  final DateTime? revokedAt;
  final String revokedReason;
  final DateTime? lastActiveAt;
  final bool notificationsEnabled;

  /// How many mobile sessions are bound to it — a count, never the keys.
  final int activeSessions;

  /// The list was read from this very device.
  final bool isCurrentDevice;

  /// What to call it: its label, else its model. Empty when the server knows
  /// neither — the screen says "Unnamed device" then.
  String get name => label.isNotEmpty ? label : deviceModel;

  /// As the server reports it after `DELETE /devices/{id}/`: no longer
  /// authorized, no sessions, revoked [at].
  MobileDevice revoked(DateTime at) => MobileDevice(
    id: id,
    label: label,
    platform: platform,
    appVersion: appVersion,
    deviceModel: deviceModel,
    authorized: false,
    authorizedAt: authorizedAt,
    revokedAt: at,
    revokedReason: revokedReason,
    lastActiveAt: lastActiveAt,
    notificationsEnabled: false,
    activeSessions: 0,
    isCurrentDevice: isCurrentDevice,
  );
}

/// One employee's devices and the limit they count against.
class MobileDeviceList {
  const MobileDeviceList({
    required this.employeeId,
    required this.limit,
    this.limitOverride,
    required this.roleDefaultLimit,
    required this.enforced,
    required this.authorizedCount,
    this.devices = const [],
  });

  factory MobileDeviceList.fromJson(Map<String, dynamic> json) =>
      MobileDeviceList(
        employeeId: JsonSafe.asInt(json['employee_id']),
        limit: JsonSafe.asInt(json['mobile_device_limit']),
        limitOverride: JsonSafe.asIntOrNull(
          json['mobile_device_limit_override'],
        ),
        roleDefaultLimit: JsonSafe.asInt(json['role_default_limit']),
        enforced: JsonSafe.asBool(json['enforced']),
        authorizedCount: JsonSafe.asInt(json['authorized_count']),
        devices: JsonSafe.parseList(json['devices'], MobileDevice.fromJson),
      );

  final int employeeId;

  /// The limit in force: the employee's override, else their role's default.
  /// Always the server's number — the app never assumes one.
  final int limit;
  final int? limitOverride;
  final int roleDefaultLimit;

  /// Whether the organization refuses sign-ins over [limit] yet.
  final bool enforced;

  /// Devices counting against [limit] now.
  final int authorizedCount;
  final List<MobileDevice> devices;

  /// The list once device [deviceId] has been revoked, before the server is
  /// asked again: the device no longer authorized, and no longer counted.
  MobileDeviceList withRevoked(int deviceId, DateTime at) {
    final target = devices.where((d) => d.id == deviceId).firstOrNull;
    final freed = (target?.authorized ?? false) ? 1 : 0;
    return MobileDeviceList(
      employeeId: employeeId,
      limit: limit,
      limitOverride: limitOverride,
      roleDefaultLimit: roleDefaultLimit,
      enforced: enforced,
      authorizedCount: authorizedCount - freed < 0
          ? 0
          : authorizedCount - freed,
      devices: [
        for (final device in devices)
          device.id == deviceId ? device.revoked(at) : device,
      ],
    );
  }
}

DateTime? _parseDate(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value)?.toLocal();
}
