/// Mobile devices — the web's mobile-devices card, in Profile (the signed-in
/// employee's own, `GET /devices/mine/`) and in an employee's settings (that
/// employee's, `GET /devices/employee/{id}/`, for `employee.manage`).
///
/// Pins what is read and shown (the server's count and limit, the current
/// device, no identifiers), what signing a device out sends
/// (`DELETE /devices/{id}/`, after a confirmation, once), what success and
/// failure leave on screen, who is offered it, and both reading directions.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scenario_mobile/core/api/api_client.dart';
import 'package:scenario_mobile/core/models/directory.dart';
import 'package:scenario_mobile/core/models/employee.dart';
import 'package:scenario_mobile/core/models/mobile_device.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/devices/mobile_devices_controller.dart';
import 'package:scenario_mobile/features/devices/mobile_devices_section.dart';
import 'package:scenario_mobile/features/directory/employee_form_sheet.dart';
import 'package:scenario_mobile/features/settings/settings_screen.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';

Map<String, dynamic> _device(
  int id, {
  String label = '',
  String platform = 'ANDROID',
  String model = '',
  bool authorized = true,
  bool current = false,
  int sessions = 1,
  String? lastActive = '2026-12-06T09:50:00Z',
}) => {
  'id': id,
  'label': label,
  'platform': platform,
  'app_version': '1.2.5',
  'device_model': model,
  'authorized': authorized,
  'authorized_at': '2026-12-01T08:00:00Z',
  'revoked_at': authorized ? null : '2026-12-02T08:00:00Z',
  'revoked_reason': '',
  'last_active_at': lastActive,
  'notifications_enabled': true,
  'active_sessions': sessions,
  'is_current_device': current,
  // Never sent by the server; here to prove it would never be shown.
  'device_identifier': 'install-secret-0001',
};

/// The server: one device list per owner, keyed `null` for the caller.
class _Server implements HttpClientAdapter {
  _Server({
    Map<int?, List<Map<String, dynamic>>>? devices,
    this.limit = 3,
    this.enforced = true,
  }) : devices =
           devices ??
           {
             null: [
               _device(1, label: 'Android', current: true),
               _device(2, label: 'iPhone', platform: 'IOS', sessions: 2),
               _device(3, label: 'Old tablet', authorized: false),
             ],
           };

  final Map<int?, List<Map<String, dynamic>>> devices;
  int limit;
  bool enforced;

  /// Answers device-list reads with this status instead.
  int? listFailure;

  /// Holds device-list reads until completed.
  Completer<void>? listGate;

  /// Holds sign-outs until completed.
  Completer<void>? revokeGate;

  /// Answers sign-outs with this status (and message) instead.
  int? revokeFailure;
  String revokeFailureMessage = '';

  /// Once the current device is signed out, its next request is refused.
  bool sessionEnded = false;

  final requests = <RequestOptions>[];

  int count(String method, String path) =>
      requests.where((r) => r.method == method && r.path == path).length;

  Map<String, dynamic> _list(int? owner) {
    final rows = devices[owner] ?? const [];
    return {
      'employee_id': owner ?? 1,
      'mobile_device_limit': limit,
      'mobile_device_limit_override': null,
      'role_default_limit': limit,
      'enforced': enforced,
      'authorized_count': rows.where((d) => d['authorized'] == true).length,
      'devices': rows,
    };
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = options.path;
    if (sessionEnded) {
      return _json({
        'error': {'code': 'not_authenticated', 'message': 'Signed out.'},
      }, 401);
    }
    final mine = path == '/devices/mine/';
    final employee = RegExp(r'^/devices/employee/(\d+)/$').firstMatch(path);
    if (options.method == 'GET' && (mine || employee != null)) {
      if (listGate case final gate?) await gate.future;
      if (listFailure case final status?) {
        return _json({
          'error': {'code': 'error', 'message': ''},
        }, status);
      }
      return _json(_list(mine ? null : int.parse(employee!.group(1)!)));
    }
    final revoke = RegExp(r'^/devices/(\d+)/$').firstMatch(path);
    if (options.method == 'DELETE' && revoke != null) {
      if (revokeGate case final gate?) await gate.future;
      if (revokeFailure case final status?) {
        return _json({
          'error': {'code': 'error', 'message': revokeFailureMessage},
        }, status);
      }
      final id = int.parse(revoke.group(1)!);
      for (final rows in devices.values) {
        for (final d in rows) {
          if (d['id'] == id) {
            final ended = d['active_sessions'] as int;
            d
              ..['authorized'] = false
              ..['revoked_at'] = '2026-12-06T10:00:00Z'
              ..['active_sessions'] = 0;
            if (d['is_current_device'] == true) sessionEnded = true;
            return _json({'sessions_ended': ended});
          }
        }
      }
      return _json({
        'error': {'code': 'not_found', 'message': 'Not found.'},
      }, 404);
    }
    return _json(<String, dynamic>{});
  }

  static ResponseBody _json(Object body, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

const _agent = Employee(
  id: 1,
  email: 'sam@acme.test',
  fullName: 'Sam Agent',
  initials: 'SA',
  role: 'AGENT',
  roleDisplay: 'Agent',
  availability: 'ONLINE',
  permissions: {Perm.employeeView},
  visibilityScope: 'ASSIGNED',
);

const _admin = Employee(
  id: 1,
  email: 'ada@acme.test',
  fullName: 'Ada Admin',
  initials: 'AA',
  role: 'ADMIN',
  roleDisplay: 'Admin',
  availability: 'ONLINE',
  permissions: {Perm.employeeView, Perm.employeeManage},
  visibilityScope: 'ALL',
);

const _jane = DirectoryEmployee(
  id: 10,
  fullName: 'Jane Doe',
  initials: 'JD',
  email: 'jane@acme.test',
  role: 'AGENT',
  roleDisplay: 'Agent',
  availability: 'ONLINE',
  isActive: true,
  teamNames: [],
  maxOpenChats: null,
);

/// Reports of an ended session, as the app's expiry hook receives them.
var _expiries = 0;

Future<ProviderContainer> _pump(
  WidgetTester tester,
  _Server server, {
  required Widget home,
  Employee employee = _agent,
  Locale locale = const Locale('en'),
  Size size = const Size(390, 844),
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  _expiries = 0;
  final client = ApiClient.create(
    cookieJar: CookieJar(),
    onSessionExpired: (_) => _expiries++,
  );
  client.raw.httpClientAdapter = server;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(client),
        currentEmployeeProvider.overrideWithValue(employee),
        cookieJarProvider.overrideWithValue(CookieJar()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

/// The section alone, as Profile holds it: in a scrolling page.
Widget _page(Widget section) => Scaffold(
  body: ListView(padding: const EdgeInsets.all(16), children: [section]),
);

/// Lets requests land while a spinner may be animating.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Finder _inDevice(int id, Finder finder) => find.descendant(
  of: find.byKey(ValueKey('mobileDevice-$id')),
  matching: finder,
);

Finder _revokeButton(int id) => find.byKey(ValueKey('mobileDeviceRevoke-$id'));

String _usage(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('mobileDevicesUsage'))).data!;

Future<void> _signOut(
  WidgetTester tester,
  int id, {
  bool confirm = true,
}) async {
  await tester.tap(_revokeButton(id));
  await tester.pumpAndSettle();
  await tester.tap(
    confirm
        ? find.byKey(const ValueKey('mobileDeviceRevokeConfirm'))
        : find.text('Cancel'),
  );
  await tester.pump();
}

void main() {
  group('the list', () {
    testWidgets('Profile lists the signed-in employee\'s own devices', (
      tester,
    ) async {
      final server = _Server();
      await _pump(
        tester,
        server,
        home: const SettingsScreen(),
        size: const Size(800, 2400),
      );
      await tester.dragUntilVisible(
        find.byKey(const ValueKey('mobileDevicesSection')),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mobile devices'), findsOneWidget);
      expect(server.count('GET', '/devices/mine/'), 1);
      expect(
        server.requests.where((r) => r.path.startsWith('/devices/employee/')),
        isEmpty,
      );
      expect(_inDevice(1, find.text('Android')), findsOneWidget);
      expect(_inDevice(2, find.text('iPhone')), findsOneWidget);
      expect(
        _inDevice(1, find.textContaining('ANDROID · v1.2.5 · last active')),
        findsOneWidget,
      );
      expect(_inDevice(2, find.textContaining('IOS')), findsOneWidget);
      expect(_inDevice(3, find.text('Revoked')), findsOneWidget);
      expect(
        find.textContaining('Browser sessions are unaffected'),
        findsOneWidget,
      );
    });

    testWidgets("an employee's settings list that employee's devices", (
      tester,
    ) async {
      final server = _Server(
        devices: {
          10: [_device(7, label: 'Jane’s Galaxy')],
        },
      );
      await _pump(
        tester,
        server,
        employee: _admin,
        home: Scaffold(
          body: Builder(
            builder: (ctx) => TextButton(
              onPressed: () => showEditEmployeeSheet(ctx, employee: _jane),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.byKey(const ValueKey('mobileDevice-7')),
        find.byType(ListView).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(server.count('GET', '/devices/employee/10/'), 1);
      expect(server.count('GET', '/devices/mine/'), 0);
      expect(_inDevice(7, find.text('Jane’s Galaxy')), findsOneWidget);
      // Not the caller's own: no "this browser/app" hint.
      expect(
        find.textContaining('Browser sessions are unaffected'),
        findsNothing,
      );
    });

    testWidgets('count and limit are the server\'s', (tester) async {
      final server = _Server(limit: 5, enforced: false);
      await _pump(
        tester,
        server,
        home: _page(const MobileDevicesSection.mine()),
      );
      expect(_usage(tester), '2 of 5 authorized · limit not yet enforced here');

      final enforced = _Server(limit: 1);
      await _pump(
        tester,
        enforced,
        home: _page(const MobileDevicesSection.mine()),
      );
      expect(_usage(tester), '2 of 1 authorized');
    });

    testWidgets('only the device in hand is marked as this device', (
      tester,
    ) async {
      await _pump(
        tester,
        _Server(),
        home: _page(const MobileDevicesSection.mine()),
      );
      expect(
        find.byKey(const ValueKey('mobileDeviceThisDevice')),
        findsOneWidget,
      );
      expect(
        _inDevice(1, find.byKey(const ValueKey('mobileDeviceThisDevice'))),
        findsOneWidget,
      );
      expect(_inDevice(1, find.text('This device')), findsOneWidget);
    });

    testWidgets('no identifiers: a nameless device is named by its model, or '
        'not at all', (tester) async {
      final server = _Server(
        devices: {
          null: [_device(4, model: 'Pixel 8'), _device(5, lastActive: null)],
        },
      );
      await _pump(
        tester,
        server,
        home: _page(const MobileDevicesSection.mine()),
      );
      expect(_inDevice(4, find.text('Pixel 8')), findsOneWidget);
      expect(_inDevice(5, find.text('Unnamed device')), findsOneWidget);
      expect(_inDevice(5, find.textContaining('never active')), findsOneWidget);
      expect(find.textContaining('install-secret'), findsNothing);
    });

    test('the model reads only what is safe', () {
      final device = MobileDevice.fromJson(_device(9, label: ' Work phone '));
      expect(device.name, 'Work phone');
      expect(device.isCurrentDevice, isFalse);
      final list = MobileDeviceList.fromJson({
        'employee_id': 3,
        'mobile_device_limit': 2,
        'mobile_device_limit_override': 2,
        'role_default_limit': 1,
        'enforced': true,
        'authorized_count': 1,
        'devices': [_device(9), 'garbage'],
      });
      expect(list.limit, 2);
      expect(list.devices.map((d) => d.id), [9]);
      final after = list.withRevoked(9, DateTime(2026));
      expect(after.authorizedCount, 0);
      expect(after.devices.single.authorized, isFalse);
      // Revoking a device that no longer counts frees nothing.
      expect(after.withRevoked(9, DateTime(2026)).authorizedCount, 0);
    });
  });

  group('states', () {
    testWidgets('loading, then the list', (tester) async {
      final semantics = tester.ensureSemantics();
      final server = _Server()..listGate = Completer();
      await _pump(
        tester,
        server,
        home: _page(const MobileDevicesSection.mine()),
        settle: false,
      );
      await tester.pump();
      expect(find.bySemanticsLabel(RegExp('Loading mobile devices')), findsOneWidget);
      expect(find.byKey(const ValueKey('mobileDevicesUsage')), findsNothing);
      semantics.dispose();
      server.listGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mobileDevice-1')), findsOneWidget);
    });

    testWidgets('empty', (tester) async {
      await _pump(
        tester,
        _Server(devices: {null: []}),
        home: _page(const MobileDevicesSection.mine()),
      );
      expect(find.byKey(const ValueKey('mobileDevicesEmpty')), findsOneWidget);
      expect(find.text('No mobile devices'), findsOneWidget);
      expect(_usage(tester), '0 of 3 authorized');
    });

    testWidgets('error, and Try again', (tester) async {
      final server = _Server()..listFailure = 500;
      await _pump(
        tester,
        server,
        home: _page(const MobileDevicesSection.mine()),
      );
      expect(find.byKey(const ValueKey('mobileDevicesError')), findsOneWidget);
      expect(
        find.textContaining("Couldn't load mobile devices."),
        findsOneWidget,
      );

      server.listFailure = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mobileDevicesError')), findsNothing);
      expect(find.byKey(const ValueKey('mobileDevice-1')), findsOneWidget);
    });

    testWidgets('a refusal is not offered a retry', (tester) async {
      final server = _Server(devices: {10: []})..listFailure = 403;
      await _pump(
        tester,
        server,
        employee: _admin,
        home: _page(const MobileDevicesSection.employee(10)),
      );
      expect(find.byKey(const ValueKey('mobileDevicesError')), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });
  });

  group('signing a device out', () {
    testWidgets('asks first; Cancel sends nothing', (tester) async {
      final server = _Server();
      await _pump(
        tester,
        server,
        home: _page(const MobileDevicesSection.mine()),
      );
      await tester.tap(_revokeButton(2));
      await tester.pumpAndSettle();
      expect(find.text('Sign out this device?'), findsOneWidget);
      expect(find.textContaining('iPhone will be signed out'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(server.count('DELETE', '/devices/2/'), 0);
    });

    testWidgets('sends DELETE /devices/{id}/ for that device; the list and '
        'count follow', (tester) async {
      final server = _Server();
      await _pump(
        tester,
        server,
        home: _page(const MobileDevicesSection.mine()),
      );
      expect(_usage(tester), '2 of 3 authorized');
      final readsBefore = server.count('GET', '/devices/mine/');

      await _signOut(tester, 2);
      await _settle(tester);

      expect(server.count('DELETE', '/devices/2/'), 1);
      expect(
        server.requests.where((r) => r.method == 'DELETE').length,
        1,
        reason: 'only the chosen device',
      );
      expect(_inDevice(2, find.text('Revoked')), findsOneWidget);
      expect(_revokeButton(2), findsNothing);
      expect(_revokeButton(1), findsOneWidget);
      expect(_usage(tester), '1 of 3 authorized');
      expect(
        find.text('Device signed out. 2 mobile sessions ended.'),
        findsOneWidget,
      );
      // Then the server's own figures, read again quietly.
      expect(server.count('GET', '/devices/mine/'), readsBefore + 1);
      // Another device: this session goes on.
      expect(_expiries, 0);
    });

    testWidgets('one request however often it is asked for; a spinner '
        'meanwhile, and no other sign-out', (tester) async {
      final server = _Server()..revokeGate = Completer();
      final c = await _pump(
        tester,
        server,
        home: _page(const MobileDevicesSection.mine()),
      );
      await _signOut(tester, 2);
      await _settle(tester);

      expect(
        _inDevice(2, find.byType(CircularProgressIndicator)),
        findsOneWidget,
      );
      expect(tester.widget<TextButton>(_revokeButton(2)).onPressed, isNull);
      expect(tester.widget<TextButton>(_revokeButton(1)).onPressed, isNull);
      await tester.tap(_revokeButton(2), warnIfMissed: false);
      await tester.pump();
      expect(find.byType(AlertDialog), findsNothing);

      // The controller joins a second call for the same device.
      final device = c
          .read(mobileDevicesProvider(null))
          .requireValue
          .devices[1];
      unawaited(c.read(mobileDevicesProvider(null).notifier).revoke(device));

      server.revokeGate!.complete();
      await _settle(tester);
      expect(server.count('DELETE', '/devices/2/'), 1);
      expect(_inDevice(2, find.text('Revoked')), findsOneWidget);
    });

    testWidgets('a failure keeps the list, says so, and Try again works', (
      tester,
    ) async {
      final server = _Server()..revokeFailure = 500;
      await _pump(
        tester,
        server,
        home: _page(const MobileDevicesSection.mine()),
      );

      await _signOut(tester, 2);
      await _settle(tester);

      expect(
        find.byKey(const ValueKey('mobileDeviceRevokeFailedBanner')),
        findsOneWidget,
      );
      expect(
        find.textContaining("Couldn't sign this device out."),
        findsOneWidget,
      );
      expect(_inDevice(2, find.text('Authorized')), findsOneWidget);
      expect(_revokeButton(2), findsOneWidget);
      expect(_usage(tester), '2 of 3 authorized');

      server.revokeFailure = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mobileDeviceRevokeConfirm')));
      await _settle(tester);
      expect(server.count('DELETE', '/devices/2/'), 2);
      expect(_inDevice(2, find.text('Revoked')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('mobileDeviceRevokeFailedBanner')),
        findsNothing,
      );
    });

    testWidgets("a refusal shows the server's reason", (tester) async {
      final server = _Server()
        ..revokeFailure = 403
        ..revokeFailureMessage = 'You may not manage this device.';
      await _pump(
        tester,
        server,
        home: _page(const MobileDevicesSection.mine()),
      );
      await _signOut(tester, 2);
      await _settle(tester);
      expect(
        find.textContaining('You may not manage this device.'),
        findsOneWidget,
      );
      expect(_inDevice(2, find.text('Authorized')), findsOneWidget);
    });

    testWidgets('this device: warned first, then signed out the usual way', (
      tester,
    ) async {
      final server = _Server();
      await _pump(
        tester,
        server,
        home: _page(const MobileDevicesSection.mine()),
      );
      await tester.tap(_revokeButton(1));
      await tester.pumpAndSettle();
      expect(
        find.textContaining("You'll be signed out of the app right away"),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('mobileDeviceRevokeConfirm')));
      await _settle(tester);

      expect(server.count('DELETE', '/devices/1/'), 1);
      // The next request is refused, and reported as an ended session — the
      // app's own sign-out path from there.
      expect(_expiries, greaterThanOrEqualTo(1));
    });

    testWidgets("an administrator signs out an employee's device", (
      tester,
    ) async {
      final server = _Server(
        devices: {
          10: [_device(7, label: 'Galaxy'), _device(8, label: 'Spare')],
        },
      );
      await _pump(
        tester,
        server,
        employee: _admin,
        home: _page(const MobileDevicesSection.employee(10)),
      );
      await _signOut(tester, 8);
      await _settle(tester);
      expect(server.count('DELETE', '/devices/8/'), 1);
      expect(server.count('GET', '/devices/employee/10/'), 2);
      expect(_usage(tester), '1 of 3 authorized');
    });
  });

  group('who is offered it', () {
    for (final (label, employee) in [
      ('an agent', _agent),
      (
        'a supervisor with employee.manage',
        const Employee(
          id: 4,
          email: 'sue@acme.test',
          fullName: 'Sue',
          initials: 'S',
          role: 'SUPERVISOR',
          roleDisplay: 'Supervisor',
          availability: 'ONLINE',
          permissions: {Perm.employeeManage},
          visibilityScope: 'ALL',
        ),
      ),
    ]) {
      testWidgets("$label sees no one else's devices, and nothing is "
          'requested', (tester) async {
        final server = _Server(
          devices: {
            10: [_device(7)],
          },
        );
        await _pump(
          tester,
          server,
          employee: employee,
          home: _page(const MobileDevicesSection.employee(10)),
        );
        expect(
          find.byKey(const ValueKey('mobileDevicesSection')),
          findsNothing,
        );
        expect(server.requests, isEmpty);
      });
    }

    testWidgets('everyone manages their own', (tester) async {
      final server = _Server();
      await _pump(
        tester,
        server,
        home: _page(const MobileDevicesSection.mine()),
      );
      expect(_revokeButton(1), findsOneWidget);
      expect(_revokeButton(2), findsOneWidget);
      // A revoked device has nothing to sign out of.
      expect(_revokeButton(3), findsNothing);
    });
  });

  group('layout', () {
    for (final (label, locale, rtl) in [
      ('English', const Locale('en'), false),
      ('Arabic', const Locale('ar'), true),
    ]) {
      for (final width in [320.0, 390.0]) {
        testWidgets('$label at ${width.toInt()}px: reads in its direction, '
            'nothing overflows', (tester) async {
          final server = _Server(
            devices: {
              null: [
                _device(
                  1,
                  label: 'A very long device name that goes on and on and on',
                  current: true,
                ),
                _device(2, label: 'iPhone', platform: 'IOS'),
              ],
            },
          );
          await _pump(
            tester,
            server,
            locale: locale,
            size: Size(width, 900),
            home: _page(const MobileDevicesSection.mine()),
          );
          expect(tester.takeException(), isNull);
          if (rtl) {
            expect(find.text('الأجهزة المحمولة'), findsOneWidget);
            expect(_usage(tester), '2 من 3 مُصرّح');
            expect(_inDevice(2, find.text('تسجيل الخروج')), findsOneWidget);
            expect(_inDevice(1, find.text('هذا الجهاز')), findsOneWidget);
          } else {
            expect(find.text('Mobile devices'), findsOneWidget);
            expect(_inDevice(2, find.text('Sign out')), findsOneWidget);
          }
          final name = tester.getRect(_inDevice(2, find.text('iPhone')));
          final action = tester.getRect(_revokeButton(2));
          expect(
            rtl ? action.right < name.left : action.left > name.right,
            isTrue,
          );
          for (final id in [1, 2]) {
            final row = tester.getRect(
              find.byKey(ValueKey('mobileDevice-$id')),
            );
            expect(row.left, greaterThanOrEqualTo(0));
            expect(row.right, lessThanOrEqualTo(width));
            final button = tester.getRect(_revokeButton(id));
            expect(row.contains(button.center), isTrue);
          }
        });
      }
    }
  });
}
