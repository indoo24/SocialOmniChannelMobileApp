/// The inbox's date range: All time, the web's presets, or two dates.
///
/// What it sends is the web's contract, on the list and its counts alike:
/// `preset=<name>`, or `from` and `to` (`YYYY-MM-DD`), or nothing for All
/// time. The server does the filtering, so these pin what is asked for — by
/// the first page, the next ones, realtime refreshes, pull to refresh — what
/// else is kept while it changes, and that an answer for a range no longer
/// chosen is never shown.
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
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/conversations/conversation_repository.dart';
import 'package:scenario_mobile/features/conversations/inbox_controller.dart';
import 'package:scenario_mobile/features/conversations/inbox_date_range.dart';
import 'package:scenario_mobile/features/conversations/inbox_screen.dart';
import 'package:scenario_mobile/features/directory/directory_providers.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';

import 'support/grouped_server.dart' show convoJson, groupJson, testChannel5;

typedef _Query = Map<String, dynamic>;

/// The range a request asked for: a preset's name, `from:to`, or `all`.
String _rangeOf(_Query q) =>
    (q['preset'] ?? (q['from'] == null ? 'all' : '${q['from']}:${q['to']}'))
        as String;

/// Answers each range with its own conversations: [firstOf] is the first id
/// of a range's rows (All time: 1), [sizes] how many it has.
class _Server implements HttpClientAdapter {
  final sizes = <String, int>{};
  final _firstIds = <String, int>{'all': 1};
  int _nextFirst = 1000;

  /// Holds the answers for a range until completed.
  final gates = <String, Completer<void>>{};
  final countGates = <String, Completer<void>>{};
  int? failure;

  final lists = <_Query>[];
  final counts = <_Query>[];

  int firstOf(String range) =>
      _firstIds.putIfAbsent(range, () => _nextFirst += 1000);

  /// What every count of [range] says.
  int countOf(String range) => firstOf(range) + 500;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final q = options.queryParameters;
    final range = _rangeOf(q);
    if (options.path == '/conversations/grouped/') {
      lists.add(q);
      if (gates[range] case final gate?) await gate.future;
      if (failure case final status?) {
        return _json({
          'error': {'code': 'server_error', 'message': 'Boom.'},
        }, status);
      }
      final page = q['page'] as int;
      final total = sizes[range] ?? 2;
      final ids = [for (var i = 0; i < total; i++) firstOf(range) + i];
      final pages = total == 0 ? 1 : (total / 30).ceil();
      return _json({
        'count': total,
        'page': page,
        'page_size': 30,
        'total_pages': pages,
        'next': page < pages
            ? '/conversations/grouped/?page=${page + 1}'
            : null,
        'previous': null,
        'results': [
          for (final id in ids.skip((page - 1) * 30).take(30))
            groupJson('G_$id', [
              {...convoJson(id), 'needs_reply': true},
            ]),
        ],
      });
    }
    if (options.path == '/conversations/counts/') {
      counts.add(q);
      if (countGates[range] case final gate?) await gate.future;
      final n = countOf(range);
      return _json({'all': n, 'needs_reply': n, 'unread': n, 'review_mine': n});
    }
    if (options.path.contains('/conversations/')) return _json({'results': []});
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
  permissions: {Perm.conversationView, Perm.conversationReview},
  visibilityScope: 'ALL',
);

Future<ProviderContainer> _pumpInbox(
  WidgetTester tester,
  _Server server, {
  Locale locale = const Locale('en'),
  Size size = const Size(390, 844),
  double textScale = 1,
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const InboxScreen(),
      ),
    ),
  );
  await _settle(tester);
  return ProviderScope.containerOf(tester.element(find.byType(InboxScreen)));
}

/// Lets requests land and menus open or close while a skeleton shimmers.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 14; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

final _menu = find.byKey(const Key('inbox_date_menu'));
final _sort = find.byKey(const Key('needs_reply_order_menu'));
final _sheet = find.byKey(const Key('inbox_date_sheet'));
final _apply = find.byKey(const Key('inbox_date_apply'));
Finder _option(String name) => find.byKey(Key('inbox_date_$name'));

String _label(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('inbox_date_current'))).data!;

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(_menu);
  await _settle(tester);
}

Future<void> _choose(WidgetTester tester, String name) async {
  await _openMenu(tester);
  await tester.ensureVisible(_option(name));
  await tester.tap(_option(name));
  await _settle(tester);
}

/// Picks [day] of the month the picker opens on.
Future<void> _pickDay(WidgetTester tester, String field, int day) async {
  await tester.tap(find.byKey(Key('inbox_date_$field')));
  await _settle(tester);
  await tester.tap(
    find.descendant(
      of: find.byType(CalendarDatePicker),
      matching: find.text('$day'),
    ),
  );
  await _settle(tester);
  await tester.tap(find.text('OK'));
  await _settle(tester);
}

bool _canApply(WidgetTester tester) =>
    tester.widget<FilledButton>(_apply).onPressed != null;

String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

List<int> _ids(ProviderContainer c) => [
  for (final convo
      in c.read(inboxControllerProvider).requireValue.conversations)
    convo.id,
];

const _presets = {
  'last_1_hour': ('Last hour', 'آخر ساعة'),
  'last_24_hours': ('Last 24 hours', 'آخر 24 ساعة'),
  'today': ('Today', 'اليوم'),
  'yesterday': ('Yesterday', 'أمس'),
  'last_3_days': ('Last 3 days', 'آخر 3 أيام'),
  'last_7_days': ('Last 7 days', 'آخر 7 أيام'),
  'last_30_days': ('Last 30 days', 'آخر 30 يوم'),
  'this_month': ('This month', 'هذا الشهر'),
};

void main() {
  group('All time', () {
    testWidgets('is the default: named on the control, ticked in the menu, '
        'nothing sent', (tester) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      expect(_label(tester), 'All time');
      expect(c.read(inboxFiltersProvider).dateRange, isNull);
      expect(server.lists, isNotEmpty);
      expect(server.counts, isNotEmpty);
      for (final q in [...server.lists, ...server.counts]) {
        expect(q.keys.toSet().intersection({'preset', 'from', 'to'}), isEmpty);
      }

      await _openMenu(tester);
      expect(
        find.descendant(
          of: _option('all_time'),
          matching: find.byIcon(Icons.check_rounded),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });

    testWidgets('chosen again: the range is dropped, from list and counts', (
      tester,
    ) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      await _choose(tester, 'today');
      expect(_ids(c), [server.firstOf('today'), server.firstOf('today') + 1]);

      await _choose(tester, 'all_time');
      expect(_label(tester), 'All time');
      expect(_rangeOf(server.lists.last), 'all');
      expect(_rangeOf(server.counts.last), 'all');
      expect(_ids(c), [1, 2]);
    });
  });

  group('presets', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('the web\'s ten options, in its order — $locale', (
        tester,
      ) async {
        await _pumpInbox(tester, _Server(), locale: locale);
        await _openMenu(tester);
        final ar = locale.languageCode == 'ar';
        final expected = [
          ('all_time', ar ? 'كل الفترات' : 'All time'),
          for (final e in _presets.entries)
            (e.key, ar ? e.value.$2 : e.value.$1),
          ('custom', ar ? 'فترة مخصصة' : 'Custom range'),
        ];
        var y = -1.0;
        for (final (name, label) in expected) {
          expect(
            find.descendant(of: _option(name), matching: find.text(label)),
            findsOneWidget,
          );
          final top = tester.getTopLeft(_option(name)).dy;
          expect(top, greaterThan(y), reason: name);
          y = top;
        }
        expect(_option('last_month'), findsNothing);
      });
    }

    for (final MapEntry(key: name, value: (label, _)) in _presets.entries) {
      testWidgets('$label: sent by name to the list and the counts', (
        tester,
      ) async {
        final server = _Server();
        final c = await _pumpInbox(tester, server);
        await _choose(tester, name);

        final list = server.lists.last;
        expect(list['preset'], name);
        expect(list['page'], 1);
        expect(list.containsKey('from') || list.containsKey('to'), isFalse);
        expect(server.counts.last['preset'], name);
        expect(_label(tester), label);
        expect(_ids(c), [server.firstOf(name), server.firstOf(name) + 1]);
        expect(
          c.read(conversationCountsProvider).value?['needs_reply'],
          server.countOf(name),
        );
      });
    }

    testWidgets('the one already chosen asks for nothing again', (
      tester,
    ) async {
      final server = _Server();
      await _pumpInbox(tester, server);
      await _choose(tester, 'today');
      final lists = server.lists.length;
      final counts = server.counts.length;
      await _choose(tester, 'today');
      await _choose(tester, 'today');
      expect(server.lists, hasLength(lists));
      expect(server.counts, hasLength(counts));
    });
  });

  group('custom range', () {
    final now = DateTime.now();
    DateTime day(int d) => DateTime(now.year, now.month, d);

    testWidgets('two dates, sent as the days picked, named on the control', (
      tester,
    ) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      await _choose(tester, 'custom');
      expect(_sheet, findsOneWidget);
      // Opening it asks for nothing.
      expect(_rangeOf(server.lists.last), 'all');

      await _pickDay(tester, 'from', 10);
      await _pickDay(tester, 'to', 15);
      await tester.tap(_apply);
      await _settle(tester);

      expect(_sheet, findsNothing);
      for (final q in [server.lists.last, server.counts.last]) {
        expect(q['from'], _iso(day(10)));
        expect(q['to'], _iso(day(15)));
        expect(q.containsKey('preset'), isFalse);
      }
      expect(server.lists.last['page'], 1);
      final label = _label(tester);
      expect(label, startsWith('10 '));
      expect(label, contains(' – 15 '));

      // Opened again it starts from them; a preset replaces it.
      await _choose(tester, 'custom');
      expect(_canApply(tester), isTrue);
      await tester.tap(find.byKey(const Key('inbox_date_cancel')));
      await _settle(tester);
      await _choose(tester, 'today');
      expect(server.lists.last['preset'], 'today');
      expect(server.lists.last.containsKey('from'), isFalse);
      expect(c.read(inboxFiltersProvider).dateRange!.isCustom, isFalse);
    });

    testWidgets('incomplete or inverted: cannot be applied', (tester) async {
      final server = _Server();
      await _pumpInbox(tester, server);
      final lists = server.lists.length;
      await _choose(tester, 'custom');
      expect(_canApply(tester), isFalse);

      await _pickDay(tester, 'from', 15);
      expect(_canApply(tester), isFalse);
      expect(find.byKey(const Key('inbox_date_error')), findsNothing);

      await _pickDay(tester, 'to', 10);
      expect(_canApply(tester), isFalse);
      expect(
        find.text('The start date must not be after the end date.'),
        findsOneWidget,
      );
      await tester.tap(_apply, warnIfMissed: false);
      await _settle(tester);
      expect(_sheet, findsOneWidget);
      expect(server.lists, hasLength(lists));

      // Put right, it can.
      await _pickDay(tester, 'from', 10);
      expect(_canApply(tester), isTrue);
      expect(find.byKey(const Key('inbox_date_error')), findsNothing);
      await tester.tap(_apply);
      await _settle(tester);
      // One day is a range.
      expect(_rangeOf(server.lists.last), '${_iso(day(10))}:${_iso(day(10))}');
      expect(_label(tester), isNot(contains('–')));
    });

    test('the server\'s limits: in order, and at most 366 days', () {
      final from = DateTime(2026, 3, 1);
      expect(
        inboxDateRangeProblem(null, from),
        InboxDateRangeProblem.incomplete,
      );
      expect(
        inboxDateRangeProblem(from, null),
        InboxDateRangeProblem.incomplete,
      );
      expect(inboxDateRangeProblem(from, from), isNull);
      expect(
        inboxDateRangeProblem(from, DateTime(2026, 2, 28)),
        InboxDateRangeProblem.inverted,
      );
      expect(inboxDateRangeProblem(from, DateTime(2027, 3, 2)), isNull);
      expect(
        inboxDateRangeProblem(from, DateTime(2027, 3, 3)),
        InboxDateRangeProblem.tooLong,
      );
    });

    for (final (how, dismiss) in [
      (
        'Cancel',
        (WidgetTester t) => t.tap(find.byKey(const Key('inbox_date_cancel'))),
      ),
      ('a tap outside', (WidgetTester t) => t.tapAt(const Offset(195, 60))),
    ]) {
      testWidgets('$how leaves the range in force as it was', (tester) async {
        final server = _Server();
        final c = await _pumpInbox(tester, server);
        await _choose(tester, 'last_7_days');
        final lists = server.lists.length;
        final before = c.read(inboxFiltersProvider);

        await _choose(tester, 'custom');
        await _pickDay(tester, 'from', 10);
        await _pickDay(tester, 'to', 15);
        await dismiss(tester);
        await _settle(tester);

        expect(_sheet, findsNothing);
        expect(c.read(inboxFiltersProvider), before);
        expect(_label(tester), 'Last 7 days');
        expect(server.lists, hasLength(lists));
      });
    }
  });

  group('with the rest of the inbox', () {
    testWidgets('a new range starts again at page 1; load more, realtime, '
        'pull to refresh and a resync keep it', (tester) async {
      final server = _Server()..sizes.addAll({'all': 40, 'last_7_days': 70});
      final c = await _pumpInbox(tester, server);
      final inbox = c.read(inboxControllerProvider.notifier);
      InboxState state() => c.read(inboxControllerProvider).requireValue;
      unawaited(inbox.loadMore());
      await _settle(tester);
      expect(state().page, 2);
      expect(state().groups, hasLength(40));

      await _choose(tester, 'last_7_days');
      expect(server.lists.last['page'], 1);
      expect(state().page, 1);
      expect(state().total, 70);
      final first = server.firstOf('last_7_days');
      expect(_ids(c), [for (var i = 0; i < 30; i++) first + i]);

      var asked = server.lists.length;
      void expectAsked(List<int> pages) {
        final since = server.lists.skip(asked).toList();
        expect([for (final q in since) q['page']], pages);
        expect({for (final q in since) q['preset']}, {'last_7_days'});
        asked = server.lists.length;
      }

      unawaited(inbox.loadMore());
      await _settle(tester);
      expectAsked([2]);
      expect(_ids(c), hasLength(60));

      inbox.refreshForEvent('message.created', conversationId: first);
      await tester.pump(InboxController.realtimeSettle);
      await _settle(tester);
      expectAsked([1]);
      expect(_ids(c), hasLength(60));

      unawaited(inbox.resync());
      await _settle(tester);
      expectAsked([1, 2]);

      unawaited(inbox.refresh());
      await _settle(tester);
      expectAsked([1]);
      expect(server.counts.last['preset'], 'last_7_days');
      expect(_label(tester), 'Last 7 days');
    });

    testWidgets('the order is kept by a new range, and the range by a new '
        'order', (tester) async {
      final server = _Server();
      await _pumpInbox(tester, server);
      await tester.tap(_sort);
      await _settle(tester);
      await tester.tap(find.byKey(const Key('needs_reply_order_newest')));
      await _settle(tester);

      await _choose(tester, 'today');
      expect(server.lists.last['ordering'], '-last_customer_message_at');

      await tester.tap(_sort);
      await _settle(tester);
      await tester.tap(
        find.byKey(const Key('needs_reply_order_longestWaiting')),
      );
      await _settle(tester);
      expect(server.lists.last['ordering'], 'last_customer_message_at');
      expect(server.lists.last['preset'], 'today');
    });

    testWidgets('every other filter stays in force', (tester) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      const filters = ConversationFilters(
        status: 'OPEN',
        priority: 'HIGH',
        provider: 'WHATSAPP',
        assignedEmployee: InboxEmployeeFilter(id: 9, name: 'Omar'),
        unread: true,
        search: 'order',
        selectedAccounts: {'WHATSAPP': 5},
        channelConnections: [5],
      );
      c.read(inboxFiltersProvider.notifier).update(filters);
      await _settle(tester);
      final before = {...server.lists.last};

      await _choose(tester, 'last_3_days');
      expect(server.lists.last, {...before, 'preset': 'last_3_days'});
      expect(
        c.read(inboxFiltersProvider),
        filters.copyWith(
          dateRange: const InboxDateRange(preset: InboxDatePreset.last3Days),
        ),
      );
    });

    testWidgets('offered in every tab and kept from one to the next; the '
        'order only in Needs reply', (tester) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      await _choose(tester, 'yesterday');
      for (final tab in InboxQuickFilter.values) {
        c.read(inboxFiltersProvider.notifier).selectQuickFilter(tab);
        await _settle(tester);
        expect(_label(tester), 'Yesterday', reason: tab.name);
        expect(server.lists.last['preset'], 'yesterday', reason: tab.name);
        expect(
          _sort,
          tab == InboxQuickFilter.needsReply ? findsOneWidget : findsNothing,
          reason: tab.name,
        );
      }
    });

    testWidgets('the tabs count the range — Need review too — and the '
        'drawer\'s badge all of it', (tester) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      await _choose(tester, 'today');
      final dated = '${server.countOf('today')}';
      for (final badge in ['needs_reply_count_badge', 'review_count_badge']) {
        expect(
          find.descendant(
            of: find.byKey(Key(badge), skipOffstage: false),
            matching: find.text(dated, skipOffstage: false),
            skipOffstage: false,
          ),
          findsOneWidget,
          reason: badge,
        );
      }

      final sub = c.listen(allTimeCountsProvider, (_, _) {});
      await _settle(tester);
      expect(_rangeOf(server.counts.last), 'all');
      expect(sub.read().value?['unread'], server.countOf('all'));
      // And stays so as the range moves, and when both are read again.
      await _choose(tester, 'yesterday');
      c.refreshInboxCounts(now: true);
      await _settle(tester);
      expect(sub.read().value?['unread'], server.countOf('all'));
      expect(
        c.read(conversationCountsProvider).value?['unread'],
        server.countOf('yesterday'),
      );
    });

    test('part of the filters\' identity', () {
      const none = ConversationFilters();
      final today = none.copyWith(
        dateRange: const InboxDateRange(preset: InboxDatePreset.today),
      );
      expect(today, isNot(none));
      expect(today.isEmpty, isFalse);
      expect(today.copyWith(search: 'x').dateRange, today.dateRange);
      expect(today.copyWith(clearDateRange: true), none);
      expect(today.copyWith(clearDateRange: true).hashCode, none.hashCode);
    });
  });

  group('answers that come late, empty or not at all', () {
    testWidgets('an older range\'s answer never replaces the newer one\'s', (
      tester,
    ) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      final slow = server.gates['today'] = Completer<void>();
      final slowCounts = server.countGates['today'] = Completer<void>();
      await _choose(tester, 'today');
      // Waiting: the controls stay, nothing covers the screen.
      expect(_label(tester), 'Today');
      expect(c.read(inboxControllerProvider).isLoading, isTrue);

      await _choose(tester, 'yesterday');
      final wanted = [
        server.firstOf('yesterday'),
        server.firstOf('yesterday') + 1,
      ];
      expect(_ids(c), wanted);

      slow.complete();
      slowCounts.complete();
      await _settle(tester);
      expect(_ids(c), wanted);
      expect(_label(tester), 'Yesterday');
      expect(
        c.read(conversationCountsProvider).value?['needs_reply'],
        server.countOf('yesterday'),
      );
    });

    testWidgets('nor does a refresh or a next page of the older range', (
      tester,
    ) async {
      final server = _Server()..sizes['all'] = 40;
      final c = await _pumpInbox(tester, server);
      final inbox = c.read(inboxControllerProvider.notifier);
      final slow = server.gates['all'] = Completer<void>();
      unawaited(inbox.refreshQuietly());
      unawaited(inbox.loadMore());
      await tester.pump();

      await _choose(tester, 'today');
      final wanted = [server.firstOf('today'), server.firstOf('today') + 1];
      expect(_ids(c), wanted);
      slow.complete();
      await _settle(tester);
      expect(_ids(c), wanted);
    });

    testWidgets('nothing in the range: says the filters match nothing, and '
        'clearing them leaves All time', (tester) async {
      final server = _Server()..sizes['last_1_hour'] = 0;
      final c = await _pumpInbox(tester, server);
      await _choose(tester, 'last_1_hour');
      final empty = find.byKey(const ValueKey('inboxNoFilterMatches'));
      expect(empty, findsOneWidget);
      // Not "nobody is waiting": only nobody in that hour.
      expect(find.byKey(const ValueKey('inboxNobodyWaiting')), findsNothing);

      await tester.tap(
        find.descendant(of: empty, matching: find.byType(OutlinedButton)),
      );
      await _settle(tester);
      expect(_label(tester), 'All time');
      expect(_ids(c), [1, 2]);
    });

    testWidgets('a failed load is tried again for the same range', (
      tester,
    ) async {
      final server = _Server();
      final c = await _pumpInbox(tester, server);
      final asked = server.lists.length;
      server.failure = 500;
      await _choose(tester, 'today');
      expect(c.read(inboxControllerProvider).hasError, isTrue);
      expect(_label(tester), 'Today');

      // The inbox's own retry, as for any load that fails.
      server.failure = null;
      await tester.pump(const Duration(seconds: 7));
      await _settle(tester);
      expect(
        {for (final q in server.lists.skip(asked)) _rangeOf(q)},
        {'today'},
      );
      expect(_ids(c), [server.firstOf('today'), server.firstOf('today') + 1]);
    });
  });

  group('layout', () {
    for (final (locale, width, scale) in const [
      (Locale('en'), 320.0, 1.0),
      (Locale('en'), 390.0, 1.0),
      (Locale('en'), 390.0, 1.6),
      (Locale('en'), 800.0, 1.0),
      (Locale('ar'), 320.0, 1.0),
      (Locale('ar'), 390.0, 1.0),
      (Locale('ar'), 390.0, 1.6),
    ]) {
      testWidgets('order and dates side by side, inside the page — '
          '$locale, $width wide, text ×$scale', (tester) async {
        final c = await _pumpInbox(
          tester,
          _Server(),
          locale: locale,
          size: Size(width, 900),
          textScale: scale,
        );
        // The longest label it can hold.
        c
            .read(inboxFiltersProvider.notifier)
            .setDateRange(
              InboxDateRange(
                preset: null,
                customFrom: DateTime(2025, 9, 28),
                customTo: DateTime(2026, 9, 28),
              ),
            );
        await _settle(tester);
        expect(tester.takeException(), isNull);

        final order = tester.getRect(_sort);
        final dates = tester.getRect(_menu);
        expect(dates.center.dy, closeTo(order.center.dy, 1));
        final rtl = locale.languageCode == 'ar';
        expect(
          Directionality.of(tester.element(_menu)),
          rtl ? TextDirection.rtl : TextDirection.ltr,
        );
        final (first, second) = rtl ? (dates, order) : (order, dates);
        expect(first.left, greaterThanOrEqualTo(16));
        expect(first.right, lessThan(second.left));
        expect(second.right, lessThanOrEqualTo(width - 16));
        // The leading edge of the page, in either direction.
        expect(rtl ? width - order.right : order.left, closeTo(16, 1));

        for (final icon in [
          Icons.swap_vert_rounded,
          Icons.calendar_month_outlined,
        ]) {
          expect(find.byIcon(icon), findsOneWidget);
        }

        await _choose(tester, 'custom');
        expect(_sheet, findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
