import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:io';
import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:scenario_mobile/core/api/api_client.dart';
import 'package:scenario_mobile/core/models/employee.dart';
import 'package:scenario_mobile/core/widgets/settings_section_header.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/core/theme/app_theme.dart';
import 'package:scenario_mobile/core/theme/tokens.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/conversations/inbox_screen.dart';
import 'package:scenario_mobile/features/directory/customers_screen.dart';
import 'package:scenario_mobile/features/settings/more_settings_tab.dart';
import 'package:scenario_mobile/features/settings/settings_screen.dart';
import 'package:scenario_mobile/l10n/generated/app_localizations.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

class _FakePathProvider extends PathProviderPlatform {
  _FakePathProvider(this.directory);

  final Directory directory;

  @override
  Future<String?> getTemporaryPath() async => directory.path;
}

class _FakeSharePlatform extends SharePlatform {
  final List<ShareParams> shared = [];

  @override
  Future<ShareResult> share(ShareParams params) async {
    shared.add(params);
    return const ShareResult('ok', ShareResultStatus.success);
  }
}

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);

  final FutureOr<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> received = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? _,
    Future<void>? _,
  ) async {
    received.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(dynamic body, [int status = 200]) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

ResponseBody _csv(String text, [int status = 200]) {
  final bom = [0xEF, 0xBB, 0xBF];
  final bytes = [...bom, ...utf8.encode(text)];
  return ResponseBody.fromBytes(
    bytes,
    status,
    headers: {
      Headers.contentTypeHeader: ['text/csv'],
    },
  );
}

ResponseBody _jsonError(String message, int status) => ResponseBody.fromString(
  jsonEncode({
    'error': {
      'code': status == 429 ? 'rate_limited' : 'error',
      'message': message,
    },
  }),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

final _sampleCustomerFields = [
  {
    'id': 1,
    'key': 'vip_status',
    'label': 'VIP Status',
    'field_type': 'TEXT',
    'is_required': false,
    'is_active': true,
    'order': 1,
  },
  {
    'id': 2,
    'key': 'account_balance',
    'label': 'Account Balance',
    'field_type': 'NUMBER',
    'is_required': false,
    'is_active': false,
    'order': 2,
  },
];

final _sampleSavedReplies = [
  {
    'id': 1,
    'public_id': 'uuid-1',
    'title': 'Greeting',
    'shortcut': 'hello',
    'body': 'Hello! How can I help you today?',
    'scope': 'organization',
    'category': 'General',
    'is_active': true,
    'can_edit': true,
    'created_at': '2026-01-01T00:00:00Z',
    'updated_at': '2026-01-01T00:00:00Z',
  },
  {
    'id': 2,
    'public_id': 'uuid-2',
    'title': 'Pricing',
    'shortcut': 'price',
    'body': 'Our pricing details can be found on our website.',
    'scope': 'personal',
    'category': 'Sales',
    'is_active': true,
    'can_edit': true,
    'created_at': '2026-01-01T00:00:00Z',
    'updated_at': '2026-01-01T00:00:00Z',
  },
];

Employee _employeeWithPermissions(Set<String> perms) => Employee(
  id: 7,
  email: 'admin@acme.test',
  fullName: 'Admin User',
  initials: 'AU',
  role: 'ADMIN',
  roleDisplay: 'Admin',
  availability: 'ONLINE',
  permissions: perms,
  visibilityScope: 'ALL',
);

final _fullAdmin = _employeeWithPermissions({
  Perm.channelView,
  Perm.channelManage,
  Perm.routingManage,
  Perm.customerFieldManage,
  Perm.savedReplyManage,
  Perm.crmExport,
  Perm.conversationView,
  Perm.conversationReply,
  Perm.customerView,
});

/// Opens a sub-tab of the More settings tab.
Future<void> openMoreSection(WidgetTester tester, String id) async {
  // On a narrow phone the sub-tab bar scrolls, as Settings' own does.
  await tester.ensureVisible(find.byKey(Key('more-tab-$id')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('more-tab-$id')));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late _FakeSharePlatform fakeShare;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('more_settings_test_');
    PathProviderPlatform.instance = _FakePathProvider(tempDir);
    fakeShare = _FakeSharePlatform();
    SharePlatform.instance = fakeShare;
  });

  tearDownAll(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  setUp(() {
    fakeShare.shared.clear();
  });

  Widget createHarness({
    required ApiClient apiClient,
    Employee? employee,
    Locale locale = const Locale('en'),
    ThemeData? theme,
    Widget? home,
  }) {
    return ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(apiClient),
        currentEmployeeProvider.overrideWithValue(employee ?? _fullAdmin),
        cookieJarProvider.overrideWithValue(CookieJar()),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme ?? AppTheme.light,
        home: home ?? const SettingsScreen(),
      ),
    );
  }

  _StubAdapter defaultAdapter({
    FutureOr<ResponseBody>? Function(RequestOptions)? onRequest,
  }) {
    return _StubAdapter((options) {
      if (onRequest != null) {
        final handled = onRequest(options);
        if (handled != null) return handled;
      }
      if (options.path == '/customer-fields/') {
        return _json(_sampleCustomerFields);
      }
      if (options.path == '/saved-replies/') {
        return _json({
          'count': _sampleSavedReplies.length,
          'next': null,
          'previous': null,
          'results': _sampleSavedReplies,
        });
      }
      if (options.path == '/channels/') {
        return _json({'results': [], 'count': 0});
      }
      if (options.path == '/routing/policy/') {
        return _json({
          'is_enabled': true,
          'max_open_chats_per_agent': 200,
          'timezone': 'UTC',
          'heartbeat_max_seconds': 0,
          'first_response_sla_seconds': 300,
          'sticky_conversation_ownership': false,
          'escalation_max_hops': 3,
        });
      }
      if (options.path == '/conversations/export/') {
        return _csv('id,status\n1,OPEN\n');
      }
      if (options.path == '/customers/export/') {
        return _csv('id,name\n1,Alice\n');
      }
      return _json({}, 200);
    });
  }

  group('Settings Navigation & Tab Bar', () {
    testWidgets('Settings tabs are Channels, Routing, Profile, More in order', (
      tester,
    ) async {
      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      await tester.pumpWidget(createHarness(apiClient: client));
      await tester.pumpAndSettle();

      // All four present...
      expect(find.text('Channels'), findsOneWidget);
      expect(find.text('Routing'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('More'), findsOneWidget);

      // ...and in this exact left-to-right order. Presence alone would still
      // pass if Profile and More were swapped back, which is the thing this
      // test exists to catch.
      final labels = tester
          .widgetList<Tab>(find.byType(Tab))
          .map((t) => t.text)
          .toList();
      expect(labels, ['Channels', 'Routing', 'Profile', 'More']);

      // The old label is gone entirely.
      expect(find.text('More settings'), findsNothing);
      // Security is no longer a tab — it is a section inside Profile.
      expect(find.widgetWithText(Tab, 'Security'), findsNothing);

      // Separate Customer fields and Saved replies tabs are removed from TabBar
      expect(find.widgetWithText(Tab, 'Customer fields'), findsNothing);
      expect(find.widgetWithText(Tab, 'Saved replies'), findsNothing);
    });

    testWidgets(
      'Tab bar scrolls horizontally on narrow mobile screens (320px)',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final adapter = defaultAdapter();
        final client = ApiClient.create(cookieJar: CookieJar());
        client.raw.httpClientAdapter = adapter;

        await tester.pumpWidget(createHarness(apiClient: client));
        await tester.pumpAndSettle();

        // No RenderFlex overflow
        expect(tester.takeException(), isNull);

        // Scroll the tab bar to reveal the More settings tab
        await tester.drag(find.byType(TabBar), const Offset(-250, 0));
        await tester.pumpAndSettle();

        // More settings tab is accessible
        final moreSettingsTab = find.text('More');
        expect(moreSettingsTab, findsOneWidget);
        await tester.tap(moreSettingsTab);
        await tester.pumpAndSettle();

        expect(find.byType(MoreSettingsTab), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('More Settings Tab — Content & Sections', () {
    testWidgets(
      'Customer fields, Saved replies and Export data are sub-tabs, each '
      'opening its own section',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final adapter = defaultAdapter();
        final client = ApiClient.create(cookieJar: CookieJar());
        client.raw.httpClientAdapter = adapter;

        await tester.pumpWidget(createHarness(apiClient: client));
        await tester.pumpAndSettle();

        // Switch to More settings tab
        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('more-section-tabs')), findsOneWidget);
        expect(find.byKey(const Key('more-tab-customer-fields')), findsOne);
        expect(find.byKey(const Key('more-tab-saved-replies')), findsOne);
        expect(find.byKey(const Key('more-tab-export-data')), findsOne);
        // Conversation states and team markers are `team.manage`.
        expect(find.byKey(const Key('more-tab-conversation-states')), findsNothing);
        expect(find.byKey(const Key('more-tab-team-markers')), findsNothing);

        // Section A: Customer fields — on its own.
        expect(find.text('Customer fields'), findsWidgets);
        expect(find.text('VIP Status'), findsOneWidget);
        expect(find.text('Account Balance'), findsOneWidget);
        expect(find.widgetWithText(FilledButton, 'Add field'), findsOneWidget);
        expect(find.text('Greeting'), findsNothing);
        expect(find.text('Export data'), findsOneWidget); // the tab only

        // Section B: Saved replies
        await openMoreSection(tester, 'saved-replies');
        expect(find.text('VIP Status'), findsNothing);
        expect(find.text('Saved replies'), findsWidgets);
        expect(find.text('Greeting'), findsOneWidget);
        expect(find.text('Pricing'), findsOneWidget);
        expect(find.byKey(const Key('add-saved-reply')), findsOneWidget);

        // Section C: Export data
        await openMoreSection(tester, 'export-data');
        expect(find.text('Greeting'), findsNothing);
        expect(find.text('Export data'), findsWidgets);
        expect(
          find.text('Export your application data as CSV files.'),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('export-conversations-csv-button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('export-customers-csv-button')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Customer fields and Saved replies are separate sections, one shown '
      'at a time',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final adapter = defaultAdapter();
        final client = ApiClient.create(cookieJar: CookieJar());
        client.raw.httpClientAdapter = adapter;

        await tester.pumpWidget(createHarness(apiClient: client));
        await tester.pumpAndSettle();

        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();

        final customerFields = find.byKey(
          const Key('more-section-customer-fields'),
        );
        final savedReplies = find.byKey(
          const Key('more-section-saved-replies'),
        );

        // The first section opens; the other is not shown beside it.
        expect(customerFields, findsOneWidget);
        expect(savedReplies, findsNothing);
        expect(
          find.descendant(
            of: customerFields,
            matching: find.widgetWithText(FilledButton, 'Add field'),
          ),
          findsOneWidget,
        );

        await openMoreSection(tester, 'saved-replies');
        expect(customerFields, findsNothing);
        expect(savedReplies, findsOneWidget);
        expect(
          find.descendant(
            of: savedReplies,
            matching: find.byKey(const Key('add-saved-reply')),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('a section opened again is as it was — not read again', (
      tester,
    ) async {
      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      await tester.pumpWidget(createHarness(apiClient: client));
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      int reads(String path) =>
          adapter.received.where((r) => r.path == path).length;
      expect(reads('/customer-fields/'), 1);
      // Saved replies is not read until it is opened.
      final repliesBefore = reads('/saved-replies/');

      await openMoreSection(tester, 'saved-replies');
      expect(reads('/saved-replies/'), greaterThan(repliesBefore));
      await openMoreSection(tester, 'customer-fields');
      expect(reads('/customer-fields/'), 1);
      expect(find.text('VIP Status'), findsOneWidget);
    });

    testWidgets('Tapping Add field opens the Customer field dialog', (
      tester,
    ) async {
      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      await tester.pumpWidget(createHarness(apiClient: client));
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('add-customer-field')));
      await tester.pumpAndSettle();

      // Verify the Add field sheet is opened
      expect(find.text('Key'), findsOneWidget);
      expect(find.text('Label'), findsOneWidget);
      expect(find.text('Type'), findsOneWidget);
    });

    testWidgets('Tapping New reply opens the Saved reply dialog', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      await tester.pumpWidget(createHarness(apiClient: client));
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await openMoreSection(tester, 'saved-replies');

      await tester.tap(find.byKey(const Key('add-saved-reply')));
      await tester.pumpAndSettle();

      // Verify the New reply sheet is opened
      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Shortcut'), findsOneWidget);
      expect(find.byKey(const Key('saved-reply-form-body')), findsOneWidget);
    });
  });

  group('Export Data in More Settings', () {
    testWidgets('Export conversations CSV triggers API and shares CSV file', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      await tester.pumpWidget(createHarness(apiClient: client));
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await openMoreSection(tester, 'export-data');

      // Tap Export conversations CSV under runAsync for real IO
      await tester.runAsync(() async {
        await tester.tap(
          find.byKey(const Key('export-conversations-csv-button')),
        );
        // Allow async fetch and file write to complete
        await Future.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpAndSettle();

      // Verify that the /conversations/export/ endpoint was called
      final exportReq = adapter.received.firstWhere(
        (r) => r.path == '/conversations/export/',
      );
      expect(exportReq, isNotNull);
      expect(fakeShare.shared, hasLength(1));
    });

    testWidgets('Export customers CSV triggers API and shares CSV file', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      await tester.pumpWidget(createHarness(apiClient: client));
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await openMoreSection(tester, 'export-data');

      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('export-customers-csv-button')));
        await Future.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpAndSettle();

      final exportReq = adapter.received.firstWhere(
        (r) => r.path == '/customers/export/',
      );
      expect(exportReq, isNotNull);
      expect(fakeShare.shared, hasLength(1));
    });

    testWidgets('Export error displays error SnackBar', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final adapter = defaultAdapter(
        onRequest: (options) {
          if (options.path == '/conversations/export/') {
            return _jsonError('Rate limited. Please wait.', 429);
          }
          return null;
        },
      );
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      await tester.pumpWidget(createHarness(apiClient: client));
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await openMoreSection(tester, 'export-data');

      await tester.tap(
        find.byKey(const Key('export-conversations-csv-button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Too many exports in the last minute. Please wait and try again.',
        ),
        findsOneWidget,
      );
    });
  });

  group('Permission Gating', () {
    testWidgets('Employee without crm.export cannot trigger exports', (
      tester,
    ) async {
      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      final limitedEmployee = _employeeWithPermissions({
        Perm.customerFieldManage,
        Perm.customerView,
        Perm.savedReplyManage,
        Perm.conversationReply,
      });

      await tester.pumpWidget(
        createHarness(apiClient: client, employee: limitedEmployee),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      // Export section is omitted when user lacks crm.export
      expect(find.byKey(const Key('more-tab-export-data')), findsNothing);
      expect(find.text('Export data'), findsNothing);
      expect(find.text('Export conversations CSV'), findsNothing);
      expect(find.text('Export customers CSV'), findsNothing);
    });

    testWidgets('Employee without any more settings permissions sees no tab', (
      tester,
    ) async {
      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      final minimalEmployee = _employeeWithPermissions({Perm.channelView});

      await tester.pumpWidget(
        createHarness(apiClient: client, employee: minimalEmployee),
      );
      await tester.pumpAndSettle();

      expect(find.text('Channels'), findsOneWidget);
      expect(find.text('More'), findsNothing);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.widgetWithText(Tab, 'Security'), findsNothing);
    });
  });

  group('Export actions removed from Inbox and Customers', () {
    testWidgets('InboxScreen does not display Export button', (tester) async {
      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      await tester.pumpWidget(
        createHarness(apiClient: client, home: const InboxScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('export-csv-menu')), findsNothing);
      expect(find.text('Export CSV'), findsNothing);
    });

    testWidgets('CustomersScreen does not display Export button', (
      tester,
    ) async {
      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      await tester.pumpWidget(
        createHarness(apiClient: client, home: const CustomersScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('export-csv-menu')), findsNothing);
      expect(find.text('Export CSV'), findsNothing);
    });
  });

  group('Arabic (RTL), Narrow Screens & Dark Theme', () {
    testWidgets('Arabic RTL renders properly without overflow', (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      await tester.pumpWidget(
        createHarness(apiClient: client, locale: const Locale('ar')),
      );
      await tester.pumpAndSettle();

      // Arabic More settings tab
      final moreSettingsTab = find.text('المزيد');
      expect(moreSettingsTab, findsOneWidget);
      await tester.tap(moreSettingsTab);
      await tester.pumpAndSettle();

      // Arabic sub-tab titles
      expect(find.text('حقول العملاء'), findsWidgets);
      expect(find.text('الردود المحفوظة'), findsWidgets);
      expect(find.text('تصدير البيانات'), findsOneWidget);

      for (final probe in [
        (
          id: 'customer-fields',
          section: const Key('more-section-customer-fields'),
          button: const Key('add-customer-field'),
          title: 'حقول العملاء',
        ),
        (
          id: 'saved-replies',
          section: const Key('more-section-saved-replies'),
          button: const Key('add-saved-reply'),
          title: 'الردود المحفوظة',
        ),
      ]) {
        await openMoreSection(tester, probe.id);
        final section = find.byKey(probe.section);
        final button = find.descendant(
          of: section,
          matching: find.byKey(probe.button),
        );
        expect(button, findsOneWidget);

        final header = find.descendant(
          of: section,
          matching: find.byType(SettingsSectionHeader),
        );
        final sectionBox = tester.getRect(section);
        final headerBox = tester.getRect(header);
        final buttonBox = tester.getRect(button);
        final titleBox = tester.getRect(
          find.descendant(of: header, matching: find.text(probe.title)),
        );

        // Action button is at the far left edge of the section header in RTL
        expect((buttonBox.left - headerBox.left).abs(), lessThanOrEqualTo(1.0));

        // Section title is at the far right edge in RTL
        expect(
          (headerBox.right - titleBox.right).abs(),
          lessThanOrEqualTo(1.0),
        );

        // The button does NOT sit close to the title; space is distributed between them
        expect(titleBox.left - buttonBox.right, greaterThan(Space.md));

        // Compact, content-sized button, not full-width
        expect(buttonBox.width, lessThan(sectionBox.width / 2));
        expect(buttonBox.height, lessThanOrEqualTo(40.0));
      }

      expect(tester.takeException(), isNull);
    });

    testWidgets('Narrow screen 320px in Arabic RTL has no overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      await tester.pumpWidget(
        createHarness(apiClient: client, locale: const Locale('ar')),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(TabBar), const Offset(250, 0));
      await tester.pumpAndSettle();

      await tester.tap(find.text('المزيد'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'section actions are compact and sit at the top-right of the header',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final adapter = defaultAdapter();
        final client = ApiClient.create(cookieJar: CookieJar());
        client.raw.httpClientAdapter = adapter;

        await tester.pumpWidget(createHarness(apiClient: client));
        await tester.pumpAndSettle();

        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();

        for (final probe in [
          (
            id: 'customer-fields',
            section: const Key('more-section-customer-fields'),
            button: const Key('add-customer-field'),
            title: 'Customer fields',
          ),
          (
            id: 'saved-replies',
            section: const Key('more-section-saved-replies'),
            button: const Key('add-saved-reply'),
            title: 'Saved replies',
          ),
        ]) {
          await openMoreSection(tester, probe.id);
          final section = find.byKey(probe.section);
          final button = find.descendant(
            of: section,
            matching: find.byKey(probe.button),
          );
          expect(button, findsOneWidget);

          final sectionBox = tester.getRect(section);
          final buttonBox = tester.getRect(button);
          final titleBox = tester.getRect(
            find.descendant(of: section, matching: find.text(probe.title)),
          );
          final header = find.descendant(
            of: section,
            matching: find.byType(SettingsSectionHeader),
          );
          final headerBox = tester.getRect(header);

          // Content-sized, not stretched across the section.
          expect(buttonBox.width, lessThan(sectionBox.width / 2));

          // On the far right edge in LTR
          expect(
            (headerBox.right - buttonBox.right).abs(),
            lessThanOrEqualTo(1.0),
          );

          // Title is at the far left edge in LTR
          expect(
            (titleBox.left - headerBox.left).abs(),
            lessThanOrEqualTo(1.0),
          );

          // Space is distributed between title and button
          expect(buttonBox.left - titleBox.right, greaterThan(Space.md));

          // On the header line rather than a row of its own below it.
          expect(buttonBox.top, lessThan(titleBox.bottom));

          // A section action, not a full-height primary button.
          expect(buttonBox.height, lessThanOrEqualTo(40.0));
        }

        // The headings carry no explanatory text any more — the cards follow
        // the heading directly.
        expect(
          find.text('Fields your team records for every customer.'),
          findsNothing,
        );
        expect(
          find.text('Reusable text you insert into the reply box.'),
          findsNothing,
        );
      },
    );

    testWidgets('section actions stay compact on a narrow screen', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      await tester.pumpWidget(createHarness(apiClient: client));
      await tester.pumpAndSettle();

      // The tab bar itself overflows 320px, so scroll it before tapping.
      await tester.drag(find.byType(TabBar), const Offset(-250, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      // No overflow, and the buttons never stretch to the full width even
      // when they have to wrap under the description.
      expect(tester.takeException(), isNull);
      for (final (id, key) in [
        ('customer-fields', const Key('add-customer-field')),
        ('saved-replies', const Key('add-saved-reply')),
      ]) {
        await openMoreSection(tester, id);
        final list = find.descendant(
          of: find.byKey(Key('more-section-$id')),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.byKey(key),
          200,
          scrollable: list.first,
        );
        await tester.pumpAndSettle();

        // Compact means three things, all of which the old full-width bar
        // failed: sized by its own label rather than stretched by the
        // layout, no taller than a section action should be, and never
        // wrapped onto a second line.
        final box = tester.renderObject<RenderBox>(find.byKey(key));
        final available = tester
            .getRect(
              find.ancestor(
                of: find.byKey(key),
                matching: find.byType(SettingsSectionHeader),
              ),
            )
            .width;
        final intrinsic = box.getMaxIntrinsicWidth(double.infinity);
        expect(box.size.width, min(intrinsic, available));
        expect(box.size.height, lessThanOrEqualTo(40.0));

        // One line: a wrapped label would paint at least twice as tall as
        // the height it reports for unbounded width.
        final label = tester.renderObject<RenderBox>(
          find
              .descendant(of: find.byKey(key), matching: find.byType(RichText))
              .last,
        );
        expect(
          label.size.height,
          lessThan(2 * label.getMinIntrinsicHeight(double.infinity)),
        );
      }
    });

    testWidgets('Dark theme renders properly', (tester) async {
      final adapter = defaultAdapter();
      final client = ApiClient.create(cookieJar: CookieJar());
      client.raw.httpClientAdapter = adapter;

      await tester.pumpWidget(
        createHarness(apiClient: client, theme: AppTheme.dark),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();

      expect(find.byType(MoreSettingsTab), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
