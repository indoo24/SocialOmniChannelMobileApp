/// The inbox — the core mobile experience.
///
/// Mobile-native rather than the web's three columns: one scrolling list,
/// filters in a sheet rather than a sidebar, and the conversation pushed on
/// top instead of shown beside. The product concepts are unchanged — same
/// rows, same badges, same terminology, same visibility.
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../app/router.dart';
import '../../core/models/conversation.dart';
import '../../core/models/conversation_group.dart';
import '../../core/models/employee.dart' show EmployeeBrief;
import '../../core/realtime/realtime_bridge.dart';
import '../../core/realtime/realtime_client.dart';
import '../../core/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/section_scaffold.dart';
import '../../core/widgets/shimmer.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/user_account_menu.dart';
import '../../core/utils/formatting.dart';
import '../../core/utils/search_highlight.dart';
import '../../core/utils/text_direction.dart';
import '../../l10n/l10n_extensions.dart';
import 'conversation_preview_formatter.dart';
import 'conversation_pin.dart';
import 'conversation_repository.dart'
    show ConversationFilters, InboxEmployeeFilter;
import '../authentication/auth_controller.dart';
import '../notifications/notification_bell_button.dart';
import 'customer_conversation_group_sheet.dart';
import 'inbox_controller.dart';
import 'inbox_filters_sheet.dart';
import 'inbox_list_merge.dart' show pinnedFirst;
import 'inbox_quick_filter_bar.dart';
import 'platform_account_filter_bar.dart';
import 'swipe_to_mark_handled.dart';

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  /// Within this much of the top the agent is "at the top": a realtime
  /// refresh may reorder rows there without moving anything they are
  /// reading.
  static const _headExtent = 150.0;

  /// The next batch is requested when the list builds a row within this many
  /// of the last one loaded — about 600 px of rows, so loading starts well
  /// before the end comes into view and the agent normally never sees it.
  ///
  /// Counted in rows, not pixels, on purpose: a lazy list does not re-estimate
  /// its scroll extent when rows are appended beyond the built ones until the
  /// next scroll-driven layout, so `extentAfter` right after a batch lands can
  /// read "at the very end" and ask for a batch nobody scrolled towards.
  /// Which rows are *built* is exact.
  static const _prefetchRows = 8;

  /// The Scroll to top button appears once the agent is further than this
  /// from the top — roughly a dozen rows — and goes away again only when they
  /// are back within [_hideScrollTopBelow]. The gap between the two is
  /// deliberate: a single threshold would make the button flicker in and out
  /// for anyone scrolling around it.
  static const _showScrollTopAfter = 1000.0;
  static const _hideScrollTopBelow = 400.0;

  /// Further than this many viewport heights from the top, the scroll to top
  /// first jumps to within three of them and animates the rest: gliding past
  /// hundreds of rows would only make the lazy list build and discard them.
  static const _animateFromViewports = 3;

  /// Whether the Scroll to top button is showing. A notifier rather than
  /// state, so scrolling rebuilds only the button, never the list.
  final _showScrollTop = ValueNotifier<bool>(false);

  /// The one controller for the inbox list. A list replaced from the top gets
  /// its own scrollable (see [InboxState.navigation] where the list is
  /// built), so it starts at offset 0; `keepScrollOffset: false` also stops
  /// PageStorage from restoring an old list's depth into a new one.
  final _scrollController = ScrollController(keepScrollOffset: false);

  /// Starts on the search the inbox is on (see [initState]): the filters
  /// outlive this screen, so coming back to the inbox shows the query that
  /// still narrows the list — in an unfocused field.
  late final TextEditingController _searchController;

  /// The search field's focus, owned here rather than by the field so the
  /// screen decides when it lets go — see [_dismissSearchKeyboard]. The field
  /// only ever gains it from the agent's own tap: nothing here asks for it.
  final _searchFocus = FocusNode(debugLabel: 'inboxSearch');

  /// How long typing must pause before the query is sent. Pressing Search on
  /// the keyboard sends it at once.
  static const searchDebounce = Duration(milliseconds: 400);

  /// Shorter queries are only sent from the keyboard's Search key: one
  /// character matches most of the inbox and would cost a request per
  /// keystroke for nothing anyone wants.
  static const _minLiveSearchLength = 2;

  Timer? _searchDebounce;
  late final InboxController _inbox;
  bool? _reportedAtHead;

  @override
  void initState() {
    super.initState();
    _inbox = ref.read(inboxControllerProvider.notifier);
    _searchController = TextEditingController(
      text: ref.read(inboxFiltersProvider).search,
    );
    _scrollController.addListener(_onScroll);
  }

  /// Puts the keyboard away and takes focus off the search field.
  ///
  /// `unfocus()` on the field's own node — not on the route's `FocusScope` —
  /// because it also clears the scope's memory of the field. A route that
  /// becomes current again (a conversation, sheet or menu popped off it)
  /// refocuses whatever its scope last remembered; unfocusing the scope
  /// instead left the field remembered, which is what reopened the keyboard
  /// on every return to the inbox.
  void _dismissSearchKeyboard() => _searchFocus.unfocus();

  /// Opens a conversation with the keyboard already put away, so it is not
  /// still sliding down over the conversation as it opens.
  void _openConversation(int conversationId) {
    _dismissSearchKeyboard();
    context.push(Routes.conversation(conversationId));
  }

  @override
  void dispose() {
    _inbox.screenDetached();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _showScrollTop.dispose();
    _searchDebounce?.cancel();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  /// Asks for the next batch — called while a row near the end of the loaded
  /// list is being built, so it only *schedules*: a provider may not change
  /// while the tree is building. Safe to call for every such row on every
  /// build, as often as scrolling likes: it does nothing unless a batch is
  /// wanted and none is on its way or has just failed, and the controller
  /// itself ignores a second request, so there is no duplicate however fast
  /// they scroll.
  void _requestMoreIfNeeded(InboxState state) {
    if (_loadRequested ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.loadMoreError != null) {
      return;
    }
    _loadRequested = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRequested = false;
      if (mounted) _inbox.loadMore();
    });
  }

  bool _loadRequested = false;

  /// The single scroll listener: where the agent is, for the controller
  /// ([_syncHead]) and for the Scroll to top button ([_syncScrollTop]).
  void _onScroll() {
    _syncHead();
    _syncScrollTop();
  }

  /// Shows the Scroll to top button past [_showScrollTopAfter] and hides it
  /// below [_hideScrollTopBelow] (hysteresis). With no list attached — the
  /// skeleton, a reload in progress — it is hidden.
  void _syncScrollTop() {
    if (!mounted) return;
    final bool visible;
    if (!_scrollController.hasClients) {
      visible = false;
    } else {
      final pixels = _scrollController.position.pixels;
      visible = _showScrollTop.value
          ? pixels > _hideScrollTopBelow
          : pixels > _showScrollTopAfter;
    }
    if (visible != _showScrollTop.value) _showScrollTop.value = visible;
  }

  /// Back to the first conversation. Only moves the existing scroll position:
  /// nothing is reloaded, cleared or re-requested, and what is loaded stays.
  Future<void> _scrollToTop() async {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final nearest = position.viewportDimension * _animateFromViewports;
    if (position.pixels > nearest) _scrollController.jumpTo(nearest);
    await _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  /// Typing: send the query once typing pauses for [searchDebounce]. Each
  /// keystroke restarts the wait, so a word typed quickly is one request.
  /// Emptying the field restores the unsearched inbox the same way.
  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    final term = value.trim();
    if (term.isNotEmpty && term.runes.length < _minLiveSearchLength) return;
    _searchDebounce = Timer(searchDebounce, () => _applySearch(value));
  }

  /// Sends [value] as the inbox's search — unless it is already the search
  /// on screen, so a pause after pressing Search (or retyping the same word)
  /// sends nothing twice. A newer search replaces the list; an answer to an
  /// older one that arrives late is dropped by the inbox controller.
  void _applySearch(String value) {
    _searchDebounce?.cancel();
    if (!mounted) return;
    final filters = ref.read(inboxFiltersProvider);
    final term = value.trim();
    if (term == filters.search.trim()) return;
    ref
        .read(inboxFiltersProvider.notifier)
        .update(filters.copyWith(search: term));
  }

  /// Empties the search field and drops the query, showing the unsearched
  /// inbox again.
  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    final filters = ref.read(inboxFiltersProvider);
    if (filters.search.isNotEmpty) {
      ref
          .read(inboxFiltersProvider.notifier)
          .update(filters.copyWith(search: ''));
    }
  }

  void _syncHead() {
    if (!mounted || !_scrollController.hasClients) return;
    final atHead = _scrollController.position.pixels <= _headExtent;
    if (atHead != _reportedAtHead) {
      _reportedAtHead = atHead;
      _inbox.followHead(atHead);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inbox = ref.watch(inboxControllerProvider);
    final filters = ref.watch(inboxFiltersProvider);
    final employee = ref.watch(currentEmployeeProvider);
    ref.listen(inboxControllerProvider, (_, _) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
    });
    // The field always shows the search the inbox is on. Typing reaches the
    // filters through [_applySearch] with what is in the field, so this only
    // ever acts when the search was changed elsewhere — an employee's inbox
    // opened, a notification's view chosen, "Clear search" in the empty
    // state — and the field would otherwise keep a stale query.
    ref.listen(inboxFiltersProvider.select((f) => f.search), (previous, next) {
      if (next.trim() == _searchController.text.trim()) return;
      _searchDebounce?.cancel();
      _searchController.text = next;
    });

    // Keeps the socket alive and the cache invalidated while this screen lives.
    ref.watch(realtimeEventProvider);

    return Scaffold(
      // The drawer is the mobile form of the web sidebar — every top-level
      // section reaches every other one from here.
      drawer: const AppDrawer(),
      appBar: AppBar(
        // Search lives in its own bar under the quick filters, so the title
        // has the bar to itself next to the actions.
        title: Text(
          context.l10n.inboxTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        actions: [
          _FilterButton(active: filters.hasAdvancedFilters),
          const NotificationBellButton(),
          const UserAccountMenuButton(),
          const SizedBox(width: Space.xs),
        ],
        bottom: const ConnectionBanner(),
      ),
      body: Column(
        children: [
          if (filters.assignedEmployee case final employee?)
            EmployeeInboxBanner(
              employee: employee,
              onClear: () =>
                  ref.read(inboxFiltersProvider.notifier).clearEmployee(),
            ),
          // Where conversations came from, then which of them (the views),
          // then what they say (search), then their order and dates.
          const InboxChannelAccountFilters(),
          const SizedBox(height: Space.sm),
          const InboxQuickFilterBar(),
          InboxSearchBar(
            controller: _searchController,
            focusNode: _searchFocus,
            onChanged: _onSearchChanged,
            // The Search key sends the query at once and puts the keyboard
            // away: the agent is done typing and wants the results.
            onSubmitted: (value) {
              _applySearch(value);
              _dismissSearchKeyboard();
            },
            onClear: _clearSearch,
          ),
          const InboxSortBar(),
          // Separates the controls from the list they act on.
          const Divider(height: 1),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(inboxControllerProvider.notifier).refresh(),
              // New filters or a new search clear the list: the skeleton is
              // shown until the first batch of the new query arrives. (Loading
              // *more* never lands here — it is a flag on the loaded state.)
              child: inbox.when(
                loading: () => AppShimmer(
                  child: ListView.separated(
                    itemCount: 8,
                    separatorBuilder: (_, _) => const Divider(
                      height: 1,
                      indent: Sizes.rowDividerIndent,
                    ),
                    itemBuilder: (_, _) => const ConversationSkeleton(),
                  ),
                ),
                error: (error, _) => ListView(
                  children: [
                    SizedBox(
                      height: MediaQuery.sizeOf(context).height * 0.6,
                      child: ErrorStateView(
                        error: error,
                        onRetry: () => ref
                            .read(inboxControllerProvider.notifier)
                            .refresh(),
                      ),
                    ),
                  ],
                ),
                data: (state) {
                  if (state.isEmpty) {
                    return ListView(
                      children: [
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.6,
                          child: InboxEmptyState(
                            filters: filters,
                            onClearSearch: _clearSearch,
                            onClearFilters: () =>
                                ref.read(inboxFiltersProvider.notifier).clear(),
                          ),
                        ),
                      ],
                    );
                  }

                  // Pinned conversations at the top. Display order only:
                  // the controller keeps the server's order for paging and
                  // refreshing.
                  final groups = pinnedFirst(state.groups);
                  // The search the rows on screen answer — what the list was
                  // loaded for, not what is being typed.
                  final searchQuery = filters.search.trim();

                  // One extra item after the last group while the next batch
                  // loads or after it failed — not a state of its own, so the
                  // loaded rows above it are never replaced or dimmed.
                  final showFooter =
                      state.isLoadingMore || state.loadMoreError != null;

                  // Built lazily: only the rows near the viewport exist,
                  // however many groups have been loaded.
                  final list = ListView.separated(
                    key: const ValueKey('inboxList'),
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    // Scrolling through the results puts the keyboard away
                    // (by unfocusing the field itself, so it stays away).
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: groups.length + (showFooter ? 1 : 0),
                    // Hairlines inset to the page margins, like the web
                    // inbox's rows.
                    separatorBuilder: (_, _) => const Divider(
                      height: 1,
                      indent: Space.lg,
                      endIndent: Space.lg,
                    ),
                    itemBuilder: (context, index) {
                      if (index >= groups.length) {
                        return _LoadMoreFooter(
                          failed: state.loadMoreError != null,
                          onRetry: _inbox.retryLoadMore,
                        );
                      }
                      // Building a row close to the end of what is loaded
                      // is the signal to fetch the next batch.
                      if (index >= groups.length - _prefetchRows) {
                        _requestMoreIfNeeded(state);
                      }
                      final group = groups[index];
                      if (group.isMultiConversation) {
                        return ConversationGroupRow(
                          key: ValueKey('inbox-group-${group.groupKey}'),
                          group: group,
                          searchQuery: searchQuery,
                          showWaiting: filters.needsReply,
                          onTap: () {
                            _dismissSearchKeyboard();
                            CustomerConversationGroupSheet.show(
                              context,
                              group: group,
                            );
                          },
                        );
                      }

                      final conversation = group.primaryConversation;
                      final row = ConversationRow(
                        key: ValueKey('inbox-conversation-${conversation.id}'),
                        conversation: conversation,
                        currentEmployeeId: employee?.id,
                        teamFirst:
                            employee?.teamFirstAssignmentEnabled ?? false,
                        searchQuery: searchQuery,
                        showWaiting: filters.needsReply,
                        onTap: () => _openConversation(conversation.id),
                        onLongPress: () {
                          _dismissSearchKeyboard();
                          showConversationQuickActions(
                            context,
                            conversation: conversation,
                          );
                        },
                      );
                      // Swipe to mark as replied: in the Needs reply view
                      // only, on a thread still waiting for an answer. A
                      // customer's group of threads opens its own sheet, so
                      // it is not swiped as one.
                      if (!filters.isNeedsReplyView ||
                          !conversation.needsReply) {
                        return row;
                      }
                      return SwipeToMarkHandled(
                        key: ValueKey('inbox-swipe-${conversation.id}'),
                        conversation: conversation,
                        child: row,
                      );
                    },
                  );

                  return Stack(
                    children: [
                      // A list replaced from the top (new filters, pull to
                      // refresh, a reload) is a new subtree and so a new
                      // scrollable, built at offset 0. Reusing the old one
                      // would lay the new, shorter list out at the old depth
                      // — near *its* end — and prefetch a batch nobody
                      // scrolled towards. Appending a batch or merging fresh
                      // rows keeps `navigation`, and so the same scrollable.
                      KeyedSubtree(
                        key: ValueKey('inbox-list-${state.navigation}'),
                        child: list,
                      ),
                      Positioned.fill(
                        child: SafeArea(
                          top: false,
                          minimum: const EdgeInsets.all(Space.lg),
                          child: Align(
                            alignment: AlignmentDirectional.bottomEnd,
                            child: _ScrollToTopButton(
                              visible: _showScrollTop,
                              onPressed: _scrollToTop,
                            ),
                          ),
                        ),
                      ),
                      if (state.hasPendingUpdates)
                        PositionedDirectional(
                          top: Space.sm,
                          start: 0,
                          end: 0,
                          child: Center(
                            child: _NewActivityPill(
                              onTap: () {
                                // To the top first, so the reloaded list is
                                // built there — at the old depth it would
                                // build rows near *its* end and prefetch a
                                // batch nobody scrolled towards.
                                if (_scrollController.hasClients) {
                                  _scrollController.jumpTo(0);
                                }
                                _inbox.refresh();
                              },
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown while scrolled down when the list changed in a way that could not be
/// shown without moving the rows the agent is reading — it is not reshuffled
/// under them; tapping reloads the list from the top.
class _NewActivityPill extends StatelessWidget {
  const _NewActivityPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      key: const ValueKey('inboxNewActivity'),
      color: scheme.primary,
      elevation: 2,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.xs + 2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.arrow_upward_rounded,
                size: 16,
                color: scheme.onPrimary,
              ),
              const SizedBox(width: Space.xs),
              Text(
                context.l10n.inboxNewActivity,
                style: TextStyle(
                  color: scheme.onPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ConversationGroupRow extends StatelessWidget {
  const ConversationGroupRow({
    required this.group,
    required this.onTap,
    this.searchQuery = '',
    this.showWaiting = false,
    super.key,
  });

  final CustomerConversationGroup group;
  final VoidCallback onTap;

  /// Shows how long the customer has been waiting (the Needs reply view).
  final bool showWaiting;

  /// The inbox's active search; empty when it is not searching.
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _InboxRowLayout(
      onTap: onTap,
      avatar: InitialsAvatar(
        initials: group.customer.initials,
        imageUrl: group.customer.avatarUrl,
        provider: group.provider,
        size: Sizes.rowAvatar,
      ),
      name: group.customer.displayName,
      phone: group.customer.phone,
      time: group.lastMessageAt,
      // The longest wait among this customer's threads — in this view the
      // server lists only the threads that need a reply.
      waitingSince: showWaiting ? _longestWait(group) : null,
      preview: formatConversationPreview(context, group: group),
      searchQuery: searchQuery,
      searchMatch: group.searchMatch,
      unreadCount: group.isUnread ? group.unreadCount : 0,
      // One of this customer's threads is pinned (each keeps its own pin).
      pinned: group.hasPinned,
      assignee: _sharedAssignee(group),
      outboundDeliveryStatus: group.lastMessageDirection == 'OUTBOUND'
          ? group.lastMessageDeliveryStatus
          : null,
      footer: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusBadge(
                label:
                    '${ConversationBadges.providerLabel(context, group.provider)} · ${context.l10n.groupedConversationsCount(group.conversationCount)}',
                tone: BadgeTone.info,
                dense: true,
                icon: Icons.forum_outlined,
              ),
            ),
          ),
          const SizedBox(width: Space.sm),
          Icon(
            Icons.chevron_right_rounded,
            size: Sizes.iconMd,
            color: theme.textTheme.bodySmall?.color,
          ),
        ],
      ),
    );
  }
}

/// The employee holding every one of [group]'s threads, or null when they
/// are held by different people or any is unassigned — one avatar must not
/// claim a group for someone who holds only part of it.
EmployeeBrief? _sharedAssignee(CustomerConversationGroup group) {
  EmployeeBrief? shared;
  for (final c in group.conversations) {
    final holder = c.isUnassigned ? null : c.assignedTo;
    if (holder == null || (shared != null && shared.id != holder.id)) {
      return null;
    }
    shared = holder;
  }
  return shared;
}

/// The earliest `last_customer_message_at` among [group]'s threads: how long
/// the customer has been waiting on the oldest unanswered one. Null when
/// none carries one.
DateTime? _longestWait(CustomerConversationGroup group) {
  DateTime? earliest;
  for (final c in group.conversations) {
    final at = c.lastCustomerMessageAt;
    if (at != null && (earliest == null || at.isBefore(earliest))) {
      earliest = at;
    }
  }
  return earliest;
}

class ConversationRow extends StatelessWidget {
  const ConversationRow({
    required this.conversation,
    required this.onTap,
    this.onLongPress,
    this.currentEmployeeId,
    this.teamFirst = false,
    this.searchQuery = '',
    this.showWaiting = false,
    super.key,
  });

  final Conversation conversation;
  final VoidCallback onTap;

  /// The organization is on team-first ownership: a conversation with a
  /// team and nobody working it is the team's, not ownerless, and its badge
  /// names the team.
  final bool teamFirst;

  /// Shows how long the customer has been waiting (the Needs reply view).
  final bool showWaiting;

  /// The inbox's active search; empty when it is not searching.
  final String searchQuery;

  /// The row's quick actions (pinning); none when null.
  final VoidCallback? onLongPress;
  final int? currentEmployeeId;

  @override
  Widget build(BuildContext context) {
    final (statusLabel, statusTone) = ConversationBadges.statusOf(
      context,
      conversation.status,
      customLabel: conversation.customState?.label,
    );
    final (priorityLabel, priorityTone) = ConversationBadges.priority(
      context,
      conversation.priority,
    );
    final stageValue = conversation.intelligence?.stage.isNotEmpty == true
        ? conversation.intelligence!.stage
        : (conversation.customer.lifecycleStage.isNotEmpty
              ? conversation.customer.lifecycleStage
              : null);
    final (stageLabel, stageTone) = stageValue != null
        ? ConversationBadges.stage(context, stageValue)
        : ('', BadgeTone.neutral);
    final ownedByMe =
        !conversation.isUnassigned &&
        conversation.isOwnedBy(currentEmployeeId ?? -1);

    return _InboxRowLayout(
      onTap: onTap,
      onLongPress: onLongPress,
      avatar: InitialsAvatar(
        initials: conversation.customer.initials,
        imageUrl: conversation.customer.avatarUrl,
        provider: conversation.provider,
        size: Sizes.rowAvatar,
      ),
      name: conversation.customer.displayName,
      phone: conversation.customer.phone,
      time: conversation.lastMessageAt,
      waitingSince: showWaiting ? conversation.lastCustomerMessageAt : null,
      preview: formatConversationPreview(context, conversation: conversation),
      searchQuery: searchQuery,
      searchMatch: conversation.searchMatch,
      unreadCount: conversation.hasUnread ? conversation.unreadCount : 0,
      pinned: conversation.isPinned,
      assignee: conversation.isUnassigned ? null : conversation.assignedTo,
      outboundDeliveryStatus: conversation.lastMessageDirection == 'OUTBOUND'
          ? conversation.lastMessageDeliveryStatus
          : null,
      // Most important first: where the conversation stands and what needs
      // someone's attention (filled), then descriptive metadata (outlined),
      // then who holds it (plain text) — unless that is nobody or the agent
      // themself, which are worth a filled badge.
      footer: Wrap(
        spacing: Space.xs,
        runSpacing: Space.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          StatusBadge(label: statusLabel, tone: statusTone, dense: true),
          if (ConversationBadges.showsPriority(conversation.priority))
            StatusBadge(
              label: priorityLabel,
              tone: priorityTone,
              dense: true,
              icon: Icons.priority_high,
            ),
          if (conversation.isFollowUp)
            _FollowUpBadge(followUpDate: conversation.followUpDate),
          if (conversation.isUnassigned)
            StatusBadge(
              key: const ValueKey('rowUnassignedBadge'),
              label:
                  teamFirst &&
                      conversation.assignedTeam?.name.trim().isNotEmpty == true
                  ? context.l10n.teamUnassignedBadge(
                      conversation.assignedTeam!.name,
                    )
                  : context.l10n.unassignedBadge,
              tone: BadgeTone.warning,
              dense: true,
            )
          else if (ownedByMe)
            StatusBadge(
              label: context.l10n.youBadge,
              tone: BadgeTone.info,
              dense: true,
            ),
          if (stageValue != null)
            StatusBadge(
              label: stageLabel,
              tone: stageTone,
              dense: true,
              subtle: stageTone == BadgeTone.neutral,
            ),
          if (conversation.category != null)
            StatusBadge(
              label: conversation.category!.label,
              dense: true,
              subtle: true,
            ),
          if (!conversation.isUnassigned && !ownedByMe)
            _AssigneeLabel(name: conversation.assignedTo!.fullName),
        ],
      ),
    );
  }
}

/// The shared shape of an inbox row, as on the web inbox:
///
///  - start (the right in Arabic): the customer's avatar with its channel;
///  - middle: the name with a red unread count right beside it, how long the
///    customer has waited, the last message, and the badges;
///  - end (the left in Arabic): when, and below it who holds the
///    conversation — the assigned employee's avatar.
///
/// Name leads; the preview is secondary; the badges are the quietest line.
class _InboxRowLayout extends StatelessWidget {
  const _InboxRowLayout({
    required this.onTap,
    this.onLongPress,
    this.pinned = false,
    required this.avatar,
    required this.name,
    required this.time,
    required this.preview,
    required this.unreadCount,
    required this.outboundDeliveryStatus,
    required this.footer,
    this.assignee,
    this.phone = '',
    this.searchQuery = '',
    this.searchMatch,
    this.waitingSince,
  });

  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// When the customer last wrote, for "Waiting 1h 24m"; null shows nothing.
  final DateTime? waitingSince;

  /// The customer's registered phone, shown under the name while searching
  /// so a match on another number can be told from the customer's own.
  final String phone;

  /// The inbox's active search; empty when it is not searching.
  final String searchQuery;

  /// What the search matched, when the server said. Shown — in place of the
  /// last message, with its own time — only while [searchQuery] is active.
  final SearchMatch? searchMatch;

  /// Shows the pin beside the time.
  final bool pinned;
  final Widget avatar;
  final String name;
  final DateTime? time;
  final String preview;

  /// 0 when read.
  final int unreadCount;

  /// Who holds the conversation, shown under the time; null when nobody
  /// does (the Unassigned badge says so) or, for a customer's group, when
  /// their threads are held by different people.
  final EmployeeBrief? assignee;

  /// The last message's delivery status when the agent's side sent it; null
  /// for a customer's message, which carries no tick.
  final String? outboundDeliveryStatus;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unread = unreadCount > 0;
    final muted = theme.textTheme.bodySmall?.color;
    final startAlign = ambientStartAlign(context);
    final searching = searchQuery.isNotEmpty;
    final match = searching ? searchMatch : null;
    final highlight = TextStyle(
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.primary,
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
    );

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.lg,
          vertical: Space.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            avatar,
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          // Own direction, so an English name in the Arabic
                          // app (or the reverse) is cut off at its own end.
                          textDirection: textDirectionOf(name),
                          textAlign: startAlign,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: unread
                                ? FontWeight.w800
                                : FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                      ),
                      if (unread) ...[
                        const SizedBox(width: Space.sm),
                        _UnreadBadge(count: unreadCount),
                      ],
                    ],
                  ),
                  if (searching && phone.isNotEmpty)
                    Text.rich(
                      TextSpan(
                        children: highlightSearchMatches(
                          phone,
                          searchQuery,
                          highlight: highlight,
                        ),
                      ),
                      key: const ValueKey('inboxRowPhone'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      // A number reads left to right in either language.
                      textDirection: TextDirection.ltr,
                      textAlign: startAlign,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  if (waitingSince != null) _WaitingLabel(since: waitingSince!),
                  const SizedBox(height: Space.xxs),
                  if (match != null)
                    _SearchMatchLine(
                      match: match,
                      query: searchQuery,
                      highlight: highlight,
                    )
                  else
                    Row(
                      children: [
                        if (outboundDeliveryStatus != null) ...[
                          _RowDeliveryIcon(status: outboundDeliveryStatus!),
                          const SizedBox(width: Space.xs),
                        ],
                        Expanded(
                          child: Text(
                            preview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: textDirectionOf(preview),
                            textAlign: startAlign,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 13.5,
                              height: 1.35,
                              color: unread
                                  ? theme.colorScheme.onSurface
                                  : muted,
                              fontWeight: unread
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: Space.sm),
                  footer,
                ],
              ),
            ),
            const SizedBox(width: Space.md),
            _RowTrailing(
              time: formatRelativeTime(context, match?.createdAt ?? time),
              unread: unread,
              pinned: pinned,
              assignee: assignee,
            ),
          ],
        ),
      ),
    );
  }
}

/// A row's end column: the time (with the pin) on top, the assigned
/// employee's avatar under it, both against the row's end edge.
class _RowTrailing extends StatelessWidget {
  const _RowTrailing({
    required this.time,
    required this.unread,
    required this.pinned,
    required this.assignee,
  });

  final String time;
  final bool unread;
  final bool pinned;
  final EmployeeBrief? assignee;

  /// Room enough for "31 Aug" / "31 أغسطس" and a pin; a longer label is
  /// cut rather than allowed to squeeze the name.
  static const _maxWidth = 96.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (pinned) ...[
                const PinnedIndicator(),
                const SizedBox(width: Space.xs),
              ],
              Flexible(
                child: Text(
                  time,
                  key: const ValueKey('inboxRowTime'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: unread
                        ? theme.colorScheme.primary
                        : theme.textTheme.bodySmall?.color,
                    fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          if (assignee case final employee?) ...[
            const SizedBox(height: Space.sm),
            _AssigneeAvatar(employee: employee),
          ],
        ],
      ),
    );
  }
}

/// The assigned employee as a small avatar (their photo, or initials), named
/// on long press and to screen readers.
class _AssigneeAvatar extends StatelessWidget {
  const _AssigneeAvatar({required this.employee});

  final EmployeeBrief employee;

  static const _size = 30.0;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.assignedToSemantics(employee.fullName);
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        label: label,
        excludeSemantics: true,
        child: InitialsAvatar(
          key: const ValueKey('inboxRowAssignee'),
          initials: employee.initials.isNotEmpty
              ? employee.initials
              : initialsOf(employee.fullName),
          imageUrl: employee.avatarUrl,
          size: _size,
        ),
      ),
    );
  }
}

/// Up to two initials from [name], for an employee the server sent none
/// for.
@visibleForTesting
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return words
      .take(2)
      .map((w) => String.fromCharCode(w.runes.first).toUpperCase())
      .join();
}

/// "Waiting 1h 24m" — how long the customer has been waiting for a reply,
/// worked out here from when they last wrote and kept current while on
/// screen (re-read once a minute; nothing is asked of the server).
class _WaitingLabel extends StatefulWidget {
  const _WaitingLabel({required this.since});

  final DateTime since;

  @override
  State<_WaitingLabel> createState() => _WaitingLabelState();
}

class _WaitingLabelState extends State<_WaitingLabel> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Space.xxs),
      child: Text(
        context.l10n.waitingFor(formatWaitDuration(widget.since)),
        key: const ValueKey('inboxRowWaiting'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colors.warning,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// The message a search matched in, in place of a row's last message: the
/// server's snippet with the query's words marked, prefixed "You:" when this
/// side sent it. Two lines, since the match is often mid-sentence.
class _SearchMatchLine extends StatelessWidget {
  const _SearchMatchLine({
    required this.match,
    required this.query,
    required this.highlight,
  });

  final SearchMatch match;
  final String query;
  final TextStyle highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.color;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(top: 2, end: Space.xs),
          child: Icon(Icons.search_rounded, size: 14, color: muted),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                if (match.isOutbound)
                  TextSpan(
                    text: context.l10n.searchMatchYouPrefix,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ...highlightSearchMatches(
                  match.snippet,
                  query,
                  highlight: highlight,
                ),
              ],
            ),
            key: const ValueKey('inboxRowSearchMatch'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textDirection: textDirectionOf(match.snippet),
            textAlign: ambientStartAlign(context),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 13.5,
              height: 1.35,
              color: muted,
            ),
          ),
        ),
      ],
    );
  }
}

/// Who holds a conversation that is neither unassigned nor the agent's own —
/// worth knowing, not worth a coloured badge on every row.
class _AssigneeLabel extends StatelessWidget {
  const _AssigneeLabel({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontSize: 11.5,
      fontWeight: FontWeight.w500,
      height: 1.2,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 180),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.xxs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_outline, size: 13, color: style?.color),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FollowUpBadge extends StatelessWidget {
  const _FollowUpBadge({this.followUpDate});

  final DateTime? followUpDate;

  @override
  Widget build(BuildContext context) {
    final label = followUpDate != null
        ? DateFormat('d MMM', context.l10n.localeName).format(followUpDate!)
        : context.l10n.followUpTooltip;

    return StatusBadge(
      label: label,
      tone: BadgeTone.warning,
      icon: Icons.flag_rounded,
      dense: true,
    );
  }
}

/// The inbox row's own delivery tick — only ever shown when
/// [Conversation.lastMessageDirection] is `OUTBOUND` (the caller checks
/// that), so a customer's own message never carries a tick meant for the
/// agent's side of the conversation.
class _RowDeliveryIcon extends StatelessWidget {
  const _RowDeliveryIcon({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = ConversationBadges.deliveryStatusIcon(
      context,
      status,
    );
    return Icon(icon, size: 13, color: color);
  }
}

/// The unread count beside a customer's name, as on the web inbox: white on
/// red, a circle for one or two digits that stretches into a pill for "99+",
/// and read aloud as a sentence rather than a bare number.
class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  static const _size = 22.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.unreadMessagesSemantics(count),
      excludeSemantics: true,
      child: Container(
        key: const ValueKey('inboxRowUnread'),
        height: _size,
        constraints: const BoxConstraints(minWidth: _size),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.of(context).danger,
          borderRadius: BorderRadius.circular(Radii.pill),
        ),
        child: Text(
          count > 99 ? '99+' : '$count',
          maxLines: 1,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}

/// The Need review tab when the server has no review pending for this
/// employee (`review=mine` came back empty).
class _NoReviewsWaiting extends StatelessWidget {
  const _NoReviewsWaiting();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EmptyState(
      key: const ValueKey('inboxNoReviewsWaiting'),
      icon: Icons.rate_review_outlined,
      title: l10n.noReviewsWaitingTitle,
      message: l10n.noReviewsWaitingMessage,
    );
  }
}

/// Why the inbox is empty, told apart: nothing has arrived yet, the search
/// found nothing, or the filters exclude everything — each with its own way
/// out. (A failed load is never shown here; that is [ErrorStateView].)
class InboxEmptyState extends StatelessWidget {
  const InboxEmptyState({
    required this.filters,
    required this.onClearSearch,
    required this.onClearFilters,
    super.key,
  });

  final ConversationFilters filters;
  final VoidCallback onClearSearch;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (filters.search.trim().isNotEmpty) {
      return EmptyState(
        key: const ValueKey('inboxNoSearchResults'),
        icon: Icons.search_off_rounded,
        title: l10n.noSearchResultsTitle(filters.search.trim()),
        message: l10n.noSearchResultsMessage,
        action: OutlinedButton(
          onPressed: onClearSearch,
          child: Text(l10n.clearSearchButton),
        ),
      );
    }
    // Over some dates only, "none" is not the whole answer: the filters'
    // own empty state below offers the way back to all of them.
    final dated = filters.dateRange != null;
    if (filters.needsMyReview && !dated) return const _NoReviewsWaiting();
    // An employee's inbox: say whose, and — if something else narrows it —
    // offer to widen it back to all of theirs. Leaving their inbox is the
    // banner's job, not this one's.
    if (filters.assignedEmployee case final employee?) {
      final narrowed =
          filters != ConversationFilters(assignedEmployee: employee);
      return EmptyState(
        key: const ValueKey('inboxEmployeeEmpty'),
        icon: Icons.person_search_outlined,
        title: l10n.employeeInboxEmptyTitle(employee.name),
        message: narrowed
            ? l10n.noFilterMatchesMessage
            : l10n.employeeInboxEmptyMessage,
        action: narrowed
            ? OutlinedButton(
                onPressed: onClearFilters,
                child: Text(l10n.clearFiltersButton),
              )
            : null,
      );
    }
    // The default view with nothing else narrowing it: nobody is waiting.
    if (filters.needsReply &&
        !dated &&
        !filters.hasSheetFilters &&
        !filters.hasActiveAccountFilter) {
      return EmptyState(
        key: const ValueKey('inboxNobodyWaiting'),
        icon: Icons.mark_chat_read_outlined,
        title: l10n.needsReplyEmptyTitle,
        message: l10n.needsReplyEmptyMessage,
      );
    }
    if (!filters.isEmpty) {
      return EmptyState(
        key: const ValueKey('inboxNoFilterMatches'),
        icon: Icons.filter_alt_off_outlined,
        title: l10n.noFilterMatchesTitle,
        message: l10n.noFilterMatchesMessage,
        action: OutlinedButton(
          onPressed: onClearFilters,
          child: Text(l10n.clearFiltersButton),
        ),
      );
    }
    return EmptyState(
      key: const ValueKey('inboxEmpty'),
      title: l10n.noConversationsTitle,
      message: l10n.noConversationsMessage,
    );
  }
}

/// Shown above the inbox while it lists only one employee's conversations
/// (opened by tapping them on the Employees screen): whose they are, and a
/// way back to the normal inbox. Stays for as long as the filter does —
/// across quick filters, search, refreshes and opening a conversation.
class EmployeeInboxBanner extends StatelessWidget {
  const EmployeeInboxBanner({
    required this.employee,
    required this.onClear,
    super.key,
  });

  final InboxEmployeeFilter employee;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    return Material(
      key: const Key('employee_inbox_banner'),
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          Space.lg,
          Space.xs,
          Space.xs,
          Space.xs,
        ),
        child: Row(
          children: [
            Icon(
              Icons.person_outline,
              size: 20,
              color: scheme.onPrimaryContainer,
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Text(
                l10n.employeeInboxBanner(employee.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              key: const Key('employee_inbox_clear'),
              tooltip: l10n.employeeInboxClear,
              visualDensity: VisualDensity.compact,
              icon: Icon(Icons.close, color: scheme.onPrimaryContainer),
              onPressed: onClear,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterButton extends ConsumerWidget {
  const _FilterButton({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        IconButton(
          tooltip: context.l10n.filtersTooltip,
          icon: const Icon(Icons.tune),
          onPressed: () => showInboxFiltersSheet(context, ref),
        ),
        if (active)
          PositionedDirectional(
            end: 10,
            top: 10,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}

/// The inbox's search, always on screen under the quick filters: a rounded,
/// full-width field with the search glyph inside and, while it holds text, a
/// clear button. It only collects the query — debouncing and sending it are
/// the inbox screen's ([onChanged] / [onSubmitted]), as before.
///
/// Focus is the agent's to give: the field never focuses itself, lets go
/// when they tap anywhere else, and cannot take focus while another route
/// (a conversation, a sheet, a menu, a dialog) covers the inbox. That last
/// part is what keeps the keyboard shut on the way back: a route that
/// becomes current again refocuses the field its scope last held, unless
/// that field cannot take focus at that moment.
class InboxSearchBar extends StatelessWidget {
  const InboxSearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    super.key,
  });

  final TextEditingController controller;

  /// Owned by the inbox screen, which disposes of it.
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    // Rebuilt whenever a route is pushed over the inbox or popped off it.
    // Null outside any route (a bare widget test): nothing covers it.
    final onTop = ModalRoute.isCurrentOf(context) ?? true;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.color;
    final shape = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radii.xl),
      borderSide: BorderSide(color: scheme.outlineVariant, width: 1.2),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.sm),
      child: TextField(
        key: const Key('inbox_search_field'),
        controller: controller,
        focusNode: focusNode,
        // Only the agent's tap opens the keyboard — never arriving here.
        autofocus: false,
        canRequestFocus: onTop,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        // Keeps the search going but puts the keyboard away when the agent
        // moves on to the list. The field's own node, not the route's scope:
        // unfocusing the scope would leave the field remembered, to be
        // refocused when the agent comes back.
        onTapOutside: (_) => focusNode.unfocus(),
        style: theme.textTheme.bodyLarge,
        decoration: InputDecoration(
          hintText: context.l10n.searchConversationsHint,
          prefixIcon: Icon(Icons.search_rounded, color: muted),
          // Rebuilt with the text so the clear button shows only while there
          // is something to clear.
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    key: const Key('inbox_search_clear'),
                    tooltip: context.l10n.clearSearchButton,
                    icon: Icon(Icons.close_rounded, color: muted),
                    onPressed: onClear,
                  ),
          ),
          filled: true,
          fillColor: scheme.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.md,
          ),
          border: shape,
          enabledBorder: shape,
          focusedBorder: shape.copyWith(
            borderSide: BorderSide(color: scheme.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}

/// Realtime connection state, watched by the banner every section shows.
///
/// Lives here because the inbox is what the socket exists for; the banner
/// itself moved to `section_scaffold.dart` when every section gained one.
final realtimeStatusProvider = StreamProvider<RealtimeStatus>(
  (ref) => ref.watch(realtimeClientProvider).statusChanges,
);

/// A small round floating button that takes the agent back to the first
/// conversation. It fades and scales in and out, takes no pointer events while
/// hidden, and is not part of the list — an overlay on it.
class _ScrollToTopButton extends StatelessWidget {
  const _ScrollToTopButton({required this.visible, required this.onPressed});

  final ValueListenable<bool> visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: visible,
      builder: (context, show, _) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: show
            ? FloatingActionButton.small(
                key: const ValueKey('inboxScrollToTop'),
                // No shared hero tag: other screens have their own floating
                // buttons, and two would collide in a route transition.
                heroTag: null,
                tooltip: context.l10n.inboxScrollToTop,
                onPressed: onPressed,
                child: const Icon(Icons.keyboard_arrow_up_rounded),
              )
            : const SizedBox.shrink(key: ValueKey('inboxScrollToTopHidden')),
      ),
    );
  }
}

/// The end of the loaded list while the next batch is on its way, or after it
/// failed: a small spinner, or the reason and a Retry. Everything above it is
/// the rows already loaded, untouched.
class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.failed, required this.onRetry});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!failed) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: Space.lg),
        child: Center(
          child: SizedBox(
            key: ValueKey('inboxLoadingMore'),
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return Padding(
      key: const ValueKey('inboxLoadMoreError'),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.lg,
        vertical: Space.md,
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 18, color: theme.colorScheme.error),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Text(
              context.l10n.inboxLoadMoreFailed,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            key: const ValueKey('inboxLoadMoreRetry'),
            onPressed: onRetry,
            child: Text(context.l10n.retryButton),
          ),
          // Room for the floating Scroll to top button, which sits over the
          // end of the list: Retry must never be underneath it.
          const SizedBox(width: 56),
        ],
      ),
    );
  }
}
