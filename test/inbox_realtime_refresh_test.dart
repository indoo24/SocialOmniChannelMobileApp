/// How realtime events refresh the inbox list — through the real event switch
/// (`applyRealtimeEventForTesting`) into the real [InboxController], over a
/// fake `/conversations/grouped/`.
///
/// One change on the server arrives as several events at once (a customer's
/// message: `message.created` + `conversation.updated`, often
/// `conversation.assigned`). Each used to start its own refetch of the top of
/// the list, and its own re-read of the account list. Now the events of one
/// burst share a single refetch, a short settle window after the first —
/// while nothing they carry is lost: new conversations, assignments, unread
/// counts, events that arrive mid-refresh or mid-reload, the filters and how
/// deep the list is loaded.
library;

import 'dart:async';
import 'dart:convert';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scenario_mobile/core/api/api_client.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/realtime/realtime_bridge.dart';
import 'package:scenario_mobile/core/realtime/realtime_client.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/conversations/inbox_controller.dart';
import 'package:scenario_mobile/features/directory/directory_providers.dart';

import 'support/grouped_server.dart';

final _refProvider = Provider<Ref>((ref) => ref);

/// [GroupedServer], plus [holdNext]: the next list request is answered from
/// the server's list *as it was when the request arrived*, but only once the
/// completer completes — a slow response carrying old data.
class _Server implements HttpClientAdapter {
  _Server(this.inner);

  final GroupedServer inner;
  Completer<void>? holdNext;

  /// Requests for anything other than the grouped list (details, counts).
  final others = <Uri>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final uri = options.uri;
    if (!uri.path.endsWith('/conversations/grouped/')) others.add(uri);
    final response = await inner.fetch(options, requestStream, cancelFuture);
    final hold = holdNext;
    if (hold != null &&
        uri.path.endsWith('/conversations/grouped/') &&
        uri.queryParameters['page_size'] != '1') {
      holdNext = null;
      final body = await utf8.decoder.bind(response.stream).join();
      await hold.future;
      return ResponseBody.fromString(
        body,
        response.statusCode,
        headers: response.headers,
      );
    }
    return response;
  }

  @override
  void close({bool force = false}) {}
}

/// The inbox list requests made since [from] (an index into the server's
/// request log).
int _listRequestsSince(GroupedServer s, int from) =>
    s.listRequests.length - from;

void main() {
  late List<String> logs;
  late DebugPrintCallback originalDebugPrint;

  setUp(() {
    logs = [];
    originalDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) logs.add(message);
    };
  });
  tearDown(() => debugPrint = originalDebugPrint);

  List<String> events(String event) => logs
      .where((l) => l.startsWith('[INBOX_PAGINATION]'))
      .where((l) => l.contains('] $event '))
      .toList();

  bool has(String event, List<String> parts) =>
      events(event).any((line) => parts.every(line.contains));

  // The settle window, and a wait that is safely past it.
  const window = InboxController.realtimeSettle;
  Future<void> pastWindow() =>
      Future<void>.delayed(window + const Duration(milliseconds: 150));

  late GroupedServer grouped;
  late _Server server;
  late int channelReads;

  ProviderContainer open(List<Json> groups, {int pageSize = 30}) {
    grouped = GroupedServer(groups, pageSize: pageSize);
    server = _Server(grouped);
    channelReads = 0;
    final client = ApiClient.create(cookieJar: CookieJar());
    client.raw.httpClientAdapter = server;
    final container = ProviderContainer(
      overrides: [
        apiClientProvider.overrideWithValue(client),
        currentEmployeeProvider.overrideWith((ref) => testEmployee),
        channelsProvider.overrideWith((ref) async {
          channelReads++;
          return const [testChannel5];
        }),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<InboxState> loaded(ProviderContainer c) =>
      c.read(inboxControllerProvider.future);

  InboxState state(ProviderContainer c) =>
      c.read(inboxControllerProvider).requireValue;

  InboxController inbox(ProviderContainer c) =>
      c.read(inboxControllerProvider.notifier);

  void emit(ProviderContainer c, String event, int conversationId) =>
      applyRealtimeEventForTesting(
        c.read(_refProvider),
        RealtimeEvent(event, {'conversation_id': conversationId}),
      );

  /// Lets the bridge's microtask run.
  Future<void> dispatched() => Future<void>.delayed(Duration.zero);

  List<String> topKeys(ProviderContainer c, [int n = 3]) =>
      state(c).groups.take(n).map((g) => g.groupKey).toList();

  group('a burst of events is one refresh', () {
    test('a customer message (message.created + conversation.updated + '
        'conversation.status_changed) refetches the top once', () async {
      final c = open(singleGroups(5));
      await loaded(c);
      final before = grouped.listRequests.length;
      final channelsBefore = channelReads;

      final unreadBefore = state(c).groups
          .firstWhere((g) => g.groupKey == 'WHATSAPP_3')
          .conversations
          .first
          .unreadCount;
      grouped.bump('WHATSAPP_3');
      emit(c, RealtimeEvents.messageCreated, 3);
      emit(c, RealtimeEvents.conversationUpdated, 3);
      emit(c, RealtimeEvents.conversationStatusChanged, 3);
      await dispatched();
      // Nothing yet: the window is open.
      expect(_listRequestsSince(grouped, before), 0);

      await pastWindow();
      expect(_listRequestsSince(grouped, before), 1);
      // The account list is re-read once for the burst, not per event.
      expect(channelReads - channelsBefore, 1);
      // And what the events announced is on screen.
      expect(topKeys(c, 1), ['WHATSAPP_3']);
      expect(
        state(c).groups.first.conversations.first.unreadCount,
        unreadBefore + 1,
      );

      expect(
        has('REALTIME_EVENT', [
          'event=message.created',
          'conversationId=3',
          'action=scheduled',
          'eventsInWindow=1',
        ]),
        isTrue,
      );
      expect(
        has('REALTIME_EVENT', [
          'event=conversation.status_changed',
          'action=coalesced',
          'eventsInWindow=3',
        ]),
        isTrue,
      );
      expect(
        has('REFRESH', [
          'reason=realtime',
          'trigger=realtime',
          'events=3',
          'eventTypes=message.created,conversation.updated,'
              'conversation.status_changed',
          'conversationIds=3',
        ]),
        isTrue,
      );
    });

    test('events for different conversations share the refresh', () async {
      final c = open(singleGroups(6));
      await loaded(c);
      final before = grouped.listRequests.length;

      grouped
        ..bump('WHATSAPP_4')
        ..bump('WHATSAPP_6');
      emit(c, RealtimeEvents.messageCreated, 4);
      emit(c, RealtimeEvents.conversationUpdated, 4);
      emit(c, RealtimeEvents.messageCreated, 6);
      emit(c, RealtimeEvents.messageDeleted, 2);
      await pastWindow();

      expect(_listRequestsSince(grouped, before), 1);
      expect(topKeys(c, 2), ['WHATSAPP_6', 'WHATSAPP_4']);
      expect(has('REFRESH', ['events=4', 'conversationIds=4,6,2']), isTrue);
    });

    test('a steady stream is not held back: the window does not extend',
        () async {
      final c = open(singleGroups(5));
      await loaded(c);
      final before = grouped.listRequests.length;

      // An event every 50 ms for ~600 ms.
      for (var i = 0; i < 12; i++) {
        emit(c, RealtimeEvents.messageCreated, 1);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      await pastWindow();
      final made = _listRequestsSince(grouped, before);
      // Refreshed during the stream, not only after it ...
      expect(made, greaterThanOrEqualTo(2));
      // ... and far fewer times than there were events.
      expect(made, lessThan(12));
    });

    test('rapid events on one conversation: one refresh', () async {
      final c = open(singleGroups(5));
      await loaded(c);
      final before = grouped.listRequests.length;

      for (var i = 0; i < 10; i++) {
        grouped.bump('WHATSAPP_2');
        emit(c, RealtimeEvents.messageCreated, 2);
      }
      await pastWindow();

      expect(_listRequestsSince(grouped, before), 1);
      expect(topKeys(c, 1), ['WHATSAPP_2']);
      expect(state(c).groups.first.conversations.first.unreadCount, 10);
      expect(
        events('REFRESH').any(
          (l) => l.contains('events=10') && l.endsWith('conversationIds=2'),
        ),
        isTrue,
      );
    });
  });

  group('nothing is lost', () {
    test('a new conversation lands at the top', () async {
      final c = open(singleGroups(4));
      await loaded(c);

      grouped.insertTop(groupJson('WHATSAPP_50', [convoJson(50, unread: 1)]));
      emit(c, RealtimeEvents.conversationCreated, 50);
      await pastWindow();

      expect(topKeys(c, 1), ['WHATSAPP_50']);
      expect(state(c).groups, hasLength(5));
      expect(state(c).total, 5);
    });

    test('assignment: one moved away leaves, one assigned in arrives',
        () async {
      final c = open(singleGroups(4));
      await loaded(c);

      // The server no longer lists 2 for this employee, and now lists 60.
      grouped
        ..removeGroup('WHATSAPP_2')
        ..insertTop(groupJson('WHATSAPP_60', [convoJson(60)]));
      emit(c, RealtimeEvents.conversationAssigned, 2);
      emit(c, RealtimeEvents.conversationAssigned, 60);
      await pastWindow();

      final keys = state(c).groups.map((g) => g.groupKey).toList();
      expect(keys, isNot(contains('WHATSAPP_2')));
      expect(keys.first, 'WHATSAPP_60');
    });

    test('events during a running refresh: exactly one follow-up, which '
        'brings the later change', () async {
      final c = open(singleGroups(5));
      await loaded(c);
      final before = grouped.listRequests.length;

      // The first refresh is slow.
      final slow = server.holdNext = Completer<void>();
      grouped.bump('WHATSAPP_4');
      emit(c, RealtimeEvents.messageCreated, 4);
      await pastWindow();
      expect(_listRequestsSince(grouped, before), 1);

      // More changes while it is out, in separate windows.
      for (final id in [5, 3, 5]) {
        grouped.bump('WHATSAPP_$id');
        emit(c, RealtimeEvents.messageCreated, id);
        await pastWindow();
      }
      // Still only the first: the rest wait for it.
      expect(_listRequestsSince(grouped, before), 1);
      expect(has('REFRESH_QUEUED', ['alreadyRunning=true']), isTrue);

      slow.complete();
      await pastWindow();
      expect(_listRequestsSince(grouped, before), 2);
      // The follow-up's answer, not the slow one's, is what stays.
      expect(topKeys(c), ['WHATSAPP_5', 'WHATSAPP_3', 'WHATSAPP_4']);
      expect(
        has('REFRESH', ['reason=realtime', 'events=3', 'conversationIds=5,3']),
        isTrue,
      );
    });

    test('events during pull to refresh are refetched when it ends', () async {
      final c = open(singleGroups(4));
      await loaded(c);

      // Pull to refresh; its answer is taken before the new conversation.
      final slow = server.holdNext = Completer<void>();
      final reload = inbox(c).refresh();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      grouped.insertTop(groupJson('WHATSAPP_70', [convoJson(70)]));
      emit(c, RealtimeEvents.conversationCreated, 70);
      await pastWindow();
      expect(has('REFRESH_SKIPPED', ['reason=reloading']), isTrue);

      slow.complete();
      await reload;
      await pastWindow();

      // Was lost before: skipped during the reload, never asked again.
      expect(topKeys(c, 1), ['WHATSAPP_70']);
      expect(has('REFRESH', ['trigger=after_reload']), isTrue);
    });

    test('an older response landing after a newer one is dropped', () async {
      final c = open(singleGroups(4));
      await loaded(c);

      // A realtime refresh answers slowly, with the list as it was ...
      final slow = server.holdNext = Completer<void>();
      emit(c, RealtimeEvents.messageCreated, 1);
      await pastWindow();
      final headSeq = RegExp(r'seq=(\d+)')
          .firstMatch(events('FETCH_START').last)!
          .group(1);

      // ... while pull to refresh brings the newer list first.
      grouped.insertTop(groupJson('WHATSAPP_80', [convoJson(80)]));
      await inbox(c).refresh();
      expect(topKeys(c, 1), ['WHATSAPP_80']);

      slow.complete();
      await pastWindow();
      expect(topKeys(c, 1), ['WHATSAPP_80']);
      expect(
        has('STALE_RESPONSE_DROPPED', ['seq=$headSeq', 'what=head_refresh']),
        isTrue,
      );
    });
  });

  group('the list stays as the agent left it', () {
    test('filters and loaded depth survive a realtime refresh', () async {
      final c = open(singleGroups(40), pageSize: 10);
      c
          .read(inboxFiltersProvider.notifier)
          .selectQuickFilter(InboxQuickFilter.unread);
      await loaded(c);
      await inbox(c).loadMore();
      await inbox(c).loadMore();
      expect(state(c).page, 3);
      final loadedGroups = state(c).groups.length;
      final firstQuery = grouped.listRequests.first.queryParameters;

      grouped.bump('WHATSAPP_25');
      emit(c, RealtimeEvents.messageCreated, 25);
      await pastWindow();

      final head = grouped.listRequests.last.queryParameters;
      // The same question as the list on screen, page 1 only.
      expect(head, firstQuery);
      expect(state(c).page, 3);
      expect(state(c).groups.length, greaterThanOrEqualTo(loadedGroups));
      expect(c.read(inboxFiltersProvider).unread, isTrue);
      expect(head['unread'], 'true');
    });
  });

  group('what is not delayed', () {
    test('a direct refreshQuietly (after the agent\'s own action) fetches '
        'at once', () async {
      final c = open(singleGroups(3));
      await loaded(c);
      final before = grouped.listRequests.length;

      await inbox(c).refreshQuietly();
      expect(_listRequestsSince(grouped, before), 1);
      expect(has('REFRESH', ['reason=realtime', 'trigger=direct']), isTrue);
    });

    test('the counts: still re-read for the event, and once per burst',
        () async {
      final c = open(singleGroups(3));
      // The tab bar watches the counts.
      c.listen(conversationCountsProvider, (_, _) {}, fireImmediately: true);
      await loaded(c);
      await Future<void>.delayed(
        ConversationCountsController.settleDelay * 2,
      );
      int counts() => server.others
          .where((u) => u.path.endsWith('/conversations/counts/'))
          .length;
      final before = counts();

      emit(c, RealtimeEvents.messageCreated, 1);
      emit(c, RealtimeEvents.conversationUpdated, 1);
      await Future<void>.delayed(
        ConversationCountsController.settleDelay * 2,
      );
      // The list's later refresh joins the counts' own window rather than
      // asking again.
      expect(counts() - before, 1);
    });
  });

  test('disposed while a window is open: no refresh, no error', () async {
    final c = open(singleGroups(3));
    await loaded(c);
    final before = grouped.listRequests.length;

    emit(c, RealtimeEvents.messageCreated, 1);
    await dispatched();
    c.dispose();
    await pastWindow();

    expect(_listRequestsSince(grouped, before), 0);
  });

  test('the log names events and ids, never message text or customers',
      () async {
    final c = open([
      groupJson('WHATSAPP_9', [
        convoJson(9, name: 'Mona Hassan', preview: 'my card is 4111'),
      ]),
    ]);
    await loaded(c);
    grouped.bump('WHATSAPP_9', preview: 'call me on +201069171483');
    emit(c, RealtimeEvents.messageCreated, 9);
    await pastWindow();

    final all = logs.where((l) => l.startsWith('[INBOX_PAGINATION]')).join();
    expect(all, contains('event=message.created'));
    for (final secret in ['Mona', 'Hassan', '4111', '1069171483', 'call me']) {
      expect(all, isNot(contains(secret)), reason: '"$secret" leaked');
    }
  });
}
