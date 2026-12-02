/// TEMPORARY — send-audit diagnostics. Remove once the web's Message Source
/// panel shows a Device ID for messages sent from the app.
///
/// The web's "Device ID" is the backend's `device_fingerprint` on a message's
/// send audit (`GET /conversations/{id}/messages/{message_id}/send-audit/`).
/// Whether the backend fills it from the `X-Client-Install` header cannot be
/// read from the API schema, and no backend source is available to the app.
/// So this answers it from the device, for each message the app sends:
///
///  1. the request that sent it — its endpoint, and whether it carried
///     `X-Client-Install` (the id shortened, never in full);
///  2. what the backend then recorded for that message — read back from its
///     send audit a moment later, as the web's panel reads it.
///
/// A send that carried the header and an audit with an empty
/// `device_fingerprint` is proof that the backend does not take the app's
/// install id from that header.
///
/// Never logged: cookies, the CSRF token, message text or any request body,
/// the full install id, or the fingerprints themselves (only whether each is
/// there). Debug builds only — [enabledByDefault] — and through
/// `AppLog.debug`, which release builds compile out.
library;

import 'dart:async';
import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../logging/app_log.dart';
import 'api_client.dart' show ApiClient;

class SendDiagnostics extends Interceptor {
  SendDiagnostics({
    this.auditDelay = const Duration(seconds: 2),
    void Function(String message)? log,
  }) : _log = log ?? ((message) => AppLog.debug('SendDiag', message));

  /// On in a debug build of the app, off in release and under `flutter test`
  /// (where a read-back still pending as a test ends would fail it).
  static bool get enabledByDefault =>
      kDebugMode && Platform.environment['FLUTTER_TEST'] != 'true';

  /// How long after a send its audit is read back.
  final Duration auditDelay;

  final void Function(String message) _log;

  Dio? _dio;

  /// The client this reads audits back through — the same one, with the same
  /// session, as the web panel's own request would be.
  void attach(Dio dio) => _dio = dio;

  /// Marks this interceptor's own audit read, so it is not taken for a send.
  static const _own = 'sendDiagnostics.own';

  static final _reply = RegExp(r'^/conversations/(\d+)/reply/$');
  static final _template = RegExp(r'^/conversations/(\d+)/send-template/$');
  static final _retry = RegExp(r'^/conversations/(\d+)/messages/(\d+)/retry/$');
  static final _outbound = RegExp(
    r'^/integrations/whatsapp/\d+/templates/send/$',
  );

  /// Which kind of send [options] is — the backend audits SEND and RETRY —
  /// or null for anything else.
  static String? kindOf(RequestOptions options) {
    if (options.method.toUpperCase() != 'POST') return null;
    if (options.extra[_own] == true) return null;
    final path = options.path;
    if (_reply.hasMatch(path)) return 'SEND reply';
    if (_template.hasMatch(path)) return 'SEND template';
    if (_outbound.hasMatch(path)) return 'SEND outbound template';
    if (_retry.hasMatch(path)) return 'RETRY';
    return null;
  }

  /// Enough of the install id to tell two installs apart in a log, not the
  /// id: `mob-1a2b…(36 chars)`.
  static String shorten(String id) => id.length <= 8
      ? '…(${id.length} chars)'
      : '${id.substring(0, 8)}…(${id.length} chars)';

  static String _installOf(RequestOptions options) {
    final id = options.headers[ApiClient.clientInstallHeader];
    return id is String && id.isNotEmpty ? 'present ${shorten(id)}' : 'ABSENT';
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final kind = kindOf(options);
    if (kind != null) {
      _log(
        '$kind → ${options.method} ${options.path} — '
        '${ApiClient.clientInstallHeader}: ${_installOf(options)}',
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    final kind = kindOf(options);
    if (kind != null) {
      final status = response.statusCode ?? 0;
      _log('$kind ← ${options.path} answered $status');
      if (status >= 200 && status < 300) {
        final ids = _messageOf(options.path, response.data);
        if (ids == null) {
          _log(
            '$kind — the answer names no message, so its audit cannot be '
            'read back here; open its Message Source on the web.',
          );
        } else {
          unawaited(
            _readAudit(ids.conversation, ids.message, sentWith: options),
          );
        }
      }
    }
    handler.next(response);
  }

  /// The conversation and message a successful send answered with.
  static ({int conversation, int message})? _messageOf(
    String path,
    Object? data,
  ) {
    final retry = _retry.firstMatch(path);
    if (retry != null) {
      return (
        conversation: int.parse(retry.group(1)!),
        message: int.parse(retry.group(2)!),
      );
    }
    if (data is! Map) return null;
    final inPath = (_reply.firstMatch(path) ?? _template.firstMatch(path))
        ?.group(1);
    final conversation =
        _int(inPath) ??
        _int(data['conversation_id']) ??
        _int(data['conversation']) ??
        _int(
          (data['conversation'] as Object?) is Map
              ? (data['conversation'] as Map)['id']
              : null,
        );
    final message =
        _int(data['message_id']) ??
        (data['message'] is Map
            ? _int((data['message'] as Map)['id'])
            : null) ??
        _int(data['id']);
    if (conversation == null || message == null) return null;
    return (conversation: conversation, message: message);
  }

  static int? _int(Object? value) => switch (value) {
    final int v => v,
    final String v => int.tryParse(v),
    _ => null,
  };

  Future<void> _readAudit(
    int conversation,
    int message, {
    required RequestOptions sentWith,
  }) async {
    final dio = _dio;
    if (dio == null) return;
    await Future<void>.delayed(auditDelay);
    final path = '/conversations/$conversation/messages/$message/send-audit/';
    try {
      final response = await dio.get<dynamic>(
        path,
        options: Options(extra: {_own: true}),
      );
      final status = response.statusCode ?? 0;
      if (status == 403) {
        _log(
          'message $message — not allowed to read its send audit '
          '(needs conversation.view_send_audit); check it on the web.',
        );
        return;
      }
      final data = response.data;
      if (status != 200 || data is! Map) {
        _log('message $message — send audit answered $status.');
        return;
      }
      _describe(message, data, sentWith: sentWith);
    } catch (error) {
      _log('message $message — send audit not read: ${error.runtimeType}');
    }
  }

  void _describe(
    int message,
    Map<dynamic, dynamic> audit, {
    required RequestOptions sentWith,
  }) {
    if (audit['available'] != true) {
      _log(
        'message $message — audit not available: '
        '"${audit['unavailable_reason'] ?? ''}"',
      );
      return;
    }
    final entry = audit['send'];
    if (entry is! Map) {
      _log('message $message — audit has no send entry.');
      return;
    }
    String text(String key) => '${entry[key] ?? ''}';
    String presence(String key) {
      final value = text(key);
      return value.isEmpty ? 'EMPTY' : 'present(${value.length})';
    }

    _log(
      'message $message — recorded: action=${text('action')} '
      'client_type=${text('client_type')} '
      'client_label="${text('client_label')}" '
      'platform="${text('platform')}" '
      'app_version="${text('app_version')}" '
      'user_agent_summary="${text('user_agent_summary')}" '
      'device_fingerprint=${presence('device_fingerprint')} '
      'browser_fingerprint=${presence('browser_fingerprint')} '
      'session_fingerprint=${presence('session_fingerprint')}',
    );

    final sentInstall = _installOf(sentWith) != 'ABSENT';
    final recorded = text('device_fingerprint').isNotEmpty;
    _log(switch ((sentInstall, recorded)) {
      (_, true) =>
        'message $message — VERDICT: the backend recorded a device '
            'fingerprint; the web shows it as Device ID.',
      (true, false) =>
        'message $message — VERDICT: the send carried '
            '${ApiClient.clientInstallHeader} and the backend recorded no '
            'device fingerprint — it does not take the app\'s install id '
            'from that header.',
      (false, false) =>
        'message $message — VERDICT: the send carried no '
            '${ApiClient.clientInstallHeader}; nothing to fingerprint.',
    });
  }
}
