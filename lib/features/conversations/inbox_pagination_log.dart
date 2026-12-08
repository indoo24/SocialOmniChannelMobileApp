/// Development-only diagnostics for the Inbox's page-by-page loading.
///
/// Observability only: nothing here changes what is requested, parsed or shown.
/// Every line starts with `[INBOX_PAGINATION]` so it filters cleanly in Android
/// Studio or `adb logcat | findstr INBOX_PAGINATION`, and is a single line of
/// `key=value` pairs so a logcat split cannot separate a value from its event.
///
/// Goes through [AppLog.debug], the project's gate: compiled out of release
/// builds, and never written on a shipped app.
///
/// What is deliberately *not* logged: message text, customer names, phone
/// numbers, cookies, CSRF or push tokens, installation ids, or the response
/// body. The inbox `search=` term is routinely a customer's name or number, so
/// only its length is written — in the query, the filter summary and the
/// `next` / `previous` URLs alike. The counts and ids that remain describe
/// pages, channels, realtime event types and conversation ids, not people.
library;

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/logging/app_log.dart';
import '../../core/models/conversation.dart' show PageLinkShape, Paginated;
import '../../core/models/conversation_group.dart';
import 'inbox_date_range.dart';
import 'conversation_repository.dart' show ConversationFilters;

class InboxPaginationLog {
  static const tag = 'INBOX_PAGINATION';

  /// Count / page numbers of the previous response, and the query it answered
  /// (page removed), so a change *within one filter state* can be flagged.
  String? _lastQueryKey;
  int? _lastCount;
  int? _lastTotalPages;

  static void _emit(String event, Map<String, Object?> fields) {
    if (!kDebugMode) return;
    final body = fields.entries.map((e) => '${e.key}=${e.value}').join(' ');
    AppLog.debug(tag, body.isEmpty ? event : '$event $body');
  }

  static void _warn(String code, Map<String, Object?> fields) =>
      _emit('WARNING $code', fields);

  // -- request -------------------------------------------------------------

  /// A request for [page] is about to be sent to [endpoint]. [seq] numbers
  /// it; its response (or its drop as stale) carries the same number.
  void fetchStart({
    required String endpoint,
    required int page,
    required ConversationFilters filters,
    required Map<String, dynamic> query,
    int? seq,
  }) => _emit('FETCH_START', {
    'seq': ?seq,
    'endpoint': endpoint,
    'requestedPage': page,
    'filters': describeFilters(filters),
    'query': describeQuery(query),
  });

  /// The API answered with a page. `httpStatus` is 200 here by construction:
  /// the API client only hands back a body for a successful response, and
  /// raises [ApiException] (see [error]) for anything else.
  ///
  /// `hasNext` / `hasPrevious` are what the app read from the response
  /// ([Paginated.hasMore], [Paginated.hasPrevious]); `next` / `previous` say
  /// what the response actually held — a URL's path, `null`, `absent` (no
  /// such key), `bool:true` / `bool:false` (a boolean where the contract has
  /// a URL) or `<other>`.
  void apiResponse({
    required String endpoint,
    required int requestedPage,
    required Paginated<CustomerConversationGroup> result,
    required Map<String, dynamic> query,
    int? seq,
  }) {
    if (!kDebugMode) return;
    final hasNext = result.hasMore;
    final hasPrevious = result.hasPrevious;
    _emit('API_RESPONSE', {
      'seq': ?seq,
      'endpoint': endpoint,
      'requestedPage': requestedPage,
      'httpStatus': 200,
      'responsePage': result.page,
      'count': result.count,
      'pageSize': result.pageSize,
      'totalPages': result.totalPages,
      'resultsLength': result.results.length,
      // Rows the server sent, before per-row parsing: if this is larger than
      // resultsLength, the app dropped rows it could not parse.
      'rawResultsLength': result.rawResultsLength,
      'hasNext': hasNext,
      'hasPrevious': hasPrevious,
      'next': describeLink(result.nextShape, result.next, hasNext),
      'previous': describeLink(
        result.previousShape,
        result.previous,
        hasPrevious,
      ),
    });
    _checkResponse(
      requestedPage: requestedPage,
      result: result,
      query: query,
      hasNext: hasNext,
      hasPrevious: hasPrevious,
    );
  }

  /// The parsed page, as held in `InboxState.groups`. Counts only.
  ///
  /// [totalPagesSource] is `raw` when [totalPages] is the response's own
  /// `total_pages`, `derived` when the app worked it out from `count`.
  /// [hasNext] is whether the inbox will ask for a page after this one —
  /// the response's `next`, bounded by its `total_pages`.
  void groupsParsed({
    required int requestedPage,
    required int responsePage,
    required int totalPages,
    required List<CustomerConversationGroup> groups,
    String? totalPagesSource,
    bool? hasNext,
  }) => _emit('GROUPS_PARSED', {
    'requestedPage': requestedPage,
    'responsePage': responsePage,
    'totalPages': totalPages,
    'totalPagesSource': ?totalPagesSource,
    'hasNext': ?hasNext,
    'groupsCount': groups.length,
    'conversationCountInsideGroups': groups.fold<int>(
      0,
      (sum, g) => sum + g.conversations.length,
    ),
  });

  // -- loading more and refreshes -----------------------------------------

  /// The next batch is being requested because the agent scrolled near the end
  /// (or tapped Retry).
  void loadMore({
    required int nextPage,
    required int loadedGroups,
    required int knownTotalPages,
  }) => _emit('LOAD_MORE', {
    'nextPage': nextPage,
    'loadedGroups': loadedGroups,
    'knownTotalPages': knownTotalPages,
  });

  /// A load-more that was not made, and why: `no_more_results`, `busy`,
  /// `reloading` or `previous_error` (the footer's Retry owns that one).
  void loadMoreRefused({required String reason, required int loadedGroups}) =>
      _emit('LOAD_MORE_REFUSED', {
        'reason': reason,
        'loadedGroups': loadedGroups,
      });

  /// What appending a batch did to the loaded list.
  void appended({
    required int requestedPage,
    required int added,
    required int duplicatesDropped,
    required int totalLoaded,
    required bool hasMore,
  }) => _emit('APPENDED', {
    'requestedPage': requestedPage,
    'added': added,
    'duplicatesDropped': duplicatesDropped,
    'totalLoaded': totalLoaded,
    'hasMore': hasMore,
  });

  /// A response that arrived for a list that is no longer the one on screen
  /// (the filters changed, or the list was reloaded) and was dropped. [seq]
  /// is the dropped request's number (see [fetchStart]).
  void staleDropped({
    required String what,
    required int requestedPage,
    int? seq,
  }) => _emit('STALE_RESPONSE_DROPPED', {
    'seq': ?seq,
    'what': what,
    'requestedPage': requestedPage,
  });

  /// The refreshed top of the list was combined into the loaded one:
  /// `apply` (agent at the top: rows may move) or `patch` (scrolled down:
  /// rows are updated where they are, nothing moves).
  void headMerge({
    required String mode,
    required int loadedGroups,
    required int headGroups,
    required bool pending,
  }) => _emit('HEAD_MERGE', {
    'mode': mode,
    'loadedGroups': loadedGroups,
    'headGroups': headGroups,
    'pendingPill': pending,
  });

  /// One of `initial_load`, `filter_change`, `pull_to_refresh`, `realtime`
  /// (the quiet refresh, also used after the agent's own actions), `reset`
  /// (a quiet reload after a channel changed) or `manual_retry`.
  ///
  /// [detail] says, for a quiet refresh, what asked for it: `trigger`
  /// (`direct` — a call such as after the agent's own action — `realtime`,
  /// `back_to_top` or `after_reload`) and, for realtime, how many events,
  /// their types and the conversation ids they named.
  void refresh({
    required int currentPage,
    required String reason,
    Map<String, Object?> detail = const {},
  }) => _emit('REFRESH', {
    'currentPage': currentPage,
    'reason': reason,
    ...detail,
  });

  // -- realtime -------------------------------------------------------------

  /// A realtime event asked for the top of the list to be refetched.
  /// [action] is `scheduled` (it opened a settle window: the refetch runs
  /// when the window closes) or `coalesced` (a window was already open: it
  /// joins that refetch). [eventsInWindow] counts the window's events so far.
  /// Only the event type and the conversation id: never the payload.
  void realtimeEvent({
    required String event,
    required int? conversationId,
    required String action,
    required int eventsInWindow,
  }) => _emit('REALTIME_EVENT', {
    'event': event,
    'conversationId': conversationId ?? 'none',
    'action': action,
    'eventsInWindow': eventsInWindow,
  });

  /// A quiet refresh was asked for while one was already running: it is
  /// queued — one more runs when the current one ends, however many arrive.
  void refreshQueued(Map<String, Object?> detail) =>
      _emit('REFRESH_QUEUED', {'alreadyRunning': true, ...detail});

  /// A quiet refresh that was not made, and why: `reloading` (the list is
  /// being reloaded from the top; one runs when that is done) or `no_list`
  /// (nothing is loaded to refresh).
  void refreshSkipped({
    required String reason,
    Map<String, Object?> detail = const {},
  }) => _emit('REFRESH_SKIPPED', {'reason': reason, ...detail});

  // -- failures ------------------------------------------------------------

  void error({
    required String endpoint,
    required int requestedPage,
    required int? knownTotalPages,
    required Object error,
  }) {
    if (!kDebugMode) return;
    final status = error is ApiException ? error.statusCode : null;
    _emit('ERROR', {
      'endpoint': endpoint,
      'requestedPage': requestedPage,
      'httpStatus': status ?? 'none',
      'errorType': error.runtimeType,
      // ApiException messages are written to be safe to show (never a raw
      // body). Anything else could carry data, so it is not logged.
      'errorMessage': error is ApiException ? error.message : '<not logged>',
    });
    if (status == 404 && requestedPage > 1) {
      _emit('OUT_OF_RANGE', {
        'endpoint': endpoint,
        'requestedPage': requestedPage,
        'knownTotalPages': knownTotalPages ?? 'unknown',
        'httpStatus': status,
      });
    }
  }

  // -- consistency checks --------------------------------------------------

  void _checkResponse({
    required int requestedPage,
    required Paginated<CustomerConversationGroup> result,
    required Map<String, dynamic> query,
    required bool hasNext,
    required bool hasPrevious,
  }) {
    final page = result.page;
    final totalPages = result.totalPages;

    if (page > 0 && page != requestedPage) {
      _warn('RESPONSE_PAGE_MISMATCH', {
        'requestedPage': requestedPage,
        'responsePage': page,
      });
    }
    if (totalPages > 0 && requestedPage > totalPages) {
      _warn('PAGE_GT_TOTAL', {
        'requestedPage': requestedPage,
        'totalPages': totalPages,
      });
    }
    if (result.results.isEmpty && result.count > 0) {
      _warn('EMPTY_VALID_PAGE', {
        'page': page,
        'totalPages': totalPages,
        'count': result.count,
        'rawResultsLength': result.rawResultsLength,
      });
    }
    final next = describeLink(result.nextShape, result.next, hasNext);
    final previous = describeLink(
      result.previousShape,
      result.previous,
      hasPrevious,
    );
    // The contract has a URL or null in both. Anything else is read for what
    // it says (see [PageLinkShape]) — and said here, not passed over.
    for (final (field, shape, value) in [
      ('next', result.nextShape, next),
      ('previous', result.previousShape, previous),
    ]) {
      if (shape != PageLinkShape.url && shape != PageLinkShape.none) {
        _warn('LINK_NOT_URL', {
          'field': field,
          'value': value,
          'contract': 'uri|null',
          'page': page,
        });
      }
    }
    if (totalPages > 0 && page >= totalPages && hasNext) {
      _warn('NEXT_ON_LAST_PAGE', {
        'page': page,
        'totalPages': totalPages,
        'next': next,
      });
    }
    // The page this answers: the response's own, or the one asked for.
    final answered = page > 0 ? page : requestedPage;
    if (totalPages > 0 && answered < totalPages && !hasNext) {
      _warn('NO_NEXT_BEFORE_LAST_PAGE', {
        'page': answered,
        'totalPages': totalPages,
        'next': next,
      });
    }
    if (page > 1 && !hasPrevious) {
      _warn('MISSING_PREVIOUS', {'page': page, 'previous': previous});
    }
    if (answered == 1 && hasPrevious) {
      _warn('PREVIOUS_ON_FIRST_PAGE', {'page': answered, 'previous': previous});
    }

    // The same filters should keep answering with the same totals. (Live
    // traffic legitimately moves `count`; this flags it, it does not judge.)
    final key = _queryKey(query);
    if (_lastQueryKey == key &&
        (_lastCount != result.count || _lastTotalPages != totalPages)) {
      _warn('METADATA_CHANGED', {
        'previousCount': _lastCount,
        'currentCount': result.count,
        'previousTotalPages': _lastTotalPages,
        'currentTotalPages': totalPages,
        'page': page,
      });
    }
    _lastQueryKey = key;
    _lastCount = result.count;
    _lastTotalPages = totalPages;
  }

  // -- redaction -----------------------------------------------------------

  /// The query as sent, with the `search` term reduced to its length.
  static String describeQuery(Map<String, dynamic> query) {
    final safe = <String, Object?>{
      for (final e in query.entries)
        e.key: e.key == 'search' ? _redactedSearch('${e.value}') : e.value,
    };
    return '{${safe.entries.map((e) => '${e.key}: ${e.value}').join(', ')}}';
  }

  /// [ConversationFilters] as flags, never the search text.
  static String describeFilters(ConversationFilters f) =>
      'status=${f.status} priority=${f.priority} provider=${f.provider} '
      'assignedToMe=${f.assignedToMe} unassigned=${f.unassigned} '
      'unread=${f.unread} searchLength=${f.search.trim().length} '
      'accounts=${f.selectedAccounts} '
      'channelConnections=${f.channelConnections} '
      'dateRange=${f.dateRange?.toQuery() ?? 'all_time'}';

  /// What a response's `next` / `previous` held: a URL as [describeUrl]
  /// writes it, `null`, `absent` (the key was missing), `bool:true` /
  /// `bool:false` (a boolean, or the string "true"/"false", in place of a
  /// URL) or `<other>`. [exists] is what the app read it as.
  static String describeLink(PageLinkShape shape, String? url, bool exists) =>
      switch (shape) {
        PageLinkShape.url => describeUrl(url),
        PageLinkShape.none => 'null',
        PageLinkShape.absent => 'absent',
        PageLinkShape.flag => 'bool:$exists',
        PageLinkShape.other => '<other>',
      };

  /// A `next` / `previous` URL as path and query, without scheme or host, and
  /// with any `search` value redacted.
  static String describeUrl(String? url) {
    if (url == null || url.isEmpty) return 'null';
    final uri = Uri.tryParse(url);
    if (uri == null) return '<unparseable>';
    final params = <String, String>{
      for (final e in uri.queryParameters.entries)
        e.key: e.key == 'search' ? _redactedSearch(e.value) : e.value,
    };
    final query = params.entries.map((e) => '${e.key}=${e.value}').join('&');
    return query.isEmpty ? uri.path : '${uri.path}?$query';
  }

  static String _redactedSearch(String value) =>
      '<redacted:${value.length} chars>';

  /// The query without its page, so two pages of one filter state compare
  /// equal.
  static String _queryKey(Map<String, dynamic> query) {
    final keys = query.keys.where((k) => k != 'page').toList()..sort();
    return keys.map((k) => '$k=${query[k]}').join('&');
  }
}
