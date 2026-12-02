/// The accounts each team receives, on its Teams card — `Team.incoming` from
/// the one `GET /teams/` list, shown as the web's card shows it: in the
/// server's order, at most six then "+N", each by its `display_name` (or
/// `#channel_connection_id`), marked "Not live" when it is not.
library;

import 'dart:convert';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:scenario_mobile/core/api/api_client.dart';
import 'package:scenario_mobile/core/models/directory.dart';
import 'package:scenario_mobile/core/models/employee.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/directory/teams_screen.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';

// ---------------------------------------------------------------------------
// Backend
// ---------------------------------------------------------------------------

/// One `incoming` entry, in the routing overview's own shape.
Map<String, dynamic> _account(
  int id,
  String name, {
  String provider = 'WHATSAPP',
  bool live = true,
  int team = 1,
}) => {
  'channel_connection_id': id,
  'provider': provider,
  'display_name': name,
  'status': live ? 'CONNECTED' : 'DISCONNECTED',
  'is_live': live,
  'team': {
    'id': team,
    'name': 'Team $team',
    'is_active': true,
    'is_system_default': false,
  },
  'scope': 'connection',
  'explicit': true,
  'fallback': false,
  'configured': true,
  'reason': '',
  'routable_employee_count': 1,
  'rule_ids': [id + 100],
};

Map<String, dynamic> _team(
  int id,
  String name, {
  List<Map<String, dynamic>>? incoming,
  bool system = false,
  bool active = true,
}) => {
  'id': id,
  'name': name,
  'description': '',
  'language': '',
  'color': '#6366F1',
  'is_active': active,
  'member_count': 2,
  'members': [
    {'id': id * 10, 'full_name': 'Ahmed One', 'initials': 'AO'},
    {'id': id * 10 + 1, 'full_name': 'Mona Two', 'initials': 'MT'},
  ],
  'leaders': [
    {'id': id * 10, 'full_name': 'Ahmed One', 'initials': 'AO'},
  ],
  'is_system_default': system,
  'incoming': ?incoming,
};

const _long =
    'Scenario Customer Care — Cairo & Alexandria branches (official WhatsApp '
    'Business line for returns and exchanges)';

List<Map<String, dynamic>> _fixture() => [
  _team(1, 'Sales', incoming: [_account(11, 'Scenario DM')]),
  _team(
    2,
    'Team 2',
    incoming: [
      _account(21, 'IndooTech', provider: 'INSTAGRAM'),
      _account(22, 'scenario', provider: 'FACEBOOK'),
      _account(23, 'TikTok -000OQGk', provider: 'TIKTOK', live: false),
      _account(24, 'Yousef Kandeel', live: false),
    ],
  ),
  _team(3, 'Night shift', incoming: []),
  _team(
    4,
    'Big team',
    incoming: [for (var i = 1; i <= 8; i++) _account(40 + i, 'Account $i')],
  ),
  _team(
    9,
    'Global',
    system: true,
    incoming: [_account(91, 'scenario.eg', provider: 'INSTAGRAM', team: 9)],
  ),
  // An older payload: no `incoming` at all.
  _team(5, 'Legacy'),
  _team(
    6,
    'Odd ones',
    incoming: [
      _account(61, _long),
      {..._account(62, ''), 'display_name': ''},
      {..._account(63, 'No channel said')}..remove('provider'),
    ],
  ),
];

class _Backend implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  List<Map<String, dynamic>> teams = _fixture();

  int get listCalls =>
      requests.where((r) => r.method == 'GET' && r.path == '/teams/').length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? _,
    Future<void>? _,
  ) async {
    requests.add(options);
    final path = options.path;
    if (path == '/teams/' && options.method == 'GET') {
      return _json({'count': teams.length, 'next': null, 'results': teams});
    }
    final match = RegExp(r'^/teams/(\d+)/$').firstMatch(path);
    if (match != null && options.method == 'DELETE') {
      final id = int.parse(match.group(1)!);
      teams = [
        for (final t in teams) t['id'] == id ? {...t, 'is_active': false} : t,
      ];
      return _json(teams.firstWhere((t) => t['id'] == id));
    }
    if (path.startsWith('/routing/responsibilities/')) return _json([]);
    if (path.contains('/employees/') || path.contains('/channels/')) {
      return _json({'count': 0, 'next': null, 'results': []});
    }
    return _json({});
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

Employee _admin() => const Employee(
  id: 1,
  email: 'a@acme.test',
  fullName: 'Admin',
  initials: 'AD',
  role: 'ADMIN',
  roleDisplay: 'Admin',
  availability: 'ONLINE',
  permissions: {Perm.teamView, Perm.teamManage, Perm.employeeView},
  visibilityScope: 'ALL',
);

Future<void> _pump(
  WidgetTester tester,
  _Backend backend, {
  Locale locale = const Locale('en'),
  Size size = const Size(430, 3200),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final client = ApiClient.create(cookieJar: CookieJar());
  client.raw.httpClientAdapter = backend;
  final router = GoRouter(
    initialLocation: '/x',
    routes: [GoRoute(path: '/x', builder: (_, _) => const TeamsScreen())],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        cookieJarProvider.overrideWithValue(CookieJar()),
        apiClientProvider.overrideWithValue(client),
        currentEmployeeProvider.overrideWithValue(_admin()),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: locale,
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _k(String key) => find.byKey(ValueKey(key));
Finder _card(int id) => _k('teamCard_$id');
Finder _in(int id, Finder f) => find.descendant(of: _card(id), matching: f);

/// What an account chip reads, suffix included.
String _chip(WidgetTester tester, int accountId) => tester
    .widget<Text>(_k('teamIncomingName_$accountId'))
    .textSpan!
    .toPlainText();

/// The account chips on team [teamId], in the order they are laid out.
List<int> _order(WidgetTester tester, int teamId) {
  final chips =
      _in(
            teamId,
            find.byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  RegExp(
                    r'^teamIncoming_\d+$',
                  ).hasMatch((w.key! as ValueKey<String>).value),
            ),
          )
          .evaluate()
          .map((e) => e.widget.key! as ValueKey<String>)
          .toList();
  return [for (final k in chips) int.parse(k.value.split('_').last)];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('mapping', () {
    test('incoming is read from the team itself, in the server\'s order', () {
      final team = Team.fromJson(_fixture()[1]);
      expect(team.incoming.map((a) => a.channelConnectionId), [21, 22, 23, 24]);
      expect(team.incoming.map((a) => a.displayName), [
        'IndooTech',
        'scenario',
        'TikTok -000OQGk',
        'Yousef Kandeel',
      ]);
      expect(team.incoming.map((a) => a.isLive), [true, true, false, false]);
      expect(team.incoming.first.provider, 'INSTAGRAM');
    });

    test('none, an empty list, or something that is not an account', () {
      expect(Team.fromJson(_fixture()[5]).incoming, isEmpty);
      expect(Team.fromJson(_fixture()[2]).incoming, isEmpty);
      expect(
        Team.fromJson({
          ..._fixture()[0],
          'incoming': ['junk', 7, null],
        }).incoming,
        isEmpty,
      );
    });
  });

  testWidgets('one account: under "Incoming", with its channel', (
    tester,
  ) async {
    final backend = _Backend();
    await _pump(tester, backend);

    expect(_in(1, _k('teamIncoming')), findsOneWidget);
    expect(_in(1, find.text('Incoming')), findsOneWidget);
    expect(_chip(tester, 11), 'Scenario DM');
    expect(_in(1, _k('teamIncomingChannel_11')), findsOneWidget);
    expect(_in(1, _k('teamIncomingMore')), findsNothing);
    // Everything came with the one list; nothing else was asked or changed.
    expect(backend.listCalls, 1);
    expect(backend.requests.where((r) => r.path.contains('/routing/')), isEmpty);
    expect(backend.requests.where((r) => r.method != 'GET'), isEmpty);
  });

  testWidgets('several accounts, in the server\'s order; not live is said', (
    tester,
  ) async {
    await _pump(tester, _Backend());
    expect(_order(tester, 2), [21, 22, 23, 24]);
    expect(_chip(tester, 21), 'IndooTech');
    expect(_chip(tester, 22), 'scenario');
    expect(_chip(tester, 23), 'TikTok -000OQGk — Not live');
    expect(_chip(tester, 24), 'Yousef Kandeel — Not live');
    // Each channel is its own glyph, apart from the account's name.
    for (final id in [21, 22, 23, 24]) {
      expect(_in(2, _k('teamIncomingChannel_$id')), findsOneWidget);
    }
    // Read out (the card is one semantics node) as channel, then account.
    final spoken = tester.getSemantics(_card(2)).label;
    expect(
      spoken,
      contains(
        'Incoming\n'
        'Instagram account: IndooTech\n'
        'Messenger account: scenario\n'
        'TikTok account: TikTok -000OQGk — Not live\n'
        'WhatsApp account: Yousef Kandeel — Not live',
      ),
    );
  });

  testWidgets('no accounts, or none sent: no Incoming section', (
    tester,
  ) async {
    await _pump(tester, _Backend());
    expect(_in(3, _k('teamIncoming')), findsNothing);
    expect(_in(5, _k('teamIncoming')), findsNothing);
    // The rest of those cards is unchanged.
    expect(_in(3, find.text('Night shift')), findsOneWidget);
    expect(_in(3, find.text('2 members')), findsOneWidget);
  });

  testWidgets('more than six: six, then "+2" — as the web', (tester) async {
    await _pump(tester, _Backend());
    expect(_order(tester, 4), [41, 42, 43, 44, 45, 46]);
    expect(tester.widget<Text>(
      find.descendant(of: _k('teamIncomingMore'), matching: find.byType(Text)),
    ).data, '+2');
  });

  testWidgets('no name: "#id"; no channel named: no glyph guessed', (
    tester,
  ) async {
    await _pump(tester, _Backend());
    expect(_chip(tester, 62), '#62');
    expect(_in(6, _k('teamIncomingChannel_63')), findsNothing);
    expect(_chip(tester, 63), 'No channel said');
  });

  for (final width in [320.0, 430.0]) {
    testWidgets('a long account name ends inside its chip at ${width.toInt()}'
        'pt', (tester) async {
      await _pump(tester, _Backend(), size: Size(width, 3200));
      expect(tester.takeException(), isNull);
      final text = tester.widget<Text>(_k('teamIncomingName_61'));
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      final card = tester.getRect(_card(6));
      final chip = tester.getRect(_k('teamIncoming_61'));
      expect(chip.right, lessThanOrEqualTo(card.right));
      expect(chip.left, greaterThanOrEqualTo(card.left));
      // One line: no taller than a short chip beside it.
      expect(
        chip.height,
        closeTo(tester.getRect(_k('teamIncoming_63')).height, 0.5),
      );
    });
  }

  testWidgets('Arabic: الوارد, غير نشط, and right to left', (tester) async {
    await _pump(tester, _Backend(), locale: const Locale('ar'));
    expect(_in(2, find.text('الوارد')), findsOneWidget);
    expect(_chip(tester, 23), 'TikTok -000OQGk — غير نشط');
    expect(
      Directionality.of(tester.element(_k('teamIncoming_21'))),
      TextDirection.rtl,
    );
    // The first chip starts at the card's right-hand side.
    final first = tester.getRect(_k('teamIncoming_21'));
    final second = tester.getRect(_k('teamIncoming_22'));
    expect(first.left, greaterThan(second.left));
    // "+2", not "2+".
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: _k('teamIncomingMore'),
              matching: find.byType(Text),
            ),
          )
          .textDirection,
      TextDirection.ltr,
    );
  });

  testWidgets('the system team lists what it receives, still with no edit '
      'or deactivate', (tester) async {
    await _pump(tester, _Backend());
    expect(_chip(tester, 91), 'scenario.eg');
    expect(_in(9, _k('teamSystemBadge_9')), findsOneWidget);
    expect(_in(9, find.text('All eligible employees')), findsOneWidget);
    expect(_k('teamEdit_9'), findsNothing);
    expect(_k('teamDeactivate_9'), findsNothing);
  });

  testWidgets('edit and deactivate are where they were', (tester) async {
    final backend = _Backend();
    await _pump(tester, backend);
    expect(_k('teamEdit_2'), findsOneWidget);
    expect(_k('teamDeactivate_2'), findsOneWidget);

    await tester.tap(_k('teamDeactivate_2'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      backend.requests.where((r) => r.method == 'DELETE'),
      hasLength(1),
    );
    expect(_k('teamReactivate_2'), findsOneWidget);
    // Its accounts are still listed; nothing about routing was sent.
    expect(_chip(tester, 21), 'IndooTech');
    expect(backend.requests.where((r) => r.path.contains('/routing/')), isEmpty);

    await tester.tap(_k('teamEdit_1'));
    await tester.pumpAndSettle();
    expect(find.text('Edit team'), findsWidgets);
  });
}
