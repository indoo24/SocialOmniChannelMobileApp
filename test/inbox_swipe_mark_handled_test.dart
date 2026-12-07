/// Swipe a Needs reply row to mark it as replied ("تم الرد").
///
/// The swipe is the conversation header's "Mark as handled", not a second
/// implementation: the same `POST /conversations/{id}/mark-handled/` with
/// the newest customer message, the same handling of the answer, the same
/// inbox update. These pin where the swipe is offered, what a swipe has to
/// be to count, what it sends and what the inbox and its counts do with the
/// answer — including an older list answer arriving after it — and that
/// scrolling, long press and both reading directions still behave.
///
/// The inbox shows it ahead of the server (optimistic): the row leaves and
/// the count drops before the request is answered, nothing is reloaded on
/// success, and a refusal puts both back where they were.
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
import 'package:scenario_mobile/core/models/conversation.dart';
import 'package:scenario_mobile/core/models/employee.dart';
import 'package:scenario_mobile/core/models/message.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/conversations/inbox_controller.dart';
import 'package:scenario_mobile/features/conversations/inbox_mark_handled.dart';
import 'package:scenario_mobile/features/conversations/inbox_screen.dart';
import 'package:scenario_mobile/features/conversations/swipe_to_mark_handled.dart';
import 'package:scenario_mobile/features/directory/directory_providers.dart';
import 'package:scenario_mobile/features/messages/conversation_controller.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';

import 'support/grouped_server.dart' show convoJson, groupJson, testChannel5;

const _width = 390.0;

final _t0 = DateTime.utc(2026, 12, 1, 9);

Map<String, dynamic> _message(int id, String direction, DateTime at) => {
  'id': id,
  'text': 'Message $id',
  'direction': direction,
  'sender_type': direction == 'INBOUND' ? 'CUSTOMER' : 'AGENT',
  'sent_at': at.toIso8601String(),
  'delivery_status': 'DELIVERED',
  'attachments': const [],
};

/// Conversation 42 (Customer 7) is the one swiped; 43 (Customer 8) also
/// needs a reply; 50 and 51 are one customer's two threads (a group row).
class _Server implements HttpClientAdapter {
  _Server({this.extraRows = 0, this.pageSize});

  /// More single rows needing a reply, below the rest (for scrolling).
  final int extraRows;

  /// Groups per page of the list; all on one page when null.
  final int? pageSize;

  bool needsReply42 = true;
  int? acknowledged;

  /// 42's thread. Inbound 102 is the newest customer message.
  late List<Map<String, dynamic>> messages = [
    _message(105, 'INBOUND', _t0),
    _message(101, 'OUTBOUND', _t0.add(const Duration(minutes: 1))),
    _message(102, 'INBOUND', _t0.add(const Duration(minutes: 2))),
  ];

  DateTime get lastCustomerAt => messages
      .where((m) => m['direction'] == 'INBOUND')
      .map((m) => DateTime.parse(m['sent_at'] as String))
      .reduce((a, b) => a.isAfter(b) ? a : b);

  int get newestInbound =>
      messages.firstWhere(
            (m) =>
                m['direction'] == 'INBOUND' &&
                DateTime.parse(m['sent_at'] as String) == lastCustomerAt,
          )['id']
          as int;

  /// The customer writes again: 42 needs a reply for that message.
  void customerWrites(int id, {Duration after = const Duration(hours: 1)}) {
    messages.add(_message(id, 'INBOUND', _t0.add(after)));
    needsReply42 = true;
  }

  Completer<void>? markGate;
  int? markFailure;

  /// Holds every thread read (`…/messages/`) until completed.
  Completer<void>? readGate;

  /// Runs once, right after 42's thread has been read.
  void Function()? afterThreadRead;

  /// Holds the next list response, answered as the server stood when it
  /// was asked.
  Completer<void>? holdNextList;

  /// Holds every counts response until completed.
  Completer<void>? holdCounts;

  final requests = <RequestOptions>[];

  List<Object?> get markedIds => [
    for (final r in requests)
      if (r.method == 'POST' && r.path.endsWith('/mark-handled/'))
        (r.data as Map)['customer_message_id'],
  ];

  int count(String path) => requests.where((r) => r.path == path).length;

  Map<String, dynamic> _row42() => {
    ...convoJson(42, customerId: 7),
    'needs_reply': needsReply42,
    'acknowledged_customer_message_id': acknowledged,
    'last_customer_message_at': lastCustomerAt.toIso8601String(),
    'assigned_to': {'id': 1, 'full_name': 'Sara', 'initials': 'SS'},
  };

  Map<String, dynamic> _waiting(int id, {int? customerId}) => {
    ...convoJson(id, customerId: customerId),
    'needs_reply': true,
  };

  List<Map<String, dynamic>> _groups({required bool needsReplyView}) => [
    if (!needsReplyView || needsReply42) groupJson('C_7', [_row42()]),
    groupJson('C_8', [_waiting(43, customerId: 8)]),
    groupJson('C_9', [
      _waiting(50, customerId: 9),
      _waiting(51, customerId: 9),
    ]),
    for (var i = 0; i < extraRows; i++)
      groupJson('X_$i', [_waiting(200 + i, customerId: 200 + i)]),
  ];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = options.path;
    if (options.method == 'POST' && path == '/conversations/42/mark-handled/') {
      if (markGate case final gate?) await gate.future;
      if (markFailure case final status?) {
        return _json({
          'error': {'code': 'server_error', 'message': ''},
        }, status);
      }
      final id = (options.data as Map)['customer_message_id'];
      if (id != newestInbound) {
        return _json({
          'error': {
            'code': 'LATEST_CUSTOMER_MESSAGE_CHANGED',
            'message': 'The customer has written again.',
          },
        }, 409);
      }
      needsReply42 = false;
      acknowledged = id as int;
      return _json(_row42());
    }
    if (path.endsWith('/messages/')) {
      if (readGate case final gate?) await gate.future;
    }
    if (path == '/conversations/42/messages/') {
      final body = _json({
        'count': messages.length,
        'next': null,
        'results': messages.reversed.toList(),
      });
      final after = afterThreadRead;
      afterThreadRead = null;
      after?.call();
      return body;
    }
    if (path == '/conversations/42/') return _json(_row42());
    if (path == '/conversations/grouped/') {
      // Taken now, as a server answers.
      final rows = _groups(
        needsReplyView: options.queryParameters['view'] == 'needs_reply',
      );
      final hold = holdNextList;
      if (hold != null) {
        holdNextList = null;
        await hold.future;
      }
      final page = int.tryParse('${options.queryParameters['page'] ?? 1}') ?? 1;
      final size = pageSize ?? (rows.isEmpty ? 1 : rows.length);
      final pages = rows.isEmpty ? 1 : (rows.length / size).ceil();
      return _json({
        'count': rows.length,
        'page': page,
        'page_size': size,
        'total_pages': pages,
        'next': page < pages
            ? '/conversations/grouped/?page=${page + 1}'
            : null,
        'previous': null,
        'results': rows.skip((page - 1) * size).take(size).toList(),
      });
    }
    if (path == '/conversations/counts/') {
      final waiting = 3 + extraRows + (needsReply42 ? 1 : 0);
      if (holdCounts case final hold?) await hold.future;
      return _json({'all': 4 + extraRows, 'needs_reply': waiting});
    }
    if (path.contains('/notes/') || path.contains('/facts/')) {
      return _json(<Object>[]);
    }
    if (path.contains('/conversations/')) return _json({'results': []});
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

const _me = Employee(
  id: 1,
  email: 'sara@acme.test',
  fullName: 'Sara',
  initials: 'SS',
  role: 'ADMIN',
  roleDisplay: 'Admin',
  availability: 'ONLINE',
  permissions: {Perm.conversationView, Perm.conversationReply},
  visibilityScope: 'ALL',
);

Future<ProviderContainer> _pumpInbox(
  WidgetTester tester,
  _Server server, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(_width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final client = ApiClient.create(cookieJar: CookieJar());
  client.raw.httpClientAdapter = server;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(client),
        currentEmployeeProvider.overrideWithValue(_me),
        channelsProvider.overrideWith((ref) async => const [testChannel5]),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const InboxScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(InboxScreen)));
}

/// Lets requests land and frames build while a spinner may be animating.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Finder _row(int id) => find.byKey(ValueKey('inbox-conversation-$id'));
Finder _swipe(int id) => find.byKey(ValueKey('inbox-swipe-$id'));
final _action = find.byKey(const ValueKey('inbox-swipe-action'));

List<int> _ids(ProviderContainer c) => [
  for (final g in c.read(inboxControllerProvider).requireValue.groups)
    for (final convo in g.conversations) convo.id,
];

int? _needsReplyCount(ProviderContainer c) =>
    c.read(conversationCountsProvider).value?['needs_reply'];

/// Drags 42's row by [dx] and lets go.
Future<void> _swipeBy(WidgetTester tester, double dx, {int id = 42}) async {
  await tester.drag(_row(id), Offset(dx, 0));
  await _settle(tester);
}

void main() {
  group('where it is offered', () {
    testWidgets('on every single thread in Needs reply; not on a customer\'s '
        'group of threads', (tester) async {
      await _pumpInbox(tester, _Server());
      expect(_swipe(42), findsOneWidget);
      expect(_swipe(43), findsOneWidget);
      expect(find.byKey(const ValueKey('inbox-group-C_9')), findsOneWidget);
      expect(find.byType(SwipeToMarkHandled), findsNWidgets(2));
      // Nothing permanent on the rows: the action shows only while swiping.
      expect(_action, findsNothing);
      expect(find.text('Mark as replied'), findsNothing);
    });

    for (final tab in [
      InboxQuickFilter.all,
      InboxQuickFilter.open,
      InboxQuickFilter.mine,
      InboxQuickFilter.unread,
      InboxQuickFilter.resolved,
      InboxQuickFilter.unassigned,
    ]) {
      testWidgets('not in ${tab.name}: a swipe there does nothing', (
        tester,
      ) async {
        final server = _Server();
        final c = await _pumpInbox(tester, server);
        c.read(inboxFiltersProvider.notifier).selectQuickFilter(tab);
        await tester.pumpAndSettle();
        expect(find.byType(SwipeToMarkHandled), findsNothing);

        if (_row(42).evaluate().isNotEmpty) {
          await _swipeBy(tester, -300);
          expect(tester.getTopLeft(_row(42)).dx, 0);
        }
        expect(server.markedIds, isEmpty);
        expect(_action, findsNothing);
      });
    }
  });

  group('what counts as a swipe', () {
    testWidgets('dragging reveals the green action; short of the threshold '
        'the row springs back and nothing is sent', (tester) async {
      final server = _Server();
      await _pumpInbox(tester, server);

      final gesture = await tester.startGesture(tester.getCenter(_row(42)));
      await gesture.moveBy(const Offset(-30, 0));
      await gesture.moveBy(const Offset(-80, 0));
      await tester.pump();
      expect(_action, findsOneWidget);
      expect(find.text('Mark as replied'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(tester.getTopLeft(_row(42)).dx, lessThan(-60));

      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(_row(42)).dx, 0);
      expect(_action, findsNothing);
      expect(server.markedIds, isEmpty);
      expect(server.count('/conversations/42/messages/'), 0);
    });

    testWidgets('a small horizontal movement does not move the row', (
      tester,
    ) async {
      final server = _Server();
      await _pumpInbox(tester, server);
      final gesture = await tester.startGesture(tester.getCenter(_row(42)));
      await gesture.moveBy(const Offset(-8, 0));
      await tester.pump();
      expect(tester.getTopLeft(_row(42)).dx, 0);
      expect(_action, findsNothing);
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(server.markedIds, isEmpty);
    });

    testWidgets('let go short of ${SwipeToMarkHandled.completeAt * 100}% of '
        'the width: nothing; past it: marked', (tester) async {
      final server = _Server();
      await _pumpInbox(tester, server);
      final gesture = await tester.startGesture(tester.getCenter(_row(42)));
      await gesture.moveBy(const Offset(-30, 0));
      await tester.pump();
      final start = tester.getTopLeft(_row(42)).dx;
      await gesture.moveBy(
        Offset(-_width * SwipeToMarkHandled.completeAt + 10 - start, 0),
      );
      await gesture.up();
      await _settle(tester);
      expect(server.markedIds, isEmpty);
      expect(tester.getTopLeft(_row(42)).dx, 0);

      await _swipeBy(tester, -_width * 0.5);
      expect(server.markedIds, [102]);
    });
  });

  group('a completed swipe', () {
    testWidgets('sends the header\'s request once — the newest customer '
        'message — and the row leaves Needs reply', (tester) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      expect(_ids(c), [42, 43, 50, 51]);

      await _swipeBy(tester, -300);
      expect(server.markedIds, [102]);
      expect(server.acknowledged, 102);
      await tester.pumpAndSettle();
      expect(_ids(c), [43, 50, 51]);
      expect(_row(42), findsNothing);
      // Nothing was sent to the customer, and the thread was not opened (so
      // not marked read either).
      expect(server.count('/conversations/42/reply/'), 0);
      expect(server.count('/conversations/42/read/'), 0);
      expect(server.count('/conversations/42/'), 0);
      expect(find.text('Marked as handled'), findsNothing);
    });

    testWidgets('the Needs reply count drops at once — once — and the '
        'server\'s count follows', (tester) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      expect(_needsReplyCount(c), 4);

      final counts = server.holdCounts = Completer<void>();
      await _swipeBy(tester, -300);
      expect(_needsReplyCount(c), 3);
      // A second report of the same confirmation changes nothing.
      c.read(inboxControllerProvider.notifier).markedHandled(42);
      expect(_needsReplyCount(c), 3);

      server.holdCounts = null;
      counts.complete();
      await tester.pumpAndSettle();
      expect(_needsReplyCount(c), 3);
    });

    testWidgets('while it runs: no spinner, the row is already gone, and a '
        'second swipe or call sends nothing more', (tester) async {
      final server = _Server()..markGate = Completer<void>();
      final c = await _pumpInbox(tester, server);
      final row = c
          .read(inboxControllerProvider)
          .requireValue
          .groups
          .first
          .conversations
          .first;

      await _swipeBy(tester, -300);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(_row(42), findsNothing);
      expect(c.read(inboxMarkHandledProvider), {42});

      // Asked again — as a Retry or a repeated call would — while it runs.
      final notifier = c.read(inboxMarkHandledProvider.notifier);
      final joined = <MarkHandledResult>[];
      for (var i = 0; i < 3; i++) {
        unawaited(notifier.markHandled(row).then(joined.add));
      }
      await _settle(tester);
      expect(server.markedIds, hasLength(1));
      expect(server.count('/conversations/42/messages/'), 1);

      server.markGate!.complete();
      await _settle(tester);
      expect(joined, List.filled(3, MarkHandledResult.handled));
      expect(server.markedIds, hasLength(1));
      expect(c.read(inboxMarkHandledProvider), isEmpty);
      expect(_ids(c), [43, 50, 51]);
    });

    testWidgets('a thread already opened is marked by its own controller — '
        'the header\'s path, with what was read there', (tester) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      // Opened earlier: its controller is alive with the thread loaded.
      c.listen(conversationControllerProvider(42), (_, _) {});
      await _settle(tester);
      expect(c.read(conversationControllerProvider(42)).hasValue, isTrue);
      final reads = server.count('/conversations/42/messages/');

      final lists = server.count('/conversations/grouped/');
      final counts = server.count('/conversations/counts/');
      await _swipeBy(tester, -300);
      expect(server.markedIds, [102]);
      expect(server.count('/conversations/42/messages/'), reads);
      expect(
        c
            .read(conversationControllerProvider(42))
            .requireValue
            .conversation
            .needsReply,
        isFalse,
      );
      await tester.pumpAndSettle();
      expect(_ids(c), isNot(contains(42)));
      // The inbox showed it already: the header's re-read is not made.
      await tester.pump(const Duration(seconds: 3));
      expect(server.count('/conversations/grouped/'), lists);
      expect(server.count('/conversations/counts/'), counts);
    });
  });

  group('when it does not go through', () {
    testWidgets('a failure: the row comes back as it was, the error says '
        'so, and Try again marks it', (tester) async {
      final server = _Server()..markFailure = 500;
      final c = await _pumpInbox(tester, server);

      await _swipeBy(tester, -300);
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.text("Couldn't mark this conversation as handled. Try again."),
        findsOneWidget,
      );
      expect(tester.getTopLeft(_row(42)).dx, 0);
      expect(_ids(c), [42, 43, 50, 51]);
      expect(
        c
            .read(inboxControllerProvider)
            .requireValue
            .groups
            .first
            .conversations
            .first
            .needsReply,
        isTrue,
      );
      expect(_needsReplyCount(c), 4);

      server.markFailure = null;
      await tester.tap(find.text('Try again'));
      await _settle(tester);
      expect(server.markedIds, [102, 102]);
      await tester.pumpAndSettle();
      expect(_ids(c), [43, 50, 51]);
    });

    testWidgets('a failure leaves the row swipeable again', (tester) async {
      final server = _Server()..markFailure = 500;
      final c = await _pumpInbox(tester, server);
      await _swipeBy(tester, -300);
      await tester.pumpAndSettle();
      server.markFailure = null;
      await _swipeBy(tester, -300);
      await tester.pumpAndSettle();
      expect(server.markedIds, [102, 102]);
      expect(_ids(c), isNot(contains(42)));
    });

    testWidgets('the customer wrote after the row was drawn: that message '
        'is not acknowledged unseen — nothing is sent and the list is '
        're-read', (tester) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      server.customerWrites(130);
      final lists = server.count('/conversations/grouped/');

      await _swipeBy(tester, -300);
      await tester.pump(const Duration(milliseconds: 400));
      expect(server.markedIds, isEmpty);
      expect(
        find.text(
          'The customer has sent a new message. '
          'The conversation has been updated.',
        ),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
      expect(server.count('/conversations/grouped/'), greaterThan(lists));
      expect(_ids(c), contains(42));
      expect(tester.getTopLeft(_row(42)).dx, 0);
    });

    testWidgets('the server finds a newer message (409): nothing recorded, '
        'the row stays', (tester) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      // Written between reading the thread and sending: only the server can
      // tell.
      server.afterThreadRead = () => server.customerWrites(131);

      await _swipeBy(tester, -300);
      await tester.pumpAndSettle();
      expect(server.markedIds, [102]);
      expect(server.acknowledged, isNull);
      expect(_ids(c), contains(42));
      expect(tester.getTopLeft(_row(42)).dx, 0);
    });
  });

  group('realtime', () {
    testWidgets('a list answer asked for before the swipe, landing after it, '
        'does not bring the row back; a new customer message does', (
      tester,
    ) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      final inbox = c.read(inboxControllerProvider.notifier);

      // A realtime refresh asks while 42 still needs a reply; it is slow.
      final slow = server.holdNextList = Completer<void>();
      unawaited(inbox.refreshQuietly());
      await tester.pump();

      await _swipeBy(tester, -300);
      expect(server.markedIds, [102]);
      expect(_ids(c), isNot(contains(42)));

      slow.complete();
      await tester.pumpAndSettle();
      expect(_ids(c), [43, 50, 51]);
      expect(_needsReplyCount(c), 3);

      // The customer writes again: the server lists it, and so do we.
      server.customerWrites(140);
      inbox.refreshForEvent('message.created', conversationId: 42);
      await tester.pump(InboxController.realtimeSettle);
      await tester.pumpAndSettle();
      expect(_ids(c), contains(42));
      expect(_swipe(42), findsOneWidget);
      expect(tester.getTopLeft(_row(42)).dx, 0);
    });

    testWidgets('an event refreshing the list mid-request: the row does not '
        'come back, not even for a frame, and is listed once after', (
      tester,
    ) async {
      final server = _Server()..markGate = Completer<void>();
      final c = await _pumpInbox(tester, server);
      final inbox = c.read(inboxControllerProvider.notifier);

      // The event lands while the row is still sliding away.
      await tester.drag(_row(42), const Offset(-300, 0));
      await tester.pump();
      inbox.refreshForEvent('conversation.updated', conversationId: 43);
      var gone = false;
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        if (_row(42).evaluate().isEmpty) gone = true;
        if (gone) expect(_row(42), findsNothing, reason: 'frame $i');
      }
      expect(gone, isTrue);
      expect(_ids(c), [43, 50, 51]);
      expect(c.read(inboxMarkHandledProvider), {42});
      expect(_needsReplyCount(c), 3);

      // Another one, after it has left.
      inbox.refreshForEvent('message.created', conversationId: 50);
      await tester.pump(InboxController.realtimeSettle);
      await _settle(tester);
      expect(_row(42), findsNothing);

      server.markGate!.complete();
      await _settle(tester);
      await tester.pumpAndSettle();
      expect(_ids(c), [43, 50, 51]);
      expect(_needsReplyCount(c), 3);
      expect(server.markedIds, hasLength(1));
    });
  });

  group('shown before the server answers', () {
    testWidgets('the count drops on release and the row is gone once its '
        'exit has played — the request still unanswered, nothing '
        'blocking', (tester) async {
      final server = _Server()..markGate = Completer<void>();
      final c = await _pumpInbox(tester, server);
      expect(_needsReplyCount(c), 4);
      final barriers = find.byType(ModalBarrier).evaluate().length;

      await tester.drag(_row(42), const Offset(-300, 0));
      await tester.pump();
      expect(_needsReplyCount(c), 3);
      expect(c.read(inboxMarkHandledProvider), {42});

      // Sliding off, then closing up.
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.getTopLeft(_row(42)).dx, lessThanOrEqualTo(-_width + 1));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      // No overlay over the list.
      expect(find.byType(ModalBarrier), findsNWidgets(barriers));
      await tester.pump(SwipeToMarkHandled.exitDuration);
      await tester.pump();
      expect(_row(42), findsNothing);
      expect(_ids(c), [43, 50, 51]);
      expect(server.acknowledged, isNull);
      // The rest of the list is usable meanwhile.
      expect(_swipe(43), findsOneWidget);
      expect(tester.getTopLeft(_row(43)).dx, 0);

      server.markGate!.complete();
      await _settle(tester);
      await tester.pumpAndSettle();
      expect(server.acknowledged, 102);
      expect(_ids(c), [43, 50, 51]);
      expect(_needsReplyCount(c), 3);
    });

    testWidgets('success reloads nothing: no list, no counts', (tester) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      final lists = server.count('/conversations/grouped/');
      final counts = server.count('/conversations/counts/');

      await _swipeBy(tester, -300);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(server.markedIds, [102]);
      expect(server.count('/conversations/grouped/'), lists);
      expect(server.count('/conversations/counts/'), counts);
      expect(_ids(c), [43, 50, 51]);
      expect(_needsReplyCount(c), 3);
    });

    testWidgets('a failure puts the row back where it stood, and the count; '
        'once, and with the error and Try again', (tester) async {
      final server = _Server()..readGate = Completer<void>();
      final c = await _pumpInbox(tester, server);
      final lists = server.count('/conversations/grouped/');

      // 43, second in the list. Its thread has no customer message to
      // acknowledge, so it cannot be marked.
      await _swipeBy(tester, -300, id: 43);
      expect(_ids(c), [42, 50, 51]);
      expect(_needsReplyCount(c), 3);

      server.readGate!.complete();
      await _settle(tester);
      expect(_ids(c), [42, 43, 50, 51]);
      expect(_needsReplyCount(c), 4);
      expect(tester.getTopLeft(_row(43)).dx, 0);
      expect(
        tester.getTopLeft(_row(43)).dy,
        greaterThan(tester.getTopLeft(_row(42)).dy),
      );
      expect(
        find.text("Couldn't mark this conversation as handled. Try again."),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsOneWidget);
      // Put back in place, not re-read.
      expect(server.count('/conversations/grouped/'), lists);
      await tester.pumpAndSettle();
      expect(_ids(c), [42, 43, 50, 51]);
    });

    testWidgets('a refusal of the first row: back at the top, count back', (
      tester,
    ) async {
      final server = _Server()
        ..markGate = Completer<void>()
        ..markFailure = 500;
      final c = await _pumpInbox(tester, server);
      await _swipeBy(tester, -300);
      expect(_ids(c), [43, 50, 51]);
      expect(_needsReplyCount(c), 3);

      server.markGate!.complete();
      await _settle(tester);
      expect(_ids(c), [42, 43, 50, 51]);
      expect(_needsReplyCount(c), 4);
      expect(c.read(inboxMarkHandledProvider), isEmpty);
    });

    testWidgets('older answers — a list and counts asked for before the '
        'swipe — land after it and bring back neither', (tester) async {
      final server = _Server()..markGate = Completer<void>();
      final c = await _pumpInbox(tester, server);
      final inbox = c.read(inboxControllerProvider.notifier);

      final slowCounts = server.holdCounts = Completer<void>();
      c.read(conversationCountsProvider.notifier).refresh(now: true);
      await tester.pump();
      final slowList = server.holdNextList = Completer<void>();
      unawaited(inbox.refreshQuietly());
      await tester.pump();

      await _swipeBy(tester, -300);
      expect(_ids(c), [43, 50, 51]);

      // Both say 42 still needs a reply, as it did when they were asked.
      server.holdCounts = null;
      slowCounts.complete();
      slowList.complete();
      await _settle(tester);
      expect(_ids(c), [43, 50, 51]);
      expect(_needsReplyCount(c), 3);

      server.markGate!.complete();
      await _settle(tester);
      await tester.pumpAndSettle();
      expect(_ids(c), [43, 50, 51]);
      expect(_needsReplyCount(c), 3);
    });

    testWidgets('pages loaded, their order and the filters are kept', (
      tester,
    ) async {
      final server = _Server(extraRows: 10, pageSize: 8);
      final c = await _pumpInbox(tester, server);
      final inbox = c.read(inboxControllerProvider.notifier);
      await inbox.loadMore();
      await tester.pumpAndSettle();
      final before = c.read(inboxControllerProvider).requireValue;
      expect(before.page, 2);
      expect(before.groups, hasLength(13));
      expect(before.total, 13);
      final filters = c.read(inboxFiltersProvider);
      final lists = server.count('/conversations/grouped/');

      await _swipeBy(tester, -300);
      await tester.pumpAndSettle();
      final after = c.read(inboxControllerProvider).requireValue;
      expect(after.page, 2);
      expect(after.hasMore, before.hasMore);
      expect(after.total, 12);
      expect(
        [for (final g in after.groups) g.groupKey],
        [
          for (final g in before.groups)
            if (g.groupKey != 'C_7') g.groupKey,
        ],
      );
      expect(c.read(inboxFiltersProvider), filters);
      expect(server.count('/conversations/grouped/'), lists);
    });
  });

  group('other gestures', () {
    testWidgets('the list still scrolls vertically, also from a swipeable '
        'row, and a scroll marks nothing', (tester) async {
      final server = _Server(extraRows: 20);
      await _pumpInbox(tester, server);
      double scrolled() => tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byKey(const ValueKey('inboxList')),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position
          .pixels;
      expect(scrolled(), 0);

      // Mostly vertical, with a little sideways drift, from a swipeable row.
      await tester.drag(_row(42), const Offset(12, -400));
      await tester.pumpAndSettle();
      expect(scrolled(), greaterThan(200));
      expect(server.markedIds, isEmpty);
      expect(_action, findsNothing);
    });

    testWidgets('long press still opens the row\'s quick actions', (
      tester,
    ) async {
      await _pumpInbox(tester, _Server());
      await tester.longPress(_row(42));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('quickActionPin')), findsOneWidget);
    });

    testWidgets('screen readers get it as a named action', (tester) async {
      final handle = tester.ensureSemantics();
      final server = _Server();
      await _pumpInbox(tester, server);
      final node = tester.getSemantics(_swipe(42));
      expect(node.getSemanticsData().customSemanticsActionIds, isNotEmpty);
      handle.dispose();
    });
  });

  group('reading direction', () {
    testWidgets('Arabic: swiped to the right, "تم الرد" on the left', (
      tester,
    ) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server, locale: const Locale('ar'));

      // Towards the end (left in Arabic) does nothing.
      await _swipeBy(tester, -300);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(_row(42)).dx, 0);
      expect(server.markedIds, isEmpty);

      final gesture = await tester.startGesture(tester.getCenter(_row(42)));
      await gesture.moveBy(const Offset(30, 0));
      await gesture.moveBy(const Offset(150, 0));
      await tester.pump();
      expect(find.text('تم الرد'), findsOneWidget);
      expect(tester.getCenter(find.text('تم الرد')).dx, lessThan(_width / 2));
      expect(tester.getTopLeft(_row(42)).dx, greaterThan(100));
      await gesture.moveBy(const Offset(60, 0));
      await gesture.up();
      await _settle(tester);
      expect(server.markedIds, [102]);
      await tester.pumpAndSettle();
      expect(_ids(c), isNot(contains(42)));
    });

    testWidgets('English: the action on the right, swiped to the left', (
      tester,
    ) async {
      await _pumpInbox(tester, _Server());
      final gesture = await tester.startGesture(tester.getCenter(_row(42)));
      await gesture.moveBy(const Offset(-30, 0));
      await gesture.moveBy(const Offset(-150, 0));
      await tester.pump();
      expect(
        tester.getCenter(find.text('Mark as replied')).dx,
        greaterThan(_width / 2),
      );
      // Towards the end (right) only moves it back, never past its place.
      await gesture.moveBy(const Offset(400, 0));
      await tester.pump();
      expect(tester.getTopLeft(_row(42)).dx, 0);
      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('which message a swipe acknowledges', () {
    Message m(int id, String direction, DateTime at) =>
        Message.fromJson(_message(id, direction, at));

    test('the one the row was drawn with, and not one sent after it — not '
        'even a second later', () {
      final server = _Server();
      // 42's row as the list carries it.
      final row = Conversation.fromJson(server._row42());
      expect(
        InboxMarkHandledController.shownOnRow(
          row,
          m(102, 'INBOUND', server.lastCustomerAt),
        ),
        isTrue,
      );
      expect(
        InboxMarkHandledController.shownOnRow(
          row,
          m(
            103,
            'INBOUND',
            server.lastCustomerAt.add(const Duration(seconds: 1)),
          ),
        ),
        isFalse,
      );
      expect(
        InboxMarkHandledController.shownOnRow(
          row,
          m(
            130,
            'INBOUND',
            server.lastCustomerAt.add(const Duration(hours: 1)),
          ),
        ),
        isFalse,
      );
    });
  });
}
