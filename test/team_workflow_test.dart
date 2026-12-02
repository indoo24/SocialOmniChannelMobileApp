/// Analytics → Team workflow (`GET /api/dashboard/team-workflow/`).
///
/// The report is the backend's, drawn as the web draws it: who sees it (the
/// team-first flag and `analytics.view`), what is asked for (the shared date
/// range, unchanged), what is read from the answer, and how each of its five
/// views renders — including empty, zero, long and right-to-left — with the
/// rest of Analytics left as it was.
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
import 'package:scenario_mobile/core/models/team_workflow.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/session/session_reset.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/core/widgets/states.dart';
import 'package:scenario_mobile/features/analytics/analytics_screen.dart';
import 'package:scenario_mobile/features/analytics/team_workflow_section.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/dashboard/dashboard_cache.dart';
import 'package:scenario_mobile/features/dashboard/dashboard_date_filter_state.dart';
import 'package:scenario_mobile/features/directory/directory_providers.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';

const _path = '/dashboard/team-workflow/';

// ---------------------------------------------------------------------------
// Fixtures: shaped as the API schema's TeamWorkflowReport
// ---------------------------------------------------------------------------

Map<String, Object?> _team(int? id, String name) => {
  'id': id,
  'name': name,
  'is_system_default': false,
};

const _unknown = 'Unknown / legacy';

Map<String, Object?> _row(
  int? id,
  String name, {
  int received = 0,
  int replied = 0,
  int resolved = 0,
  int marked = 0,
  int transferredAway = 0,
  int customers = 0,
}) => {
  'team': _team(id, name),
  'received': received,
  'replied': replied,
  'resolved': resolved,
  'marked': marked,
  'transferred_away': transferredAway,
  'customers': customers,
  'customers_finished': 0,
  'customers_open': customers,
};

Map<String, Object?> _report({
  String? historyFrom = '2026-10-01T12:00:00Z',
  bool complete = false,
  List<Map<String, Object?>>? teams,
  List<Map<String, Object?>>? channels,
  List<Map<String, Object?>>? markers,
  List<Map<String, Object?>>? transitions,
  Map<String, Object?>? resolution,
}) => {
  'window': {'preset': 'today', 'from': '2026-12-02', 'to': '2026-12-02'},
  'coverage': {
    'history_from': historyFrom,
    'conversations': 40,
    'conversations_without_team': complete ? 0 : 3,
    'complete': complete,
  },
  'teams':
      teams ??
      [
        _row(
          1,
          'Sales',
          received: 21,
          replied: 19,
          resolved: 13,
          marked: 8,
          transferredAway: 5,
          customers: 17,
        ),
        _row(2, 'Shipping'), // every count zero
        _row(null, _unknown, received: 3, customers: 3),
      ],
  'channels':
      channels ??
      [
        {
          'connection_id': 9,
          'display_name': 'Main WhatsApp',
          'provider': 'WHATSAPP',
          'conversations': 24,
          'teams': [
            {'team': _team(1, 'Sales'), 'conversations': 21},
            {'team': _team(null, _unknown), 'conversations': 3},
          ],
        },
        {
          'connection_id': null,
          'display_name': '',
          'provider': 'INSTAGRAM',
          'conversations': 0,
          'teams': <Object?>[],
        },
      ],
  'markers':
      markers ??
      [
        {
          'team': _team(1, 'Sales'),
          'label': 'Interested',
          'applied': 9,
          'conversations': 7,
          'actors': 3,
        },
        {
          'team': _team(2, 'Shipping'),
          'label': 'Delayed',
          'applied': 1,
          'conversations': 1,
          'actors': 1,
        },
      ],
  'transitions':
      transitions ??
      [
        {
          'from_team': _team(1, 'Sales'),
          'to_team': _team(2, 'Shipping'),
          'transfers': 5,
          'conversations': 4,
        },
      ],
  'resolution':
      resolution ??
      {
        'resolved': 13,
        'undone': 2,
        'reopened': 1,
        'by_team': [
          {'team': _team(1, 'Sales'), 'resolved': 13},
        ],
      },
};

const _dashboardJson = '''
{
  "conversations": {"open": 5, "new": 2, "unassigned": 1, "waiting": 1,
    "resolved": 4, "unread": 2, "mine_open": 2},
  "intelligence": {"qualified_leads": 4, "hot_leads": 1, "purchase_claims": 2,
    "agent_confirmed_purchases": 1, "confirmed_today": 1, "pending_review": 0,
    "average_lead_score": 82.5},
  "team": null,
  "period": {"preset": "today", "start_at": "2026-12-01T22:00:00Z",
    "end_at": "2026-12-02T22:00:00Z", "timezone": "Africa/Cairo",
    "from": "2026-12-02", "to": "2026-12-02"},
  "recent_conversations": []
}
''';

// ---------------------------------------------------------------------------
// A server that answers what Analytics asks
// ---------------------------------------------------------------------------

class _Server implements HttpClientAdapter {
  _Server({this.teamWorkflow});

  /// Answers `/dashboard/team-workflow/`; the full report when unset.
  FutureOr<ResponseBody> Function(RequestOptions options)? teamWorkflow;

  final requests = <RequestOptions>[];

  List<RequestOptions> get workflowRequests =>
      requests.where((r) => r.path == _path).toList();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? _,
    Future<void>? _,
  ) async {
    requests.add(options);
    switch (options.path) {
      case _path:
        return teamWorkflow?.call(options) ?? _json(_report());
      case '/dashboard/':
        return _raw(_dashboardJson);
      case '/dashboard/channels/':
        return _raw('[{"provider": "WHATSAPP", "total": 12, "open": 3}]');
      case '/dashboard/performance/':
        return _raw(
          '{"window_days": 14, "start_date": "2026-11-18", '
          '"end_date": "2026-12-02", "results": []}',
        );
    }
    return _raw('{}');
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _raw(String body, [int status = 200]) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

ResponseBody _json(Object body, [int status = 200]) =>
    _raw(jsonEncode(body), status);

/// The backend's error envelope.
Map<String, Object?> _error(String code, String message) => {
  'error': {'code': code, 'message': message},
};

Employee _employee({
  bool teamFirst = true,
  Set<String> permissions = const {Perm.conversationView, Perm.analyticsView},
}) => Employee(
  id: 1,
  email: 'sam@acme.test',
  fullName: 'Sam Self',
  initials: 'SS',
  role: 'ADMIN',
  roleDisplay: 'Admin',
  availability: 'ONLINE',
  permissions: permissions,
  visibilityScope: 'ALL',
  organization: const Organization(
    id: 1,
    name: 'Acme Retail',
    timezone: 'Africa/Cairo',
  ),
  teamFirstAssignmentEnabled: teamFirst,
);

ProviderContainer _container(_Server server, {Employee? employee}) {
  final api = ApiClient.create(cookieJar: CookieJar());
  api.raw.httpClientAdapter = server;
  final container = ProviderContainer(
    overrides: [
      apiClientProvider.overrideWithValue(api),
      currentEmployeeProvider.overrideWithValue(employee ?? _employee()),
      cookieJarProvider.overrideWithValue(CookieJar()),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// The Analytics screen as the app shows it, on a tall surface so the whole
/// section is laid out.
Future<ProviderContainer> _pumpAnalytics(
  WidgetTester tester,
  _Server server, {
  Employee? employee,
  Locale locale = const Locale('en'),
  double width = 800,
  bool settle = true,
}) async {
  tester.view.physicalSize = Size(width, 4000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final container = _container(server, employee: employee);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AnalyticsScreen(),
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return container;
}

Finder _inSection(Finder finder) =>
    find.descendant(of: find.byType(TeamWorkflowSection), matching: finder);

Finder _teamCard(int? id) =>
    find.byKey(ValueKey('team-workflow-team-${id ?? 'unknown'}'));

Finder _inTeamCard(int? id, String text) =>
    find.descendant(of: _teamCard(id), matching: find.text(text));

Finder _subsection(String key) => find.byKey(PageStorageKey<String>(key));

Finder _inSubsection(String key, Finder finder) =>
    find.descendant(of: _subsection(key), matching: finder);

final _refProvider = Provider<Ref>((ref) => ref);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // =========================================================================
  // Reading the answer
  // =========================================================================

  group('TeamWorkflowReport.fromJson', () {
    test('reads every view of the report', () {
      final report = TeamWorkflowReport.fromJson(_report());

      expect(report.coverage.historyFrom, DateTime.utc(2026, 10, 1, 12));
      expect(report.coverage.conversations, 40);
      expect(report.coverage.conversationsWithoutTeam, 3);
      expect(report.coverage.complete, isFalse);

      expect(report.teams.map((r) => r.team.name), [
        'Sales',
        'Shipping',
        _unknown,
      ]);
      final sales = report.teams.first;
      expect(
        [
          sales.received,
          sales.replied,
          sales.resolved,
          sales.marked,
          sales.transferredAway,
          sales.customers,
        ],
        [21, 19, 13, 8, 5, 17],
      );
      expect(sales.team.id, 1);
      expect(sales.team.isUnknown, isFalse);
      expect(report.teams.last.team.isUnknown, isTrue);

      final whatsapp = report.channels.first;
      expect(whatsapp.connectionId, 9);
      expect(whatsapp.displayName, 'Main WhatsApp');
      expect(whatsapp.provider, 'WHATSAPP');
      expect(whatsapp.conversations, 24);
      expect(
        [for (final t in whatsapp.teams) (t.team.name, t.count)],
        [('Sales', 21), (_unknown, 3)],
      );
      expect(report.channels.last.connectionId, isNull);

      final marker = report.markers.first;
      expect(
        (marker.label, marker.team.name, marker.applied, marker.conversations),
        ('Interested', 'Sales', 9, 7),
      );
      expect(marker.actors, 3);

      final handoff = report.transitions.single;
      expect(
        (handoff.from.name, handoff.to.name, handoff.transfers),
        ('Sales', 'Shipping', 5),
      );
      expect(handoff.conversations, 4);

      final resolution = report.resolution;
      expect(
        (resolution.resolved, resolution.undone, resolution.reopened),
        (13, 2, 1),
      );
      expect(
        [for (final t in resolution.byTeam) (t.team.name, t.count)],
        [('Sales', 13)],
      );
    });

    test('keeps the backend\'s order', () {
      final report = TeamWorkflowReport.fromJson(
        _report(
          markers: [
            for (final label in ['Zeta', 'Alpha', 'Mid'])
              {
                'team': _team(1, 'Sales'),
                'label': label,
                'applied': 1,
                'conversations': 1,
                'actors': 1,
              },
          ],
        ),
      );
      expect(report.markers.map((m) => m.label), ['Zeta', 'Alpha', 'Mid']);
    });

    test('a missing count is 0 and a missing list is empty', () {
      final report = TeamWorkflowReport.fromJson({
        'coverage': {'history_from': null},
        'teams': [
          {
            'team': {'id': 4, 'name': 'Ops'},
          },
        ],
      });
      expect(report.coverage.historyFrom, isNull);
      expect(report.coverage.conversations, 0);
      expect(report.teams.single.received, 0);
      expect(report.teams.single.customers, 0);
      expect(report.channels, isEmpty);
      expect(report.markers, isEmpty);
      expect(report.transitions, isEmpty);
      expect(report.resolution.byTeam, isEmpty);
      expect(report.resolution.resolved, 0);
    });

    test('an unexpected body reads as an empty report, not a crash', () {
      for (final body in [null, <Object?>[], 'oops', 7]) {
        final report = TeamWorkflowReport.fromJson(body);
        expect(report.teams, isEmpty, reason: '$body');
        expect(report.coverage.historyFrom, isNull);
      }
    });

    test('the no-team bucket is named from the teams, then the resolution, '
        'else not at all — as the web names it', () {
      expect(TeamWorkflowReport.fromJson(_report()).unknownTeamName, _unknown);
      expect(
        TeamWorkflowReport.fromJson(
          _report(
            teams: [_row(1, 'Sales')],
            resolution: {
              'resolved': 1,
              'undone': 0,
              'reopened': 0,
              'by_team': [
                {'team': _team(null, 'No team (legacy)'), 'resolved': 1},
              ],
            },
          ),
        ).unknownTeamName,
        'No team (legacy)',
      );
      expect(
        TeamWorkflowReport.fromJson(
          _report(teams: [_row(1, 'Sales')]),
        ).unknownTeamName,
        '',
      );
    });
  });

  // =========================================================================
  // Who sees it
  // =========================================================================

  group('teamWorkflowAvailable', () {
    test('team-first and analytics.view, both', () {
      expect(teamWorkflowAvailable(_employee()), isTrue);
      expect(teamWorkflowAvailable(_employee(teamFirst: false)), isFalse);
      expect(
        teamWorkflowAvailable(_employee(permissions: {Perm.conversationView})),
        isFalse,
      );
      expect(teamWorkflowAvailable(null), isFalse);
    });
  });

  // =========================================================================
  // What is asked for
  // =========================================================================

  group('the request', () {
    test('today by default, as the other dashboard reports', () async {
      final server = _Server();
      final container = _container(server);

      await container.read(teamWorkflowProvider.future);

      final request = server.workflowRequests.single;
      expect(request.method, 'GET');
      expect(request.queryParameters, {'preset': 'today'});
    });

    test('a preset is sent as the preset', () async {
      final server = _Server();
      final container = _container(server);
      container
          .read(dashboardDateFilterProvider.notifier)
          .selectPreset(DashboardPreset.last7Days);

      await container.read(teamWorkflowProvider.future);

      expect(server.workflowRequests.single.queryParameters, {
        'preset': 'last_7_days',
      });
    });

    test('a custom range is sent as from and to, with no preset', () async {
      final server = _Server();
      final container = _container(server);
      container
          .read(dashboardDateFilterProvider.notifier)
          .selectCustomRange(
            from: DateTime(2026, 11, 3),
            to: DateTime(2026, 11, 9),
          );

      await container.read(teamWorkflowProvider.future);

      expect(server.workflowRequests.single.queryParameters, {
        'from': '2026-11-03',
        'to': '2026-11-09',
      });
    });

    test(
      'one request per range: a rebuild and a return reuse the answer',
      () async {
        final server = _Server();
        final container = _container(server);
        final filter = container.read(dashboardDateFilterProvider.notifier);

        await container.read(teamWorkflowProvider.future);
        container.invalidate(teamWorkflowProvider);
        await container.read(teamWorkflowProvider.future);
        expect(server.workflowRequests, hasLength(1));

        filter.selectPreset(DashboardPreset.last30Days);
        await container.read(teamWorkflowProvider.future);
        filter.selectPreset(DashboardPreset.today);
        await container.read(teamWorkflowProvider.future);

        expect(
          [
            for (final r in server.workflowRequests)
              r.queryParameters['preset'],
          ],
          ['today', 'last_30_days'],
        );
      },
    );

    test('two readers at once share one request', () async {
      final gate = Completer<void>();
      final server = _Server(
        teamWorkflow: (_) async {
          await gate.future;
          return _json(_report());
        },
      );
      final container = _container(server);
      final first = container.read(teamWorkflowProvider.future);
      container.invalidate(teamWorkflowProvider);
      final second = container.read(teamWorkflowProvider.future);
      gate.complete();
      await Future.wait([first, second]);
      expect(server.workflowRequests, hasLength(1));
    });

    test('signing out forgets it', () async {
      final server = _Server();
      final container = _container(server);
      await container.read(teamWorkflowProvider.future);
      final key = dashboardTeamWorkflowKey(
        container.read(dashboardDateFilterProvider),
      );
      expect(
        container.read(dashboardCacheProvider).teamWorkflow.contains(key),
        isTrue,
      );

      clearSessionScopedState(container.read(_refProvider));

      expect(
        container.read(dashboardCacheProvider).teamWorkflow.contains(key),
        isFalse,
      );
      await container.read(teamWorkflowProvider.future);
      expect(server.workflowRequests, hasLength(2));
    });
  });

  // =========================================================================
  // On screen
  // =========================================================================

  group('Analytics → Team workflow', () {
    testWidgets('all five views, as the web shows them', (tester) async {
      final server = _Server();
      await _pumpAnalytics(tester, server);

      // Heading, subtitle, coverage and history.
      expect(_inSection(find.text('Team workflow')), findsOneWidget);
      expect(
        _inSection(find.textContaining('Built from recorded team ownership')),
        findsOneWidget,
      );
      expect(
        _inSection(
          find.text(
            '3 of 40 conversations in this window have no recorded team. '
            'They are reported as Unknown / legacy rather than assigned to '
            'anybody. Team history starts 1 Oct 2026.',
          ),
        ),
        findsOneWidget,
      );

      // A. Team performance: one card per team, the web's six figures.
      expect(_teamCard(1), findsOneWidget);
      expect(_teamCard(2), findsOneWidget);
      expect(_teamCard(null), findsOneWidget);
      for (final (label, value) in [
        ('RECEIVED', '21'),
        ('REPLIED', '19'),
        ('RESOLVED', '13'),
        ('MARKED', '8'),
        ('HANDED ON', '5'),
        ('CUSTOMERS', '17'),
      ]) {
        expect(_inTeamCard(1, label), findsOneWidget, reason: label);
        expect(_inTeamCard(1, value), findsOneWidget, reason: label);
      }
      expect(_inTeamCard(1, 'Sales'), findsOneWidget);
      // The no-team bucket under the backend's own name.
      expect(_inTeamCard(null, _unknown), findsOneWidget);

      // B. Channel to team.
      const channels = 'teamWorkflow.channels';
      expect(
        _inSubsection(channels, find.text('CHANNEL TO TEAM')),
        findsOneWidget,
      );
      expect(
        _inSubsection(channels, find.text('Main WhatsApp')),
        findsOneWidget,
      );
      expect(_inSubsection(channels, find.text('24')), findsOneWidget);
      expect(_inSubsection(channels, find.text(' · 21')), findsOneWidget);
      expect(_inSubsection(channels, find.text(' · 3')), findsOneWidget);
      // No display name: named by its provider.
      expect(_inSubsection(channels, find.text('Instagram')), findsOneWidget);

      // C. Markers used, in the backend's order, each number named.
      const markers = 'teamWorkflow.markers';
      expect(
        _inSubsection(markers, find.text('Interested · Sales')),
        findsOneWidget,
      );
      expect(
        _inSubsection(markers, find.text('Applied 9 times · 7 conversations')),
        findsOneWidget,
      );
      expect(
        _inSubsection(markers, find.text('Applied once · 1 conversation')),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(find.text('Interested · Sales')).dy,
        lessThan(tester.getTopLeft(find.text('Delayed · Shipping')).dy),
      );

      // D. Handoffs between teams.
      const transitions = 'teamWorkflow.transitions';
      expect(
        _inSubsection(
          transitions,
          find.bySemanticsLabel('Sales to Shipping: 5'),
        ),
        findsOneWidget,
      );
      expect(
        _inSubsection(transitions, find.byIcon(Icons.arrow_forward)),
        findsOneWidget,
      );

      // E. Resolution: the three totals, then resolutions per team.
      const resolution = 'teamWorkflow.resolution';
      for (final (label, value) in [
        ('RESOLVED', '13'),
        ('UNDONE', '2'),
        ('REOPENED', '1'),
      ]) {
        expect(_inSubsection(resolution, find.text(label)), findsOneWidget);
        expect(
          _inSubsection(resolution, find.text(value)),
          findsAtLeastNWidgets(1),
        );
      }
      expect(
        _inSubsection(resolution, find.textContaining('Undone and reopened')),
        findsOneWidget,
      );
      expect(_inSubsection(resolution, find.text('Sales')), findsOneWidget);

      // Sent once, for the range on screen.
      expect(server.workflowRequests, hasLength(1));
    });

    testWidgets('a team with nothing in the window shows zeros', (
      tester,
    ) async {
      await _pumpAnalytics(tester, _Server());
      expect(_inTeamCard(2, 'Shipping'), findsOneWidget);
      expect(_inTeamCard(2, '0'), findsNWidgets(6));
    });

    testWidgets('a complete window says so', (tester) async {
      await _pumpAnalytics(
        tester,
        _Server(teamWorkflow: (_) => _json(_report(complete: true))),
      );
      expect(
        _inSection(
          find.text(
            'Every conversation in this window has a recorded team. '
            'Team history starts 1 Oct 2026.',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('an empty window: each view says there is nothing', (
      tester,
    ) async {
      await _pumpAnalytics(
        tester,
        _Server(
          teamWorkflow: (_) => _json(
            _report(
              complete: true,
              teams: [],
              channels: [],
              markers: [],
              transitions: [],
              resolution: {
                'resolved': 0,
                'undone': 0,
                'reopened': 0,
                'by_team': <Object?>[],
              },
            ),
          ),
        ),
      );

      expect(
        _inSection(find.text('No team activity in this window.')),
        findsOneWidget,
      );
      for (final key in [
        'teamWorkflow.channels',
        'teamWorkflow.markers',
        'teamWorkflow.transitions',
      ]) {
        expect(
          _inSubsection(key, find.text('Nothing recorded in this window.')),
          findsOneWidget,
          reason: key,
        );
      }
      // The totals are the resolution's content, zeros included.
      expect(
        _inSubsection(
          'teamWorkflow.resolution',
          find.text('Nothing recorded in this window.'),
        ),
        findsNothing,
      );
      expect(
        _inSubsection('teamWorkflow.resolution', find.text('0')),
        findsNWidgets(3),
      );
      expect(
        _inSection(find.textContaining('No team ownership')),
        findsNothing,
      );
    });

    testWidgets('no team history yet: says so', (tester) async {
      await _pumpAnalytics(
        tester,
        _Server(
          teamWorkflow: (_) =>
              _json(_report(historyFrom: null, teams: [], complete: true)),
        ),
      );
      expect(
        _inSection(
          find.text(
            'No team ownership has been recorded yet, so there is nothing to '
            'report.',
          ),
        ),
        findsOneWidget,
      );
      expect(
        _inSection(find.textContaining('Team history starts')),
        findsNothing,
      );
    });

    testWidgets('long names fit a narrow phone', (tester) async {
      final long = 'Customer Success and Post-Sale Escalations ' * 3;
      await _pumpAnalytics(
        tester,
        width: 320,
        _Server(
          teamWorkflow: (_) => _json(
            _report(
              teams: [
                _row(
                  1,
                  long,
                  received: 123456,
                  replied: 123456,
                  resolved: 123456,
                  marked: 123456,
                  transferredAway: 123456,
                  customers: 123456,
                ),
                _row(null, long),
              ],
              channels: [
                {
                  'connection_id': 1,
                  'display_name': long,
                  'provider': 'WHATSAPP',
                  'conversations': 123456,
                  'teams': [
                    {'team': _team(1, long), 'conversations': 123456},
                    {'team': _team(null, long), 'conversations': 1},
                  ],
                },
              ],
              markers: [
                {
                  'team': _team(1, long),
                  'label': long,
                  'applied': 123456,
                  'conversations': 123456,
                  'actors': 1,
                },
              ],
              transitions: [
                {
                  'from_team': _team(1, long),
                  'to_team': _team(2, long),
                  'transfers': 123456,
                  'conversations': 1,
                },
              ],
              resolution: {
                'resolved': 123456,
                'undone': 123456,
                'reopened': 123456,
                'by_team': [
                  {'team': _team(1, long), 'resolved': 123456},
                ],
              },
            ),
          ),
        ),
      );

      // Laid out without overflowing (an overflow fails the test), and the
      // counts beside long names are still there in full.
      expect(tester.takeException(), isNull);
      expect(_teamCard(1), findsOneWidget);
      expect(_inSection(find.text(' · 123456')), findsOneWidget);
    });

    testWidgets('right-to-left in Arabic: the heading as asked, handoffs '
        'read from source to destination', (tester) async {
      await _pumpAnalytics(tester, _Server(), locale: const Locale('ar'));

      expect(_inSection(find.text('سير عمل الفريق')), findsOneWidget);
      expect(_inSection(find.text('القناة إلى الفريق')), findsOneWidget);
      expect(_inSection(find.text('الوسوم المستخدمة')), findsOneWidget);
      expect(_inSection(find.text('التحويل بين الفرق')), findsOneWidget);
      expect(_inSection(find.text('الإنهاء')), findsOneWidget);
      expect(_inTeamCard(1, 'استلم'), findsOneWidget);
      expect(_inTeamCard(1, 'حُوّل'), findsOneWidget);
      expect(
        _inSection(find.textContaining('تاريخ الفرق يبدأ')),
        findsOneWidget,
      );
      expect(
        Directionality.of(tester.element(find.byType(TeamWorkflowSection))),
        TextDirection.rtl,
      );

      // Source on the start (right) side, destination after it.
      final row = _subsection('teamWorkflow.transitions');
      final from = find.descendant(of: row, matching: find.text('Sales'));
      final to = find.descendant(of: row, matching: find.text('Shipping'));
      expect(tester.getCenter(from).dx, greaterThan(tester.getCenter(to).dx));
      // The arrow mirrors with the text.
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.arrow_forward)),
        findsOneWidget,
      );
      expect(Icons.arrow_forward.matchTextDirection, isTrue);
    });

    testWidgets('left-to-right in English: source on the left', (tester) async {
      await _pumpAnalytics(tester, _Server());
      final row = _subsection('teamWorkflow.transitions');
      final from = find.descendant(of: row, matching: find.text('Sales'));
      final to = find.descendant(of: row, matching: find.text('Shipping'));
      expect(tester.getCenter(from).dx, lessThan(tester.getCenter(to).dx));
    });

    testWidgets('loading, then the report', (tester) async {
      final gate = Completer<void>();
      await _pumpAnalytics(
        tester,
        settle: false,
        _Server(
          teamWorkflow: (_) async {
            await gate.future;
            return _json(_report());
          },
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(_inSection(find.text('Team workflow')), findsOneWidget);
      expect(_inSection(find.byType(LoadingState)), findsOneWidget);
      expect(_teamCard(1), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();
      expect(_inSection(find.byType(LoadingState)), findsNothing);
      expect(_teamCard(1), findsOneWidget);
    });

    testWidgets('a server error offers a retry that asks again', (
      tester,
    ) async {
      var fail = true;
      final server = _Server(
        teamWorkflow: (_) => fail
            ? _json(_error('server_error', 'Server error.'), 500)
            : _json(_report()),
      );
      await _pumpAnalytics(tester, server);

      expect(_inSection(find.byType(ErrorStateView)), findsOneWidget);
      expect(_teamCard(1), findsNothing);
      // The rest of Analytics is unaffected.
      expect(find.text('Lead pipeline'), findsOneWidget);

      // Riverpod's own retries for a 5xx have run their course by now.
      final before = server.workflowRequests.length;
      expect(before, greaterThan(1));

      fail = false;
      await tester.tap(_inSection(find.text('Try again')));
      await tester.pumpAndSettle();

      expect(server.workflowRequests, hasLength(before + 1));
      expect(_inSection(find.byType(ErrorStateView)), findsNothing);
      expect(_teamCard(1), findsOneWidget);
    });

    testWidgets('a refused range shows the backend\'s reason, no retry', (
      tester,
    ) async {
      final server = _Server(
        teamWorkflow: (_) =>
            _json(_error('invalid_period', 'Unknown period.'), 400),
      );
      await _pumpAnalytics(tester, server);
      expect(_inSection(find.text('Unknown period.')), findsOneWidget);
      expect(_inSection(find.text('Try again')), findsNothing);
      // Not asked again behind the agent's back either.
      expect(server.workflowRequests, hasLength(1));
    });

    testWidgets('an organization outside the rollout (404) sees no section, '
        'and the rest of Analytics as before', (tester) async {
      final server = _Server(
        teamWorkflow: (_) => _json(_error('not_found', 'Not found.'), 404),
      );
      await _pumpAnalytics(tester, server);
      expect(server.workflowRequests, hasLength(1));
      expect(find.byType(TeamWorkflowSection), findsOneWidget);
      expect(_inSection(find.text('Team workflow')), findsNothing);
      expect(_inSection(find.byType(ErrorStateView)), findsNothing);
      expect(find.text('Volume by channel'), findsOneWidget);
      expect(find.text('Lead pipeline'), findsOneWidget);
    });

    testWidgets('without team-first: no section and no request, the rest of '
        'Analytics unchanged', (tester) async {
      final server = _Server();
      await _pumpAnalytics(
        tester,
        server,
        employee: _employee(teamFirst: false),
      );

      expect(_inSection(find.text('Team workflow')), findsNothing);
      expect(server.workflowRequests, isEmpty);
      expect(find.text('Volume by channel'), findsOneWidget);
      expect(find.text('Lead pipeline'), findsOneWidget);
      expect(find.text('Purchase evidence'), findsOneWidget);
      expect(
        server.requests.map((r) => r.path).toSet(),
        containsAll(['/dashboard/', '/dashboard/channels/']),
      );
    });

    testWidgets('without analytics.view: no section and no request', (
      tester,
    ) async {
      final server = _Server();
      await _pumpAnalytics(
        tester,
        server,
        employee: _employee(permissions: {Perm.conversationView}),
      );
      expect(_inSection(find.text('Team workflow')), findsNothing);
      expect(server.workflowRequests, isEmpty);
    });

    testWidgets('changing the date range asks for that range and shows it', (
      tester,
    ) async {
      final server = _Server(
        teamWorkflow: (options) => _json(
          options.queryParameters['preset'] == 'last_7_days'
              ? _report(teams: [_row(7, 'Week team', received: 77)])
              : _report(),
        ),
      );
      final container = await _pumpAnalytics(tester, server);
      expect(_teamCard(7), findsNothing);

      container
          .read(dashboardDateFilterProvider.notifier)
          .selectPreset(DashboardPreset.last7Days);
      await tester.pumpAndSettle();

      expect(
        [for (final r in server.workflowRequests) r.queryParameters['preset']],
        ['today', 'last_7_days'],
      );
      expect(_inTeamCard(7, '77'), findsOneWidget);
      expect(_teamCard(1), findsNothing);
    });

    testWidgets('a view folds away and opens again', (tester) async {
      await _pumpAnalytics(tester, _Server());
      const key = 'teamWorkflow.channels';
      expect(_inSubsection(key, find.text('Main WhatsApp')), findsOneWidget);

      await tester.tap(_inSubsection(key, find.text('CHANNEL TO TEAM')));
      await tester.pumpAndSettle();
      expect(_inSubsection(key, find.text('Main WhatsApp')), findsNothing);
      // Only that one: the others stay open.
      expect(
        _inSubsection('teamWorkflow.markers', find.text('Interested · Sales')),
        findsOneWidget,
      );

      await tester.tap(_inSubsection(key, find.text('CHANNEL TO TEAM')));
      await tester.pumpAndSettle();
      expect(_inSubsection(key, find.text('Main WhatsApp')), findsOneWidget);
    });

    testWidgets('pull to refresh asks again', (tester) async {
      final server = _Server();
      await _pumpAnalytics(tester, server);
      expect(server.workflowRequests, hasLength(1));

      // The screen's own pull-to-refresh, as a pull starts it.
      unawaited(
        tester
            .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
            .show(),
      );
      await tester.pumpAndSettle();

      expect(server.workflowRequests, hasLength(2));
    });
  });
}
