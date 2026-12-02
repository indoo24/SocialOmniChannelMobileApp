/// The install id on the requests that actually send a message — verified
/// where it matters, on the wire.
///
/// The backend audits two actions, SEND and RETRY, and the app reaches them
/// through four requests: a reply, a template into the conversation, an
/// outbound template, and a retry of a stored message (a failed reply is
/// retried as a reply again). Each is driven here through the code the
/// screens call, over Dio's real socket adapter to a server on this machine,
/// which reads the header off the request it actually received.
///
/// Then the temporary send diagnostics: what they log about a send, what
/// they never log, and how they read back what the backend recorded.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scenario_mobile/core/api/api_client.dart';
import 'package:scenario_mobile/core/api/api_exception.dart';
import 'package:scenario_mobile/core/api/send_diagnostics.dart';
import 'package:scenario_mobile/core/config/environment.dart';
import 'package:scenario_mobile/core/models/conversation.dart';
import 'package:scenario_mobile/core/models/message.dart';
import 'package:scenario_mobile/core/models/template.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/storage/secure_store.dart';
import 'package:scenario_mobile/features/messages/conversation_controller.dart';
import 'package:scenario_mobile/features/templates/templates_providers.dart';

// ---------------------------------------------------------------------------
// The device: secure storage, at its platform channel
// ---------------------------------------------------------------------------

const _channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
const _deviceKey = 'scenario.device_id';

class _Keychain {
  final values = <String, String>{};
  int failNextReads = 0;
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
            if (key == _deviceKey && keychain.failNextReads > 0) {
              keychain.failNextReads--;
              throw PlatformException(code: 'keystore', message: 'locked');
            }
            return keychain.values[key];
          case 'write':
            keychain.values[key!] = args['value'] as String;
            return null;
          case 'delete':
            keychain.values.remove(key);
            return null;
          default:
            return null;
        }
      });
}

// ---------------------------------------------------------------------------
// The backend: a real HTTP server on this machine
// ---------------------------------------------------------------------------

/// One request as the server received it off the socket.
class _Received {
  _Received(this.method, this.path, this.install, this.body);
  final String method;
  final String path;

  /// `X-Client-Install` as it arrived, or null.
  final String? install;
  final Map<String, dynamic> body;
}

class _Backend {
  late final HttpServer _server;
  final received = <_Received>[];

  /// The next reply is refused, as a provider outage refuses it.
  bool failNextReply = false;
  int _nextId = 500;

  String get baseUrl => 'http://127.0.0.1:${_server.port}/api';

  Iterable<_Received> to(String path) =>
      received.where((r) => r.path == '/api$path');

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((request) async {
      final raw = await utf8.decoder.bind(request).join();
      final body = raw.isEmpty
          ? <String, dynamic>{}
          : Map<String, dynamic>.from(jsonDecode(raw) as Map);
      received.add(
        _Received(
          request.method,
          request.uri.path,
          request.headers.value('x-client-install'),
          body,
        ),
      );
      final path = request.uri.path;
      var status = 200;
      Object answer = <String, dynamic>{};
      if (path == '/api/conversations/1/reply/') {
        if (failNextReply) {
          failNextReply = false;
          status = 400;
          answer = {
            'error': {
              'code': 'provider_unavailable',
              'message': 'The provider could not be reached.',
            },
          };
        } else {
          status = 201;
          answer = _message(_nextId++, body['client_message_id'] as String?);
        }
      } else if (path == '/api/conversations/1/messages/42/retry/') {
        answer = _message(42, null);
      } else if (path == '/api/conversations/1/send-template/') {
        answer = {'status': 'sent'};
      } else if (path == '/api/integrations/whatsapp/7/templates/send/') {
        answer = {'conversation_id': 9, 'message_id': 77};
      }
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(answer));
      await request.response.close();
    });
  }

  Future<void> stop() => _server.close(force: true);

  static Map<String, dynamic> _message(int id, String? clientMessageId) => {
    'id': id,
    'text': 'ok',
    'direction': 'OUTBOUND',
    'sender_type': 'AGENT',
    'sent_at': '2026-12-01T10:00:00Z',
    'delivery_status': 'SENT',
    'client_message_id': ?clientMessageId,
  };
}

/// `flutter_test` answers every `HttpClient` request with a 400 unless told
/// otherwise; these tests need the real one.
class _RealHttp extends HttpOverrides {}

// ---------------------------------------------------------------------------
// The app: its own providers, a conversation already open
// ---------------------------------------------------------------------------

Conversation _conversation() => Conversation.fromJson({
  'id': 1,
  'customer': {'id': 100, 'display_name': 'Test Customer'},
  'provider': 'WHATSAPP',
  'status': 'OPEN',
  'priority': 'NORMAL',
  'unread_count': 0,
  'message_count': 1,
  'last_message_preview': 'Hello',
  'last_message_at': '2026-12-01T09:00:00Z',
});

Message _failedStored() => Message.fromJson({
  'id': 42,
  'text': 'Photo',
  'direction': 'OUTBOUND',
  'sender_type': 'AGENT',
  'sent_at': '2026-12-01T09:00:00Z',
  'delivery_status': 'FAILED',
  'delivery_error': 'The provider could not be reached.',
});

class _OpenConversation extends ConversationController {
  _OpenConversation() : super(1);

  @override
  Future<ConversationState> build() async => ConversationState(
    conversation: _conversation(),
    messages: [_failedStored()],
  );

  @override
  Future<void> refreshFromServer({String? triggerTraceId}) async {}
}

/// The app as the screens use it, its one API client pointed at [backend].
Future<ProviderContainer> _app(_Backend backend, SecureStore store) async {
  final container = ProviderContainer(
    overrides: [
      cookieJarProvider.overrideWithValue(CookieJar()),
      secureStoreProvider.overrideWithValue(store),
      conversationControllerProvider(1).overrideWith(_OpenConversation.new),
    ],
  );
  addTearDown(container.dispose);
  container.read(apiClientProvider).raw.options.baseUrl = backend.baseUrl;
  await container.read(conversationControllerProvider(1).future);
  return container;
}

ConversationController _controller(ProviderContainer c) =>
    c.read(conversationControllerProvider(1).notifier);

const _template = WhatsAppTemplate(
  id: 't1',
  name: 'order_update',
  language: 'en',
  category: 'UTILITY',
  status: 'APPROVED',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Keychain keychain;
  late _Backend backend;

  setUp(() async {
    keychain = _Keychain();
    _install(keychain);
    backend = _Backend();
    await HttpOverrides.runWithHttpOverrides(backend.start, _RealHttp());
  });

  tearDown(() async {
    await backend.stop();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  /// Runs [body] with real sockets.
  Future<void> wire(Future<void> Function() body) =>
      HttpOverrides.runWithHttpOverrides(body, _RealHttp());

  group('on the wire, every request that sends a message', () {
    test('a reply: the install id arrives with it', () async {
      await wire(() async {
        final store = SecureStore();
        final app = await _app(backend, store);
        await _controller(app).send('Hello');

        final sent = backend.to('/conversations/1/reply/').single;
        expect(sent.method, 'POST');
        expect(sent.install, await store.deviceId());
        expect(sent.install, matches(RegExp(r'^mob-[0-9a-f]{32}$')));
      });
    });

    test('a failed reply retried: both attempts, the same id and the same '
        'client_message_id', () async {
      await wire(() async {
        final store = SecureStore();
        final app = await _app(backend, store);
        backend.failNextReply = true;
        await expectLater(
          _controller(app).send('Hello'),
          throwsA(isA<ApiException>()),
        );
        final failed = app
            .read(conversationControllerProvider(1))
            .value!
            .messages
            .singleWhere((m) => m.hasFailed && m.localId != null);

        await _controller(app).retry(failed.localId!);

        final attempts = backend.to('/conversations/1/reply/').toList();
        expect(attempts, hasLength(2));
        final id = await store.deviceId();
        expect([for (final a in attempts) a.install], [id, id]);
        expect(
          attempts.map((a) => a.body['client_message_id']).toSet(),
          hasLength(1),
        );
      });
    });

    test('a stored message retried (RETRY in the audit)', () async {
      await wire(() async {
        final store = SecureStore();
        final app = await _app(backend, store);
        await _controller(app).retryStoredMessage(42);

        expect(
          backend.to('/conversations/1/messages/42/retry/').single.install,
          await store.deviceId(),
        );
      });
    });

    test('a template into the conversation', () async {
      await wire(() async {
        final store = SecureStore();
        final app = await _app(backend, store);
        await _controller(app).sendTemplate(_template);

        expect(
          backend.to('/conversations/1/send-template/').single.install,
          await store.deviceId(),
        );
      });
    });

    test('an outbound template', () async {
      await wire(() async {
        final store = SecureStore();
        final app = await _app(backend, store);
        await app
            .read(templatesRepositoryProvider)
            .sendOutboundTemplate(
              7,
              phone: '+201000000000',
              templateName: 'order_update',
              language: 'en',
            );

        expect(
          backend.to('/integrations/whatsapp/7/templates/send/').single.install,
          await store.deviceId(),
        );
      });
    });

    test('all of them, one install id', () async {
      await wire(() async {
        final store = SecureStore();
        final app = await _app(backend, store);
        await _controller(app).send('Hello');
        await _controller(app).retryStoredMessage(42);
        await _controller(app).sendTemplate(_template);

        expect(backend.received.map((r) => r.install).toSet(), {
          await store.deviceId(),
        });
      });
    });
  });

  group('the install id itself', () {
    test('fresh installation: the very first request is a send, and carries '
        'the id that is then kept', () async {
      expect(keychain.values, isEmpty);
      await wire(() async {
        final app = await _app(backend, SecureStore());
        await _controller(app).send('Hello');
      });

      final sent = backend.to('/conversations/1/reply/').single;
      expect(sent.install, isNotNull);
      expect(keychain.values[_deviceKey], sent.install);
      // A later launch — a new store over the same keychain — sends the same.
      expect(await SecureStore().deviceId(), sent.install);
    });

    test('unavailable for a moment: the send still goes, without it; the '
        'next send has it', () async {
      keychain.values[_deviceKey] = 'mob-${'c' * 32}';
      keychain.failNextReads = 1;
      await wire(() async {
        final app = await _app(backend, SecureStore());
        await _controller(app).send('First');
        await _controller(app).send('Second');
      });

      final sends = backend.to('/conversations/1/reply/').toList();
      expect(sends, hasLength(2));
      // A customer's message is never held back for an audit field.
      expect(sends[0].install, isNull);
      expect(sends[1].install, 'mob-${'c' * 32}');
    });
  });

  // =========================================================================
  // The temporary diagnostics
  // =========================================================================

  group('send diagnostics (temporary)', () {
    late List<String> lines;
    late List<RequestOptions> requests;

    ApiClient client({
      required Map<String, dynamic> Function(RequestOptions) audit,
      int auditStatus = 200,
      Future<String> Function()? installId,
    }) {
      lines = [];
      requests = [];
      final jar = CookieJar();
      final api = ApiClient.create(
        cookieJar: jar,
        installId:
            installId ?? () async => 'mob-0123456789abcdef0123456789abcdef',
        sendDiagnostics: SendDiagnostics(
          auditDelay: Duration.zero,
          log: lines.add,
        ),
      );
      api.raw.httpClientAdapter = _Stub((options) {
        requests.add(options);
        if (options.path.endsWith('/send-audit/')) {
          return (auditStatus, audit(options));
        }
        if (options.path == '/conversations/5/reply/') {
          return (
            201,
            {'id': 99, 'text': 'Secret words', 'direction': 'OUTBOUND'},
          );
        }
        return (200, <String, dynamic>{});
      });
      unawaited(
        jar.saveFromResponse(Uri.parse(Environment.current.apiBaseUrl), [
          Cookie('scenario_csrftoken', 'CSRFVALUE123'),
          Cookie('scenario_session', 'SESSIONVALUE456'),
        ]),
      );
      return api;
    }

    Map<String, dynamic> auditWith({String deviceFingerprint = ''}) => {
      'message_id': 99,
      'available': true,
      'unavailable_reason': '',
      'send': {
        'action': 'SEND',
        'client_type': 'MOBILE',
        'client_label': 'Scenario mobile app',
        'platform': '',
        'app_version': '1.0',
        'user_agent_summary': 'ScenarioMobileApp 1.0',
        'device_fingerprint': deviceFingerprint,
        'browser_fingerprint': '',
        'session_fingerprint': '0b83b52570f8',
      },
      'retries': [],
    };

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 50));

    test('names the send, its endpoint and the header — shortened', () async {
      final api = client(audit: (_) => auditWith());
      await api.post<dynamic>(
        '/conversations/5/reply/',
        body: {'text': 'Secret words'},
      );
      await settle();

      expect(
        lines.first,
        'SEND reply → POST /conversations/5/reply/ — X-Client-Install: '
        'present mob-0123…(36 chars)',
      );
      // Never the credentials, the message, the id in full or a fingerprint.
      final all = lines.join('\n');
      for (final secret in [
        'CSRFVALUE123',
        'SESSIONVALUE456',
        'Secret words',
        'mob-0123456789abcdef0123456789abcdef',
        '0b83b52570f8',
      ]) {
        expect(all, isNot(contains(secret)), reason: secret);
      }
    });

    test(
      'reads the message\'s send audit back, as the web panel does',
      () async {
        final api = client(audit: (_) => auditWith());
        await api.post<dynamic>('/conversations/5/reply/', body: {'text': 'x'});
        await settle();

        final read = requests.where((r) => r.path.endsWith('/send-audit/'));
        expect(read.single.path, '/conversations/5/messages/99/send-audit/');
        expect(read.single.method, 'GET');
        // The read-back is not itself mistaken for a send.
        expect(lines.where((l) => l.contains('send-audit')), isEmpty);
      },
    );

    test(
      'header sent, nothing recorded: says the backend ignores it',
      () async {
        final api = client(audit: (_) => auditWith());
        await api.post<dynamic>('/conversations/5/reply/', body: {'text': 'x'});
        await settle();

        expect(lines, contains(contains('device_fingerprint=EMPTY')));
        expect(
          lines.last,
          contains(
            'carried X-Client-Install and the backend recorded no device '
            'fingerprint',
          ),
        );
      },
    );

    test('recorded: says the web will show it', () async {
      final api = client(
        audit: (_) => auditWith(deviceFingerprint: 'a1b2c3d4e5f6'),
      );
      await api.post<dynamic>('/conversations/5/reply/', body: {'text': 'x'});
      await settle();

      expect(lines, contains(contains('device_fingerprint=present(12)')));
      expect(lines.last, contains('the web shows it as Device ID'));
    });

    test('no header on the send: says so', () async {
      final api = client(
        audit: (_) => auditWith(),
        installId: () async => throw PlatformException(code: 'keystore'),
      );
      await api.post<dynamic>('/conversations/5/reply/', body: {'text': 'x'});
      await settle();

      expect(lines.first, endsWith('X-Client-Install: ABSENT'));
      expect(lines.last, contains('the send carried no X-Client-Install'));
    });

    test('a retry is read back by its own message id', () async {
      final api = client(audit: (_) => auditWith());
      await api.post<dynamic>('/conversations/5/messages/42/retry/');
      await settle();

      expect(
        lines.first,
        startsWith('RETRY → POST /conversations/5/messages/42/retry/'),
      );
      expect(
        requests.where((r) => r.path.endsWith('/send-audit/')).single.path,
        '/conversations/5/messages/42/send-audit/',
      );
    });

    test('not allowed to read the audit: says which permission', () async {
      final api = client(audit: (_) => {}, auditStatus: 403);
      await api.post<dynamic>('/conversations/5/reply/', body: {'text': 'x'});
      await settle();

      expect(lines.last, contains('conversation.view_send_audit'));
    });

    test('anything else is left alone', () async {
      final api = client(audit: (_) => auditWith());
      await api.get<dynamic>('/conversations/');
      await api.post<dynamic>('/conversations/5/notes/', body: {'text': 'x'});
      await settle();

      expect(lines, isEmpty);
      expect(requests, hasLength(2));
    });

    test('off under flutter test, so no test is left a pending read-back', () {
      expect(SendDiagnostics.enabledByDefault, isFalse);
    });
  });
}

class _Stub implements HttpClientAdapter {
  _Stub(this.answer);

  final (int, Object) Function(RequestOptions) answer;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final (status, body) = answer(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
