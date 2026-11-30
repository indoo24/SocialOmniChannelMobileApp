/// The redesigned Customers screen (search bar under the title, compact
/// rows) and customer profile (header with quick actions, one card per kind
/// of information) — the same data, requests and navigation as before.
library;

import 'dart:async';
import 'dart:convert';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:scenario_mobile/core/api/api_client.dart';
import 'package:scenario_mobile/core/models/employee.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/core/widgets/avatar.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/directory/customer_profile_screen.dart';
import 'package:scenario_mobile/features/directory/customers_screen.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';

// ---------------------------------------------------------------------------
// Backend
// ---------------------------------------------------------------------------

Map<String, Object?> _customer(
  int id,
  String name, {
  String phone = '',
  String email = '',
  String city = '',
  String stage = 'UNKNOWN',
  int conversations = 1,
  List<String> providers = const ['WHATSAPP'],
}) => {
  'id': id,
  'display_name': name,
  'email': email,
  'phone': phone,
  'city': city,
  'country': '',
  'preferred_language': '',
  'lifecycle_stage': stage,
  'conversation_count': conversations,
  'identities': [
    for (final (i, p) in providers.indexed)
      {
        'id': id * 10 + i,
        'provider': p,
        'external_id': p == 'WHATSAPP' ? '201000000$id' : 'acct_$id',
        'username': '',
        'display_name': '',
      },
  ],
  'last_seen_at': DateTime.now()
      .toUtc()
      .subtract(const Duration(minutes: 5))
      .toIso8601String(),
};

final _list = [
  _customer(
    1,
    'Mona Hassan',
    phone: '+201112223344',
    stage: 'EXISTING_CUSTOMER',
    conversations: 3,
    providers: ['WHATSAPP', 'INSTAGRAM'],
  ),
  _customer(
    2,
    'Unknown Stage Person',
    email: 'person@example.com',
    providers: ['INSTAGRAM'],
  ),
  _customer(3, 'No Contact At All', providers: ['TIKTOK']),
];

class _Server implements HttpClientAdapter {
  List<Map<String, Object?>> customers = _list;
  Map<String, Object?> detail = {
    ..._list.first,
    'first_seen_at': '2026-08-01T10:00:00Z',
    'notes': '',
    'facts': [],
    'confirmed_purchase_count': 2,
  };
  bool failList = false;

  final requests = <RequestOptions>[];

  List<RequestOptions> get listRequests => [
    for (final r in requests)
      if (r.path == '/customers/') r,
  ];

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? _,
    Future<void>? _,
  ) async {
    requests.add(o);
    final path = o.path;
    if (path == '/customers/') {
      if (failList) {
        return _json({
          'error': {'code': 'error', 'message': 'Customers are down.'},
        }, 500);
      }
      final search = (o.queryParameters['search'] as String? ?? '')
          .toLowerCase();
      final rows = [
        for (final c in customers)
          if (search.isEmpty ||
              (c['display_name'] as String).toLowerCase().contains(search))
            c,
      ];
      return _json({
        'count': rows.length,
        'next': null,
        'previous': null,
        'results': rows,
      });
    }
    if (RegExp(r'^/customers/\d+/$').hasMatch(path)) return _json(detail);
    if (path.contains('/conversations')) {
      return _json({'count': 0, 'next': null, 'results': []});
    }
    if (path.contains('/orders')) return _json({'results': []});
    if (path.contains('/facts')) return _json(<Object>[]);
    if (path.contains('field')) return _json(<Object>[]);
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

Employee _me({Set<String> permissions = const {Perm.customerView}}) =>
    Employee(
      id: 1,
      email: 'agent@acme.test',
      fullName: 'Agent Alex',
      initials: 'AA',
      role: 'AGENT',
      roleDisplay: 'Agent',
      availability: 'ONLINE',
      permissions: permissions,
      visibilityScope: 'ALL',
      organization: const Organization(id: 1, name: 'Acme'),
    );

/// The Customers screen inside a router, so a row can open the profile.
Future<GoRouter> _pump(
  WidgetTester tester,
  _Server server, {
  Locale locale = const Locale('en'),
  Size size = const Size(390, 1400),
  Employee? me,
  String initial = '/customers',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final client = ApiClient.create(cookieJar: CookieJar());
  client.raw.httpClientAdapter = server;
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(
        path: '/customers',
        builder: (_, _) => const CustomersScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, state) => CustomerProfileScreen(
              customerId: int.parse(state.pathParameters['id']!),
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        cookieJarProvider.overrideWithValue(CookieJar()),
        apiClientProvider.overrideWithValue(client),
        currentEmployeeProvider.overrideWithValue(me ?? _me()),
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
  return router;
}

Finder _k(String key) => find.byKey(ValueKey(key));
final _search = _k('customerSearchField');
Finder _row(int id) => _k('customerRow_$id');
Finder _inRow(int id, Finder f) => find.descendant(of: _row(id), matching: f);

String? _searched(RequestOptions r) => r.queryParameters['search'] as String?;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Customers — search', () {
    testWidgets('a search bar under the title, above the field filter; no '
        'search icon in the app bar; no keyboard on arrival', (tester) async {
      await _pump(tester, _Server());

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.search),
        ),
        findsNothing,
      );
      expect(_search, findsOneWidget);
      expect(find.text('Search customers by name or phone'), findsOneWidget);
      final bar = tester.getRect(_search);
      final filter = tester.getRect(
        find.byKey(const Key('customer-field-filter-button')),
      );
      expect(bar.bottom, lessThanOrEqualTo(filter.top));
      expect(tester.getRect(find.byType(AppBar)).bottom, lessThan(bar.top));
      // Full width, give or take the page's margins.
      expect(bar.width, greaterThan(390 - 2 * 16 - 1));
      // Not focused: the keyboard stays down.
      expect(tester.widget<TextField>(_search).autofocus, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('searches on submit, not on every keystroke', (tester) async {
      final server = _Server();
      await _pump(tester, server);
      final before = server.listRequests.length;

      await tester.enterText(_search, 'mona');
      await tester.pumpAndSettle();
      expect(server.listRequests.length, before);

      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(_searched(server.listRequests.last), 'mona');
      expect(_row(1), findsOneWidget);
      expect(_row(2), findsNothing);
    });

    testWidgets('the clear button shows with a query and brings everyone '
        'back', (tester) async {
      final server = _Server();
      await _pump(tester, server);
      expect(_k('customerSearchClear'), findsNothing);

      await tester.enterText(_search, 'mona');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(_k('customerSearchClear'), findsOneWidget);
      expect(_row(2), findsNothing);

      await tester.tap(_k('customerSearchClear'));
      await tester.pumpAndSettle();
      expect(_k('customerSearchClear'), findsNothing);
      expect(tester.widget<TextField>(_search).controller!.text, isEmpty);
      expect(_searched(server.listRequests.last), isNull);
      expect(_row(2), findsOneWidget);
    });

    testWidgets('erasing the query by hand brings everyone back too', (
      tester,
    ) async {
      final server = _Server();
      await _pump(tester, server);
      await tester.enterText(_search, 'mona');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      await tester.enterText(_search, '');
      await tester.pumpAndSettle();
      expect(_searched(server.listRequests.last), isNull);
      expect(_row(3), findsOneWidget);
    });

    testWidgets('pull to refresh reads the list again', (tester) async {
      final server = _Server();
      await _pump(tester, server);
      final before = server.listRequests.length;
      await tester.fling(_k('customersList'), const Offset(0, 500), 1200);
      await tester.pumpAndSettle();
      expect(server.listRequests.length, greaterThan(before));
    });
  });

  group('Customers — rows', () {
    testWidgets('name, how to reach them, chips, last activity', (
      tester,
    ) async {
      await _pump(tester, _Server());

      expect(_inRow(1, find.text('Mona Hassan')), findsOneWidget);
      expect(_inRow(1, find.text('‎+201112223344')), findsOneWidget);
      expect(_inRow(1, find.text('WhatsApp')), findsOneWidget);
      expect(_inRow(1, find.text('Instagram')), findsOneWidget);
      expect(_inRow(1, find.text('3 chats')), findsOneWidget);
      expect(_inRow(1, find.text('Existing customer')), findsOneWidget);
      expect(_inRow(1, find.text('5m')), findsOneWidget);
      // E-mail when there is no number.
      expect(_inRow(2, find.text('‎person@example.com')), findsOneWidget);
    });

    testWidgets('a customer named by their address is not told twice', (
      tester,
    ) async {
      final server = _Server()
        ..customers = [
          _customer(
            9,
            'gehansalah1975h@gmail.com',
            email: 'gehansalah1975h@gmail.com',
            providers: ['FACEBOOK'],
          ),
        ];
      await _pump(tester, server);
      expect(find.text('gehansalah1975h@gmail.com'), findsOneWidget);
      expect(find.text('‎gehansalah1975h@gmail.com'), findsNothing);
    });

    testWidgets('no "Unknown" stage chip, and no dash for a customer with '
        'nothing to reach them by', (tester) async {
      await _pump(tester, _Server());
      expect(find.text('Unknown'), findsNothing);
      expect(find.text('—'), findsNothing);
      expect(_inRow(3, find.text('No Contact At All')), findsOneWidget);
      expect(_inRow(3, find.text('TikTok')), findsOneWidget);
    });

    testWidgets('the whole row opens the profile, and back returns to the '
        'list', (tester) async {
      final router = await _pump(tester, _Server());
      await tester.tap(_inRow(1, find.text('3 chats')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CustomerProfileScreen>(find.byType(CustomerProfileScreen))
            .customerId,
        1,
      );

      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(CustomersScreen), findsOneWidget);
      expect(_row(1), findsOneWidget);
    });

    for (final width in [320.0, 390.0]) {
      testWidgets('long names, numbers, addresses and emoji fit a '
          '${width.toInt()}pt phone', (tester) async {
        final server = _Server()
          ..customers = [
            _customer(
              7,
              '😍لي كل شئ نهايه😍😍 and a very long display name that goes on',
              phone: '+2010300718710000000000000000000',
              stage: 'REPEAT_BUYER',
              conversations: 120,
              providers: ['WHATSAPP', 'INSTAGRAM', 'FACEBOOK', 'TIKTOK'],
            ),
            _customer(
              8,
              'Email Person',
              email:
                  'a.very.long.email.address.for.testing.purposes@example.com',
            ),
          ];
        await _pump(tester, server, size: Size(width, 1200));
        expect(tester.takeException(), isNull);
        for (final id in [7, 8]) {
          final row = tester.getRect(_row(id));
          expect(row.right, lessThanOrEqualTo(width));
        }
      });
    }

    testWidgets('Arabic: the avatar on the right, the hint in Arabic', (
      tester,
    ) async {
      await _pump(tester, _Server(), locale: const Locale('ar'));
      expect(find.text('ابحث عن عميل بالاسم أو رقم الهاتف'), findsOneWidget);
      expect(_inRow(1, find.text('عميل حالي')), findsOneWidget);
      final avatar = tester.getRect(_inRow(1, find.byType(InitialsAvatar)));
      final name = tester.getRect(_inRow(1, find.text('Mona Hassan')));
      expect(avatar.left, greaterThan(name.right));
      // The + stays in front of the number.
      expect(_inRow(1, find.text('‎+201112223344')), findsOneWidget);
    });

    testWidgets('empty and error states', (tester) async {
      await _pump(tester, _Server()..customers = []);
      expect(find.text('No customers'), findsOneWidget);
    });

    testWidgets('a failed list offers a retry', (tester) async {
      final server = _Server()..failList = true;
      await _pump(tester, server);
      expect(find.text('Customers are down.'), findsOneWidget);
      server.failList = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(_row(1), findsOneWidget);
    });
  });

  group('Customer profile', () {
    testWidgets('the header: picture, name, number, stage, quick actions', (
      tester,
    ) async {
      await _pump(tester, _Server(), initial: '/customers/1');

      final header = _k('customerProfileHeader');
      expect(
        find.descendant(of: header, matching: find.byType(InitialsAvatar)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: header, matching: find.text('Mona Hassan')),
        findsOneWidget,
      );
      expect(_k('customerProfilePhone'), findsOneWidget);
      expect(
        find.descendant(of: header, matching: find.text('Existing customer')),
        findsOneWidget,
      );
      expect(_k('customerQuickCall'), findsOneWidget);
      expect(_k('customerQuickCopy'), findsOneWidget);
      // Edit needs customer.manage.
      expect(_k('customerQuickEdit'), findsNothing);
      // The app bar keeps its actions.
      expect(find.byKey(const Key('saveToContactsButton')), findsOneWidget);
    });

    testWidgets('Copy number puts it on the clipboard and says so', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _pump(tester, _Server(), initial: '/customers/1');

      await tester.tap(_k('customerQuickCopy'));
      await tester.pumpAndSettle();
      expect(copied, '+201112223344');
      expect(find.text('Number copied'), findsOneWidget);
    });

    testWidgets('with customer.manage: Edit opens the editor', (tester) async {
      await _pump(
        tester,
        _Server(),
        initial: '/customers/1',
        me: _me(permissions: const {Perm.customerView, Perm.customerManage}),
      );
      await tester.tap(_k('customerQuickEdit'));
      await tester.pumpAndSettle();
      expect(find.text('Edit customer'), findsWidgets);
    });

    testWidgets('one card per kind of information', (tester) async {
      await _pump(
        tester,
        _Server(),
        initial: '/customers/1',
        size: const Size(390, 3000),
      );
      for (final title in [
        'Basic information',
        'Channels',
        'Customer insights',
        'Purchases & orders',
        'Conversations',
      ]) {
        expect(find.text(title), findsOneWidget, reason: title);
      }
      // Labels sit under their values' icons; values are what stand out.
      expect(find.text('Phone'), findsOneWidget);
      expect(find.text('Confirmed purchases'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('a customer at an unknown stage has no stage chip', (
      tester,
    ) async {
      final server = _Server()
        ..detail = {
          ..._Server().detail,
          'lifecycle_stage': 'UNKNOWN',
        };
      await _pump(tester, server, initial: '/customers/1');
      expect(find.text('Unknown'), findsNothing);
    });

    for (final (label, locale) in [
      ('English', const Locale('en')),
      ('Arabic', const Locale('ar')),
    ]) {
      testWidgets('$label at 320pt with a long name: no overflow', (
        tester,
      ) async {
        final server = _Server()
          ..detail = {
            ..._Server().detail,
            'display_name':
                '😍لي كل شئ نهايه😍😍 with a much longer name than fits on one '
                'line of a narrow phone',
            'email': 'a.very.long.email.address.for.testing.purposes@example.com',
          };
        await _pump(
          tester,
          server,
          initial: '/customers/1',
          locale: locale,
          size: const Size(320, 2600),
        );
        expect(tester.takeException(), isNull);
        if (locale.languageCode == 'ar') {
          expect(find.text('المعلومات الأساسية'), findsOneWidget);
          expect(find.text('نسخ الرقم'), findsOneWidget);
        }
      });
    }
  });
}
