/// Inbox list state: loaded as the agent scrolls, filterable,
/// realtime-merged.
///
/// The list is authoritative from REST. WebSocket events do not patch rows from
/// their payload — they trigger a refetch of the *top* of the list, which is
/// folded into what is already loaded. That is what keeps the app from
/// becoming a second database that slowly disagrees with the server.
///
/// ## Infinite scrolling
///
/// `GET /conversations/grouped/` is page-number pagination over **groups** —
/// one row per customer, carrying their threads (30 groups per batch by
/// default). The inbox loads the first batch when it opens and, as the agent
/// nears the end of what is loaded, asks for the next ([loadMore]) and
/// *appends* it; nothing already loaded is replaced. Whether another batch
/// exists is the response's own `next` link — never a page count worked out
/// here — and `count` / `total_pages` are the server's. Rows are shown as the
/// server sent them: no client-side grouping or filtering, and the only
/// processing a batch gets is dropping a group that is already held.
///
/// New filters or a new search throw the loaded list away and start again at
/// the first batch. Every request remembers which list it was asked for
/// ([_epoch]) and is dropped if that list has since been replaced.
///
/// ## Realtime against an incremental list
///
/// A realtime refresh refetches only the first batch and folds it in
/// ([_refreshHead]) — one request however deep the agent has scrolled. At the
/// top, rows move as the server now orders them; scrolled down, rows are
/// updated where they stand so nothing shifts under the agent, and
/// [InboxState.hasPendingUpdates] raises the "New activity" pill for a change
/// that could not be shown without moving them. A refresh never returns the
/// agent to the top and never discards the groups they have loaded.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/conversation.dart';
import '../../core/models/conversation_group.dart';
import '../../core/models/conversation_review.dart';
import '../../core/models/directory.dart';
import '../../core/models/employee.dart';
import '../../core/providers.dart';
import '../authentication/auth_controller.dart';
import '../directory/directory_providers.dart';
import 'conversation_repository.dart';
import 'inbox_counts.dart';
import 'inbox_date_range.dart';
import 'inbox_list_merge.dart';
import 'inbox_pagination_log.dart';

export 'inbox_counts.dart';

/// Computes allowed channel IDs across all platforms, matching Web's `pn(selection, connections)`.
List<int>? computeAllowedChannelConnections(
  Map<String, int?> selectedAccounts,
  List<ChannelConnection>? channels,
) {
  if (channels == null || channels.isEmpty) return null;
  final hasSpecificSelection = selectedAccounts.values.any((id) => id != null);
  if (!hasSpecificSelection) return null;

  final activeChannels = channels.where(
    (c) => c.isActive && c.isConnected && !c.isMuted,
  );
  final allowedIds = <int>[];

  final byProvider = <String, List<ChannelConnection>>{};
  for (final c in activeChannels) {
    (byProvider[c.provider.toUpperCase()] ??= []).add(c);
  }

  for (final entry in byProvider.entries) {
    final provider = entry.key;
    final providerChannels = entry.value;
    final selectedId = selectedAccounts[provider];

    if (selectedId == null) {
      // "All accounts" for this provider: all its channels are allowed
      allowedIds.addAll(providerChannels.map((c) => c.id));
    } else {
      // Specific account selected: only include that channel if active
      if (providerChannels.any((c) => c.id == selectedId)) {
        allowedIds.add(selectedId);
      }
    }
  }

  return allowedIds..sort();
}

/// The accounts whose conversations the inbox may show: those the account
/// list still lists, active and not `DISCONNECTED` (its credential destroyed —
/// `POST …/disconnect/`). A degraded, failing or pending account stays in:
/// that is a passing problem, not a disconnection. Muted accounts are left
/// out, as the server leaves them out by default.
///
/// An allow-list, not a list of exclusions: a removed account is archived,
/// and an archived account is missing from the account list altogether (and
/// a 404 on `/channels/{id}/`) while the server keeps its conversations — and,
/// by default, still lists them in the inbox. Only naming the accounts that
/// remain, as `channel_connections`, keeps those out.
///
/// Null — no narrowing, the server's own default — when the list is unknown.
/// An empty list means none is eligible.
List<int>? eligibleInboxAccounts(List<ChannelConnection>? channels) {
  if (channels == null) return null;
  return [
    for (final c in channels)
      if (c.isActive && c.status.toUpperCase() != 'DISCONNECTED' && !c.isMuted)
        c.id,
  ]..sort();
}

/// [filters] for a request, limited to [accounts] unless the agent already
/// picked accounts (a pick only ever names connected ones).
ConversationFilters scopeToEligibleAccounts(
  ConversationFilters filters,
  List<int>? accounts,
) => filters.channelConnections != null || accounts == null
    ? filters
    : filters.copyWith(channelConnections: accounts);

bool _sameIds(List<int>? a, List<int>? b) {
  if (a == null || b == null) return a == b;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// The primary quick filters permanently visible in the Inbox header, in the
/// order shown: Needs reply (the default view), All, Mine, Need review,
/// Unread, Resolved, then Unassigned and Open. Each is identified by its
/// value, never its position.
enum InboxQuickFilter {
  needsReply,
  all,
  mine,
  needsReview,
  unread,
  resolved,
  unassigned,
  open,
}

/// The quick filters shown to someone who [canReview] (holds
/// `conversation.review`), in order. Need review is for them alone — it is
/// their own review queue — so for anyone else it is left out of the bar, not
/// disabled; the others keep their relative order.
///
/// In an employee's inbox ([employeeScoped]) Mine and Unassigned are left out
/// too: each names whose conversations to show, which the employee filter
/// already does — "assigned to Ahmed" cannot also be "assigned to me" or
/// "assigned to nobody".
List<InboxQuickFilter> visibleQuickFilters({
  required bool canReview,
  bool employeeScoped = false,
}) => [
  for (final filter in InboxQuickFilter.values)
    if ((filter != InboxQuickFilter.needsReview || canReview) &&
        !(employeeScoped && _ownershipQuickFilters.contains(filter)))
      filter,
];

/// The quick filters that say whose conversations to show.
const _ownershipQuickFilters = {
  InboxQuickFilter.mine,
  InboxQuickFilter.unassigned,
};

/// The statuses a quick filter sets, and so clears when another is chosen.
const _quickFilterStatuses = {'OPEN', 'RESOLVED'};

extension ConversationFiltersQuickFilterX on ConversationFilters {
  InboxQuickFilter get activeQuickFilter {
    // First: the view itself. An Unread or Mine chosen in the filter sheet
    // narrows it rather than replacing it.
    if (needsReply) return InboxQuickFilter.needsReply;
    if (unread) return InboxQuickFilter.unread;
    if (unassigned) return InboxQuickFilter.unassigned;
    if (assignedToMe) return InboxQuickFilter.mine;
    if (needsMyReview) return InboxQuickFilter.needsReview;
    if (status == 'OPEN') return InboxQuickFilter.open;
    if (status == 'RESOLVED') return InboxQuickFilter.resolved;
    return InboxQuickFilter.all;
  }
}

final inboxFiltersProvider =
    NotifierProvider<InboxFiltersController, ConversationFilters>(
      InboxFiltersController.new,
    );

class InboxFiltersController extends Notifier<ConversationFilters> {
  // Deliberately depends on nothing — least of all who is signed in. The auth
  // controller ends a session by invalidating the inbox providers, and a
  // provider that (transitively) depended on the auth controller would make
  // that a circular dependency. What follows from the signed-in employee's
  // capabilities is done where the tab is drawn (`InboxQuickFilterBar`), and
  // in [selectQuickFilter] by reading, not watching.
  @override
  ConversationFilters build() => defaultInboxFilters;

  /// What the inbox opens on: Needs reply, longest wait first.
  static const defaultInboxFilters = ConversationFilters(needsReply: true);

  void update(ConversationFilters filters) => state = filters;

  /// Oldest first or newest first, for the Needs reply view. A new order is a
  /// new list: the server sorts, and the inbox starts again at page 1.
  void setNeedsReplyOrder(NeedsReplyOrder order) {
    if (!state.needsReply || state.needsReplyOrder == order) return;
    state = state.copyWith(needsReplyOrder: order);
  }

  /// Only conversations active in [range]; null for All time. Everything else
  /// chosen is kept — and choosing another view or order keeps this, as on
  /// the web. A new range is a new list, from page 1; the one already in
  /// force changes nothing, so nothing is asked for again.
  void setDateRange(InboxDateRange? range) {
    if (state.dateRange == range) return;
    state = state.copyWith(dateRange: range, clearDateRange: range == null);
  }

  /// Exactly one quick filter at a time: choosing one turns the others off,
  /// including a status another quick filter set. A status chosen in the
  /// filter sheet (say WAITING_CUSTOMER) is left alone.
  void selectQuickFilter(InboxQuickFilter filter) {
    // Not offered to someone without the capability, so never selectable.
    if (filter == InboxQuickFilter.needsReview &&
        !ref.read(canProvider(Perm.conversationReview))) {
      return;
    }
    final quickStatus = _quickFilterStatuses.contains(state.status);
    final status = switch (filter) {
      InboxQuickFilter.open => 'OPEN',
      InboxQuickFilter.resolved => 'RESOLVED',
      _ => null,
    };
    state = state.copyWith(
      assignedToMe: filter == InboxQuickFilter.mine,
      unassigned: filter == InboxQuickFilter.unassigned,
      unread: filter == InboxQuickFilter.unread,
      needsMyReview: filter == InboxQuickFilter.needsReview,
      needsReply: filter == InboxQuickFilter.needsReply,
      // Choosing Needs reply opens it longest-wait first, as the web does.
      needsReplyOrder: NeedsReplyOrder.longestWaiting,
      status: status,
      clearStatus: status == null && quickStatus,
      // Every other quick filter narrows the employee's inbox and keeps it.
      // Mine and Unassigned (not offered there — [visibleQuickFilters]) would
      // contradict it, so choosing one anyway leaves it.
      clearAssignedEmployee: _ownershipQuickFilters.contains(filter),
    );
  }

  /// The inbox of one employee, opened from the Employees screen: every
  /// conversation assigned to them (the All view), nothing else carried over
  /// — no search, sheet filter or account pick from whatever was on screen
  /// before. Replaces any employee filter already active, so tapping someone
  /// else switches to their inbox rather than combining the two.
  void showEmployee(InboxEmployeeFilter employee) =>
      state = ConversationFilters(assignedEmployee: employee);

  /// Leaves an employee's inbox for the normal one — the inbox as it opens.
  /// Does nothing when no employee filter is active, so the agent's own
  /// choices in the normal inbox are left alone. Called by the banner's
  /// clear button and by every way into the inbox that is not "this
  /// employee's conversations" (the drawer's Inbox, the dashboard's Open
  /// inbox, a notification), so the filter never leaks into those.
  void clearEmployee() {
    if (state.assignedEmployee == null) return;
    state = defaultInboxFilters;
  }

  void selectAccount(
    String provider,
    int? channelId,
    List<ChannelConnection>? channels,
  ) {
    final key = provider.toUpperCase();
    final updated = Map<String, int?>.from(state.selectedAccounts);
    if (channelId == null) {
      updated.remove(key);
    } else {
      updated[key] = channelId;
    }
    final allowed = computeAllowedChannelConnections(updated, channels);
    state = state.copyWith(
      selectedAccounts: updated,
      channelConnections: allowed,
      clearChannelConnections: allowed == null,
    );
  }

  void clearSheetFilters() {
    state = state.copyWith(
      clearStatus: true,
      clearPriority: true,
      clearProvider: true,
      assignedToMe: false,
      unassigned: false,
      unread: false,
    );
  }

  /// Back to what the inbox opens on — or, in an employee's inbox, to that
  /// employee's whole inbox: only [clearEmployee] leaves it.
  void clear() => state = switch (state.assignedEmployee) {
    final employee? => ConversationFilters(assignedEmployee: employee),
    null => defaultInboxFilters,
  };
}

class InboxState {
  const InboxState({
    this.groups = const [],
    this.page = 1,
    this.totalPages = 1,
    this.total = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreError,
    this.hasPendingUpdates = false,
    this.navigation = 0,
  });

  /// Every group loaded so far, in the order the server sent them, the later
  /// pages appended to the earlier ones. Exactly what
  /// `GET /conversations/grouped/` returned — a customer and their threads per
  /// row — never regrouped or filtered here.
  final List<CustomerConversationGroup> groups;

  /// Every conversation nested in [groups], in row order.
  List<Conversation> get conversations => [
    for (final group in groups) ...group.conversations,
  ];

  /// The last page appended to [groups]; the next request asks for `page + 1`.
  final int page;

  /// What the server says there are (informational — whether there is a next
  /// batch is [hasMore], taken from the response's `next`).
  final int totalPages;

  /// Rows (groups) matching the filters across every page (`count`).
  final int total;

  /// Whether the server has another batch after [page]: its `next` link is
  /// present. Not derived from a page count.
  final bool hasMore;

  /// The next batch is being fetched. The list stays on screen; this only
  /// drives the small indicator at its end.
  final bool isLoadingMore;

  /// Why the last next-batch request failed, until Retry or a reload. The
  /// groups already loaded are untouched.
  final Object? loadMoreError;

  /// Something changed while the agent was scrolled down that could not be
  /// shown without moving the rows they are reading (a new or reordered
  /// group). The "New activity" pill offers to reload from the top.
  final bool hasPendingUpdates;

  /// Bumped when the list is replaced from the top (new filters, pull to
  /// refresh, reload) so the screen can return to the top once the new list
  /// is laid out. Appending a batch or merging the head never changes it.
  final int navigation;

  bool get isEmpty => groups.isEmpty;

  InboxState copyWith({
    List<CustomerConversationGroup>? groups,
    int? page,
    int? totalPages,
    int? total,
    bool? hasMore,
    bool? isLoadingMore,
    Object? loadMoreError,
    bool clearLoadMoreError = false,
    bool? hasPendingUpdates,
    int? navigation,
  }) => InboxState(
    groups: groups ?? this.groups,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    total: total ?? this.total,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreError: clearLoadMoreError
        ? null
        : (loadMoreError ?? this.loadMoreError),
    hasPendingUpdates: hasPendingUpdates ?? this.hasPendingUpdates,
    navigation: navigation ?? this.navigation,
  );
}

class InboxController extends AsyncNotifier<InboxState> {
  /// The filters the loaded list was fetched with — the agent's, limited to
  /// the eligible accounts ([eligibleInboxAccounts]). Every batch request
  /// uses these, never whatever the filter bar says at that moment.
  ConversationFilters _listFilters = const ConversationFilters();

  /// Reloads from the top in progress. A head refresh waits them out: it
  /// could otherwise fold rows fetched for the previous account scope into
  /// the list that replaces it.
  int _reloads = 0;

  /// Identifies the list the agent is looking at. Bumped whenever it is
  /// replaced from the top — new filters or search, pull to refresh, a reload.
  /// Every request captures it when it starts and drops its own result if it
  /// has moved on: a response for a list that is no longer on screen must
  /// never be appended to, or merged into, the one that is.
  int _epoch = 0;

  /// Source of [InboxState.navigation].
  int _navigation = 0;

  /// Whether the agent is at the top of the list, as reported by the screen
  /// ([followHead]). True when no screen reports (nothing on screen to
  /// disturb).
  bool _atHead = true;

  bool _quietRefreshRunning = false;
  bool _quietRefreshAgain = false;

  /// What asked for the head refresh [_refetchQuietly] runs next, and what
  /// asked for one while it was already running. For the log only.
  _RefreshTrigger? _nextTrigger;
  _RefreshTrigger? _queuedTrigger;

  /// A head refresh was asked for while the list was being reloaded and was
  /// skipped: the reload's request may have left before the change it was
  /// asked for, so one runs as soon as the reload is done ([_afterReload]).
  bool _headAfterReload = false;

  /// How long a refresh asked for by a realtime event waits for the rest of
  /// its burst ([refreshForEvent]). The server sends the events of one change
  /// together — a customer's message brings `message.created` and
  /// `conversation.updated` within milliseconds — and each used to start its
  /// own refetch of the top of the list. The window opens with the first event and is not pushed back by
  /// later ones, so a steady stream of events still refreshes the list
  /// every [realtimeSettle] at most, never later.
  static const realtimeSettle = Duration(milliseconds: 150);
  Timer? _settleTimer;
  _RefreshTrigger? _settling;

  /// Numbers each grouped request ([_request]) so a log line can tie a
  /// response — or a stale one dropped — to the request that asked for it.
  int _requestSeq = 0;
  final _seqOf = Expando<int>('inboxRequestSeq');

  /// Pin states the server has confirmed, each numbered by [_confirmSeq] when
  /// it arrived. A list request started *before* a confirmation can still
  /// answer with the old `is_pinned`; its rows get the confirmed state put
  /// back ([_withConfirmedPins]). A request started after it is the server's
  /// own, current answer and is taken as sent.
  final _confirmedPins = <int, ({bool pinned, int seq})>{};

  /// Mark-handleds the server has confirmed ([markedHandled]), numbered the
  /// same way: an answer to a list request started before one still has that
  /// thread needing a reply, and is corrected ([_withConfirmedHandled]). One
  /// started after it is taken as sent — a customer message since then needs
  /// a reply again, and that answer says so.
  final _confirmedHandled = <int, int>{};

  /// Numbers every confirmation above, in the order they arrived.
  int _confirmSeq = 0;

  /// Mark-handleds shown ahead of the server ([beginHandled]): sent, not yet
  /// answered. Every list answer leaves them out of Needs reply — whenever
  /// it was asked for, since until the server records it any answer still
  /// lists them — and the row comes back only if the server refuses
  /// ([restoreHandled]).
  final _pendingHandled = <int>{};

  /// Rows marked ahead of the server whose exit animation is still playing:
  /// they leave the list when it ends ([dropHandledRow]), not before — even
  /// if the server confirms first.
  final _exitingHandled = <int>{};

  /// Where each pending row stood when it was taken off, to put it back
  /// there if the server refuses.
  final _hiddenRows = <int, _HiddenRow>{};

  /// Development-only `[INBOX_PAGINATION]` diagnostics. Observes; never steers.
  final _pagelog = InboxPaginationLog();
  bool _hasBuilt = false;

  @override
  Future<InboxState> build() async {
    // Rebuilds whenever the filters change — no manual resubscription.
    final filters = ref.watch(inboxFiltersProvider);
    // Whatever was loading for the previous list is dropped when it lands;
    // this build is the list now.
    final epoch = ++_epoch;
    ref.onDispose(_cancelSettle);

    // When channels change (disconnected, removed, reconnected), drop a
    // selected-account filter that points at a channel that is no longer
    // usable. That changes the *filters*, so the server answers the new
    // question; the rows themselves are never filtered here.
    ref.listen<AsyncValue<List<ChannelConnection>>>(channelsProvider, (
      prev,
      next,
    ) {
      final channels = next.value;
      final current = state.value;
      if (current != null && channels != null && channels.isNotEmpty) {
        final currentFilters = ref.read(inboxFiltersProvider);
        if (currentFilters.hasActiveAccountFilter) {
          final activeIds = channels
              .where((c) => c.isActive && c.isConnected && !c.isMuted)
              .map((c) => c.id)
              .toSet();
          bool needsReconcile = false;
          final updatedAccounts = Map<String, int?>.from(
            currentFilters.selectedAccounts,
          );
          for (final entry in currentFilters.selectedAccounts.entries) {
            if (entry.value != null && !activeIds.contains(entry.value)) {
              updatedAccounts.remove(entry.key);
              needsReconcile = true;
            }
          }
          if (needsReconcile) {
            final allowed = computeAllowedChannelConnections(
              updatedAccounts,
              channels,
            );
            ref
                .read(inboxFiltersProvider.notifier)
                .update(
                  currentFilters.copyWith(
                    selectedAccounts: updatedAccounts,
                    channelConnections: allowed,
                    clearChannelConnections: allowed == null,
                  ),
                );
            return;
          }
        }
      }
      // An account was disconnected (or reconnected) — here or on another
      // device, seen the next time the account list is read. The loaded
      // list was fetched for the old set: reload it for the new one.
      if (current != null &&
          channels != null &&
          _reloads == 0 &&
          !state.isLoading) {
        final wanted = scopeToEligibleAccounts(
          ref.read(inboxFiltersProvider),
          eligibleInboxAccounts(channels),
        ).channelConnections;
        if (!_sameIds(wanted, _listFilters.channelConnections)) {
          _resetQuietly();
        }
      }
    });

    // New filters (or a new search) always start again at the first batch,
    // with nothing carried over from the previous query.
    _listFilters = filters;
    _pagelog.refresh(
      currentPage: 1,
      reason: _hasBuilt ? 'filter_change' : 'initial_load',
    );
    _hasBuilt = true;
    final first = await _firstBatch(filters, navigation: ++_navigation);
    if (epoch == _epoch) _listFilters = first.filters;
    // A change announced while this load was out was not refreshed for (see
    // [_refreshHead]): refresh the top once the list is on screen.
    if (_headAfterReload) Future<void>(_afterReload);
    return first.state;
  }

  /// The eligible accounts ([eligibleInboxAccounts]) from the account list,
  /// read fresh when it was just invalidated. Null — no narrowing — if the
  /// list cannot be read in time; the channel listener catches up when it
  /// arrives.
  Future<List<int>?> _eligibleAccounts() async {
    try {
      final channels = await ref
          .read(channelsProvider.future)
          .timeout(const Duration(seconds: 5));
      return eligibleInboxAccounts(channels);
    } catch (_) {
      return null;
    }
  }

  // -- requests -------------------------------------------------------------

  /// One batch of [filters] from `GET /conversations/grouped/`, logged. The
  /// server applies visibility, muted channels and every filter *before* it
  /// paginates; nothing is filtered or regrouped here.
  Future<Paginated<CustomerConversationGroup>> _request(
    ConversationFilters filters,
    int page,
  ) async {
    final employeeId = ref.read(currentEmployeeProvider)?.id;
    // The same call the repository makes to build its query, so the log shows
    // the parameters actually sent.
    final query = filters.toQuery(page, employeeId);
    final seq = ++_requestSeq;
    _pagelog.fetchStart(
      endpoint: ConversationRepository.groupedPath,
      page: page,
      filters: filters,
      query: query,
      seq: seq,
    );

    final Paginated<CustomerConversationGroup> result;
    try {
      result = await ref
          .read(conversationRepositoryProvider)
          .listGrouped(
            filters: filters,
            page: page,
            currentEmployeeId: employeeId,
          );
    } catch (error) {
      _pagelog.error(
        endpoint: ConversationRepository.groupedPath,
        requestedPage: page,
        knownTotalPages: state.value?.totalPages,
        error: error,
      );
      rethrow;
    }
    _seqOf[result] = seq;
    _pagelog.apiResponse(
      endpoint: ConversationRepository.groupedPath,
      requestedPage: page,
      result: result,
      query: query,
      seq: seq,
    );
    _pagelog.groupsParsed(
      requestedPage: page,
      responsePage: _pageOf(result, page),
      totalPages: _totalPages(result, _pageOf(result, page)),
      totalPagesSource: result.totalPages > 0 ? 'raw' : 'derived',
      hasNext: _hasNextPage(result, _pageOf(result, page)),
      groups: result.results,
    );
    return result;
  }

  /// Whether a page after [page] is worth asking for: the server says one
  /// exists ([Paginated.hasMore] — its `next`) and its own `total_pages`,
  /// when it sends one, does not make [page] the last. Should the two
  /// disagree (logged as `NEXT_ON_LAST_PAGE`), `total_pages` wins: a request
  /// past it can only answer 404.
  static bool _hasNextPage(
    Paginated<CustomerConversationGroup> result,
    int page,
  ) => result.hasMore && (result.totalPages <= 0 || page < result.totalPages);

  /// Load-more batches in a row that added no group (see [loadMore]).
  int _barrenBatches = 0;

  /// After this many such batches the list is taken to have ended.
  static const _maxBarrenBatches = 3;

  /// The first batch of [filters] — limited to the eligible accounts — as a
  /// whole list, with the filters it was fetched with, which every later
  /// batch of that list uses.
  Future<({InboxState state, ConversationFilters filters})> _firstBatch(
    ConversationFilters filters, {
    required int navigation,
  }) async {
    _barrenBatches = 0;
    final confirmSeq = _confirmSeq;
    final scoped = scopeToEligibleAccounts(filters, await _eligibleAccounts());
    final result = await _request(scoped, 1);
    final page = _pageOf(result, 1);
    return (
      state: InboxState(
        groups: _withConfirmed(
          appendDeduped(const [], result.results).groups,
          confirmSeq,
          scoped,
        ),
        page: page,
        totalPages: _totalPages(result, page),
        total: result.count,
        hasMore: _hasNextPage(result, page),
        navigation: navigation,
      ),
      filters: scoped,
    );
  }

  /// The page the server says it answered, or the one that was asked for when
  /// the response does not say.
  static int _pageOf(Paginated<CustomerConversationGroup> result, int asked) =>
      result.page > 0 ? result.page : asked;

  /// `total_pages` as sent; derived from `count` for a response without it
  /// (30 per page, the backend default), never less than what `next` proves.
  /// Informational only — whether there is more is the response's `next`.
  static int _totalPages(
    Paginated<CustomerConversationGroup> result,
    int page,
  ) {
    if (result.totalPages > 0) return result.totalPages;
    final size = result.pageSize > 0 ? result.pageSize : 30;
    final fromCount = (result.count + size - 1) ~/ size;
    final atLeast = result.hasMore ? page + 1 : page;
    return fromCount > atLeast ? fromCount : atLeast;
  }

  // -- loading more ---------------------------------------------------------

  /// Fetches the next batch and appends it, when the server has one.
  ///
  /// Called by the screen as the agent nears the end of the list, as often as
  /// scrolling likes: it is a no-op unless a batch is wanted and none is
  /// already on its way. [InboxState.isLoadingMore] is set *before* the request
  /// is sent, in the same synchronous step, so a second call — however quickly
  /// it follows — sees it and returns.
  ///
  /// The list on screen is never replaced or cleared: the batch is appended
  /// (without any group already held), a failure keeps everything and records
  /// [InboxState.loadMoreError] for the footer's Retry, and a response that
  /// belongs to a list that has since been replaced is dropped.
  Future<void> loadMore() async {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null || state.isLoading) {
      _pagelog.loadMoreRefused(reason: 'reloading', loadedGroups: 0);
      return;
    }
    if (!current.hasMore) {
      _pagelog.loadMoreRefused(
        reason: 'no_more_results',
        loadedGroups: current.groups.length,
      );
      return;
    }
    if (current.isLoadingMore) {
      _pagelog.loadMoreRefused(
        reason: 'busy',
        loadedGroups: current.groups.length,
      );
      return;
    }
    if (current.loadMoreError != null) {
      _pagelog.loadMoreRefused(
        reason: 'previous_error',
        loadedGroups: current.groups.length,
      );
      return;
    }

    final epoch = _epoch;
    final filters = _listFilters;
    final page = current.page + 1;
    _pagelog.loadMore(
      nextPage: page,
      loadedGroups: current.groups.length,
      knownTotalPages: current.totalPages,
    );
    state = AsyncData(current.copyWith(isLoadingMore: true));
    final confirmSeq = _confirmSeq;

    try {
      final result = await _request(filters, page);
      if (!ref.mounted) return;
      if (epoch != _epoch) {
        _pagelog.staleDropped(
          what: 'load_more',
          requestedPage: page,
          seq: _seqOf[result],
        );
        return;
      }
      // Re-read: the list may have been patched or merged while this was in
      // flight (a realtime refresh), and the append must land on that.
      final latest = state.value ?? current;
      final merged = appendDeduped(
        latest.groups,
        _withConfirmed(result.results, confirmSeq, filters),
      );
      // Never behind the page asked for: a response that reports an earlier
      // page would otherwise have the same page asked for again, forever.
      final reported = _pageOf(result, page);
      final answered = reported > page ? reported : page;
      // The end of the list is reached when the server says so (`next`), but
      // also when its pages stop bringing anything new: an empty page, or
      // [_maxBarrenBatches] batches in a row holding only rows already shown.
      // Otherwise a `next` that never ends would keep the spinner forever.
      _barrenBatches = merged.added > 0 ? 0 : _barrenBatches + 1;
      final hasMore =
          _hasNextPage(result, answered) &&
          result.results.isNotEmpty &&
          _barrenBatches < _maxBarrenBatches;
      _pagelog.appended(
        requestedPage: page,
        added: merged.added,
        duplicatesDropped: merged.duplicates,
        totalLoaded: merged.groups.length,
        hasMore: hasMore,
      );
      state = AsyncData(
        latest.copyWith(
          groups: merged.groups,
          page: answered,
          totalPages: _totalPages(result, answered),
          total: result.count,
          hasMore: hasMore,
          isLoadingMore: false,
          clearLoadMoreError: true,
        ),
      );
    } catch (error) {
      if (!ref.mounted) return;
      if (epoch != _epoch) {
        _pagelog.staleDropped(what: 'load_more_error', requestedPage: page);
        return;
      }
      final latest = state.value ?? current;
      // The list shrank under the agent and the page they would reach next no
      // longer exists: that is the end of the list, not a failure to retry.
      final pastTheEnd = error is ApiException && error.statusCode == 404;
      state = AsyncData(
        pastTheEnd
            ? latest.copyWith(hasMore: false, isLoadingMore: false)
            : latest.copyWith(isLoadingMore: false, loadMoreError: error),
      );
    }
  }

  /// The footer's Retry: clears the failure and asks for the same batch again.
  Future<void> retryLoadMore() async {
    final current = state.value;
    if (current == null || current.loadMoreError == null) return;
    _pagelog.refresh(currentPage: current.page, reason: 'manual_retry');
    state = AsyncData(current.copyWith(clearLoadMoreError: true));
    await loadMore();
  }

  // -- reloading ------------------------------------------------------------

  /// Pull to refresh, and the "new activity" pill: the list is reloaded from
  /// the top — the first batch replaces everything — while the current one
  /// stays visible until it arrives, so the screen does not blank out under
  /// the agent's thumb.
  Future<void> refresh() async {
    _pagelog.refresh(currentPage: 1, reason: 'pull_to_refresh');
    final epoch = ++_epoch;
    _reloads++;
    try {
      ref.invalidate(channelsProvider);
      ref.refreshInboxCounts(now: true);
      final filters = ref.read(inboxFiltersProvider);
      final fresh = await _firstBatch(filters, navigation: ++_navigation);
      if (!ref.mounted || epoch != _epoch) return;
      _listFilters = fresh.filters;
      state = AsyncData(fresh.state);
    } on ApiException catch (error, stack) {
      if (!ref.mounted || epoch != _epoch) return;
      state = AsyncError(error, stack);
    } finally {
      _reloads--;
      _afterReload();
    }
  }

  /// Called after the agent's own actions, and by the realtime bridge for a
  /// change it must not wait for (access revoked). Silent — no spinner for a
  /// background refresh the agent did not ask for. Realtime events that can
  /// change the list go through [refreshForEvent], which runs this once per
  /// burst.
  ///
  /// By default it refetches only the *top* of the list and folds it into
  /// what is loaded (see [_refreshHead]): the agent's place and everything
  /// they have scrolled through are kept. With [reset] it reloads from the top
  /// instead — for a change that can remove rows anywhere in the list, such as
  /// a channel being connected or disconnected — still without a spinner, and
  /// leaving the list as it is if that fails.
  Future<void> refreshQuietly({bool reset = false}) async {
    final trigger = _nextTrigger ?? _RefreshTrigger('direct');
    _nextTrigger = null;
    ref.invalidate(channelsProvider);
    ref.refreshInboxCounts();
    if (reset) {
      await _resetQuietly();
    } else {
      await _refetchQuietly(trigger);
    }
  }

  /// A realtime [event] that can change the list — a new conversation or
  /// message, an assignment, a status change, a deleted message — about
  /// [conversationId].
  ///
  /// The server announces one change with several events at once (a
  /// customer's message brings `message.created` and `conversation.updated`
  /// together), and each used to refetch the top of the list on its own. The
  /// first event now opens a [realtimeSettle] window; the ones that arrive
  /// within it join it, and when it closes [refreshQuietly] runs once for all
  /// of them. The window is not extended by later events, so the list is
  /// never more than [realtimeSettle] behind a burst, however long it lasts.
  ///
  /// Only the list waits. The bridge re-reads the counts, the open
  /// conversation, access checks and delivery ticks for each event straight
  /// away.
  void refreshForEvent(String event, {int? conversationId}) {
    if (!ref.mounted) return;
    final trigger = _RefreshTrigger.event(event, conversationId);
    final settling = _settling;
    final window = _settling = settling == null
        ? trigger
        : settling.merge(trigger);
    final open = _settleTimer != null;
    _pagelog.realtimeEvent(
      event: event,
      conversationId: conversationId,
      action: open ? 'coalesced' : 'scheduled',
      eventsInWindow: window.eventCount,
    );
    if (open) return;
    _settleTimer = Timer(realtimeSettle, _settled);
  }

  /// The settle window closed: refresh once for every event it gathered.
  void _settled() {
    _settleTimer = null;
    final trigger = _settling;
    _settling = null;
    if (trigger == null || !ref.mounted) return;
    _nextTrigger = trigger;
    refreshQuietly();
  }

  /// The list is rebuilt (new filters) or disposed: a window still open is
  /// dropped. A rebuild fetches the top of the list itself, after the events
  /// that opened it arrived.
  void _cancelSettle() {
    _settleTimer?.cancel();
    _settleTimer = null;
    _settling = null;
  }

  /// The screen reports whether the agent is at the top of the list. Coming
  /// back to the top applies a change that was held back.
  void followHead(bool atHead) {
    _atHead = atHead;
    if (atHead &&
        !_quietRefreshRunning &&
        (state.value?.hasPendingUpdates ?? false)) {
      _refetchQuietly(_RefreshTrigger('back_to_top'));
    }
  }

  /// A reload from the top has finished. If a head refresh was skipped while
  /// it ran ([_refreshHead]), run it now: the reload's request may have left
  /// before the change that refresh was for.
  void _afterReload() {
    if (!_headAfterReload || _reloads > 0 || !ref.mounted) return;
    // A rebuild still loading calls this again when it is done (see build).
    if (state.isLoading) return;
    _headAfterReload = false;
    unawaited(_refetchQuietly(_RefreshTrigger('after_reload')));
  }

  /// The inbox screen went away: nothing is on screen to disturb, so later
  /// refreshes apply directly again.
  void screenDetached() => _atHead = true;

  Future<void> _resetQuietly() async {
    _pagelog.refresh(currentPage: 1, reason: 'reset');
    final epoch = ++_epoch;
    _reloads++;
    try {
      final filters = ref.read(inboxFiltersProvider);
      final fresh = await _firstBatch(filters, navigation: ++_navigation);
      if (!ref.mounted || epoch != _epoch) return;
      _listFilters = fresh.filters;
      state = AsyncData(fresh.state);
    } on ApiException {
      // Leave the list on screen as it is. A batch that was loading for it
      // was dropped when this reset began, so it is no longer loading.
      final current = state.value;
      if (ref.mounted &&
          epoch == _epoch &&
          current != null &&
          current.isLoadingMore) {
        state = AsyncData(current.copyWith(isLoadingMore: false));
      }
    } finally {
      _reloads--;
      _afterReload();
    }
  }

  Future<void> _refetchQuietly(_RefreshTrigger trigger) async {
    // Events arrive in bursts: one refetch at a time, plus one more if any
    // arrived while it ran, instead of a request per event racing the rest.
    // Never two at once, so an older head can never land after a newer one.
    if (_quietRefreshRunning) {
      _quietRefreshAgain = true;
      final queued = _queuedTrigger;
      final merged = _queuedTrigger = queued == null
          ? trigger
          : queued.merge(trigger);
      _pagelog.refreshQueued(merged.describe());
      return;
    }
    _quietRefreshRunning = true;
    var current = trigger;
    try {
      do {
        _quietRefreshAgain = false;
        await _refreshHead(current);
        current = _queuedTrigger ?? current;
        _queuedTrigger = null;
      } while (_quietRefreshAgain && ref.mounted);
    } finally {
      _quietRefreshRunning = false;
      _queuedTrigger = null;
    }
  }

  /// Refetches the first batch and folds it into the loaded list.
  ///
  /// New activity lives at the top, so that is all that is asked for — one
  /// request however deep the agent has scrolled — and the groups they have
  /// loaded are kept, not discarded.
  ///
  /// * **At the top** the fresh rows are put first and the rest of the list
  ///   follows ([mergeHead]): a conversation with a new message moves up, with
  ///   its new preview and unread count, and is not duplicated. When only the
  ///   first batch is loaded the fresh rows simply *are* the list, so a row
  ///   the server no longer returns goes too.
  /// * **Scrolled down** nothing may move under the agent, so each row the
  ///   fresh batch carries is updated *where it is* ([patchInPlace]) — previews,
  ///   unread counts and ticks stay current — and if the batch also holds a
  ///   row the list lacks, or a different order, [InboxState.hasPendingUpdates]
  ///   raises the "New activity" pill instead of moving anything.
  ///
  /// Never touches [InboxState.navigation], so the screen is never sent back
  /// to the top. How deep the list is loaded ([InboxState.page]) is kept.
  Future<void> _refreshHead(_RefreshTrigger trigger) async {
    final before = state.value;
    // A reload brings the top of the list itself, for the current account
    // scope; a head fetched alongside could carry the previous one's rows.
    // But its request may have left before the change this refresh is for,
    // so one runs as soon as it is done ([_afterReload]).
    final reloading = state.isLoading || _reloads > 0;
    if (before == null || reloading) {
      if (reloading) _headAfterReload = true;
      _pagelog.refreshSkipped(
        reason: reloading ? 'reloading' : 'no_list',
        detail: trigger.describe(),
      );
      return;
    }
    _pagelog.refresh(
      currentPage: 1,
      reason: 'realtime',
      detail: trigger.describe(),
    );

    final epoch = _epoch;
    final confirmSeq = _confirmSeq;
    try {
      final result = await _request(_listFilters, 1);
      if (!ref.mounted) return;
      if (epoch != _epoch) {
        _pagelog.staleDropped(
          what: 'head_refresh',
          requestedPage: 1,
          seq: _seqOf[result],
        );
        return;
      }
      final latest = state.value;
      if (latest == null) return;

      final head = _withConfirmed(
        appendDeduped(const [], result.results).groups,
        confirmSeq,
        _listFilters,
      );
      final apply = _atHead;
      // With only the first batch loaded, the fresh head *is* the whole list:
      // anything it lacks is gone from the server's list, not merely further
      // down, so it replaces the list and every difference counts.
      final firstBatchOnly = latest.page <= 1;
      final differs = firstBatchOnly
          ? !sameGroups(latest.groups, head)
          : headDiffers(latest.groups, head);
      final pending = apply ? false : (latest.hasPendingUpdates || differs);
      _pagelog.headMerge(
        mode: apply ? 'apply' : 'patch',
        loadedGroups: latest.groups.length,
        headGroups: head.length,
        pending: pending,
      );

      var next = latest.copyWith(
        groups: apply
            ? (firstBatchOnly ? head : mergeHead(latest.groups, head))
            : patchInPlace(latest.groups, head),
        total: result.count,
        hasPendingUpdates: pending,
      );
      // Only the first batch is loaded: the server's own `next` still says
      // whether a second exists. With more loaded, that is already known.
      if (latest.page <= 1) {
        next = next.copyWith(
          hasMore: _hasNextPage(result, _pageOf(result, 1)),
          totalPages: _totalPages(result, _pageOf(result, 1)),
        );
      }
      state = AsyncData(next);
    } on ApiException {
      // Leave the list on screen as it is.
    }
  }

  // -- authoritative resync ------------------------------------------------

  /// Deepest list [resync] refetches page by page; deeper than this it
  /// reloads from the top instead.
  static const maxResyncPages = 5;

  /// Brings the loaded list back to what the server holds now — after the
  /// socket reconnected or the app came back, when events may have been
  /// missed.
  ///
  /// A head refresh ([_refreshHead]) cannot do that: it only says what is at
  /// the top, so a row further down that the agent may no longer see (moved
  /// to someone else, access revoked) would stay. This refetches every page
  /// the agent has loaded and *replaces* the list with them, so such a row
  /// goes — and a row merely pushed further down is still found on the page
  /// it moved to. The agent stays where they are ([InboxState.navigation] is
  /// kept); only a list deeper than [maxResyncPages] is reloaded from the top.
  ///
  /// Nothing on screen changes if a request fails. Nothing happens while the
  /// list is still loading for the first time: that load is already the
  /// server's answer.
  Future<void> resync() async {
    final current = state.value;
    if (current == null || state.isLoading) return;
    if (current.page > maxResyncPages) {
      await _resetQuietly();
      return;
    }
    _pagelog.refresh(currentPage: current.page, reason: 'resync');
    final epoch = ++_epoch;
    _reloads++;
    try {
      final confirmSeq = _confirmSeq;
      final scoped = scopeToEligibleAccounts(
        ref.read(inboxFiltersProvider),
        await _eligibleAccounts(),
      );
      var groups = const <CustomerConversationGroup>[];
      Paginated<CustomerConversationGroup>? last;
      var page = 0;
      while (page < current.page) {
        page++;
        final result = await _request(scoped, page);
        if (!ref.mounted || epoch != _epoch) return;
        groups = appendDeduped(groups, result.results).groups;
        last = result;
        if (!_hasNextPage(result, page) || result.results.isEmpty) break;
      }
      if (last == null) return;
      _listFilters = scoped;
      _barrenBatches = 0;
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(
          groups: _withConfirmed(groups, confirmSeq, scoped),
          page: page,
          totalPages: _totalPages(last, page),
          total: last.count,
          hasMore: _hasNextPage(last, page) && last.results.isNotEmpty,
          isLoadingMore: false,
          clearLoadMoreError: true,
          hasPendingUpdates: false,
        ),
      );
    } on ApiException {
      // Leave the list as it is; a batch that was loading for it was
      // dropped when this began.
      final latest = state.value;
      if (ref.mounted &&
          epoch == _epoch &&
          latest != null &&
          latest.isLoadingMore) {
        state = AsyncData(latest.copyWith(isLoadingMore: false));
      }
    } finally {
      _reloads--;
      _afterReload();
    }
  }

  /// Access checks in flight, so a burst of events asks once per row.
  final _accessChecks = <int>{};

  /// Whether [conversationId] is in the loaded list.
  bool isLoaded(int conversationId) =>
      state.value?.groups.any(
        (g) => g.conversations.any((c) => c.id == conversationId),
      ) ??
      false;

  /// Asks the server whether a loaded row is still this employee's to see
  /// (`GET /conversations/{id}/`), and drops it if not — after a
  /// `conversation.assigned` moved it, for instance from Unassigned to a
  /// colleague. A head refresh says nothing about a row further down; the
  /// detail answer does: 404 is authoritative. Rows not loaded are not asked
  /// about.
  Future<void> reconcileAccess(int conversationId) async {
    if (!isLoaded(conversationId) || !_accessChecks.add(conversationId)) {
      return;
    }
    try {
      await ref.read(conversationRepositoryProvider).detail(conversationId);
    } on ApiException catch (error) {
      if (!ref.mounted) return;
      if (error.statusCode == 404 || error.statusCode == 403) {
        lostAccess(conversationId);
      }
    } finally {
      _accessChecks.remove(conversationId);
    }
  }

  /// The server says this conversation is gone for this employee (a 404 on
  /// it, or `conversation.access_revoked`): drop it wherever it is loaded
  /// and re-read the counts it was part of.
  void lostAccess(int conversationId) {
    // A mark-handled under way for it is moot: nothing to put back.
    _exitingHandled.remove(conversationId);
    if (_pendingHandled.remove(conversationId)) {
      _hiddenRows.remove(conversationId);
      if (ref.exists(conversationCountsProvider)) {
        ref
            .read(conversationCountsProvider.notifier)
            .releaseHold(_countHoldKey(conversationId));
      }
    }
    removeConversation(conversationId);
    ref.refreshInboxCounts();
  }

  // -- local patches --------------------------------------------------------

  /// Locally mark a conversation as read to provide immediate UI feedback.
  void markAsRead(int conversationId) => setUnreadCount(conversationId, 0);

  /// Shows [unreadCount] on the conversation's row — the badge as the server
  /// last reported it, which opening a thread no longer always clears.
  void setUnreadCount(int conversationId, int unreadCount) {
    final current = state.value;
    if (current == null) return;

    // The conversation is nested in its group; the group's unread figures
    // are computed from its threads, so patching the thread updates the row.
    final updated = [
      for (final group in current.groups)
        group.conversations.any((c) => c.id == conversationId)
            ? group.mapConversations(
                (c) => c.id == conversationId
                    ? c.copyWith(unreadCount: unreadCount)
                    : c,
              )
            : group,
    ];

    state = AsyncData(current.copyWith(groups: updated));
  }

  /// Patches the row's delivery tick from a realtime `message.updated`
  /// delivery-status event, in place of a full inbox refetch.
  ///
  /// A no-op if [conversationId] is not currently loaded (it may be on
  /// another filtered view, or a later batch not yet fetched) — the next
  /// ordinary refresh picks up the correct status anyway.
  void patchLastMessageDelivery(
    int conversationId, {
    required String direction,
    required String deliveryStatus,
  }) {
    final current = state.value;
    if (current == null) return;

    var changed = false;
    final updated = [
      for (final group in current.groups)
        group.conversations.any((c) => c.id == conversationId)
            ? group.mapConversations((c) {
                if (c.id != conversationId) return c;
                changed = true;
                return c.copyWith(
                  lastMessageDirection: direction,
                  lastMessageDeliveryStatus: deliveryStatus,
                );
              })
            : group,
    ];

    if (!changed) return;
    state = AsyncData(current.copyWith(groups: updated));
  }

  /// Records the pin state the server confirmed for [conversationId] and shows
  /// it on that thread, wherever it is loaded. Only that thread changes: the
  /// customer's other threads, and every other field of this one, are kept.
  ///
  /// Where the row belongs now is the server's call — pinned rows sort first
  /// within the current filter — so the caller follows with a quiet head
  /// refresh rather than this reordering anything itself.
  void applyPinned(int conversationId, {required bool isPinned}) {
    _confirmedPins[conversationId] = (pinned: isPinned, seq: ++_confirmSeq);
    final current = state.value;
    if (current == null) return;
    final updated = _withConfirmedPins(current.groups, _confirmSeq - 1);
    if (identical(updated, current.groups)) return;
    state = AsyncData(current.copyWith(groups: updated));
  }

  /// Shows the review the server confirmed for [conversationId] (null: none)
  /// on that thread, wherever it is loaded. Only that thread's review
  /// changes.
  ///
  /// The Need review list is the server's (`review=mine`), so a review that
  /// changed there — completed, withdrawn, retargeted — reloads it from the
  /// top rather than being judged here: the server decides what it holds.
  void applyReview(int conversationId, ConversationReview? review) {
    final current = state.value;
    if (current == null) return;
    var changed = false;
    final updated = [
      for (final group in current.groups)
        group.conversations.any((c) => c.id == conversationId)
            ? () {
                changed = true;
                return group.mapConversations(
                  (c) => c.id == conversationId
                      ? c.copyWith(review: review, clearReview: review == null)
                      : c,
                );
              }()
            : group,
    ];
    if (!changed) return;
    state = AsyncData(current.copyWith(groups: updated));
    if (_listFilters.needsMyReview) _resetQuietly();
  }

  /// [groups], fetched with [filters] by a request started when
  /// [_confirmSeq] was [sinceSeq], with every confirmation since applied.
  List<CustomerConversationGroup> _withConfirmed(
    List<CustomerConversationGroup> groups,
    int sinceSeq,
    ConversationFilters filters,
  ) => _withConfirmedHandled(
    _withConfirmedPins(groups, sinceSeq),
    sinceSeq,
    filters,
  );

  /// [groups] with every pin confirmed after [sinceSeq] applied to its
  /// thread. The same list when none applies.
  List<CustomerConversationGroup> _withConfirmedPins(
    List<CustomerConversationGroup> groups,
    int sinceSeq,
  ) {
    final newer = <int, bool>{
      for (final entry in _confirmedPins.entries)
        if (entry.value.seq > sinceSeq) entry.key: entry.value.pinned,
    };
    if (newer.isEmpty) return groups;
    var changed = false;
    final out = [
      for (final group in groups)
        group.conversations.any(
              (c) => newer.containsKey(c.id) && c.isPinned != newer[c.id],
            )
            ? () {
                changed = true;
                return group.mapConversations(
                  (c) => newer.containsKey(c.id)
                      ? c.copyWith(isPinned: newer[c.id])
                      : c,
                );
              }()
            : group,
    ];
    return changed ? out : groups;
  }

  /// [groups] with every mark-handled confirmed after [sinceSeq] applied:
  /// in the Needs reply view ([filters]) the thread is not listed (a group
  /// left with no threads goes with it); in any other it stays, no longer
  /// needing a reply. The same list when none applies.
  List<CustomerConversationGroup> _withConfirmedHandled(
    List<CustomerConversationGroup> groups,
    int sinceSeq,
    ConversationFilters filters,
  ) {
    final handled = {
      ..._pendingHandled,
      for (final entry in _confirmedHandled.entries)
        if (entry.value > sinceSeq) entry.key,
    };
    if (handled.isEmpty) return groups;
    final leaves = filters.isNeedsReplyView;
    var changed = false;
    final out = <CustomerConversationGroup>[];
    for (final group in groups) {
      if (!group.conversations.any(
        (c) => handled.contains(c.id) && (leaves || c.needsReply),
      )) {
        out.add(group);
        continue;
      }
      changed = true;
      if (!leaves) {
        out.add(
          group.mapConversations(
            (c) => handled.contains(c.id) ? c.copyWith(needsReply: false) : c,
          ),
        );
        continue;
      }
      final remaining = [
        for (final c in group.conversations)
          if (!handled.contains(c.id)) c,
      ];
      if (remaining.isNotEmpty) out.add(group.withConversations(remaining));
    }
    return changed ? out : groups;
  }

  /// A conversation was marked as needing no reply (`POST …/mark-handled/`)
  /// and the server confirmed it. Shown at once, without a reload: in the
  /// Needs reply view the row leaves — the server no longer lists it there —
  /// and in any other view it stays, its needs-reply state cleared. A list
  /// answer that was already on its way keeps it so
  /// ([_withConfirmedHandled]).
  ///
  /// The Needs reply count drops by one at once too, when the loaded row
  /// still needed a reply — so a second report of the same confirmation
  /// changes nothing. The server's count replaces it at its next read.
  void markedHandled(int conversationId) {
    // Already shown ahead of the server, count and all: only confirm it.
    if (_pendingHandled.contains(conversationId)) {
      confirmHandled(conversationId);
      return;
    }
    _confirmedHandled[conversationId] = ++_confirmSeq;
    final current = state.value;
    if (current == null) return;
    final leaves = _listFilters.isNeedsReplyView;
    final waiting = current.groups.any(
      (g) => g.conversations.any(
        (c) => c.id == conversationId && (leaves || c.needsReply),
      ),
    );
    if (!waiting) return;
    if (ref.exists(conversationCountsProvider)) {
      ref.read(conversationCountsProvider.notifier).adjust('needs_reply', -1);
    }
    if (leaves) {
      removeConversation(conversationId);
      return;
    }
    var changed = false;
    final updated = <CustomerConversationGroup>[];
    for (final group in current.groups) {
      if (!group.conversations.any(
        (c) => c.id == conversationId && c.needsReply,
      )) {
        updated.add(group);
        continue;
      }
      changed = true;
      updated.add(
        group.mapConversations(
          (c) => c.id == conversationId ? c.copyWith(needsReply: false) : c,
        ),
      );
    }
    if (changed) state = AsyncData(current.copyWith(groups: updated));
  }

  // -- mark as replied, ahead of the server ---------------------------------

  /// The agent marked [conversationId] as replied from its row: show it now,
  /// before the server answers. The Needs reply count drops at once (held
  /// against counts read meanwhile, see [ConversationCountsController.hold])
  /// and no list answer lists the row in Needs reply while the request runs.
  /// The row itself leaves with [dropHandledRow], once its exit animation
  /// has played. Nothing is requested here.
  ///
  /// False when it is already pending — nothing is done twice.
  bool beginHandled(int conversationId) {
    if (!_pendingHandled.add(conversationId)) return false;
    _exitingHandled.add(conversationId);
    final current = state.value;
    if (current == null) return true;
    final leaves = _listFilters.isNeedsReplyView;
    for (var i = 0; i < current.groups.length; i++) {
      final group = current.groups[i];
      final row = group.conversations
          .where((c) => c.id == conversationId)
          .firstOrNull;
      if (row == null) continue;
      _hiddenRows[conversationId] = _HiddenRow(
        group: group,
        index: i,
        epoch: _epoch,
        neededReply: row.needsReply,
      );
      if ((leaves || row.needsReply) &&
          ref.exists(conversationCountsProvider)) {
        ref
            .read(conversationCountsProvider.notifier)
            .hold(_countHoldKey(conversationId), 'needs_reply', -1);
      }
      break;
    }
    return true;
  }

  /// Whether [conversationId]'s row was marked ahead of the server and is
  /// on its way out — its exit animation still playing. False once it has
  /// left, or was put back.
  bool isLeaving(int conversationId) =>
      _exitingHandled.contains(conversationId);

  /// Its exit animation has played: the row leaves the list (in Needs
  /// reply) or no longer needs a reply (elsewhere) — whether the server has
  /// confirmed it yet or not. Nothing if it was restored meanwhile.
  void dropHandledRow(int conversationId) {
    if (!_exitingHandled.remove(conversationId)) return;
    _showHandled(conversationId);
  }

  /// The server recorded it. The row stays off Needs reply — answers asked
  /// for before this are corrected ([_withConfirmedHandled]), answers asked
  /// for after are the server's own — and nothing is reloaded for it.
  void confirmHandled(int conversationId) {
    _pendingHandled.remove(conversationId);
    _hiddenRows.remove(conversationId);
    _confirmedHandled[conversationId] = ++_confirmSeq;
    if (ref.exists(conversationCountsProvider)) {
      ref
          .read(conversationCountsProvider.notifier)
          .confirmHold(_countHoldKey(conversationId));
    }
    // Still sliding away: it leaves when that ends ([dropHandledRow]).
    if (!_exitingHandled.contains(conversationId)) _showHandled(conversationId);
  }

  /// The server did not record it: the row goes back where it was, needing
  /// a reply, and so does the count. Never twice: a row already listed again
  /// (a list answer since) is left where it is. If the list was replaced
  /// meanwhile, its top is read again instead, quietly.
  void restoreHandled(int conversationId) {
    if (!_pendingHandled.remove(conversationId)) return;
    _exitingHandled.remove(conversationId);
    if (ref.exists(conversationCountsProvider)) {
      ref
          .read(conversationCountsProvider.notifier)
          .releaseHold(_countHoldKey(conversationId));
    }
    final hidden = _hiddenRows.remove(conversationId);
    final current = state.value;
    if (hidden == null || current == null) return;
    final listed = current.groups.any(
      (g) => g.conversations.any((c) => c.id == conversationId),
    );
    if (listed) {
      if (!hidden.neededReply) return;
      state = AsyncData(
        current.copyWith(
          groups: [
            for (final g in current.groups)
              g.conversations.any(
                    (c) => c.id == conversationId && !c.needsReply,
                  )
                  ? g.mapConversations(
                      (c) => c.id == conversationId
                          ? c.copyWith(needsReply: true)
                          : c,
                    )
                  : g,
          ],
        ),
      );
      return;
    }
    if (hidden.epoch != _epoch) {
      unawaited(refreshQuietly());
      return;
    }
    final sameGroup = current.groups.indexWhere(
      (g) => g.groupKey == hidden.group.groupKey,
    );
    if (sameGroup >= 0) {
      // The customer's other threads are still listed: the thread goes back
      // among them, where it stood.
      final group = current.groups[sameGroup];
      final thread = hidden.group.conversations.firstWhere(
        (c) => c.id == conversationId,
      );
      final at = hidden.group.conversations.indexOf(thread);
      final threads = [...group.conversations]
        ..insert(at.clamp(0, group.conversations.length), thread);
      state = AsyncData(
        current.copyWith(
          groups: [...current.groups]
            ..[sameGroup] = group.withConversations(threads),
        ),
      );
      return;
    }
    final groups = [...current.groups];
    groups.insert(
      hidden.index < groups.length ? hidden.index : groups.length,
      hidden.group,
    );
    state = AsyncData(
      current.copyWith(
        groups: groups,
        total: hidden.removed ? current.total + 1 : current.total,
      ),
    );
  }

  /// The row as a handled conversation shows: gone from Needs reply, no
  /// longer needing a reply anywhere else. Counts are not touched.
  void _showHandled(int conversationId) {
    final current = state.value;
    if (current == null) return;
    if (_listFilters.isNeedsReplyView) {
      final listed = current.groups.any(
        (g) => g.conversations.any((c) => c.id == conversationId),
      );
      if (!listed) return;
      final hidden = _hiddenRows[conversationId];
      final whole = current.groups.any(
        (g) =>
            g.conversations.length == 1 &&
            g.conversations.first.id == conversationId,
      );
      if (hidden != null && whole) hidden.removed = true;
      removeConversation(conversationId);
      return;
    }
    if (!current.groups.any(
      (g) => g.conversations.any((c) => c.id == conversationId && c.needsReply),
    )) {
      return;
    }
    state = AsyncData(
      current.copyWith(
        groups: [
          for (final g in current.groups)
            g.conversations.any((c) => c.id == conversationId)
                ? g.mapConversations(
                    (c) => c.id == conversationId
                        ? c.copyWith(needsReply: false)
                        : c,
                  )
                : g,
        ],
      ),
    );
  }

  static String _countHoldKey(int conversationId) =>
      'mark-handled:$conversationId';

  /// Drops a conversation from the loaded list — it is no longer the agent's
  /// to see (`conversation.access_revoked`). A group left with no threads
  /// goes with it. A refetch of the head could not do this: it says nothing
  /// about rows further down.
  void removeConversation(int conversationId) {
    final current = state.value;
    if (current == null) return;

    var removedGroup = false;
    var changed = false;
    final updated = <CustomerConversationGroup>[];
    for (final group in current.groups) {
      if (!group.conversations.any((c) => c.id == conversationId)) {
        updated.add(group);
        continue;
      }
      changed = true;
      final remaining = [
        for (final c in group.conversations)
          if (c.id != conversationId) c,
      ];
      if (remaining.isEmpty) {
        removedGroup = true;
      } else {
        updated.add(group.withConversations(remaining));
      }
    }
    if (!changed) return;
    state = AsyncData(
      current.copyWith(
        groups: updated,
        total: removedGroup && current.total > 0
            ? current.total - 1
            : current.total,
      ),
    );
  }
}

/// A row taken off the list ahead of the server
/// ([InboxController.beginHandled]): its group and where it stood, to put it
/// back if the server refuses.
class _HiddenRow {
  _HiddenRow({
    required this.group,
    required this.index,
    required this.epoch,
    required this.neededReply,
  });

  final CustomerConversationGroup group;
  final int index;

  /// The list it stood in ([InboxController._epoch]).
  final int epoch;
  final bool neededReply;

  /// Its group was removed from the list by [InboxController._showHandled],
  /// which also lowered the list's total.
  bool removed = false;
}

/// What asked for a head refresh, for the `[INBOX_PAGINATION]` log only:
/// how the refresh came about ([sources]) and, for realtime events, which
/// event types and conversation ids it covers. Never steers the refresh.
class _RefreshTrigger {
  /// A refresh not caused by a realtime event: `direct` (a call to
  /// [InboxController.refreshQuietly], such as after the agent's own
  /// action), `back_to_top` or `after_reload`.
  _RefreshTrigger(String source)
    : sources = {source},
      eventTypes = const {},
      conversationIds = const {},
      eventCount = 0;

  /// One realtime [event] about [conversationId].
  _RefreshTrigger.event(String event, int? conversationId)
    : sources = const {'realtime'},
      eventTypes = {event},
      conversationIds = {?conversationId},
      eventCount = 1;

  _RefreshTrigger._merged(_RefreshTrigger a, _RefreshTrigger b)
    : sources = {...a.sources, ...b.sources},
      eventTypes = {...a.eventTypes, ...b.eventTypes},
      conversationIds = {...a.conversationIds, ...b.conversationIds},
      eventCount = a.eventCount + b.eventCount;

  final Set<String> sources;
  final Set<String> eventTypes;
  final Set<int> conversationIds;

  /// Realtime events covered, repeats included.
  final int eventCount;

  _RefreshTrigger merge(_RefreshTrigger other) =>
      _RefreshTrigger._merged(this, other);

  /// At most this many conversation ids are written; the rest are counted.
  static const _maxLoggedIds = 10;

  Map<String, Object?> describe() {
    final ids = conversationIds.take(_maxLoggedIds).join(',');
    final more = conversationIds.length - _maxLoggedIds;
    return {
      'trigger': sources.join(','),
      if (eventCount > 0) 'events': eventCount,
      if (eventTypes.isNotEmpty) 'eventTypes': eventTypes.join(','),
      if (conversationIds.isNotEmpty)
        'conversationIds': more > 0 ? '$ids,+$more' : ids,
    };
  }
}

final inboxControllerProvider =
    AsyncNotifierProvider<InboxController, InboxState>(InboxController.new);
