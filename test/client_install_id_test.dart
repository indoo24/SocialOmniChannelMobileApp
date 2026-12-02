/// The installation id: made once, kept for the life of the install, sent on
/// every request as `X-Client-Install` (what the web's send audit shows as
/// "Device ID"), and the very id the device is registered under for push.
///
/// Secure storage is stood in for at its platform channel, so the real
/// `SecureStore` code runs.
library;

import 'dart:async';
import 'dart:convert';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scenario_mobile/core/api/api_client.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/storage/secure_store.dart';

const _channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
const _deviceKey = 'scenario.device_id';

/// One installation's secure storage, as the platform keeps it.
class _Keychain {
  final values = <String, String>{};
  int reads = 0;
  int writes = 0;

  /// The next reads fail, as a keystore that is not ready yet does.
  int failNextReads = 0;

  /// While set, every read waits for it — so callers can pile up.
  Completer<void>? gate;
}

/// Points the platform channel at [keychain]: what the device has on disk.
void _install(_Keychain keychain) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, (call) async {
        final args = Map<String, dynamic>.from(
          (call.arguments as Map).cast<String, dynamic>(),
        );
        final key = args['key'] as String?;
        switch (call.method) {
          case 'read':
            if (key == _deviceKey) {
              keychain.reads++;
              // A slow keystore answers with what it found when it was
              // asked, however long the answer takes to arrive.
              final found = keychain.values[key];
              await keychain.gate?.future;
              if (keychain.failNextReads > 0) {
                keychain.failNextReads--;
                throw PlatformException(code: 'keystore', message: 'locked');
              }
              return found;
            }
            return keychain.values[key];
          case 'write':
            if (key == _deviceKey) keychain.writes++;
            keychain.values[key!] = args['value'] as String;
            return null;
          case 'delete':
            keychain.values.remove(key);
            return null;
          case 'deleteAll':
            keychain.values.clear();
            return null;
          default:
            return null;
        }
      });
}

/// Answers everything with a plausible body and keeps what was asked.
class _Server implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  Iterable<RequestOptions> to(String path) =>
      requests.where((r) => r.path == path);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final Object body = switch (options.path) {
      '/devices/register/' => {
        'id': 1,
        'device_identifier': (options.data as Map)['device_identifier'],
        'platform': (options.data as Map)['platform'],
        'notifications_enabled': true,
        'created': false,
      },
      '/conversations/5/reply/' => {
        'id': 99,
        'conversation': 5,
        'direction': 'OUTBOUND',
        'message_type': 'TEXT',
        'text': 'Hello',
        'status': 'SENT',
        'created_at': '2026-11-30T10:00:00Z',
      },
      _ => <String, dynamic>{},
    };
    return ResponseBody.fromString(
      jsonEncode(body),
      options.path == '/devices/unregister/' ? 204 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

String? _installHeader(RequestOptions request) =>
    request.headers[ApiClient.clientInstallHeader] as String?;

/// The app's own client, built by its providers over [store].
({ApiClient api, _Server server, ProviderContainer container}) _app(
  SecureStore store,
) {
  final container = ProviderContainer(
    overrides: [
      cookieJarProvider.overrideWithValue(CookieJar()),
      secureStoreProvider.overrideWithValue(store),
    ],
  );
  addTearDown(container.dispose);
  final api = container.read(apiClientProvider);
  final server = _Server();
  api.raw.httpClientAdapter = server;
  return (api: api, server: server, container: container);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Keychain keychain;

  setUp(() {
    keychain = _Keychain();
    _install(keychain);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  // =========================================================================
  // The id itself
  // =========================================================================

  group('installation id', () {
    test('first launch: made once, however many ask at once', () async {
      keychain.gate = Completer<void>();
      final store = SecureStore();
      // The first requests and the push registration, all at once.
      final asked = [for (var i = 0; i < 8; i++) store.deviceId()];
      // Every one of them has reached the keystore before it answers.
      await pumpEventQueue();
      keychain.gate!.complete();
      final ids = await Future.wait(asked);

      expect(ids.toSet(), hasLength(1));
      expect(ids.first, matches(RegExp(r'^mob-[0-9a-f]{32}$')));
      expect(keychain.writes, 1);
      expect(keychain.values[_deviceKey], ids.first);
    });

    test('read from the keychain once, then kept', () async {
      final store = SecureStore();
      for (var i = 0; i < 5; i++) {
        await store.deviceId();
      }
      expect(keychain.reads, 1);
    });

    test('app restart: the same id', () async {
      final before = await SecureStore().deviceId();
      // A new process: a new store over the same keychain.
      final after = await SecureStore().deviceId();
      expect(after, before);
      expect(keychain.writes, 1);
    });

    test(
      'sign-out keeps it: it is the install\'s, not the person\'s',
      () async {
        final store = SecureStore();
        final before = await store.deviceId();
        await store.clearSession();
        expect(await store.deviceId(), before);
        expect(await SecureStore().deviceId(), before);
      },
    );

    test(
      'a failed read is tried again, never answered with a new id',
      () async {
        keychain.values[_deviceKey] = 'mob-${'a' * 32}';
        keychain.failNextReads = 1;
        final store = SecureStore();

        await expectLater(store.deviceId(), throwsA(isA<PlatformException>()));
        // Not kept as the answer, and no id made in its place.
        expect(await store.deviceId(), 'mob-${'a' * 32}');
        expect(keychain.writes, 0);
      },
    );

    test('wiping the store starts a new one', () async {
      final store = SecureStore();
      final before = await store.deviceId();
      await store.wipe();
      final after = await store.deviceId();
      expect(after, isNot(before));
      expect(keychain.values[_deviceKey], after);
    });

    test('each installation its own', () async {
      final phone = await SecureStore().deviceId();
      _install(_Keychain()); // another handset
      final tablet = await SecureStore().deviceId();
      expect(tablet, isNot(phone));
    });
  });

  // =========================================================================
  // On the wire
  // =========================================================================

  group('X-Client-Install', () {
    test('on every request: reads, sign-in, sending and retrying', () async {
      final store = SecureStore();
      final app = _app(store);
      final id = await store.deviceId();

      await app.api.post<dynamic>(
        '/auth/login/',
        body: {'email': 'a@b.test', 'password': 'x'},
      );
      await app.api.get<dynamic>('/conversations/');
      await app.container
          .read(conversationRepositoryProvider)
          .reply(5, 'Hello', clientMessageId: 'c-1');
      await app.api.post<dynamic>('/conversations/5/messages/99/retry/');

      expect(app.server.requests, hasLength(4));
      for (final request in app.server.requests) {
        expect(_installHeader(request), id, reason: request.path);
      }
      // The send itself is unchanged: no device detail in its body.
      final reply = app.server.to('/conversations/5/reply/').single;
      expect((reply.data as Map).keys.toSet(), {'text', 'client_message_id'});
    });

    test('the keychain is read once, not on every request', () async {
      final app = _app(SecureStore());
      for (var i = 0; i < 6; i++) {
        await app.api.get<dynamic>('/conversations/');
      }
      expect(keychain.reads, 1);
    });

    test('a request is never held back for want of it', () async {
      keychain.failNextReads = 1;
      final app = _app(SecureStore());

      await app.api.get<dynamic>('/conversations/');
      expect(_installHeader(app.server.requests.single), isNull);

      // The next request tries again, and has it.
      await app.api.get<dynamic>('/conversations/');
      expect(_installHeader(app.server.requests.last), startsWith('mob-'));
    });

    test('a client given no install id sends none', () async {
      final api = ApiClient.create(cookieJar: CookieJar());
      final server = _Server();
      api.raw.httpClientAdapter = server;
      await api.get<dynamic>('/conversations/');
      expect(
        server.requests.single.headers.containsKey(
          ApiClient.clientInstallHeader,
        ),
        isFalse,
      );
    });
  });

  // =========================================================================
  // Device registration and its lifecycle
  // =========================================================================

  group('the registered device and the sending device are one', () {
    test('registered, a token refresh, a send: one id throughout', () async {
      final store = SecureStore();
      final app = _app(store);
      final devices = app.container.read(deviceRepositoryProvider);
      final id = await store.deviceId();

      await devices.register(
        deviceIdentifier: id,
        platform: 'ANDROID',
        pushToken: 'fcm-1',
      );
      // FCM rotates the token: the same device re-registers.
      await devices.register(
        deviceIdentifier: await store.deviceId(),
        platform: 'ANDROID',
        pushToken: 'fcm-2',
      );
      await app.container.read(conversationRepositoryProvider).reply(5, 'Hi');

      final registrations = app.server.to('/devices/register/').toList();
      expect(registrations, hasLength(2));
      expect(
        [for (final r in registrations) (r.data as Map)['device_identifier']],
        [id, id],
      );
      expect(
        [for (final r in registrations) (r.data as Map)['push_token']],
        ['fcm-1', 'fcm-2'],
      );
      // The documented body only: no hardware or model details.
      expect((registrations.first.data as Map).keys.toSet(), {
        'device_identifier',
        'platform',
        'push_token',
      });
      expect(
        _installHeader(app.server.to('/conversations/5/reply/').single),
        id,
      );
    });

    test('sign out and back in: the same device, not a new one', () async {
      final store = SecureStore();
      final app = _app(store);
      final devices = app.container.read(deviceRepositoryProvider);
      final id = await store.deviceId();

      await devices.register(deviceIdentifier: id, platform: 'IOS');
      // Sign-out: unregister, then the session's own data goes.
      await devices.unregister(await store.deviceId());
      await store.clearSession();
      // Signing in again — as someone else on the same handset, even.
      await devices.register(
        deviceIdentifier: await store.deviceId(),
        platform: 'IOS',
      );

      expect(
        (app.server.to('/devices/unregister/').single.data
            as Map)['device_identifier'],
        id,
      );
      expect(
        (app.server.to('/devices/register/').last.data
            as Map)['device_identifier'],
        id,
      );
      expect(keychain.writes, 1);
    });

    test('two devices of one employee: two ids, neither replaced', () async {
      final phoneStore = SecureStore();
      final phone = _app(phoneStore);
      final phoneId = await phoneStore.deviceId();

      _install(_Keychain()); // the employee's second handset
      final tabletStore = SecureStore();
      final tablet = _app(tabletStore);
      final tabletId = await tabletStore.deviceId();

      for (final (app, id) in [(phone, phoneId), (tablet, tabletId)]) {
        await app.container
            .read(deviceRepositoryProvider)
            .register(deviceIdentifier: id, platform: 'ANDROID');
        await app.container.read(conversationRepositoryProvider).reply(5, 'Hi');
      }

      expect(phoneId, isNot(tabletId));
      for (final (app, id) in [(phone, phoneId), (tablet, tabletId)]) {
        expect(
          (app.server.to('/devices/register/').single.data
              as Map)['device_identifier'],
          id,
        );
        expect(
          _installHeader(app.server.to('/conversations/5/reply/').single),
          id,
        );
      }
      // The phone's id is still the phone's after the tablet signed in.
      expect(await phoneStore.deviceId(), phoneId);
    });
  });
}
