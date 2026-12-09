/// Dashboard → Team workload → tap Received or Replied: the web's hover
/// breakdown of that figure, in a draggable bottom sheet, read from the same
/// `team.workload` row of `GET /api/dashboard/` — no request of its own.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:scenario_mobile/app/router.dart';
import 'package:scenario_mobile/core/api/api_client.dart';
import 'package:scenario_mobile/core/models/directory.dart';
import 'package:scenario_mobile/core/models/employee.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/features/directory/directory_providers.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/dashboard/dashboard_cache.dart';
import 'package:scenario_mobile/features/dashboard/dashboard_date_filter_sheet.dart';
import 'package:scenario_mobile/features/dashboard/dashboard_date_filter_state.dart';
import 'package:scenario_mobile/features/dashboard/dashboard_screen.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';

// ---------------------------------------------------------------------------
// Fake backend
// ---------------------------------------------------------------------------

/// One row's figures, as the backend sends them. Every value distinct per
/// period and employee, so a figure from the wrong row or period is caught.
typedef _Figures = ({
  int received,
  int replied,
  int sales,
  int still,
  int elsewhere,
  int unassigned,
  int needs,
  int replyElsewhere,
  int replyUnassigned,
  int expired,
  int handled,
  int acknowledged,
  int handledReplied,
  int closed,
  int liveNow,
});

const _rows = <String, Map<int, _Figures>>{
  'today': {
    // The web screenshot's row: nothing reassigned, nothing handled.
    31: (
      received: 162,
      replied: 13,
      sales: 0,
      still: 162,
      elsewhere: 0,
      unassigned: 0,
      needs: 147,
      replyElsewhere: 0,
      replyUnassigned: 0,
      expired: 2,
      handled: 0,
      acknowledged: 0,
      handledReplied: 0,
      closed: 0,
      liveNow: 147,
    ),
    // Everything above zero except one handled cause.
    32: (
      received: 50,
      replied: 20,
      sales: 1,
      still: 30,
      elsewhere: 15,
      unassigned: 5,
      needs: 10,
      replyElsewhere: 8,
      replyUnassigned: 3,
      expired: 1,
      handled: 8,
      acknowledged: 5,
      handledReplied: 0,
      closed: 3,
      liveNow: 12,
    ),
  },
  'last_3_days': {
    31: (
      received: 400,
      replied: 100,
      sales: 9,
      still: 300,
      elsewhere: 90,
      unassigned: 10,
      needs: 200,
      replyElsewhere: 50,
      replyUnassigned: 20,
      expired: 20,
      handled: 10,
      acknowledged: 4,
      handledReplied: 3,
      closed: 3,
      liveNow: 210,
    ),
    32: (
      received: 70,
      replied: 70,
      sales: 6,
      still: 70,
      elsewhere: 0,
      unassigned: 0,
      needs: 0,
      replyElsewhere: 0,
      replyUnassigned: 0,
      expired: 0,
      handled: 0,
      acknowledged: 0,
      handledReplied: 0,
      closed: 0,
      liveNow: 0,
    ),
  },
};

const _zero = (
  received: 4,
  replied: 1,
  sales: 0,
  still: 4,
  elsewhere: 0,
  unassigned: 0,
  needs: 3,
  replyElsewhere: 0,
  replyUnassigned: 0,
  expired: 0,
  handled: 0,
  acknowledged: 0,
  handledReplied: 0,
  closed: 0,
  liveNow: 3,
);

const _names = {31: 'Ahmed Osman', 32: 'Norhan Noor'};

Map<String, dynamic> _row(int id, String preset) {
  final f = _rows[preset]?[id] ?? _zero;
  return {
    'id': id,
    'full_name': _names[id] ?? 'Agent $id',
    'initials': 'XX',
    'avatar_url': '',
    'availability': 'ONLINE',
    'open_conversations': 900 + id,
    'unread_conversations': 800 + id,
    'received': f.received,
    'replied': f.replied,
    'sale_completed': f.sales,
    'still_assigned': f.still,
    'reassigned_elsewhere': f.elsewhere,
    'currently_unassigned': f.unassigned,
    'unreplied_still_needs_reply': f.needs,
    'unreplied_reassigned_elsewhere': f.replyElsewhere,
    'unreplied_currently_unassigned': f.replyUnassigned,
    'unreplied_expired': f.expired,
    'unreplied_handled': f.handled,
    'unreplied_handled_acknowledged': f.acknowledged,
    'unreplied_handled_replied': f.handledReplied,
    'unreplied_handled_closed': f.closed,
    'cohort_needs_reply_now': f.liveNow,
  };
}

const _breakdownKeys = [
  'still_assigned',
  'reassigned_elsewhere',
  'currently_unassigned',
  'unreplied_still_needs_reply',
  'unreplied_reassigned_elsewhere',
  'unreplied_currently_unassigned',
  'unreplied_expired',
  'unreplied_handled',
  'unreplied_handled_acknowledged',
  'unreplied_handled_replied',
  'unreplied_handled_closed',
  'cohort_needs_reply_now',
];

class _Backend implements HttpClientAdapter {
  final received = <RequestOptions>[];

  /// Extra employees after the two named ones.
  int extra = 0;

  /// An older server: rows without the breakdown fields.
  bool legacyRows = false;

  /// Added to every `still_assigned`: a later answer for the same period.
  int bump = 0;

  /// Employees left out of later answers; or nobody at all.
  final dropped = <int>{};
  bool emptyTeam = false;

  final holdPreset = <String, Completer<void>>{};

  Iterable<RequestOptions> get dashboards =>
      received.where((r) => r.path == '/dashboard/');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? _,
    Future<void>? _,
  ) async {
    received.add(options);
    if (options.path == '/dashboard/') {
      final preset = options.queryParameters['preset'] as String? ?? 'today';
      final hold = holdPreset[preset];
      if (hold != null) await hold.future;
      final rows = [
        for (final id in [31, 32])
          if (!dropped.contains(id)) _row(id, preset),
        for (var i = 0; i < extra; i++) _row(100 + i, preset),
      ];
      for (final r in rows) {
        r['still_assigned'] = (r['still_assigned'] as int) + bump;
      }
      if (legacyRows) {
        for (final r in rows) {
          _breakdownKeys.forEach(r.remove);
        }
      }
      return _json({
        'period': {
          'preset': preset,
          'start_at': '',
          'end_at': '',
          'timezone': 'Africa/Cairo',
          'from': '',
          'to': '',
        },
        'conversations': {
          'open': 0,
          'new': 0,
          'unassigned': 0,
          'waiting': 0,
          'resolved_today': 0,
          'unread': 0,
          'mine_open': 0,
        },
        'intelligence': {
          'qualified_leads': 0,
          'hot_leads': 0,
          'purchase_claims': 0,
          'agent_confirmed_purchases': 0,
          'confirmed_today': 0,
          'pending_review': 0,
          'average_lead_score': 0.0,
        },
        'team': {'online_agents': 3, 'workload': emptyTeam ? <Object>[] : rows},
        'recent_conversations': <Object>[],
      });
    }
    return _json({'results': []});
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

final _me = Employee(
  id: 1,
  email: 'admin@acme.test',
  fullName: 'Admin User',
  initials: 'AU',
  role: 'ADMIN',
  roleDisplay: 'Admin',
  availability: 'ONLINE',
  permissions: const {Perm.conversationView, Perm.analyticsView},
  visibilityScope: 'ALL',
);

Future<void> _pump(
  WidgetTester tester,
  _Backend backend, {
  Locale locale = const Locale('en'),
  Size size = const Size(400, 1600),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final client = ApiClient.create(cookieJar: CookieJar());
  client.raw.httpClientAdapter = backend;
  final router = GoRouter(
    initialLocation: Routes.dashboard,
    routes: [
      GoRoute(
        path: Routes.dashboard,
        builder: (_, _) => const DashboardScreen(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(client),
        currentEmployeeProvider.overrideWithValue(_me),
        cookieJarProvider.overrideWithValue(CookieJar()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: locale,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  // The Dashboard's list is lazy: on a short phone the section is built
  // only once scrolled to.
  await tester.scrollUntilVisible(
    find.byKey(const ValueKey('teamRow_31')),
    200,
    scrollable: find
        .descendant(
          of: find.byType(DashboardScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

final _section = find.byKey(const ValueKey('dashboardTeam'));
final _sheet = find.byKey(const ValueKey('teamBreakdownSheet'));

Finder _inRow(int id, String key) => find.descendant(
  of: find.byKey(ValueKey('teamRow_$id')),
  matching: find.byKey(ValueKey(key)),
);

Future<void> _open(WidgetTester tester, int id, String metric) async {
  await tester.tap(_inRow(id, '${metric}Button'));
  await tester.pumpAndSettle();
}

String _text(WidgetTester tester, String key) => tester
    .widget<Text>(
      find.descendant(of: _sheet, matching: find.byKey(ValueKey(key))),
    )
    .data!;

String _value(WidgetTester tester, String id) =>
    _text(tester, 'breakdownValue_$id');

String _labelOf(WidgetTester tester, String id) => tester
    .widget<Text>(
      find
          .descendant(
            of: find.byKey(ValueKey('breakdown_$id')),
            matching: find.byType(Text),
          )
          .first,
    )
    .data!;

/// The sheet's lines, top to bottom: `breakdown_<id>` keys in screen order.
List<String> _lines(WidgetTester tester) {
  final found = <(double, String)>[];
  for (final element
      in find
          .descendant(
            of: _sheet,
            matching: find.byWidgetPredicate((w) {
              final key = w.key;
              return key is ValueKey<String> &&
                  key.value.startsWith('breakdown_');
            }),
          )
          .evaluate()) {
    final key = (element.widget.key! as ValueKey<String>).value;
    final box = element.renderObject! as RenderBox;
    found.add((box.localToGlobal(Offset.zero).dy, key.substring(10)));
  }
  found.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final (_, id) in found) id];
}

ScrollPosition _rowsPosition(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(
        of: find.byKey(const ValueKey('teamRows')),
        matching: find.byType(Scrollable),
      ),
    )
    .position;

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(DashboardScreen)));

/// A fresh answer for the period on screen, as a pull to refresh asks it.
Future<void> _refetch(WidgetTester tester) async {
  final container = _container(tester);
  container
      .read(dashboardCacheProvider)
      .invalidateFilter(container.read(dashboardDateFilterProvider));
  container.invalidate(dashboardProvider);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Received: the web breakdown for the tapped employee and '
      'period, from the row on screen', (tester) async {
    final backend = _Backend();
    await _pump(tester, backend);
    final requests = backend.received.length;

    await _open(tester, 32, 'teamReceived');
    expect(_sheet, findsOneWidget);
    expect(_text(tester, 'teamBreakdownTitle'), 'Received breakdown');
    expect(_text(tester, 'teamBreakdownEmployee'), 'Norhan Noor');
    expect(_text(tester, 'teamBreakdownPeriod'), 'Period: Today');

    // The web's lines, in its order, with its labels — unassigned is above
    // zero for this employee, so it is shown.
    expect(_lines(tester), ['still', 'elsewhere', 'unassigned', 'total']);
    expect(_labelOf(tester, 'still'), 'Still assigned to employee');
    expect(_labelOf(tester, 'elsewhere'), 'Reassigned to another employee');
    expect(_labelOf(tester, 'unassigned'), 'Currently unassigned');
    expect(_labelOf(tester, 'total'), 'Received in this period');
    // The row's own fields, as sent.
    expect(_value(tester, 'still'), '30');
    expect(_value(tester, 'elsewhere'), '15');
    expect(_value(tester, 'unassigned'), '5');
    expect(_value(tester, 'total'), '50');
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('teamBreakdownHint')),
        matching: find.textContaining('count of hand-overs'),
      ),
      findsOneWidget,
    );

    // Read from the response already loaded: no request of its own.
    expect(backend.received.length, requests);
  });

  testWidgets('Received: "currently unassigned" is left out at zero, as on '
      'the web', (tester) async {
    await _pump(tester, _Backend());
    await _open(tester, 31, 'teamReceived');
    expect(_text(tester, 'teamBreakdownEmployee'), 'Ahmed Osman');
    expect(_lines(tester), ['still', 'elsewhere', 'total']);
    expect(_value(tester, 'still'), '162');
    expect(_value(tester, 'elsewhere'), '0');
    expect(_value(tester, 'total'), '162');
  });

  testWidgets('Replied: the full web breakdown — lead-ins, five causes, the '
      'handled ones above zero, total and the live count', (tester) async {
    final backend = _Backend();
    await _pump(tester, backend);
    final requests = backend.received.length;

    await _open(tester, 32, 'teamReplied');
    expect(_text(tester, 'teamBreakdownTitle'), 'Received & reply breakdown');
    expect(_text(tester, 'teamBreakdownEmployee'), 'Norhan Noor');
    expect(_text(tester, 'teamBreakdownPeriod'), 'Period: Today');
    expect(_lines(tester), [
      'outOf',
      'personally',
      'ofUnreplied',
      'needsTheirReply',
      'replyElsewhere',
      'replyUnassigned',
      'expired',
      'handled',
      // handled_replied is 0: left out, as on the web.
      'handledAcknowledged',
      'handledClosed',
      'total',
      'liveNow',
    ]);
    expect(_labelOf(tester, 'outOf'), 'Out of 50 received conversations:');
    expect(_labelOf(tester, 'personally'), 'Personally replied by employee');
    expect(
      _labelOf(tester, 'ofUnreplied'),
      'Of those not personally replied to:',
    );
    expect(_labelOf(tester, 'needsTheirReply'), 'Still needs their reply');
    expect(
      _labelOf(tester, 'replyElsewhere'),
      'Reassigned to another employee',
    );
    expect(_labelOf(tester, 'replyUnassigned'), 'Currently unassigned');
    expect(_labelOf(tester, 'expired'), 'Reply window expired');
    expect(_labelOf(tester, 'handled'), 'Handled without their reply');
    expect(
      _labelOf(tester, 'handledAcknowledged'),
      'marked as needing no reply',
    );
    expect(_labelOf(tester, 'handledClosed'), 'closed, or nothing was waiting');
    expect(_labelOf(tester, 'total'), 'Received in this period');
    expect(
      _labelOf(tester, 'liveNow'),
      'Currently needing a reply now within this cohort',
    );

    expect(_value(tester, 'personally'), '20');
    expect(_value(tester, 'needsTheirReply'), '10');
    expect(_value(tester, 'replyElsewhere'), '8');
    expect(_value(tester, 'replyUnassigned'), '3');
    expect(_value(tester, 'expired'), '1');
    expect(_value(tester, 'handled'), '8');
    expect(_value(tester, 'handledAcknowledged'), '5');
    expect(_value(tester, 'handledClosed'), '3');
    expect(_value(tester, 'total'), '50');
    expect(_value(tester, 'liveNow'), '12');
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('teamBreakdownHint')),
        matching: find.textContaining('A live count'),
      ),
      findsOneWidget,
    );
    expect(backend.received.length, requests);
  });

  testWidgets('Replied: with nothing handled, no handled causes — the five '
      'causes are always there', (tester) async {
    await _pump(tester, _Backend());
    await _open(tester, 31, 'teamReplied');
    expect(_lines(tester), [
      'outOf',
      'personally',
      'ofUnreplied',
      'needsTheirReply',
      'replyElsewhere',
      'replyUnassigned',
      'expired',
      'handled',
      'total',
      'liveNow',
    ]);
    // The web screenshot's figures.
    expect(_labelOf(tester, 'outOf'), 'Out of 162 received conversations:');
    expect(_value(tester, 'personally'), '13');
    expect(_value(tester, 'needsTheirReply'), '147');
    expect(_value(tester, 'replyElsewhere'), '0');
    expect(_value(tester, 'replyUnassigned'), '0');
    expect(_value(tester, 'expired'), '2');
    expect(_value(tester, 'handled'), '0');
    expect(_value(tester, 'total'), '162');
    expect(_value(tester, 'liveNow'), '147');
  });

  testWidgets('Sold has no breakdown: not a button, a tap opens nothing', (
    tester,
  ) async {
    await _pump(tester, _Backend());
    expect(_inRow(32, 'teamSalesButton'), findsNothing);
    await tester.tap(_inRow(32, 'teamSales'));
    await tester.pumpAndSettle();
    expect(_sheet, findsNothing);
  });

  testWidgets('the figures look tappable and read as buttons', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _Backend());
    final style = tester.widget<Text>(_inRow(31, 'teamReceived')).style!;
    expect(style.decoration, TextDecoration.underline);
    expect(style.decorationStyle, TextDecorationStyle.dotted);
    expect(
      find.bySemanticsLabel('Received breakdown for Ahmed Osman: 162'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        'Received and reply breakdown for Ahmed Osman: 13 replied',
      ),
      findsOneWidget,
    );
    // The row still reads as one sentence.
    expect(
      find.bySemanticsLabel(RegExp('^Ahmed Osman: 162 received')),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('rapid taps open one sheet', (tester) async {
    await _pump(tester, _Backend());
    final button = _inRow(31, 'teamReceivedButton');
    // Three taps before the sheet's first frame: the first one wins.
    await tester.tap(button);
    await tester.tap(button);
    await tester.tap(_inRow(31, 'teamRepliedButton'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(_sheet, findsOneWidget);
    expect(_text(tester, 'teamBreakdownTitle'), 'Received breakdown');

    await tester.tap(find.byKey(const ValueKey('teamBreakdownClose')));
    await tester.pumpAndSettle();
    expect(_sheet, findsNothing);
    // And it opens again once closed.
    await _open(tester, 31, 'teamReplied');
    expect(_sheet, findsOneWidget);
  });

  for (final (how, dismiss) in <(String, Future<void> Function(WidgetTester))>[
    (
      'the close button',
      (t) => t.tap(find.byKey(const ValueKey('teamBreakdownClose'))),
    ),
    ('a tap outside', (t) => t.tapAt(const Offset(200, 20))),
    (
      'a swipe down',
      (t) => t.fling(
        find.byKey(const ValueKey('teamBreakdownTitle')),
        const Offset(0, 900),
        3000,
      ),
    ),
  ]) {
    testWidgets('closing with $how keeps the table where it was', (
      tester,
    ) async {
      final backend = _Backend()..extra = 40;
      await _pump(tester, backend);
      final requests = backend.received.length;
      _rowsPosition(tester).jumpTo(600);
      await tester.pumpAndSettle();

      final button = find.byKey(const ValueKey('teamReceivedButton'));
      await tester.tap(button.hitTestable().first);
      await tester.pumpAndSettle();
      expect(_sheet, findsOneWidget);

      await dismiss(tester);
      await tester.pumpAndSettle();
      expect(_sheet, findsNothing);
      expect(_rowsPosition(tester).pixels, 600);
      expect(backend.received.length, requests);
    });
  }

  testWidgets('a period change takes the open sheet down; reopened, it shows '
      'the new period\'s figures', (tester) async {
    final backend = _Backend();
    final slow = Completer<void>();
    backend.holdPreset['last_3_days'] = slow;
    await _pump(tester, backend);

    await _open(tester, 31, 'teamReplied');
    expect(_value(tester, 'personally'), '13');

    _container(tester)
        .read(dashboardDateFilterProvider.notifier)
        .selectPreset(DashboardPreset.last3Days);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    // Today's figures are no longer the selection: no sheet shows them…
    expect(_sheet, findsNothing);
    // …and they cannot be opened while the new period loads.
    expect(_inRow(31, 'teamRepliedButton'), findsNothing);
    await tester.tap(_inRow(31, 'teamReplied'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_sheet, findsNothing);

    slow.complete();
    await tester.pumpAndSettle();
    await _open(tester, 31, 'teamReplied');
    expect(_text(tester, 'teamBreakdownPeriod'), 'Period: Last 3 days');
    expect(_labelOf(tester, 'outOf'), 'Out of 400 received conversations:');
    expect(_value(tester, 'personally'), '100');
    expect(_value(tester, 'handled'), '10');
    expect(_lines(tester), contains('handledReplied'));
    expect(_value(tester, 'handledReplied'), '3');
    expect(_value(tester, 'liveNow'), '210');
  });

  testWidgets('a fresh answer for the same period updates the open sheet in '
      'place', (tester) async {
    final backend = _Backend();
    await _pump(tester, backend);
    await _open(tester, 31, 'teamReceived');
    expect(_value(tester, 'still'), '162');

    backend.bump = 1000;
    await _refetch(tester);
    expect(_sheet, findsOneWidget);
    expect(_text(tester, 'teamBreakdownEmployee'), 'Ahmed Osman');
    expect(_value(tester, 'still'), '1162');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the employee gone from a fresh answer: the sheet closes', (
    tester,
  ) async {
    final backend = _Backend();
    await _pump(tester, backend);
    await _open(tester, 32, 'teamReplied');

    backend.dropped.add(32);
    await _refetch(tester);
    expect(_sheet, findsNothing);
    expect(find.byKey(const ValueKey('teamRow_32')), findsNothing);
    expect(tester.takeException(), isNull);
    // The table still works.
    await _open(tester, 31, 'teamReceived');
    expect(_text(tester, 'teamBreakdownEmployee'), 'Ahmed Osman');
  });

  testWidgets('the table gone (nobody this period): the sheet closes with it', (
    tester,
  ) async {
    final backend = _Backend();
    await _pump(tester, backend);
    await _open(tester, 31, 'teamReceived');

    backend.emptyTeam = true;
    await _refetch(tester);
    expect(find.byKey(const ValueKey('teamEmpty')), findsOneWidget);
    expect(_sheet, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching periods through the filter: the sheet always shows '
      'the period on screen', (tester) async {
    await _pump(tester, _Backend());
    for (final (label, still) in [('Last 3 days', '300'), ('Today', '162')]) {
      await tester.ensureVisible(find.byType(DashboardDateFilterButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DashboardDateFilterButton));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(_section);
      await tester.pumpAndSettle();
      await _open(tester, 31, 'teamReceived');
      expect(_text(tester, 'teamBreakdownPeriod'), 'Period: $label');
      expect(_value(tester, 'still'), still);
      await tester.tap(find.byKey(const ValueKey('teamBreakdownClose')));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a server without the breakdown fields: the figures stay '
      'plain, nothing opens', (tester) async {
    await _pump(tester, _Backend()..legacyRows = true);
    expect(tester.widget<Text>(_inRow(31, 'teamReceived')).data, '162');
    expect(_inRow(31, 'teamReceivedButton'), findsNothing);
    expect(_inRow(31, 'teamRepliedButton'), findsNothing);
    await tester.tap(_inRow(31, 'teamReceived'));
    await tester.pumpAndSettle();
    expect(_sheet, findsNothing);
  });

  testWidgets('Arabic: the web\'s Arabic wording, right to left', (
    tester,
  ) async {
    await _pump(tester, _Backend(), locale: const Locale('ar'));
    await _open(tester, 32, 'teamReplied');
    expect(Directionality.of(tester.element(_sheet)), TextDirection.rtl);
    expect(_text(tester, 'teamBreakdownTitle'), 'تفاصيل المستلمة والرد');
    expect(_labelOf(tester, 'outOf'), 'من أصل 50 محادثة مستلمة:');
    expect(_labelOf(tester, 'personally'), 'رد عليها الموظف فعليًا');
    expect(_labelOf(tester, 'needsTheirReply'), 'تحتاج رده الآن');
    expect(_labelOf(tester, 'total'), 'المستلمة في هذه الفترة');
    expect(_labelOf(tester, 'liveNow'), 'تحتاج ردًا الآن ضمن المجموعة كلها');
    // The label starts at the right, the figure sits at the left.
    final label = tester.getRect(
      find
          .descendant(
            of: find.byKey(const ValueKey('breakdown_personally')),
            matching: find.byType(Text),
          )
          .first,
    );
    final value = tester.getRect(
      find.byKey(const ValueKey('breakdownValue_personally')),
    );
    expect(value.right, lessThan(label.left));
    // The sub-lines are indented from the right.
    final line = tester.getRect(
      find.byKey(const ValueKey('breakdown_handled')),
    );
    final subLabel = tester.getRect(
      find
          .descendant(
            of: find.byKey(const ValueKey('breakdown_handledAcknowledged')),
            matching: find.byType(Text),
          )
          .first,
    );
    final handledLabel = tester.getRect(
      find
          .descendant(
            of: find.byKey(const ValueKey('breakdown_handled')),
            matching: find.byType(Text),
          )
          .first,
    );
    expect(subLabel.right, lessThan(handledLabel.right));
    expect(line.width, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('English: left to right, figures at the end', (tester) async {
    await _pump(tester, _Backend());
    await _open(tester, 32, 'teamReceived');
    expect(Directionality.of(tester.element(_sheet)), TextDirection.ltr);
    final label = tester.getRect(
      find
          .descendant(
            of: find.byKey(const ValueKey('breakdown_still')),
            matching: find.byType(Text),
          )
          .first,
    );
    final value = tester.getRect(
      find.byKey(const ValueKey('breakdownValue_still')),
    );
    expect(value.left, greaterThan(label.right));
  });

  testWidgets('a 320pt phone: nothing overflows, the sheet scrolls', (
    tester,
  ) async {
    await _pump(tester, _Backend(), size: const Size(320, 640));
    await _open(tester, 32, 'teamReplied');
    expect(_sheet, findsOneWidget);
    expect(tester.takeException(), isNull);
    // Long enough to scroll to the hint.
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('teamBreakdownHint')),
      200,
      scrollable: find
          .descendant(of: _sheet, matching: find.byType(Scrollable))
          .first,
    );
    expect(tester.takeException(), isNull);
  });

  test(
    'the model reads every breakdown field as sent, and null when absent',
    () {
      final row = WorkloadEntry.fromJson(_row(32, 'today'));
      expect(
        [
          row.received,
          row.replied,
          row.stillAssigned,
          row.reassignedElsewhere,
          row.currentlyUnassigned,
          row.unrepliedStillNeedsReply,
          row.unrepliedReassignedElsewhere,
          row.unrepliedCurrentlyUnassigned,
          row.unrepliedExpired,
          row.unrepliedHandled,
          row.unrepliedHandledAcknowledged,
          row.unrepliedHandledReplied,
          row.unrepliedHandledClosed,
          row.cohortNeedsReplyNow,
        ],
        [50, 20, 30, 15, 5, 10, 8, 3, 1, 8, 5, 0, 3, 12],
      );
      expect(row.hasReceivedBreakdown, isTrue);
      expect(row.hasRepliedBreakdown, isTrue);

      final legacy = WorkloadEntry.fromJson(
        _row(32, 'today')..removeWhere((k, _) => _breakdownKeys.contains(k)),
      );
      expect(legacy.received, 50);
      expect(legacy.stillAssigned, isNull);
      expect(legacy.cohortNeedsReplyNow, isNull);
      expect(legacy.hasReceivedBreakdown, isFalse);
      expect(legacy.hasRepliedBreakdown, isFalse);

      // One missing field is enough to withhold that breakdown, never to guess.
      final partial = WorkloadEntry.fromJson(
        _row(32, 'today')..remove('cohort_needs_reply_now'),
      );
      expect(partial.hasReceivedBreakdown, isTrue);
      expect(partial.hasRepliedBreakdown, isFalse);
    },
  );
}
