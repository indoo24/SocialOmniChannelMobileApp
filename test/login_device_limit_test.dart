/// Signing in on one device too many.
///
/// The backend refuses a login once the account already uses every mobile
/// device it is authorized for. Captured from a real attempt from the app:
///
///     409 {"error": {"code": "DEVICE_LIMIT_REACHED",
///                    "message": "This account already uses all of its
///                                authorized mobile devices.",
///                    "details": {"limit": 3, "authorized_count": 3,
///                                "resolution": "ADMIN_MUST_RAISE_LIMIT_OR_REVOKE"}}}
///
/// The form says so in the app's language, matched on that code — never on
/// the 409 alone — and the refused attempt leaves nothing behind: no session,
/// no signed-in state for the router or the push registration to act on, and
/// the installation id exactly as it was.
library;

import 'dart:async';
import 'dart:convert';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scenario_mobile/core/api/api_client.dart';
import 'package:scenario_mobile/core/api/api_exception.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/session/session_epoch.dart';
import 'package:scenario_mobile/core/storage/secure_store.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/authentication/login_screen.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';

const _serverMessage =
    'This account already uses all of its authorized mobile devices.';

/// The response exactly as captured.
const _deviceLimitBody = {
  'error': {
    'code': 'DEVICE_LIMIT_REACHED',
    'message': _serverMessage,
    'details': {
      'limit': 3,
      'authorized_count': 3,
      'resolution': 'ADMIN_MUST_RAISE_LIMIT_OR_REVOKE',
    },
  },
};

const _messageEn =
    'This account has reached its authorized device limit. Please contact '
    'your administrator to authorize another device or revoke an existing '
    'device.';

const _messageAr =
    'لا يمكن تسجيل الدخول لأن الحساب وصل للحد الأقصى للأجهزة المسموح بها. '
    'يرجى التواصل مع مسؤول الحساب لإضافة جهاز جديد أو إلغاء صلاحية أحد '
    'الأجهزة الحالية.';

const _invalidCredentialsEn =
    'Invalid email or password. Please check your credentials and try again.';

// ---------------------------------------------------------------------------
// A server that refuses the login, and keeps what it was asked
// ---------------------------------------------------------------------------

class _Server implements HttpClientAdapter {
  _Server({required this.loginStatus, required this.loginBody});

  final int loginStatus;
  final Object loginBody;
  final requests = <RequestOptions>[];

  Iterable<String> get paths => requests.map((r) => r.path);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? _,
    Future<void>? _,
  ) async {
    requests.add(options);
    final login = options.path == '/auth/login/';
    return ResponseBody.fromString(
      jsonEncode(login ? loginBody : <String, dynamic>{}),
      login ? loginStatus : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

// ---------------------------------------------------------------------------
// The installation's secure storage, at its platform channel, so the real
// SecureStore runs
// ---------------------------------------------------------------------------

const _channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
const _deviceKey = 'scenario.device_id';
const _installId = 'mob-0123456789abcdef0123456789abcdef';

class _Keychain {
  final values = <String, String>{_deviceKey: _installId};
  final writes = <String>[];
  final deletes = <String>[];
}

void _install(_Keychain keychain) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, (call) async {
        final args = Map<String, dynamic>.from(
          (call.arguments as Map).cast<String, dynamic>(),
        );
        final key = args['key'] as String?;
        switch (call.method) {
          case 'read':
            return keychain.values[key];
          case 'write':
            keychain.writes.add(key!);
            keychain.values[key] = args['value'] as String;
            return null;
          case 'delete':
            keychain.deletes.add(key!);
            keychain.values.remove(key);
            return null;
          case 'deleteAll':
            keychain.deletes.add('*');
            keychain.values.clear();
            return null;
          default:
            return null;
        }
      });
}

/// The app's own client and auth controller, over [server].
({ProviderContainer container, ApiClient api}) _app(_Server server) {
  final container = ProviderContainer(
    overrides: [
      cookieJarProvider.overrideWithValue(CookieJar()),
      secureStoreProvider.overrideWithValue(SecureStore()),
    ],
  );
  addTearDown(container.dispose);
  final api = container.read(apiClientProvider);
  api.raw.httpClientAdapter = server;
  return (container: container, api: api);
}

// ---------------------------------------------------------------------------
// The sign-in form
// ---------------------------------------------------------------------------

/// No stored address — the failure path never writes, so reads are all that
/// need faking.
class _EmptyStore extends SecureStore {
  @override
  Future<String?> readLastEmail() async => null;
}

Future<void> _pumpLogin(
  WidgetTester tester, {
  required int status,
  required Object body,
  Locale locale = const Locale('en'),
}) async {
  final client = ApiClient.create(cookieJar: CookieJar());
  client.raw.httpClientAdapter = _Server(loginStatus: status, loginBody: body);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(client),
        secureStoreProvider.overrideWithValue(_EmptyStore()),
      ],
      child: MaterialApp(
        locale: locale,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const LoginScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _attemptSignIn(WidgetTester tester) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), 'agent@acme.test');
  await tester.enterText(fields.at(1), 'correct-password');
  await tester.tap(find.byType(FilledButton));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // =========================================================================
  // Reading the refusal
  // =========================================================================

  group('the 409 as the client reads it', () {
    test('code, message and details kept exactly as sent', () {
      final error = ApiException.fromResponse(409, _deviceLimitBody);
      expect(error.statusCode, 409);
      expect(error.code, 'DEVICE_LIMIT_REACHED');
      expect(error.message, _serverMessage);
      expect(error.details, {
        'limit': 3,
        'authorized_count': 3,
        'resolution': 'ADMIN_MUST_RAISE_LIMIT_OR_REVOKE',
      });
    });
  });

  group('loginErrorMessage', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final ar = lookupAppLocalizations(const Locale('ar'));
    final refusal = ApiException.fromResponse(409, _deviceLimitBody);

    test('DEVICE_LIMIT_REACHED, in English', () {
      expect(loginErrorMessage(en, refusal), _messageEn);
    });

    test('DEVICE_LIMIT_REACHED, in Arabic', () {
      expect(loginErrorMessage(ar, refusal), _messageAr);
    });

    test('never the invalid-credentials wording', () {
      expect(loginErrorMessage(en, refusal), isNot(_invalidCredentialsEn));
      expect(
        loginErrorMessage(ar, refusal),
        isNot(ar.loginInvalidCredentialsError),
      );
    });

    test('another 409 keeps the server\'s own message', () {
      // A real 409 code of the same backend, from the device-limit settings.
      final other = ApiException.fromResponse(409, {
        'error': {
          'code': 'DEVICE_LIMIT_BELOW_ACTIVE',
          'message': 'Revoke devices before lowering the limit.',
          'details': <String, dynamic>{},
        },
      });
      expect(
        loginErrorMessage(en, other),
        'Revoke devices before lowering the limit.',
      );
    });

    test('a 409 with no code is not read as the device limit', () {
      final bare = ApiException.fromResponse(409, null);
      expect(loginErrorMessage(en, bare), isNot(_messageEn));
      expect(loginErrorMessage(en, bare), bare.message);
    });

    test('only the exact code: no case-folding', () {
      final lower = ApiException.fromResponse(409, {
        'error': {
          'code': 'device_limit_reached',
          'message': _serverMessage,
          'details': <String, dynamic>{},
        },
      });
      expect(loginErrorMessage(en, lower), _serverMessage);
    });

    test('invalid_credentials is unchanged', () {
      final wrong = ApiException.fromResponse(400, {
        'error': {
          'code': 'invalid_credentials',
          'message': 'Invalid email or password',
          'details': <String, dynamic>{},
        },
      });
      expect(loginErrorMessage(en, wrong), _invalidCredentialsEn);
      expect(loginErrorMessage(ar, wrong), ar.loginInvalidCredentialsError);
    });
  });

  // =========================================================================
  // On the sign-in form
  // =========================================================================

  group('Sign-in form — DEVICE_LIMIT_REACHED', () {
    testWidgets('shows the localized message, not the server\'s or the '
        'credentials one', (tester) async {
      await _pumpLogin(tester, status: 409, body: _deviceLimitBody);
      await _attemptSignIn(tester);

      expect(find.text(_messageEn), findsOneWidget);
      expect(find.text(_serverMessage), findsNothing);
      expect(find.text(_invalidCredentialsEn), findsNothing);
      // Still on the form, ready for another attempt.
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
    });

    testWidgets('in Arabic, right to left, in full on a small phone', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await _pumpLogin(
        tester,
        status: 409,
        body: _deviceLimitBody,
        locale: const Locale('ar'),
      );
      await _attemptSignIn(tester);

      expect(find.text(_messageAr), findsOneWidget);
      expect(find.text(_serverMessage), findsNothing);
      expect(
        Directionality.of(tester.element(find.text(_messageAr))),
        TextDirection.rtl,
      );
      // Wrapped, not cut off: the whole sentence is laid out.
      final text = tester.widget<Text>(find.text(_messageAr));
      expect(text.maxLines, isNull);
      expect(text.overflow, isNot(TextOverflow.ellipsis));
      expect(tester.takeException(), isNull);
    });

    testWidgets('another 409 shows what the server said, as before', (
      tester,
    ) async {
      await _pumpLogin(
        tester,
        status: 409,
        body: {
          'error': {
            'code': 'SOMETHING_ELSE',
            'message': 'That conflicts with something else.',
            'details': <String, dynamic>{},
          },
        },
      );
      await _attemptSignIn(tester);

      expect(find.text('That conflicts with something else.'), findsOneWidget);
      expect(find.text(_messageEn), findsNothing);
    });

    testWidgets('wrong credentials still get their own message', (
      tester,
    ) async {
      await _pumpLogin(
        tester,
        status: 400,
        body: {
          'error': {
            'code': 'invalid_credentials',
            'message': 'Invalid email or password',
            'details': <String, dynamic>{},
          },
        },
      );
      await _attemptSignIn(tester);

      expect(find.text(_invalidCredentialsEn), findsOneWidget);
      expect(find.text(_messageEn), findsNothing);
    });
  });

  // =========================================================================
  // What the refused attempt leaves behind: nothing
  // =========================================================================

  group('a refused sign-in', () {
    late _Keychain keychain;

    setUp(() {
      keychain = _Keychain();
      _install(keychain);
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, null);
    });

    test('saves no session and never signs in', () async {
      final server = _Server(loginStatus: 409, loginBody: _deviceLimitBody);
      final app = _app(server);
      final states = <AuthState>[];
      app.container.listen<AuthState>(
        authControllerProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );
      final epochBefore = app.container.read(sessionEpochProvider).value;

      await expectLater(
        app.container
            .read(authControllerProvider.notifier)
            .login(email: 'agent@acme.test', password: 'correct-password'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 409)
              .having((e) => e.code, 'code', 'DEVICE_LIMIT_REACHED'),
        ),
      );

      // Never signed in — the state the router sends people into the app
      // on, and the push registration starts on, was never reached.
      expect(states.where((s) => s.isAuthenticated), isEmpty);
      expect(app.container.read(currentEmployeeProvider), isNull);
      // No session cookie, and no new session lifecycle begun.
      expect(await app.api.hasSessionCookie(), isFalse);
      expect(app.container.read(sessionEpochProvider).value, epochBefore);
      // The address is remembered only after a sign-in that worked.
      expect(keychain.writes, isNot(contains('scenario.last_email')));
    });

    test('registers no device and sends no push token', () async {
      final server = _Server(loginStatus: 409, loginBody: _deviceLimitBody);
      final app = _app(server);

      await app.container
          .read(authControllerProvider.notifier)
          .login(email: 'agent@acme.test', password: 'correct-password')
          .catchError((_) {});

      expect(server.paths, isNot(contains('/devices/register/')));
      expect(server.paths, isNot(contains('/devices/heartbeat/')));
      expect(server.paths.toSet(), {'/auth/csrf/', '/auth/login/'});
    });

    test('keeps the installation id exactly as it was', () async {
      final server = _Server(loginStatus: 409, loginBody: _deviceLimitBody);
      final app = _app(server);

      await app.container
          .read(authControllerProvider.notifier)
          .login(email: 'agent@acme.test', password: 'correct-password')
          .catchError((_) {});

      // The attempt went out as this installation…
      final login = server.requests.singleWhere(
        (r) => r.path == '/auth/login/',
      );
      expect(login.headers[ApiClient.clientInstallHeader], _installId);
      // …and the id is untouched: not rewritten, not deleted, not replaced.
      expect(keychain.values[_deviceKey], _installId);
      expect(keychain.writes, isNot(contains(_deviceKey)));
      expect(keychain.deletes, isEmpty);
      expect(
        await app.container.read(secureStoreProvider).deviceId(),
        _installId,
      );
    });
  });
}
