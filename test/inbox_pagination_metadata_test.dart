/// The inbox's paging against the metadata `/conversations/grouped/` actually
/// sends — including what it should not: booleans in `next` / `previous`
/// (seen on a device as `next=true previous=false` on page 1), a `next` past
/// `total_pages`, no `next` before it, missing fields.
///
/// What must hold: page 1 never reports a previous page because `previous`
/// was `false`; `next` saying there is no more never costs another request;
/// `total_pages` bounds the requests when it is sent; and every departure
/// from the contract is named in the `[INBOX_PAGINATION]` log, with what
/// actually arrived, not hidden.
library;

import 'dart:convert';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scenario_mobile/core/api/api_client.dart';
import 'package:scenario_mobile/core/providers.dart';
import 'package:scenario_mobile/features/authentication/auth_controller.dart';
import 'package:scenario_mobile/features/conversations/inbox_controller.dart';
import 'package:scenario_mobile/features/directory/directory_providers.dart';

import 'support/grouped_server.dart';

typedef _Rewrite = Json Function(int page, Json body);

/// [GroupedServer], with each list response's body rewritten by [rewrite].
class _Rewriting implements HttpClientAdapter {
  _Rewriting(this.inner, this.rewrite);

  final GroupedServer inner;
  final _Rewrite rewrite;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final response = await inner.fetch(options, requestStream, cancelFuture);
    final uri = options.uri;
    if (!uri.path.endsWith('/conversations/grouped/') ||
        uri.queryParameters['page_size'] == '1' ||
        response.statusCode != 200) {
      return response;
    }
    final body =
        jsonDecode(await utf8.decoder.bind(response.stream).join()) as Json;
    final page = int.tryParse(uri.queryParameters['page'] ?? '') ?? 1;
    return ResponseBody.fromString(
      jsonEncode(rewrite(page, body)),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// `next` / `previous` as booleans: whether that page exists.
Json _booleans(int page, Json body) => {
  ...body,
  'next': body['next'] != null,
  'previous': body['previous'] != null,
};

ProviderContainer _container(HttpClientAdapter adapter) {
  final client = ApiClient.create(cookieJar: CookieJar());
  client.raw.httpClientAdapter = adapter;
  final container = ProviderContainer(
    overrides: [
      apiClientProvider.overrideWithValue(client),
      currentEmployeeProvider.overrideWith((ref) => testEmployee),
      channelsProvider.overrideWith((ref) async => const [testChannel5]),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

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

  List<String> warnings() => logs
      .where((l) => l.startsWith('[INBOX_PAGINATION]'))
      .where((l) => l.contains('] WARNING '))
      .toList();

  Future<(GroupedServer, ProviderContainer)> open(
    int groups, {
    int pageSize = 10,
    _Rewrite? rewrite,
    int? reportedTotalPages,
  }) async {
    final server = GroupedServer(
      singleGroups(groups),
      pageSize: pageSize,
      reportedTotalPages: reportedTotalPages,
    );
    final container = _container(
      rewrite == null ? server : _Rewriting(server, rewrite),
    );
    await container.read(inboxControllerProvider.future);
    return (server, container);
  }

  InboxController inbox(ProviderContainer c) =>
      c.read(inboxControllerProvider.notifier);
  InboxState state(ProviderContainer c) =>
      c.read(inboxControllerProvider).requireValue;

  group('booleans for next / previous (the logged response)', () {
    test('page 1 with next=true previous=false: more to load, no previous, '
        'and the log says what arrived', () async {
      final (_, c) = await open(30, rewrite: _booleans);

      expect(state(c).hasMore, isTrue);
      expect(
        has('API_RESPONSE', [
          'requestedPage=1',
          'hasNext=true',
          // Was hasPrevious=true: "false" read as a non-empty link.
          'hasPrevious=false',
          'next=bool:true',
          'previous=bool:false',
        ]),
        isTrue,
      );
      expect(
        has('WARNING LINK_NOT_URL', [
          'field=next',
          'value=bool:true',
          'contract=uri|null',
        ]),
        isTrue,
      );
      expect(
        has('WARNING LINK_NOT_URL', ['field=previous', 'value=bool:false']),
        isTrue,
      );
      expect(events('WARNING PREVIOUS_ON_FIRST_PAGE'), isEmpty);
    });

    test('next=false on the last page: no request after it', () async {
      final (server, c) = await open(30, rewrite: _booleans); // 3 pages
      await inbox(c).loadMore();
      await inbox(c).loadMore();
      expect(state(c).page, 3);
      expect(state(c).hasMore, isFalse);
      expect(state(c).groups, hasLength(30));

      await inbox(c).loadMore(); // the screen keeps asking as it scrolls
      expect(server.pagesRequested, [1, 2, 3]);
      expect(has('LOAD_MORE_REFUSED', ['reason=no_more_results']), isTrue);
      expect(events('OUT_OF_RANGE'), isEmpty);
    });

    test('the strings "true" / "false" behave the same', () async {
      final (server, c) = await open(
        20,
        rewrite: (page, body) => {
          ...body,
          'next': '${body['next'] != null}',
          'previous': '${body['previous'] != null}',
        },
      );
      await inbox(c).loadMore();
      await inbox(c).loadMore();
      expect(server.pagesRequested, [1, 2]);
      expect(state(c).hasMore, isFalse);
    });

    test('resync stops at the last page too', () async {
      final (server, c) = await open(30, rewrite: _booleans);
      await inbox(c).loadMore();
      await inbox(c).loadMore();
      server.requests.clear();

      await inbox(c).resync();
      expect(server.pagesRequested, [1, 2, 3]);
      expect(state(c).hasMore, isFalse);
      expect(state(c).groups, hasLength(30));
    });
  });

  group('contradictory metadata', () {
    test('a next on the last page (by total_pages) is not followed', () async {
      final (server, c) = await open(
        30,
        rewrite: (page, body) => page == 3
            ? {...body, 'next': 'https://x.test/grouped/?page=4'}
            : body,
      );
      await inbox(c).loadMore();
      await inbox(c).loadMore();
      expect(state(c).hasMore, isFalse);

      await inbox(c).loadMore();
      expect(server.pagesRequested, [1, 2, 3]);
      expect(
        has('WARNING NEXT_ON_LAST_PAGE', ['page=3', 'totalPages=3']),
        isTrue,
      );
      expect(has('GROUPS_PARSED', ['requestedPage=3', 'hasNext=false']), isTrue);
    });

    test('next=true on the last page is not followed either', () async {
      final (server, c) = await open(
        20,
        rewrite: (page, body) => {..._booleans(page, body), 'next': true},
      );
      await inbox(c).loadMore();
      await inbox(c).loadMore();
      expect(server.pagesRequested, [1, 2]);
      expect(state(c).hasMore, isFalse);
    });

    test('no next before the last page: next is believed, and it is said',
        () async {
      final (server, c) = await open(
        30,
        rewrite: (page, body) => {...body, 'next': null},
      );
      expect(state(c).hasMore, isFalse);
      await inbox(c).loadMore();
      expect(server.pagesRequested, [1]);
      expect(
        has('WARNING NO_NEXT_BEFORE_LAST_PAGE', ['page=1', 'totalPages=3']),
        isTrue,
      );
    });

    test('a previous on page 1 is named, and changes nothing', () async {
      final (server, c) = await open(
        20,
        rewrite: (page, body) => page == 1
            ? {...body, 'previous': 'https://x.test/grouped/?page=0'}
            : body,
      );
      expect(
        has('WARNING PREVIOUS_ON_FIRST_PAGE', ['page=1', 'previous=/grouped/']),
        isTrue,
      );
      await inbox(c).loadMore();
      expect(server.pagesRequested, [1, 2]);
      expect(state(c).groups, hasLength(20));
    });
  });

  group('missing fields', () {
    test('no next / previous / total_pages: the end, and the log says so',
        () async {
      final (server, c) = await open(
        30,
        rewrite: (page, body) => {...body}
          ..remove('next')
          ..remove('previous')
          ..remove('total_pages'),
      );
      expect(state(c).hasMore, isFalse);
      await inbox(c).loadMore();
      expect(server.pagesRequested, [1]);
      expect(
        has('API_RESPONSE', ['next=absent', 'previous=absent', 'hasNext=false']),
        isTrue,
      );
      expect(
        has('WARNING LINK_NOT_URL', ['field=next', 'value=absent']),
        isTrue,
      );
      expect(has('GROUPS_PARSED', ['totalPagesSource=derived']), isTrue);
    });

    test('no total_pages: next alone drives the paging', () async {
      final (server, c) = await open(
        25,
        rewrite: (page, body) => {...body}..remove('total_pages'),
      );
      expect(has('GROUPS_PARSED', ['totalPagesSource=derived']), isTrue);
      await inbox(c).loadMore();
      await inbox(c).loadMore();
      await inbox(c).loadMore();
      expect(server.pagesRequested, [1, 2, 3]);
      expect(state(c).groups, hasLength(25));
      expect(state(c).hasMore, isFalse);
    });
  });

  group('well-formed responses stay quiet', () {
    test('first, middle and last pages: no warnings, one request each',
        () async {
      final (server, c) = await open(30);
      expect(has('GROUPS_PARSED', ['totalPagesSource=raw']), isTrue);
      await inbox(c).loadMore();
      expect(
        has('API_RESPONSE', [
          'requestedPage=2',
          'hasNext=true',
          'hasPrevious=true',
        ]),
        isTrue,
      );
      await inbox(c).loadMore();
      await inbox(c).loadMore();
      expect(server.pagesRequested, [1, 2, 3]);
      expect(warnings(), isEmpty);
    });

    test('a single page: no load more', () async {
      final (server, c) = await open(4);
      expect(state(c).hasMore, isFalse);
      await inbox(c).loadMore();
      expect(server.pagesRequested, [1]);
      expect(warnings(), isEmpty);
    });

    test('an empty list: no load more, no warning', () async {
      final (server, c) = await open(0);
      expect(state(c).groups, isEmpty);
      expect(state(c).hasMore, isFalse);
      await inbox(c).loadMore();
      expect(server.pagesRequested, [1]);
      expect(warnings(), isEmpty);
    });
  });

  test('every request and its response share a sequence number', () async {
    final (_, c) = await open(20);
    await inbox(c).loadMore();
    expect(has('FETCH_START', ['seq=1', 'requestedPage=1']), isTrue);
    expect(has('API_RESPONSE', ['seq=1', 'requestedPage=1']), isTrue);
    expect(has('FETCH_START', ['seq=2', 'requestedPage=2']), isTrue);
    expect(has('API_RESPONSE', ['seq=2', 'requestedPage=2']), isTrue);
  });
}
