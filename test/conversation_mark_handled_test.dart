/// "Mark as handled" — the web's "تم الرد" — in the conversation header.
///
/// `POST /conversations/{id}/mark-handled/` with `{customer_message_id}`
/// records that the customer's newest message needs no reply, so the
/// conversation leaves Needs reply without anything being sent. The header
/// offers it only while the server says the conversation needs a reply
/// (`needs_reply`) and the newest customer message is loaded — the web's
/// rule — and these tests pin what a tap does to the thread, the inbox and
/// the counts, and what it does not do.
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
import 'package:scenario_mobile/core/models/employee.dart';
import 'package:scenario_mobile/core/models/message.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/conversations/inbox_controller.dart';
import 'package:scenario_mobile/features/directory/directory_providers.dart';
import 'package:scenario_mobile/features/messages/conversation_controller.dart';
import 'package:scenario_mobile/features/messages/conversation_screen.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';

import 'support/grouped_server.dart' show convoJson, groupJson, testChannel5;

const _button = ValueKey('markAsHandledButton');

Map<String, dynamic> _message(int id, String direction, DateTime at) => {
  'id': id,
  'text': 'Message $id',
  'direction': direction,
  'sender_type': direction == 'INBOUND' ? 'CUSTOMER' : 'AGENT',
  'sent_at': at.toUtc().toIso8601String(),
  'delivery_status': 'DELIVERED',
  'attachments': const [],
};

class _Server implements HttpClientAdapter {
  _Server({this.needsReply = true, this.unread = 0});

  /// The server's view of conversation 42.
  bool needsReply;
  int unread;
  int? acknowledged;

  final _t0 = DateTime.utc(2026, 12, 1, 9);

  /// The thread, as `GET …/messages/` returns it. Inbound 105 has the
  /// highest id but is not the newest: 102 was sent last.
  late List<Map<String, dynamic>> messages = [
    _message(105, 'INBOUND', _t0),
    _message(101, 'OUTBOUND', _t0.add(const Duration(minutes: 1))),
    _message(102, 'INBOUND', _t0.add(const Duration(minutes: 2))),
  ];

  /// The newest inbound message, as the server judges it.
  int get newestInbound =>
      messages
              .where((m) => m['direction'] == 'INBOUND')
              .reduce(
                (a, b) =>
                    DateTime.parse(
                      a['sent_at'] as String,
                    ).isAfter(DateTime.parse(b['sent_at'] as String))
                    ? a
                    : b,
              )['id']
          as int;

  /// A customer writes again: the acknowledgement goes stale.
  void customerWrites(int id) {
    messages.add(_message(id, 'INBOUND', _t0.add(const Duration(hours: 1))));
    needsReply = true;
  }

  /// Holds mark-handled requests until completed.
  Completer<void>? markGate;

  /// Answers mark-handled with this status (and code) instead.
  int? markFailure;
  String markFailureCode = 'server_error';
  String markFailureMessage = '';

  /// Holds every grouped-list request while set.
  Completer<void>? holdLists;

  /// Answers the next detail request from the state *at that moment*, but
  /// only once completed — a slow, older answer.
  Completer<void>? holdNextDetail;

  final requests = <RequestOptions>[];

  List<Map<String, dynamic>> get markBodies => [
    for (final r in requests)
      if (r.method == 'POST' && r.path == '/conversations/42/mark-handled/')
        Map<String, dynamic>.from(r.data as Map),
  ];

  int count(String path, {String method = 'GET'}) =>
      requests.where((r) => r.method == method && r.path == path).length;

  Map<String, dynamic> conversation() => {
    'id': 42,
    'customer': {'id': 7, 'display_name': 'Mona'},
    'provider': 'WHATSAPP',
    'channel_id': 5,
    'channel_name': 'Line 5',
    'status': 'OPEN',
    'priority': 'NORMAL',
    'unread_count': unread,
    'message_count': messages.length,
    'is_pinned': false,
    'last_customer_message_at': DateTime.now()
        .toUtc()
        .subtract(const Duration(minutes: 2))
        .toIso8601String(),
    'assigned_to': {'id': 1, 'full_name': 'Sara', 'initials': 'SS'},
    'assigned_team': {'id': 1, 'name': 'Sales', 'color': '#2563EB'},
    'needs_reply': needsReply,
    'acknowledged_customer_message_id': acknowledged,
  };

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
          'error': {'code': markFailureCode, 'message': markFailureMessage},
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
      needsReply = false;
      acknowledged = id as int;
      return _json(conversation());
    }
    if (path == '/conversations/42/') {
      final body = conversation();
      final hold = holdNextDetail;
      if (hold != null) {
        holdNextDetail = null;
        await hold.future;
      }
      return _json(body);
    }
    if (path == '/conversations/42/messages/') {
      return _json({
        'count': messages.length,
        'next': null,
        'results': messages,
      });
    }
    if (path == '/conversations/42/read/') return _json({'unread_count': 0});
    if (path == '/conversations/grouped/') {
      if (holdLists case final hold?) await hold.future;
      final inNeedsReply = options.queryParameters['view'] == 'needs_reply';
      final rows = [
        if (!inNeedsReply || needsReply)
          groupJson('C_7', [
            {...convoJson(42, customerId: 7), 'needs_reply': needsReply},
          ]),
        groupJson('C_8', [
          {...convoJson(43, customerId: 8), 'needs_reply': true},
        ]),
      ];
      return _json({
        'count': rows.length,
        'page': 1,
        'page_size': 30,
        'total_pages': 1,
        'next': null,
        'previous': null,
        'results': rows,
      });
    }
    if (path == '/conversations/counts/') {
      return _json({'all': 2, 'needs_reply': needsReply ? 2 : 1, 'unread': 0});
    }
    if (path.contains('/notes/')) return _json(<Object>[]);
    if (path.contains('/facts/')) return _json(<Object>[]);
    if (path.contains('/fields/')) return _json(<Object>[]);
    if (path.contains('/categories/')) return _json(<Object>[]);
    if (path.contains('/orders/')) return _json({'results': []});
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
  permissions: {
    Perm.conversationView,
    Perm.conversationReply,
    Perm.conversationChangeStatus,
    Perm.conversationChangeCategory,
    Perm.conversationConfirmPurchase,
    Perm.conversationAssignAny,
  },
  visibilityScope: 'ALL',
);

Future<ProviderContainer> _pump(
  WidgetTester tester,
  _Server server, {
  Locale locale = const Locale('en'),
  Size size = const Size(390, 844),
  bool withInbox = false,
}) async {
  tester.view.physicalSize = size;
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
        home: const ConversationScreen(conversationId: 42),
      ),
    ),
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(ConversationScreen)),
  );
  if (withInbox) {
    // The inbox (Needs reply, its default view) and the tab counts, kept
    // alive as the shell keeps them behind the open thread.
    container.listen(inboxControllerProvider, (_, _) {});
    container.listen(conversationCountsProvider, (_, _) {});
  }
  await tester.pumpAndSettle();
  return container;
}

/// Lets requests land and frames build while a spinner may be animating.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

List<int> _inboxIds(ProviderContainer c) => [
  for (final g in c.read(inboxControllerProvider).requireValue.groups)
    for (final convo in g.conversations) convo.id,
];

void main() {
  group('which customer message is acknowledged', () {
    Message m(int id, String direction, int minute) => Message.fromJson(
      _message(id, direction, DateTime.utc(2026, 12, 1, 9, minute)),
    );

    test('the newest inbound by time, then by id — never an outbound', () {
      expect(
        ConversationController.latestCustomerMessageId([
          m(105, 'INBOUND', 0),
          m(102, 'INBOUND', 2),
          m(120, 'OUTBOUND', 5),
        ]),
        102,
      );
      expect(
        ConversationController.latestCustomerMessageId([
          m(7, 'INBOUND', 3),
          m(9, 'INBOUND', 3),
        ]),
        9,
      );
      expect(
        ConversationController.latestCustomerMessageId([m(1, 'OUTBOUND', 0)]),
        isNull,
      );
      expect(ConversationController.latestCustomerMessageId(const []), isNull);
    });
  });

  group('visibility', () {
    testWidgets('shown while the conversation needs a reply', (tester) async {
      await _pump(tester, _Server());
      expect(find.byKey(_button), findsOneWidget);
      expect(find.byTooltip('Mark as handled'), findsOneWidget);
      // Distinct from Mark as read, which is not shown: nothing is unread.
      expect(find.byKey(const ValueKey('markAsReadButton')), findsNothing);
    });

    testWidgets('Arabic: "تم الرد", read out by screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _Server(), locale: const Locale('ar'));
      expect(find.byTooltip('تم الرد'), findsOneWidget);
      expect(
        tester.getSemantics(find.byKey(_button)),
        matchesSemantics(
          // Its visible label, read once (the tooltip repeats it for
          // sighted users only).
          label: 'تم الرد',
          isButton: true,
          hasTapAction: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('hidden when the conversation does not need a reply', (
      tester,
    ) async {
      await _pump(tester, _Server(needsReply: false));
      expect(find.byKey(_button), findsNothing);
    });

    testWidgets('hidden when no customer message is loaded to acknowledge', (
      tester,
    ) async {
      final server = _Server()
        ..messages = [_message(101, 'OUTBOUND', DateTime.utc(2026, 12, 1, 9))];
      await _pump(tester, server);
      expect(find.byKey(_button), findsNothing);
    });
  });

  group('a tap', () {
    testWidgets('sends the newest customer message, once; then the button '
        'goes and a short message says so', (tester) async {
      final server = _Server();
      final c = await _pump(tester, server);

      await tester.tap(find.byKey(_button));
      await _settle(tester);

      expect(server.markBodies, [
        {'customer_message_id': 102},
      ]);
      expect(find.byKey(_button), findsNothing);
      expect(find.text('Marked as handled'), findsOneWidget);
      final convo = c
          .read(conversationControllerProvider(42))
          .requireValue
          .conversation;
      expect(convo.needsReply, isFalse);
      expect(convo.acknowledgedCustomerMessageId, 102);
      // Nothing was sent to the customer.
      expect(server.count('/conversations/42/reply/', method: 'POST'), 0);
    });

    testWidgets('repeated taps while it runs: one request, a spinner', (
      tester,
    ) async {
      final server = _Server()..markGate = Completer<void>();
      final c = await _pump(tester, server);

      await tester.tap(find.byKey(_button));
      await _settle(tester);
      expect(
        find.descendant(
          of: find.byKey(_button),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(_button), warnIfMissed: false);
      // And a second caller joins the request in flight.
      MarkHandledResult? joined;
      unawaited(
        c
            .read(conversationControllerProvider(42).notifier)
            .markHandled()
            .then((r) => joined = r),
      );
      await _settle(tester);
      expect(server.markBodies, hasLength(1));

      server.markGate!.complete();
      await _settle(tester);
      expect(joined, MarkHandledResult.handled);
      expect(server.markBodies, hasLength(1));
      expect(find.byKey(_button), findsNothing);
    });
  });

  group('the inbox and the counts', () {
    testWidgets('the row leaves Needs reply at once, and the list and counts '
        'are re-read', (tester) async {
      final server = _Server();
      final c = await _pump(tester, server, withInbox: true);
      expect(_inboxIds(c), [42, 43]);
      final listsBefore = server.count('/conversations/grouped/');
      final countsBefore = server.count('/conversations/counts/');

      // The re-read is held: what shows is the confirmed answer alone.
      final lists = server.holdLists = Completer<void>();
      await tester.tap(find.byKey(_button));
      await _settle(tester);
      expect(_inboxIds(c), [43]);

      server.holdLists = null;
      lists.complete();
      await tester.pumpAndSettle();
      expect(_inboxIds(c), [43]);
      expect(server.count('/conversations/grouped/'), listsBefore + 1);
      expect(server.count('/conversations/counts/'), greaterThan(countsBefore));
      expect(c.read(conversationCountsProvider).requireValue['needs_reply'], 1);
    });

    testWidgets(
      'outside Needs reply the row stays, no longer needing a reply',
      (tester) async {
        final server = _Server();
        final c = await _pump(tester, server, withInbox: true);
        c
            .read(inboxFiltersProvider.notifier)
            .selectQuickFilter(InboxQuickFilter.all);
        await tester.pumpAndSettle();
        expect(_inboxIds(c), [42, 43]);

        await tester.tap(find.byKey(_button));
        await tester.pumpAndSettle();

        expect(_inboxIds(c), [42, 43]);
        final row = c
            .read(inboxControllerProvider)
            .requireValue
            .groups
            .expand((g) => g.conversations)
            .firstWhere((convo) => convo.id == 42);
        expect(row.needsReply, isFalse);
      },
    );
  });

  group('when it fails', () {
    testWidgets('nothing changes, the error says so, and Try again works', (
      tester,
    ) async {
      final server = _Server()..markFailure = 500;
      final c = await _pump(tester, server, withInbox: true);

      await tester.tap(find.byKey(_button));
      await _settle(tester);

      expect(find.byKey(_button), findsOneWidget);
      expect(
        find.text("Couldn't mark this conversation as handled. Try again."),
        findsOneWidget,
      );
      expect(
        c
            .read(conversationControllerProvider(42))
            .requireValue
            .conversation
            .needsReply,
        isTrue,
      );
      expect(_inboxIds(c), [42, 43]);

      server.markFailure = null;
      await tester.tap(find.text('Try again'));
      await _settle(tester);
      expect(server.markBodies, hasLength(2));
      expect(find.byKey(_button), findsNothing);
      expect(_inboxIds(c), [43]);
    });

    testWidgets("a refusal shows the server's own explanation", (tester) async {
      final server = _Server()
        ..markFailure = 403
        ..markFailureCode = 'permission_denied'
        ..markFailureMessage =
            'Only an administrator or the assigned employee may do this.';
      await _pump(tester, server);

      await tester.tap(find.byKey(_button));
      await _settle(tester);

      expect(
        find.text(
          'Only an administrator or the assigned employee may do this.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(_button), findsOneWidget);
    });

    testWidgets('the customer wrote again: nothing recorded, the thread is '
        're-read and still needs a reply', (tester) async {
      final server = _Server();
      final c = await _pump(tester, server);
      // A message the phone has not loaded yet.
      server.customerWrites(130);
      final threadReads = server.count('/conversations/42/messages/');

      await tester.tap(find.byKey(_button));
      await _settle(tester);

      expect(server.markBodies, [
        {'customer_message_id': 102},
      ]);
      expect(server.acknowledged, isNull);
      expect(
        find.text(
          'The customer has sent a new message. '
          'The conversation has been updated.',
        ),
        findsOneWidget,
      );
      expect(server.count('/conversations/42/messages/'), threadReads + 1);
      final state = c.read(conversationControllerProvider(42)).requireValue;
      expect(state.conversation.needsReply, isTrue);
      expect(
        ConversationController.latestCustomerMessageId(state.messages),
        130,
      );
      // Still offered — now for the message just loaded.
      expect(find.byKey(_button), findsOneWidget);
    });
  });

  group('realtime', () {
    testWidgets('an older answer landing after the action does not bring '
        'Needs reply back; a new customer message does', (tester) async {
      final server = _Server();
      final c = await _pump(tester, server);
      final controller = c.read(conversationControllerProvider(42).notifier);

      // A realtime refresh asks for the detail while it still needs a reply,
      // and its answer is slow.
      final slow = server.holdNextDetail = Completer<void>();
      unawaited(controller.refreshFromServer());
      await _settle(tester);

      await tester.tap(find.byKey(_button));
      await _settle(tester);
      expect(find.byKey(_button), findsNothing);

      slow.complete();
      await _settle(tester);
      // The old answer said needs_reply: true; it is not the last word.
      expect(
        c
            .read(conversationControllerProvider(42))
            .requireValue
            .conversation
            .needsReply,
        isFalse,
      );
      expect(find.byKey(_button), findsNothing);

      // Then the customer writes: the server says it needs a reply again.
      server.customerWrites(140);
      unawaited(controller.refreshFromServer());
      await _settle(tester);
      expect(find.byKey(_button), findsOneWidget);
    });
  });

  group('the rest of the header', () {
    testWidgets('every other action is still there and works', (tester) async {
      await _pump(tester, _Server(unread: 2));
      for (final key in [
        'markAsReadButton',
        'conversation_sold_button',
        'conversation_header_pin_button',
        'conversation_header_assign_button',
        'conversation_header_more_button',
      ]) {
        expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
      }
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('conversation_header_more_button')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
    });

    testWidgets('it sits in the customer row; tapping it does not open the '
        'customer details', (tester) async {
      await _pump(tester, _Server());
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('conversation_header_customer_area')),
          matching: find.byKey(_button),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(_button));
      await _settle(tester);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('a labelled button where the label fits; otherwise, and in '
        'the folded header, an icon with the same tooltip', (tester) async {
      // Room for the label.
      await _pump(tester, _Server(), locale: const Locale('ar'));
      expect(
        find.descendant(
          of: find.byKey(_button),
          matching: find.text('تم الرد'),
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate((w) => w is IconButton && w.key == _button),
        findsNothing,
      );

      // The test font is wide: at 320px the English label has no room.
      await _pump(tester, _Server(), size: const Size(320, 640));
      expect(
        find.byWidgetPredicate((w) => w is IconButton && w.key == _button),
        findsOneWidget,
      );
      expect(find.byTooltip('Mark as handled'), findsOneWidget);
      expect(find.text('Mark as handled'), findsNothing);

      // Keyboard up: the header folds to one line, the icon stays.
      await _pump(tester, _Server(), size: const Size(390, 420));
      expect(
        find.byKey(const ValueKey('conversationHeaderCompact')),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate((w) => w is IconButton && w.key == _button),
        findsOneWidget,
      );
      expect(find.byTooltip('Mark as handled'), findsOneWidget);
    });

    final actionRow = [
      'markAsReadButton',
      'conversation_sold_button',
      'conversation_header_pin_button',
      'conversation_header_assign_button',
      'conversation_header_more_button',
    ];
    for (final (label, locale) in [
      ('English', const Locale('en')),
      ('Arabic', const Locale('ar')),
    ]) {
      for (final width in [320.0, 360.0]) {
        testWidgets('$label at ${width.toInt()}px with Mark as read too: the '
            'action row is untouched, Mark as handled fits the customer row', (
          tester,
        ) async {
          await _pump(
            tester,
            _Server(unread: 2),
            locale: locale,
            size: Size(width, 640),
          );
          expect(tester.takeException(), isNull);
          final row = [
            for (final k in actionRow) tester.getRect(find.byKey(ValueKey(k))),
            tester.getRect(
              find.ancestor(
                of: find.byIcon(Icons.flag_outlined),
                matching: find.byType(IconButton),
              ),
            ),
          ];
          final handled = tester.getRect(find.byKey(_button));
          for (final r in [...row, handled]) {
            expect(r.left, greaterThanOrEqualTo(0));
            expect(r.right, lessThanOrEqualTo(width));
          }
          for (var i = 0; i < row.length; i++) {
            for (var j = i + 1; j < row.length; j++) {
              expect(
                row[i].intersect(row[j]).width,
                lessThanOrEqualTo(0.5),
                reason: 'action $i overlaps action $j',
              );
            }
            // Below the action row, not in it.
            expect(handled.top, greaterThanOrEqualTo(row[i].bottom - 0.5));
          }
          final area = tester.getRect(
            find.byKey(const ValueKey('conversation_header_customer_area')),
          );
          expect(area.contains(handled.center), isTrue);
        });
      }
    }
  });
}
