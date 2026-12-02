/// Settings → More: the sub-tab navigation, Conversation states
/// (`/conversation-states/…`) and Team markers (`/conversation-markers/…`),
/// against a stub server that keeps its own state — so what the screens show
/// after a change is what the server answers.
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
import 'package:scenario_mobile/core/models/conversation_state.dart';
import 'package:scenario_mobile/core/models/employee.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/core/widgets/states.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/settings/conversation_states_settings.dart';
import 'package:scenario_mobile/features/settings/settings_screen.dart';
import 'package:scenario_mobile/features/settings/team_markers_settings.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';

// ---------------------------------------------------------------------------
// Backend
// ---------------------------------------------------------------------------

Map<String, dynamic> _system(
  String status,
  String label, {
  String custom = '',
  bool visible = true,
  bool terminal = false,
}) => {
  'status': status,
  'label': custom.isEmpty ? label : custom,
  'custom_label': custom,
  'default_label': label,
  'is_visible': visible,
  'is_terminal': terminal,
};

Map<String, dynamic> _state(
  int id,
  String label, {
  String color = '#ca8a04',
  String base = 'WAITING_CUSTOMER',
  bool active = true,
}) => {
  'id': id,
  'slug': 's$id',
  'label': label,
  'color': color,
  'base_status': base,
  'is_active': active,
  'display_order': id,
  'conversation_count': 0,
};

Map<String, dynamic> _marker(
  int id,
  String label, {
  int? team,
  String teamName = '',
  String color = '#16a34a',
  bool primary = false,
  bool active = true,
  int count = 0,
}) => {
  'id': id,
  'label': label,
  'color': color,
  'scope': team == null ? 'organization' : 'team',
  'team': team,
  'team_name': teamName,
  'is_active': active,
  'is_primary': primary,
  'display_order': id,
  'assignment_count': count,
};

class _Server implements HttpClientAdapter {
  List<Map<String, dynamic>> system = [
    _system('NEW', 'New', custom: 'Fresh'),
    _system('OPEN', 'Open'),
    _system('WAITING_CUSTOMER', 'Waiting on customer', visible: false),
    _system('WAITING_INTERNAL', 'Waiting internally'),
    _system('RESOLVED', 'Resolved', terminal: true),
    _system('CLOSED', 'Closed', terminal: true),
  ];
  List<Map<String, dynamic>> states = [
    _state(3, 'Waiting for payment'),
    _state(4, 'Quote sent', color: '#7c3aed', base: 'OPEN'),
    _state(5, 'Old label', active: false),
  ];
  Map<int, int> counts = {3: 4, 4: 0};
  Set<int> allowed = {};
  List<Map<String, dynamic>> markers = [
    _marker(1, 'Sale done', primary: true, count: 3),
    _marker(2, 'Follow-up booked', team: 1, teamName: 'Sales', count: 0),
    _marker(3, 'Confirmed', team: 2, teamName: 'Support', primary: true),
    _marker(4, 'Retired', active: false),
  ];
  int _next = 20;

  /// Refuses the next write with this, once.
  ResponseBody Function()? refuse;

  /// Reads of these paths fail with a server error until taken out.
  final failReads = <String>{};

  /// While set, every read waits for it.
  Completer<void>? hold;

  final requests = <RequestOptions>[];

  List<Object?> bodies(String method, String path) => [
    for (final r in requests)
      if (r.method == method && r.path == path) r.data,
  ];

  bool _archivedAsked(RequestOptions o) =>
      o.queryParameters['include_archived'] == 'true';

  Map<String, dynamic> _policy() => {
    'restricted': allowed.isNotEmpty,
    'allowed_team_ids': ([...allowed]..sort()),
    'teams': [
      {
        'id': 1,
        'name': 'Sales',
        'is_active': true,
        'is_system_default': false,
        'is_allowed': allowed.contains(1),
      },
      {
        'id': 2,
        'name': 'Support',
        'is_active': true,
        'is_system_default': false,
        'is_allowed': allowed.contains(2),
      },
      {
        'id': 9,
        'name': 'Global',
        'is_active': true,
        'is_system_default': true,
        'is_allowed': allowed.contains(9),
      },
    ],
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? _,
    Future<void>? _,
  ) async {
    requests.add(o);
    final path = o.path;
    final method = o.method;
    if (method == 'GET') {
      await hold?.future;
      if (failReads.contains(path)) return error(500, 'Server error.');
    }
    if (method != 'GET' && refuse != null) {
      final fail = refuse!;
      refuse = null;
      return fail();
    }

    // Built-in states.
    if (path == '/conversation-states/system/') {
      if (method == 'PATCH') {
        final body = Map<String, dynamic>.from(o.data as Map);
        if (body['hidden'] case final List hidden) {
          if (hidden.contains('RESOLVED') && hidden.contains('CLOSED')) {
            return error(400, 'One way to finish a conversation must stay.');
          }
          system = [
            for (final s in system)
              {...s, 'is_visible': !hidden.contains(s['status'])},
          ];
        }
        if (body['labels'] case final Map labels) {
          system = [
            for (final s in system)
              {
                ...s,
                'custom_label': labels[s['status']] ?? '',
                'label': (labels[s['status']] as String?)?.isNotEmpty == true
                    ? labels[s['status']]
                    : s['default_label'],
              },
          ];
        }
      }
      return _json(system);
    }
    if (path == '/conversation-states/distribution/') {
      return _json({
        'system': [],
        'custom': [
          for (final e in counts.entries) {'id': e.key, 'count': e.value},
        ],
        'total': 10,
      });
    }
    if (path == '/conversation-states/resolve-policy/') {
      if (method == 'PUT') {
        allowed = {
          ...((o.data as Map)['allowed_team_ids'] as List).cast<int>(),
        };
      }
      return _json(_policy());
    }
    // Custom states.
    if (path == '/conversation-states/') {
      if (method == 'POST') {
        final body = Map<String, dynamic>.from(o.data as Map);
        final created = _state(
          _next++,
          body['label'] as String,
          color: body['color'] as String,
          base: body['base_status'] as String,
        );
        states = [...states, created];
        return _json(created, 201);
      }
      return _json([
        for (final s in states)
          if (s['is_active'] == true || _archivedAsked(o)) s,
      ]);
    }
    final state = RegExp(r'^/conversation-states/(\d+)/$').firstMatch(path);
    if (state != null) {
      final id = int.parse(state.group(1)!);
      final i = states.indexWhere((s) => s['id'] == id);
      if (method == 'PATCH') {
        states = [...states]
          ..[i] = {...states[i], ...Map<String, dynamic>.from(o.data as Map)};
        return _json(states[i]);
      }
      if (method == 'DELETE') {
        states = [...states]..[i] = {...states[i], 'is_active': false};
        return ResponseBody.fromString('', 204);
      }
    }
    final stateRestore = RegExp(
      r'^/conversation-states/(\d+)/restore/$',
    ).firstMatch(path);
    if (stateRestore != null) {
      final id = int.parse(stateRestore.group(1)!);
      final i = states.indexWhere((s) => s['id'] == id);
      states = [...states]..[i] = {...states[i], 'is_active': true};
      return _json(states[i]);
    }
    // Markers.
    if (path == '/conversation-markers/') {
      if (method == 'POST') {
        final body = Map<String, dynamic>.from(o.data as Map);
        final team = body['team'] as int?;
        final created = _marker(
          _next++,
          body['label'] as String,
          team: team,
          teamName: team == 1 ? 'Sales' : (team == 2 ? 'Support' : ''),
          color: body['color'] as String,
          primary: body['is_primary'] as bool,
        );
        markers = [...markers, created];
        return _json(created, 201);
      }
      return _json([
        for (final m in markers)
          if (m['is_active'] == true || _archivedAsked(o)) m,
      ]);
    }
    final marker = RegExp(r'^/conversation-markers/(\d+)/$').firstMatch(path);
    if (marker != null) {
      final id = int.parse(marker.group(1)!);
      final i = markers.indexWhere((m) => m['id'] == id);
      if (method == 'PATCH') {
        markers = [...markers]
          ..[i] = {...markers[i], ...Map<String, dynamic>.from(o.data as Map)};
        return _json(markers[i]);
      }
      if (method == 'DELETE') {
        markers = [...markers]..[i] = {...markers[i], 'is_active': false};
        return ResponseBody.fromString('', 204);
      }
    }
    final markerRestore = RegExp(
      r'^/conversation-markers/(\d+)/restore/$',
    ).firstMatch(path);
    if (markerRestore != null) {
      final id = int.parse(markerRestore.group(1)!);
      final i = markers.indexWhere((m) => m['id'] == id);
      markers = [...markers]..[i] = {...markers[i], 'is_active': true};
      return _json(markers[i]);
    }
    if (path == '/teams/') {
      return _json({
        'count': 3,
        'next': null,
        'results': [
          {'id': 1, 'name': 'Sales', 'is_active': true, 'member_count': 2},
          {'id': 2, 'name': 'Support', 'is_active': true, 'member_count': 1},
          {'id': 4, 'name': 'Old', 'is_active': false, 'member_count': 0},
        ],
      });
    }
    if (path == '/customer-fields/') return _json(<Object>[]);
    if (path == '/saved-replies/') {
      return _json({'count': 0, 'next': null, 'results': []});
    }
    if (path.contains('saved-reply-categories')) return _json(<Object>[]);
    return _json(<String, dynamic>{});
  }

  static ResponseBody _json(Object? body, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  static ResponseBody error(int status, String message, {Object? details}) =>
      _json({
        'error': {
          'code': 'refused',
          'message': message,
          'details': ?details,
        },
      }, status);

  @override
  void close({bool force = false}) {}
}

Employee _me({
  bool teamManage = true,
  bool markers = true,
  bool teamFirst = false,
  Set<String> extra = const {},
}) => Employee(
  id: 1,
  email: 'boss@acme.test',
  fullName: 'Sara Supervisor',
  initials: 'SS',
  role: 'ADMIN',
  roleDisplay: 'Admin',
  availability: 'ONLINE',
  permissions: {
    Perm.conversationView,
    Perm.conversationReply,
    Perm.customerView,
    if (teamManage) Perm.teamManage,
    ...extra,
  },
  visibilityScope: 'ALL',
  conversationMarkersEnabled: markers,
  teamFirstAssignmentEnabled: teamFirst,
);

Future<void> _pump(
  WidgetTester tester,
  _Server server, {
  Widget home = const Scaffold(body: ConversationStatesSettings()),
  Employee? me,
  Locale locale = const Locale('en'),
  Size size = const Size(430, 2400),
  bool settle = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final client = ApiClient.create(cookieJar: CookieJar());
  client.raw.httpClientAdapter = server;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        cookieJarProvider.overrideWithValue(CookieJar()),
        apiClientProvider.overrideWithValue(client),
        currentEmployeeProvider.overrideWithValue(me ?? _me()),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  // A read held open keeps a spinner turning: nothing would settle.
  settle ? await tester.pumpAndSettle() : await tester.pump();
}

Finder _k(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _menu(WidgetTester tester, String menu, String item) async {
  await _tap(tester, _k(menu));
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

const _markersPage = Scaffold(body: TeamMarkersSettings());

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // =========================================================================
  // Navigation
  // =========================================================================

  group('More — sub-tabs', () {
    Future<void> openMore(WidgetTester tester) async {
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
    }

    testWidgets('with team.manage and markers on: all four, plus export when '
        'allowed; each opens its own section', (tester) async {
      await _pump(
        tester,
        _Server(),
        home: const SettingsScreen(),
        me: _me(extra: {Perm.crmExport}),
      );
      await openMore(tester);
      for (final id in [
        'customer-fields',
        'saved-replies',
        'conversation-states',
        'team-markers',
        'export-data',
      ]) {
        expect(find.byKey(Key('more-tab-$id')), findsOneWidget, reason: id);
      }
      await _tap(tester, find.byKey(const Key('more-tab-conversation-states')));
      expect(_k('conversationStatesSettings'), findsOneWidget);
      expect(_k('teamMarkersSettings'), findsNothing);

      await _tap(tester, find.byKey(const Key('more-tab-team-markers')));
      expect(_k('teamMarkersSettings'), findsOneWidget);
      expect(_k('conversationStatesSettings'), findsNothing);
    });

    testWidgets('without team.manage: no states and no markers', (
      tester,
    ) async {
      await _pump(
        tester,
        _Server(),
        home: const SettingsScreen(),
        me: _me(teamManage: false),
      );
      await openMore(tester);
      expect(find.byKey(const Key('more-tab-conversation-states')), findsNothing);
      expect(find.byKey(const Key('more-tab-team-markers')), findsNothing);
      expect(find.byKey(const Key('more-tab-customer-fields')), findsOneWidget);
    });

    testWidgets('markers off for the organization: no Team markers', (
      tester,
    ) async {
      await _pump(
        tester,
        _Server(),
        home: const SettingsScreen(),
        me: _me(markers: false),
      );
      await openMore(tester);
      expect(
        find.byKey(const Key('more-tab-conversation-states')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('more-tab-team-markers')), findsNothing);
    });

    testWidgets('team.manage alone is enough to see the More tab', (
      tester,
    ) async {
      await _pump(
        tester,
        _Server(),
        home: const SettingsScreen(),
        me: Employee(
          id: 1,
          email: 'x@acme.test',
          fullName: 'X',
          initials: 'X',
          role: 'SUPERVISOR',
          roleDisplay: 'Supervisor',
          availability: 'ONLINE',
          permissions: const {Perm.teamManage},
          visibilityScope: 'ALL',
        ),
      );
      expect(find.text('More'), findsOneWidget);
      await openMore(tester);
      // The only section: no sub-tab bar, straight to it.
      expect(find.byKey(const Key('more-section-tabs')), findsNothing);
      expect(_k('conversationStatesSettings'), findsOneWidget);
    });
  });

  // =========================================================================
  // Conversation states
  // =========================================================================

  group('Conversation states — built-in', () {
    testWidgets('each built-in state, its own name, the default, hidden', (
      tester,
    ) async {
      await _pump(tester, _Server());
      expect(find.text('BUILT-IN STATES'), findsOneWidget);
      expect(
        find.descendant(of: _k('systemState_NEW'), matching: find.text('Fresh')),
        findsOneWidget,
      );
      expect(find.text('Default: New'), findsOneWidget);
      expect(_k('systemStateHidden_WAITING_CUSTOMER'), findsOneWidget);
      expect(_k('systemStateHidden_OPEN'), findsNothing);
    });

    testWidgets('hiding sends the complete hidden set', (tester) async {
      final server = _Server();
      await _pump(tester, server);
      await _menu(tester, 'systemStateMenu_OPEN', 'Hide');
      final hidden =
          (server.bodies('PATCH', '/conversation-states/system/').single!
                  as Map)['hidden']
              as List;
      expect(hidden.toSet(), {'WAITING_CUSTOMER', 'OPEN'});
      expect(_k('systemStateHidden_OPEN'), findsOneWidget);
    });

    testWidgets('showing takes it out of the set', (tester) async {
      final server = _Server();
      await _pump(tester, server);
      await _menu(tester, 'systemStateMenu_WAITING_CUSTOMER', 'Show');
      expect(server.bodies('PATCH', '/conversation-states/system/').single, {
        'hidden': <String>[],
      });
      expect(_k('systemStateHidden_WAITING_CUSTOMER'), findsNothing);
    });

    testWidgets('renaming sends every name the organization has given', (
      tester,
    ) async {
      final server = _Server();
      await _pump(tester, server);
      await _menu(tester, 'systemStateMenu_OPEN', 'Rename');
      expect(_k('systemStateRenameDialog'), findsOneWidget);
      await tester.enterText(_k('systemStateRenameField'), ' Active ');
      await _tap(tester, _k('systemStateRenameSave'));

      expect(server.bodies('PATCH', '/conversation-states/system/').single, {
        'labels': {'NEW': 'Fresh', 'OPEN': 'Active'},
      });
      expect(
        find.descendant(of: _k('systemState_OPEN'), matching: find.text('Active')),
        findsOneWidget,
      );
    });

    testWidgets('restoring the default name sends it empty', (tester) async {
      final server = _Server();
      await _pump(tester, server);
      await _menu(tester, 'systemStateMenu_NEW', 'Restore default name');
      expect(server.bodies('PATCH', '/conversation-states/system/').single, {
        'labels': {'NEW': ''},
      });
      expect(find.text('Default: New'), findsNothing);
    });

    testWidgets('the server refusing the last way out is said', (
      tester,
    ) async {
      final server = _Server()
        ..system = [
          for (final s in _Server().system)
            if (s['status'] == 'RESOLVED') {...s, 'is_visible': false} else s,
        ];
      await _pump(tester, server);
      await _menu(tester, 'systemStateMenu_CLOSED', 'Hide');
      expect(_k('systemStatesError'), findsOneWidget);
      expect(
        find.text('One way to finish a conversation must stay.'),
        findsOneWidget,
      );
      expect(_k('systemStateHidden_CLOSED'), findsNothing);
    });
  });

  group('Conversation states — your states', () {
    testWidgets('each with its base status and how many are in it', (
      tester,
    ) async {
      await _pump(tester, _Server());
      final row = _k('customStateSetting_3');
      expect(
        find.descendant(of: row, matching: find.text('Waiting for payment')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('Waiting on customer')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('4 conversations')),
        findsOneWidget,
      );
      // Archived ones only on request.
      expect(_k('customStateSetting_5'), findsNothing);
    });

    testWidgets('show archived: asked for, shown, and restorable', (
      tester,
    ) async {
      final server = _Server();
      await _pump(tester, server);
      await _tap(tester, _k('statesShowArchived'));
      expect(
        server.requests.any(
          (r) =>
              r.path == '/conversation-states/' &&
              r.queryParameters['include_archived'] == 'true',
        ),
        isTrue,
      );
      expect(_k('customStateArchived_5'), findsOneWidget);

      await _tap(tester, _k('customStateRestore_5'));
      expect(server.bodies('POST', '/conversation-states/5/restore/'), [null]);
      expect(_k('customStateArchived_5'), findsNothing);
    });

    testWidgets('archive asks first, then archives', (tester) async {
      final server = _Server();
      await _pump(tester, server);
      await _menu(tester, 'customStateMenu_3', 'Archive');
      expect(_k('stateArchiveDialog'), findsOneWidget);
      expect(
        find.descendant(
          of: _k('stateArchiveDialog'),
          matching: find.textContaining('4 conversations'),
        ),
        findsOneWidget,
      );
      await _tap(tester, _k('stateArchiveConfirm'));
      expect(
        server.requests.where(
          (r) => r.method == 'DELETE' && r.path == '/conversation-states/3/',
        ),
        hasLength(1),
      );
      expect(_k('customStateSetting_3'), findsNothing);
    });

    testWidgets('rename and recolour keep the state itself', (tester) async {
      final server = _Server();
      await _pump(tester, server);
      await _menu(tester, 'customStateMenu_4', 'Rename');
      await tester.enterText(_k('customStateNameField'), 'Quote out');
      await _tap(tester, _k('customStateColor_#dc2626'));
      await _tap(tester, _k('customStateSubmit'));
      expect(server.bodies('PATCH', '/conversation-states/4/').single, {
        'label': 'Quote out',
        'color': '#dc2626',
      });
      expect(find.text('Quote out'), findsOneWidget);
    });

    testWidgets('Add state: "Create" — made, listed, applied to nothing', (
      tester,
    ) async {
      final server = _Server();
      await _pump(tester, server);
      await _tap(tester, _k('statesAdd'));
      expect(find.text('Create'), findsOneWidget);
      expect(find.text('Create and apply'), findsNothing);
      await tester.enterText(_k('customStateNameField'), 'On hold');
      await _tap(tester, _k('customStateSubmit'));

      expect(server.bodies('POST', '/conversation-states/').single, {
        'label': 'On hold',
        'color': '#2563eb',
        'base_status': 'OPEN',
      });
      expect(
        server.requests.where((r) => r.path.contains('/status/')),
        isEmpty,
      );
      expect(find.text('On hold'), findsOneWidget);
    });

    testWidgets('a refused archive is said, and the state stays', (
      tester,
    ) async {
      final server = _Server()
        ..refuse = () => _Server.error(403, 'Forbidden.');
      await _pump(tester, server);
      await _menu(tester, 'customStateMenu_3', 'Archive');
      await _tap(tester, _k('stateArchiveConfirm'));
      expect(
        find.text("You don't have permission to manage conversation states."),
        findsOneWidget,
      );
      expect(_k('customStateSetting_3'), findsOneWidget);
    });

    testWidgets('loading, then the states', (tester) async {
      final server = _Server()..hold = Completer<void>();
      await _pump(tester, server, settle: false);
      expect(find.byType(LoadingState), findsWidgets);
      expect(find.text('Waiting for payment'), findsNothing);

      server.hold!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(LoadingState), findsNothing);
      expect(find.text('Waiting for payment'), findsOneWidget);
    });

    testWidgets('a failed read offers to try again; the rest still shows', (
      tester,
    ) async {
      final server = _Server()..failReads.add('/conversation-states/');
      await _pump(tester, server);
      expect(find.text('Something went wrong'), findsOneWidget);
      // The built-in states came back, and are shown.
      expect(_k('systemState_OPEN'), findsOneWidget);

      server.failReads.clear();
      await _tap(tester, find.text('Try again'));
      expect(find.text('Something went wrong'), findsNothing);
      expect(find.text('Waiting for payment'), findsOneWidget);
    });

    testWidgets('none of your own yet', (tester) async {
      await _pump(tester, _Server()..states = []);
      expect(_k('customStatesEmpty'), findsOneWidget);
    });
  });

  group('Conversation states — who may resolve', () {
    testWidgets('only in a team-first organization', (tester) async {
      await _pump(tester, _Server());
      expect(_k('resolvePolicy'), findsNothing);
      expect(find.text('WHO MAY RESOLVE'), findsNothing);
    });

    testWidgets('choosing a team sends the complete set; removing the '
        'restriction sends none', (tester) async {
      final server = _Server();
      await _pump(tester, server, me: _me(teamFirst: true));
      expect(find.text('No restriction'), findsOneWidget);
      // The organization-wide team is called "Global" here: said once.
      expect(
        find.descendant(of: _k('resolveTeam_9'), matching: find.text('Global')),
        findsOneWidget,
      );

      await _tap(tester, _k('resolveTeam_2'));
      expect(
        server.bodies('PUT', '/conversation-states/resolve-policy/').last,
        {
          'allowed_team_ids': [2],
        },
      );
      await _tap(tester, _k('resolveTeam_1'));
      expect(
        server.bodies('PUT', '/conversation-states/resolve-policy/').last,
        {
          'allowed_team_ids': [1, 2],
        },
      );
      expect(
        find.textContaining('Only conversations owned by the selected teams'),
        findsOneWidget,
      );

      await _tap(tester, _k('resolveClear'));
      expect(
        server.bodies('PUT', '/conversation-states/resolve-policy/').last,
        {'allowed_team_ids': <int>[]},
      );
      expect(find.text('No restriction'), findsOneWidget);
    });
  });

  testWidgets('Conversation states in Arabic, right to left', (tester) async {
    await _pump(tester, _Server(), locale: const Locale('ar'));
    expect(find.text('حالات المحادثات'), findsOneWidget);
    expect(find.text('الحالات الأساسية'), findsOneWidget);
    expect(find.text('حالاتك'), findsOneWidget);
    expect(find.text('إضافة حالة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(_k('systemState_NEW'))),
      TextDirection.rtl,
    );
    // Built-in states go by the app's Arabic names — the ones its status
    // menus use — unless the organization named them itself.
    expect(
      find.descendant(of: _k('systemState_OPEN'), matching: find.text('Open')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: _k('systemState_OPEN'),
        matching: find.text('مفتوحة'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _k('systemState_NEW'), matching: find.text('Fresh')),
      findsOneWidget,
    );
    expect(find.textContaining('New'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Conversation states fit a 320pt phone', (tester) async {
    await _pump(
      tester,
      _Server(),
      size: const Size(320, 2400),
      me: _me(teamFirst: true),
    );
    expect(tester.takeException(), isNull);
  });

  // =========================================================================
  // Team markers
  // =========================================================================

  group('Team markers', () {
    testWidgets('grouped as the web groups them, with what each is', (
      tester,
    ) async {
      await _pump(tester, _Server(), home: _markersPage);
      final everyone = tester.getTopLeft(_k('markerGroup_everyone')).dy;
      final sales = tester.getTopLeft(_k('markerGroup_1')).dy;
      final support = tester.getTopLeft(_k('markerGroup_2')).dy;
      expect(everyone < sales && sales < support, isTrue);
      expect(find.text('EVERYONE'), findsOneWidget);
      expect(find.text('SALES'), findsOneWidget);

      expect(_k('markerPrimary_1'), findsOneWidget);
      expect(_k('markerPrimary_2'), findsNothing);
      expect(
        find.descendant(
          of: _k('markerSetting_1'),
          matching: find.text('3 conversations'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: _k('markerSetting_2'),
          matching: find.text('Not used yet'),
        ),
        findsOneWidget,
      );
      expect(_k('markerSetting_4'), findsNothing);
    });

    testWidgets('a marker for everyone: the documented body', (tester) async {
      final server = _Server();
      await _pump(tester, server, home: _markersPage);
      await _tap(tester, _k('markersAdd'));
      expect(find.text('New marker'), findsOneWidget);
      await tester.enterText(_k('markerNameField'), 'Paid');
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(_k('markerPreviewText')).data, 'Paid');
      await _tap(tester, _k('markerSave'));

      expect(server.bodies('POST', '/conversation-markers/').single, {
        'label': 'Paid',
        'color': '#64748b',
        'team': null,
        'is_primary': false,
      });
      expect(find.text('Marker added.'), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);
    });

    testWidgets('a marker for one team needs the team, then sends it', (
      tester,
    ) async {
      final server = _Server();
      await _pump(tester, server, home: _markersPage);
      await _tap(tester, _k('markersAdd'));
      await tester.enterText(_k('markerNameField'), 'Callback');
      await _tap(tester, find.text('One team'));
      // The main-button switch now speaks of the team.
      expect(
        find.text('Show as the main conversation button for this team'),
        findsOneWidget,
      );
      await _tap(tester, _k('markerSave'));
      expect(find.text('Choose a team.'), findsOneWidget);
      expect(server.bodies('POST', '/conversation-markers/'), isEmpty);

      await _tap(tester, _k('markerTeamField'));
      // Archived teams are not offered.
      expect(find.text('Old'), findsNothing);
      await tester.tap(find.text('Support').last);
      await tester.pumpAndSettle();
      await _tap(tester, _k('markerPrimary'));
      await _tap(tester, _k('markerColor_#7c3aed'));
      await _tap(tester, _k('markerSave'));

      expect(server.bodies('POST', '/conversation-markers/').single, {
        'label': 'Callback',
        'color': '#7c3aed',
        'team': 2,
        'is_primary': true,
      });
    });

    for (final (width, rows) in [(390.0, 1), (360.0, 1), (320.0, 2)]) {
      testWidgets('colours at ${width.toInt()}pt: $rows even row(s)', (
        tester,
      ) async {
        await _pump(
          tester,
          _Server(),
          home: _markersPage,
          size: Size(width, 1200),
        );
        await _tap(tester, _k('markersAdd'));
        final tops = <double, int>{};
        for (final hex in customStateColors) {
          final top = tester.getTopLeft(_k('markerColor_$hex')).dy;
          tops[top] = (tops[top] ?? 0) + 1;
        }
        expect(tops, hasLength(rows));
        expect(tops.values.toSet(), {customStateColors.length ~/ rows});
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a name is required', (tester) async {
      final server = _Server();
      await _pump(tester, server, home: _markersPage);
      await _tap(tester, _k('markersAdd'));
      await _tap(tester, _k('markerSave'));
      expect(find.text('Give the marker a name.'), findsOneWidget);
      expect(server.bodies('POST', '/conversation-markers/'), isEmpty);
    });

    testWidgets('editing: name, colour, main button — the team stays', (
      tester,
    ) async {
      final server = _Server();
      await _pump(tester, server, home: _markersPage);
      await _menu(tester, 'markerMenu_2', 'Edit');
      expect(find.text('Edit marker'), findsOneWidget);
      expect(_k('markerScope'), findsNothing);
      await tester.enterText(_k('markerNameField'), 'Follow-up set');
      await _tap(tester, _k('markerPrimary'));
      await _tap(tester, _k('markerSave'));

      expect(server.bodies('PATCH', '/conversation-markers/2/').single, {
        'label': 'Follow-up set',
        'color': '#16a34a',
        'is_primary': true,
      });
      expect(find.text('Marker saved.'), findsOneWidget);
      expect(_k('markerPrimary_2'), findsOneWidget);
    });

    testWidgets('the server\'s reason is shown in the form', (tester) async {
      final server = _Server()
        ..refuse = () => _Server.error(
          400,
          'Invalid.',
          details: {
            'label': ['A marker with this name already exists.'],
          },
        );
      await _pump(tester, server, home: _markersPage);
      await _tap(tester, _k('markersAdd'));
      await tester.enterText(_k('markerNameField'), 'Sale done');
      await _tap(tester, _k('markerSave'));
      expect(_k('markerFormError'), findsOneWidget);
      expect(
        find.text('A marker with this name already exists.'),
        findsOneWidget,
      );
      expect(_k('markerForm'), findsOneWidget);
    });

    testWidgets('archive asks first; show archived restores', (tester) async {
      final server = _Server();
      await _pump(tester, server, home: _markersPage);
      await _menu(tester, 'markerMenu_1', 'Archive');
      expect(_k('markerArchiveDialog'), findsOneWidget);
      await _tap(tester, _k('markerArchiveConfirm'));
      expect(
        server.requests.where(
          (r) => r.method == 'DELETE' && r.path == '/conversation-markers/1/',
        ),
        hasLength(1),
      );
      expect(find.text('Marker archived.'), findsOneWidget);
      expect(_k('markerSetting_1'), findsNothing);

      await _tap(tester, _k('markersShowArchived'));
      expect(_k('markerArchived_1'), findsOneWidget);
      await _tap(tester, _k('markerRestore_1'));
      expect(server.bodies('POST', '/conversation-markers/1/restore/'), [null]);
      expect(_k('markerArchived_1'), findsNothing);
    });

    testWidgets('a failed read offers to try again', (tester) async {
      final server = _Server()..failReads.add('/conversation-markers/');
      await _pump(tester, server, home: _markersPage);
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(_k('markerSetting_1'), findsNothing);

      server.failReads.clear();
      await _tap(tester, find.text('Try again'));
      expect(_k('markerSetting_1'), findsOneWidget);
    });

    testWidgets('loading, then the markers', (tester) async {
      final server = _Server()..hold = Completer<void>();
      await _pump(tester, server, home: _markersPage, settle: false);
      expect(find.byType(LoadingState), findsOneWidget);
      server.hold!.complete();
      await tester.pumpAndSettle();
      expect(_k('markerSetting_1'), findsOneWidget);
    });

    testWidgets('no markers yet', (tester) async {
      await _pump(tester, _Server()..markers = [], home: _markersPage);
      expect(_k('markersEmpty'), findsOneWidget);
      expect(find.text('No markers yet.'), findsOneWidget);
    });

    testWidgets('Arabic, right to left, and a 320pt phone', (tester) async {
      await _pump(
        tester,
        _Server(),
        home: _markersPage,
        locale: const Locale('ar'),
        size: const Size(320, 2000),
      );
      expect(find.text('علامات الفرق'), findsOneWidget);
      expect(find.text('الزر الرئيسي'), findsWidgets);
      expect(
        Directionality.of(tester.element(_k('markerSetting_1'))),
        TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
