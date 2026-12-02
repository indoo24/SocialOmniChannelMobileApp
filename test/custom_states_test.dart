/// The organization's own conversation states on mobile: listed under the
/// built-in statuses in the conversation sheet, chosen with
/// `custom_state_id`, created ("Create and apply"), renamed and archived —
/// `GET|POST /conversation-states/`, `PATCH|DELETE /conversation-states/{id}/`
/// and `POST /conversations/{id}/status/`.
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
import 'package:scenario_mobile/core/models/conversation_state.dart';
import 'package:scenario_mobile/core/models/employee.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/core/widgets/badges.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/conversations/conversation_repository.dart';
import 'package:scenario_mobile/features/directory/directory_repository.dart';
import 'package:scenario_mobile/features/messages/conversation_screen.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';

// ---------------------------------------------------------------------------
// Backend
// ---------------------------------------------------------------------------

Map<String, dynamic> _state(
  int id,
  String label, {
  String color = '#ca8a04',
  String base = 'WAITING_CUSTOMER',
  bool active = true,
  int count = 0,
}) => {
  'id': id,
  'slug': label.toLowerCase().replaceAll(' ', '-'),
  'label': label,
  'color': color,
  'base_status': base,
  'is_active': active,
  'display_order': id,
  'conversation_count': count,
};

class _Server implements HttpClientAdapter {
  _Server({this.customStateId});

  String status = 'OPEN';

  /// The state the conversation is in, if any.
  int? customStateId;

  List<Map<String, dynamic>> states = [
    _state(3, 'Waiting for payment', count: 4),
    _state(4, 'Quote sent', color: '#7c3aed', base: 'OPEN'),
    _state(5, 'Old label', active: false),
  ];
  int _nextId = 10;

  /// Refuses `POST /conversation-states/` with this instead.
  ResponseBody Function()? createFailure;

  /// Answers `GET /conversation-states/` with this instead.
  ResponseBody Function()? listFailure;

  /// Holds `POST /conversation-states/` until completed.
  Completer<void>? holdCreate;

  final requests = <RequestOptions>[];

  List<RequestOptions> sent(String method, String path) => [
    for (final r in requests)
      if (r.method == method && r.path == path) r,
  ];

  Map<String, dynamic>? get _current => customStateId == null
      ? null
      : states.firstWhere((s) => s['id'] == customStateId);

  Map<String, dynamic> conversation() => {
    'id': 42,
    'customer': {'id': 7, 'display_name': 'Indoo', 'phone': '01124868273'},
    'provider': 'WHATSAPP',
    'channel_name': 'Scenario DM',
    'status': status,
    'priority': 'NORMAL',
    'unread_count': 0,
    'last_customer_message_at': DateTime.now()
        .toUtc()
        .subtract(const Duration(minutes: 2))
        .toIso8601String(),
    'custom_state': _current == null
        ? null
        : {
            'id': _current!['id'],
            'label': _current!['label'],
            'color': _current!['color'],
            'base_status': _current!['base_status'],
            'is_active': _current!['is_active'],
          },
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(o);
    final path = o.path;
    final method = o.method;
    if (path == '/conversation-states/' && method == 'GET') {
      if (listFailure case final fail?) return fail();
      return _json(states);
    }
    if (path == '/conversation-states/' && method == 'POST') {
      if (holdCreate case final gate?) await gate.future;
      if (createFailure case final fail?) return fail();
      final body = Map<String, dynamic>.from(o.data as Map);
      final created = _state(
        _nextId++,
        body['label'] as String,
        color: body['color'] as String,
        base: body['base_status'] as String,
      );
      states = [...states, created];
      return _json(created, 201);
    }
    final one = RegExp(r'^/conversation-states/(\d+)/$').firstMatch(path);
    if (one != null) {
      final id = int.parse(one.group(1)!);
      final i = states.indexWhere((s) => s['id'] == id);
      if (method == 'PATCH') {
        final body = Map<String, dynamic>.from(o.data as Map);
        states = [...states]..[i] = {...states[i], ...body};
        return _json(states[i]);
      }
      if (method == 'DELETE') {
        states = [...states]..[i] = {...states[i], 'is_active': false};
        return ResponseBody.fromString('', 204);
      }
    }
    if (path == '/conversations/42/status/' && method == 'POST') {
      final body = Map<String, dynamic>.from(o.data as Map);
      if (body.containsKey('status') == body.containsKey('custom_state_id')) {
        return _json({
          'error': {'code': 'invalid', 'message': 'Send exactly one.'},
        }, 400);
      }
      if (body['custom_state_id'] case final int id) {
        customStateId = id;
        status = states.firstWhere((s) => s['id'] == id)['base_status'];
      } else {
        customStateId = null;
        status = body['status'] as String;
      }
      return _json(conversation());
    }
    if (path == '/conversations/42/intelligence/') return _json(null);
    if (path == '/conversations/42/') return _json(conversation());
    if (path.contains('/messages/')) return _json({'results': []});
    if (path.contains('/notes/')) return _json(<Object>[]);
    if (path.contains('/orders/')) return _json({'results': []});
    if (path.contains('/facts/')) return _json(<Object>[]);
    if (path.contains('/fields/')) return _json(<Object>[]);
    if (path.contains('/categories/')) return _json(<Object>[]);
    if (path.contains('/conversations/')) return _json({'results': []});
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

  static ResponseBody error(int status, String message) => _json({
    'error': {'code': 'refused', 'message': message},
  }, status);

  @override
  void close({bool force = false}) {}
}

const _admin = {
  Perm.conversationView,
  Perm.conversationReply,
  Perm.conversationChangeStatus,
  Perm.teamView,
  Perm.teamManage,
};

Employee _me({Set<String> permissions = _admin}) => Employee(
  id: 1,
  email: 'boss@acme.test',
  fullName: 'Sara Supervisor',
  initials: 'SS',
  role: 'ADMIN',
  roleDisplay: 'Admin',
  availability: 'ONLINE',
  permissions: permissions,
  visibilityScope: 'ALL',
);

ApiClient _client(_Server server) {
  final client = ApiClient.create(cookieJar: CookieJar());
  client.raw.httpClientAdapter = server;
  return client;
}

Future<void> _pump(
  WidgetTester tester,
  _Server server, {
  Employee? me,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(430, 3400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(_client(server)),
        currentEmployeeProvider.overrideWithValue(me ?? _me()),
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
  await tester.pumpAndSettle();
}

Finder _k(String key) => find.byKey(ValueKey(key));

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(_k('conversation_header_more_button'));
  await tester.pumpAndSettle();
}

Future<void> _tapIn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

bool _chipSelected(WidgetTester tester, Finder chip) => tester
    .widget<Semantics>(
      find.descendant(of: chip, matching: find.byType(Semantics)).first,
    )
    .properties
    .selected!;

Future<void> _openForm(WidgetTester tester) async {
  await _openSheet(tester);
  await _tapIn(tester, _k('customStateCreate'));
  expect(_k('customStateForm'), findsOneWidget);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('contract', () {
    test('a state, and a conversation in one', () {
      final state = ConversationCustomState.fromJson(
        _state(3, 'Waiting for payment', count: 4),
      );
      expect(state.label, 'Waiting for payment');
      expect(state.color, '#ca8a04');
      expect(state.baseStatus, 'WAITING_CUSTOMER');
      expect(state.conversationCount, 4);
      expect(state.isActive, isTrue);

      final server = _Server(customStateId: 3)..status = 'WAITING_CUSTOMER';
      final conversation = Conversation.fromJson(server.conversation());
      expect(conversation.customState?.label, 'Waiting for payment');
      expect(conversation.status, 'WAITING_CUSTOMER');

      // A plain built-in status: no state.
      expect(
        Conversation.fromJson(_Server().conversation()).customState,
        isNull,
      );
      // Setting a built-in status here ends it.
      expect(
        conversation
            .copyWith(status: 'OPEN', clearCustomState: true)
            .customState,
        isNull,
      );
      expect(conversation.copyWith(unreadCount: 0).customState?.id, 3);
    });

    test('the documented requests', () async {
      final server = _Server();
      final directory = DirectoryRepository(_client(server));
      final conversations = ConversationRepository(_client(server));

      final list = await directory.conversationStates();
      expect(list.map((s) => s.id), [3, 4, 5]);
      final created = await directory.createConversationState(
        label: 'On hold',
        color: '#059669',
        baseStatus: 'WAITING_INTERNAL',
      );
      await directory.updateConversationState(
        created.id,
        label: 'Paused',
        color: '#dc2626',
      );
      await directory.archiveConversationState(created.id);
      final applied = await conversations.setCustomState(42, 4);

      expect(server.sent('POST', '/conversation-states/').single.data, {
        'label': 'On hold',
        'color': '#059669',
        'base_status': 'WAITING_INTERNAL',
      });
      expect(
        server.sent('PATCH', '/conversation-states/${created.id}/').single.data,
        {'label': 'Paused', 'color': '#dc2626'},
      );
      expect(
        server.sent('DELETE', '/conversation-states/${created.id}/'),
        hasLength(1),
      );
      expect(server.sent('POST', '/conversations/42/status/').single.data, {
        'custom_state_id': 4,
      });
      expect(applied.customState?.label, 'Quote sent');
      expect(applied.status, 'OPEN');
    });

    testWidgets('the shown status is the state\'s word when there is one', (
      tester,
    ) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(
        ConversationBadges.statusOf(
          context,
          'WAITING_CUSTOMER',
          customLabel: 'Waiting for payment',
        ),
        ('Waiting for payment', BadgeTone.warning),
      );
      expect(
        ConversationBadges.statusOf(context, 'OPEN').$1,
        'Open',
      );
    });
  });

  group('the status selector', () {
    testWidgets('built-in statuses, then the organization\'s own — active '
        'ones only, in their own words', (tester) async {
      final server = _Server();
      await _pump(tester, server);
      await _openSheet(tester);

      for (final s in ['OPEN', 'WAITING_CUSTOMER', 'RESOLVED', 'CLOSED']) {
        expect(_k('status_chip_$s'), findsOneWidget);
      }
      expect(find.text('CUSTOM STATES'), findsOneWidget);
      expect(_k('custom_state_chip_3'), findsOneWidget);
      expect(find.text('Waiting for payment'), findsOneWidget);
      expect(_k('custom_state_chip_4'), findsOneWidget);
      // Archived: not offered.
      expect(_k('custom_state_chip_5'), findsNothing);
      expect(_chipSelected(tester, _k('status_chip_OPEN')), isTrue);
      expect(_chipSelected(tester, _k('custom_state_chip_4')), isFalse);
    });

    testWidgets('a conversation in a state: that state is chosen, not the '
        'built-in under it, and it is what the details say', (tester) async {
      final server = _Server(customStateId: 3)..status = 'WAITING_CUSTOMER';
      await _pump(tester, server);
      await _openSheet(tester);

      expect(_chipSelected(tester, _k('custom_state_chip_3')), isTrue);
      expect(
        _chipSelected(tester, _k('status_chip_WAITING_CUSTOMER')),
        isFalse,
      );
      // The details table (and the chip) say the state's own word.
      expect(find.text('Waiting for payment'), findsNWidgets(2));
    });

    testWidgets('choosing a state sends custom_state_id — and only it', (
      tester,
    ) async {
      final server = _Server();
      await _pump(tester, server);
      await _openSheet(tester);

      await _tapIn(tester, _k('custom_state_chip_3'));

      expect(server.sent('POST', '/conversations/42/status/').single.data, {
        'custom_state_id': 3,
      });
      expect(find.text('Status updated'), findsOneWidget);
      await _openSheet(tester);
      expect(_chipSelected(tester, _k('custom_state_chip_3')), isTrue);
    });

    testWidgets('a built-in status still sends status — and ends the state', (
      tester,
    ) async {
      final server = _Server(customStateId: 3)..status = 'WAITING_CUSTOMER';
      await _pump(tester, server);
      await _openSheet(tester);

      await _tapIn(tester, _k('status_chip_WAITING_CUSTOMER'));
      expect(server.sent('POST', '/conversations/42/status/').single.data, {
        'status': 'WAITING_CUSTOMER',
      });
      await _openSheet(tester);
      expect(_chipSelected(tester, _k('custom_state_chip_3')), isFalse);
      expect(
        _chipSelected(tester, _k('status_chip_WAITING_CUSTOMER')),
        isTrue,
      );
    });

    testWidgets('a conversation in an archived state still shows it', (
      tester,
    ) async {
      await _pump(tester, _Server(customStateId: 5));
      await _openSheet(tester);
      expect(_k('custom_state_chip_5'), findsOneWidget);
      expect(_chipSelected(tester, _k('custom_state_chip_5')), isTrue);
    });

    testWidgets('without team.manage: states to choose, nothing to create '
        'or manage', (tester) async {
      final perms = {..._admin}..remove(Perm.teamManage);
      await _pump(tester, _Server(), me: _me(permissions: perms));
      await _openSheet(tester);
      expect(_k('custom_state_chip_3'), findsOneWidget);
      expect(_k('customStateCreate'), findsNothing);
      expect(_k('customStateManage'), findsNothing);
    });

    testWidgets('without team.manage and no states: no group at all', (
      tester,
    ) async {
      final perms = {..._admin}..remove(Perm.teamManage);
      await _pump(
        tester,
        _Server()..states = [],
        me: _me(permissions: perms),
      );
      await _openSheet(tester);
      expect(_k('customStatesGroup'), findsNothing);
    });

    testWidgets('without change_status: no status selector (unchanged)', (
      tester,
    ) async {
      final perms = {..._admin}..remove(Perm.conversationChangeStatus);
      await _pump(tester, _Server(), me: _me(permissions: perms));
      await _openSheet(tester);
      expect(_k('status_chip_OPEN'), findsNothing);
      expect(_k('customStatesGroup'), findsNothing);
    });

    testWidgets('the list failing to load offers a retry', (tester) async {
      final server = _Server()
        ..listFailure = () => _Server.error(500, 'Down.');
      await _pump(tester, server);
      await _openSheet(tester);
      expect(_k('customStatesLoadFailed'), findsOneWidget);
      // The built-in statuses are unaffected.
      expect(_k('status_chip_OPEN'), findsOneWidget);

      server.listFailure = null;
      await _tapIn(tester, find.text('Try again'));
      expect(_k('custom_state_chip_3'), findsOneWidget);
    });
  });

  group('creating a state', () {
    testWidgets('the form: a name, "Behaves as" from the web\'s list, the '
        'palette, a live preview', (tester) async {
      await _pump(tester, _Server());
      await _openForm(tester);

      expect(find.text('New conversation state'), findsOneWidget);
      expect(find.text('Your state'), findsOneWidget);
      // The first colour is chosen to begin with.
      final first = tester.widget<Semantics>(
        find
            .descendant(
              of: _k('customStateColor_#2563eb'),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(first.properties.selected, isTrue);

      // The web's four — never a status that finishes a conversation —
      // with Open chosen to begin with.
      final field = tester.widget<DropdownButton<String>>(
        find.descendant(
          of: _k('customStateBaseField'),
          matching: find.byType(DropdownButton<String>),
        ),
      );
      expect(field.items!.map((i) => i.value), [
        'NEW',
        'OPEN',
        'WAITING_CUSTOMER',
        'WAITING_INTERNAL',
      ]);
      expect(field.value, 'OPEN');
      await tester.tap(_k('customStateBaseField'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Waiting internally').last);
      await tester.pumpAndSettle();

      await tester.enterText(_k('customStateNameField'), 'On hold');
      await tester.tap(_k('customStateColor_#dc2626'));
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(_k('customStatePreviewText')).data, 'On hold');
      final chip = tester.widget<Container>(_k('customStatePreviewChip'));
      final decoration = chip.decoration! as BoxDecoration;
      expect(
        decoration.color,
        const Color(0xFFDC2626).withValues(alpha: 0.1),
      );
    });

    testWidgets('a name is required — nothing is sent without one', (
      tester,
    ) async {
      final server = _Server();
      await _pump(tester, server);
      await _openForm(tester);

      await tester.enterText(_k('customStateNameField'), '   ');
      await _tapIn(tester, _k('customStateSubmit'));
      expect(find.text('Give the state a name.'), findsOneWidget);
      expect(server.sent('POST', '/conversation-states/'), isEmpty);
    });

    testWidgets('create and apply: the documented body, the list read again, '
        'then the conversation is put in it', (tester) async {
      final server = _Server();
      await _pump(tester, server);
      await _openForm(tester);
      final listReads = server.sent('GET', '/conversation-states/').length;

      await tester.enterText(_k('customStateNameField'), '  On hold  ');
      await tester.tap(_k('customStateColor_#059669'));
      await tester.pumpAndSettle();
      await tester.tap(_k('customStateBaseField'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Waiting internally').last);
      await tester.pumpAndSettle();
      await _tapIn(tester, _k('customStateSubmit'));

      expect(server.sent('POST', '/conversation-states/').single.data, {
        'label': 'On hold',
        'color': '#059669',
        'base_status': 'WAITING_INTERNAL',
      });
      expect(server.sent('POST', '/conversations/42/status/').single.data, {
        'custom_state_id': 10,
      });
      expect(
        server.sent('GET', '/conversation-states/').length,
        greaterThan(listReads),
      );
      expect(find.text('Status updated'), findsOneWidget);

      await _openSheet(tester);
      expect(_k('custom_state_chip_10'), findsOneWidget);
      expect(_chipSelected(tester, _k('custom_state_chip_10')), isTrue);
    });

    testWidgets('a refusal is shown in the form, which stays open', (
      tester,
    ) async {
      final server = _Server()
        ..createFailure = () =>
            _Server.error(400, 'A state with this name already exists.');
      await _pump(tester, server);
      await _openForm(tester);

      await tester.enterText(_k('customStateNameField'), 'Quote sent');
      await _tapIn(tester, _k('customStateSubmit'));

      expect(_k('customStateFormError'), findsOneWidget);
      expect(
        find.text('A state with this name already exists.'),
        findsOneWidget,
      );
      expect(_k('customStateForm'), findsOneWidget);
      expect(server.sent('POST', '/conversations/42/status/'), isEmpty);
    });

    testWidgets('a 403 says the employee may not manage states', (
      tester,
    ) async {
      final server = _Server()
        ..createFailure = () => _Server.error(403, 'Forbidden.');
      await _pump(tester, server);
      await _openForm(tester);
      await tester.enterText(_k('customStateNameField'), 'On hold');
      await _tapIn(tester, _k('customStateSubmit'));
      expect(
        find.text("You don't have permission to manage conversation states."),
        findsOneWidget,
      );
    });

    testWidgets('one submission at a time', (tester) async {
      final server = _Server()..holdCreate = Completer<void>();
      await _pump(tester, server);
      await _openForm(tester);
      await tester.enterText(_k('customStateNameField'), 'On hold');

      await tester.ensureVisible(_k('customStateSubmit'));
      await tester.pumpAndSettle();
      await tester.tap(_k('customStateSubmit'));
      await tester.pump();
      expect(find.text('Creating…'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(_k('customStateSubmit')).onPressed,
        isNull,
      );
      await tester.tap(_k('customStateSubmit'), warnIfMissed: false);
      await tester.pump();

      server.holdCreate!.complete();
      await tester.pumpAndSettle();
      expect(server.sent('POST', '/conversation-states/'), hasLength(1));
    });

    testWidgets('Cancel sends nothing', (tester) async {
      final server = _Server();
      await _pump(tester, server);
      await _openForm(tester);
      await tester.enterText(_k('customStateNameField'), 'On hold');
      await _tapIn(tester, _k('customStateCancel'));
      expect(_k('customStateForm'), findsNothing);
      expect(server.sent('POST', '/conversation-states/'), isEmpty);
    });

    testWidgets('Arabic', (tester) async {
      await _pump(tester, _Server(), locale: const Locale('ar'));
      await _openSheet(tester);
      expect(find.text('حالات مخصصة'), findsOneWidget);
      expect(find.text('إنشاء حالة مخصصة'), findsOneWidget);
      await _tapIn(tester, _k('customStateCreate'));
      expect(find.text('حالة محادثة جديدة'), findsOneWidget);
      expect(find.text('تعمل كـ'), findsOneWidget);
      expect(find.text('إنشاء وتطبيق'), findsOneWidget);
      expect(find.text('حالتك'), findsOneWidget);
    });
  });

  group('managing states', () {
    testWidgets('rename and recolour — the base status stays as it is', (
      tester,
    ) async {
      final server = _Server();
      await _pump(tester, server);
      await _openSheet(tester);
      await _tapIn(tester, _k('customStateManage'));
      expect(_k('customStateRow_3'), findsOneWidget);
      expect(_k('customStateRow_5'), findsNothing);

      await _tapIn(tester, _k('customStateEdit_3'));
      expect(find.text('Edit state'), findsOneWidget);
      final base = tester.widget<DropdownButton<String>>(
        find.descendant(
          of: _k('customStateBaseField'),
          matching: find.byType(DropdownButton<String>),
        ),
      );
      expect(base.onChanged, isNull);
      expect(base.value, 'WAITING_CUSTOMER');

      await tester.enterText(_k('customStateNameField'), 'Awaiting payment');
      await tester.tap(_k('customStateColor_#dc2626'));
      await tester.pumpAndSettle();
      await _tapIn(tester, _k('customStateSubmit'));

      expect(server.sent('PATCH', '/conversation-states/3/').single.data, {
        'label': 'Awaiting payment',
        'color': '#dc2626',
      });
      expect(find.text('Saved.'), findsOneWidget);
      expect(find.text('Awaiting payment'), findsWidgets);
    });

    testWidgets('archive asks first, then the state is no longer offered', (
      tester,
    ) async {
      final server = _Server();
      await _pump(tester, server);
      await _openSheet(tester);
      await _tapIn(tester, _k('customStateManage'));

      await _tapIn(tester, _k('customStateArchive_3'));
      expect(_k('customStateArchiveDialog'), findsOneWidget);
      expect(find.text('Archive “Waiting for payment”?'), findsOneWidget);
      expect(
        find.descendant(
          of: _k('customStateArchiveDialog'),
          matching: find.textContaining('4 conversations'),
        ),
        findsOneWidget,
      );
      await _tapIn(tester, _k('customStateArchiveConfirm'));

      expect(server.sent('DELETE', '/conversation-states/3/'), hasLength(1));
      expect(find.text('State archived.'), findsOneWidget);
      expect(_k('customStateRow_3'), findsNothing);
    });

    testWidgets('cancelling the archive sends nothing', (tester) async {
      final server = _Server();
      await _pump(tester, server);
      await _openSheet(tester);
      await _tapIn(tester, _k('customStateManage'));
      await _tapIn(tester, _k('customStateArchive_3'));
      await _tapIn(tester, find.text('Cancel'));
      expect(server.sent('DELETE', '/conversation-states/3/'), isEmpty);
      expect(_k('customStateRow_3'), findsOneWidget);
    });
  });
}
