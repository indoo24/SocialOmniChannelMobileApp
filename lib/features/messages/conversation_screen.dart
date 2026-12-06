/// The conversation screen.
///
/// Message history, composer, and the actions the backend permits — with the
/// customer panel moved behind a push rather than shown alongside, because a
/// phone has one column.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/router.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/ai_suggestion.dart';
import '../../core/models/conversation.dart';
import '../../core/models/employee.dart';
import '../../core/models/message.dart';
import '../../core/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatting.dart';
import '../../core/utils/text_direction.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/shimmer.dart';
import '../../core/widgets/states.dart';
import '../../core/realtime/realtime_bridge.dart';
import '../../core/realtime/realtime_logger.dart';
import '../../l10n/l10n_extensions.dart';
import '../authentication/auth_controller.dart';
import '../conversations/inbox_controller.dart';
import '../templates/templates_providers.dart';
import '../saved_replies/saved_reply.dart';
import '../saved_replies/saved_reply_picker.dart';
import '../../core/models/template.dart';
import 'ai_suggestion_bar.dart';
import 'ai_suggestion_controller.dart';
import 'assign_conversation_sheet.dart';
import 'conversation_ai_banner.dart';
import 'conversation_review.dart' show ConversationReviewBanner;
import 'composer_attachment.dart';
import 'conversation_actions_sheet.dart';
import 'conversation_controller.dart';
import 'conversation_header.dart';
import 'conversation_markers.dart';
import '../conversations/conversation_pin.dart';
import 'conversation_sold_button.dart';
import 'conversation_skeleton.dart';
import 'conversation_source_card.dart';
import 'media_group_grid.dart';
import 'forward_message_sheet.dart' show startForwardMessage;
import 'message_bubble.dart';
import 'package:flutter/rendering.dart';
import 'highlight_message_coordinator.dart';
import 'contact_share.dart';
import 'image_gallery.dart';
import 'notes_controller.dart';

class ConversationScreen extends ConsumerStatefulWidget {
  const ConversationScreen({required this.conversationId, super.key});

  final int conversationId;

  @override
  ConsumerState<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends ConsumerState<ConversationScreen> {
  final _composerController = TextEditingController();
  final _scrollController = ScrollController();
  final Map<int, GlobalKey> _bubbleKeys = {};

  /// The conversation-source card's key — how "Jump to source" finds the
  /// card's actual rendered position, and how its visibility is measured.
  final _sourceCardKey = GlobalKey(debugLabel: 'conversation_source');

  /// Whether any part of the source card is inside the viewport. The
  /// "Conversation source" pill shows while it is not — including while the
  /// card is not built yet because older history is still unloaded.
  bool _sourceCardVisible = false;
  late final ActiveConversation _activeNotifier;
  late final InboxController _inboxNotifier;
  late ProviderContainer _container;
  bool _sending = false;
  bool _initialScrollDone = false;
  int _currentScrollOpId = 0;
  bool _isNavigatingToReply = false;

  void _onUserScroll() {
    _currentScrollOpId++;
    _isNavigatingToReply = false;
  }

  GlobalKey _bubbleKeyFor(int messageId) => _bubbleKeys.putIfAbsent(
    messageId,
    () => GlobalKey(debugLabel: 'msg_bubble_$messageId'),
  );

  /// True once a single `_jumpToBottomInitial` post-frame callback is
  /// in flight or has completed. Guards against `_MessageList` rebuilding
  /// (new messages, notes, keyboard-driven relayout, `_onScroll`'s own
  /// `setState`) and re-arming another post-frame jump on top of one
  /// already pending — the stacked, stale callback would otherwise fire
  /// later and yank the list back to the bottom out from under a user who
  /// had, by then, manually scrolled away. See `_jumpToBottomInitial`.
  bool _initialScrollScheduled = false;
  bool _showScrollToBottom = false;

  /// The message the agent has picked "Reply" on, if any — shown as a quote
  /// preview above the composer and sent as `reply_to_id`, cleared once the
  /// send resolves (success or failure) or the agent dismisses it.
  Message? _replyingTo;

  void _startReplyingTo(Message message) {
    setState(() => _replyingTo = message);
  }

  void _cancelReply() {
    setState(() => _replyingTo = null);
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _activeNotifier = ref.read(activeConversationProvider.notifier);
    _inboxNotifier = ref.read(inboxControllerProvider.notifier);
    final activeNotifier = _activeNotifier;
    final conversationId = widget.conversationId;
    Future.microtask(() {
      if (mounted) {
        activeNotifier.opened(conversationId);
        ref
            .read(conversationControllerProvider(conversationId).notifier)
            .refreshOnOpen();
      }
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (!pos.hasContentDimensions) return;
    final distanceFromBottom = pos.maxScrollExtent - pos.pixels;
    final show = distanceFromBottom > 150;
    final sourceVisible = _isSourceCardInViewport();
    if (show != _showScrollToBottom || sourceVisible != _sourceCardVisible) {
      setState(() {
        _showScrollToBottom = show;
        _sourceCardVisible = sourceVisible;
      });
    }
  }

  /// True when the source card is built and at least partly on screen — the
  /// same "intersecting at all" test the web's IntersectionObserver uses.
  bool _isSourceCardInViewport() {
    final context = _sourceCardKey.currentContext;
    if (context == null || !context.mounted) return false;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return false;
    if (!_scrollController.hasClients) return false;
    final position = _scrollController.position;
    if (!position.hasContentDimensions) return false;
    final top = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
    final bottom = top + box.size.height;
    return bottom > position.pixels &&
        top < position.pixels + position.viewportDimension;
  }

  /// Whether [state] renders the source card: an attribution to show, and
  /// the history loaded back to its start, where the card belongs.
  static bool _showsSourceCard(ConversationState? state) =>
      state != null && state.conversation.attribution != null && !state.hasMore;

  /// "Jump to source": loads the rest of the older history through the
  /// normal pagination (the card sits above the oldest message), then
  /// scrolls to where the card is actually rendered.
  Future<void> _jumpToSource() async {
    final opId = ++_currentScrollOpId;
    // Same flag the quoted-message jump uses: the prepend compensation must
    // not fight a deliberate scroll to the top.
    _isNavigatingToReply = true;
    try {
      final controller = ref.read(
        conversationControllerProvider(widget.conversationId).notifier,
      );
      var state = ref
          .read(conversationControllerProvider(widget.conversationId))
          .value;
      var attempts = 0;
      while (state != null && state.hasMore && attempts < 50) {
        attempts++;
        if (state.isLoadingMore) {
          // A top-of-list load is already running; wait for it.
          await Future<void>.delayed(const Duration(milliseconds: 50));
        } else {
          await controller.loadOlder();
        }
        if (!mounted || opId != _currentScrollOpId) return;
        state = ref
            .read(conversationControllerProvider(widget.conversationId))
            .value;
      }
      if (!_showsSourceCard(state)) return;

      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || opId != _currentScrollOpId) return;

      // The card is the list's first item. If it is outside the lazily built
      // range, bring the top into range first so it is laid out…
      if (_sourceCardKey.currentContext == null &&
          _scrollController.hasClients) {
        _scrollController.jumpTo(0);
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || opId != _currentScrollOpId) return;
      }
      // …then align to its real rendered position.
      final cardContext = _sourceCardKey.currentContext;
      if (cardContext == null || !cardContext.mounted) return;
      await Scrollable.ensureVisible(
        cardContext,
        alignment: 0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
      );
      if (mounted) _onScroll();
    } finally {
      if (opId == _currentScrollOpId) _isNavigatingToReply = false;
    }
  }

  bool _isNearBottom({double threshold = 150}) {
    if (!_scrollController.hasClients) return true;
    final pos = _scrollController.position;
    if (!pos.hasContentDimensions) return true;
    return (pos.maxScrollExtent - pos.pixels) <= threshold;
  }

  /// A stable identity for a message regardless of whether it has a real
  /// server [Message.id] yet — mirrors the id/localId keying the controller
  /// itself uses to de-duplicate.
  static Object _messageKey(Message m) => m.localId ?? m.id;

  /// How many messages in [next] were inserted *before* the message that used
  /// to be first in [previous] — i.e. how much older history `loadOlder()`
  /// just prepended. Zero for a plain append (a new message at the bottom),
  /// since that leaves the old first message's index unchanged.
  int _prependedCount(List<Message> previous, List<Message> next) {
    if (previous.isEmpty) return 0;
    final oldFirstKey = _messageKey(previous.first);
    final newIndex = next.indexWhere((m) => _messageKey(m) == oldFirstKey);
    return newIndex < 0 ? 0 : newIndex;
  }

  /// Compensates for `ListView`'s default prepend behavior — inserting items
  /// above the viewport without moving `pixels` visually shoves everything
  /// the user was looking at downward by the height of what was just added.
  /// Adjusts the offset by exactly that delta once the new items are laid
  /// out, so the message the user was reading stays under their eyes.
  void _preserveScrollPositionAfterPrepend() {
    if (_isNavigatingToReply) return;
    if (!_scrollController.hasClients) return;
    final before = _scrollController.position.maxScrollExtent;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients || _isNavigatingToReply) {
        return;
      }
      final pos = _scrollController.position;
      if (!pos.hasContentDimensions) return;
      final delta = pos.maxScrollExtent - before;
      if (delta > 0) {
        _scrollController.jumpTo(pos.pixels + delta);
      }
    });
  }

  /// Positions the list at the latest message before the user ever sees an
  /// unpositioned frame. Called at most once per screen instance: the first
  /// caller flips [_initialScrollScheduled] synchronously, so a rebuild that
  /// happens before the scheduled callback fires (a realtime message, notes
  /// loading, `_onScroll`'s own `setState`, a keyboard-driven relayout)
  /// cannot stack a second, later callback that would yank the list back to
  /// the bottom out from under a user who has since scrolled away.
  ///
  /// The list itself stays invisible (see `_MessageList`'s `Opacity` gate in
  /// the build method below) until [_initialScrollDone] flips, so the jump
  /// itself is never visible — there is no middle-of-conversation frame to see.
  void _jumpToBottomInitial() {
    if (_initialScrollScheduled) return;
    _initialScrollScheduled = true;

    void attempt([int retries = 0]) {
      if (!mounted) return;
      if (!_scrollController.hasClients ||
          !_scrollController.position.hasContentDimensions) {
        // Layout not ready yet (e.g. the list has no size on this frame) —
        // retry on the next frame rather than giving up silently. Bounded by
        // construction: each retry only re-schedules itself, never stacks.
        WidgetsBinding.instance.addPostFrameCallback((_) => attempt(retries));
        return;
      }
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (!_scrollController.hasClients ||
            !_scrollController.position.hasContentDimensions) {
          return;
        }
        // If jumping to maxScrollExtent caused lower/unmounted dynamic children
        // to layout and expand maxScrollExtent, repeat the jump until stable
        // before revealing the list.
        final remaining =
            _scrollController.position.maxScrollExtent -
            _scrollController.position.pixels;
        if (remaining > 1.0 && retries < 5) {
          attempt(retries + 1);
          return;
        }
        if (!_initialScrollDone) {
          setState(() => _initialScrollDone = true);
        }
        _onScroll();
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => attempt());
  }

  void _scrollToBottom({bool animated = false}) {
    final opId = ++_currentScrollOpId;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted ||
          opId != _currentScrollOpId ||
          !_scrollController.hasClients) {
        return;
      }
      if (!_scrollController.position.hasContentDimensions) return;

      int retries = 0;
      while (mounted &&
          opId == _currentScrollOpId &&
          _scrollController.hasClients &&
          _scrollController.position.hasContentDimensions &&
          retries < 8) {
        retries++;
        final target = _scrollController.position.maxScrollExtent;
        final currentPixels = _scrollController.position.pixels;
        final remaining = target - currentPixels;

        if (remaining <= 1.0) {
          break;
        }

        if (animated) {
          final durationMs = (remaining * 0.25).clamp(80.0, 250.0).toInt();
          await _scrollController.animateTo(
            target,
            duration: Duration(milliseconds: durationMs),
            curve: Curves.easeOutCubic,
          );
        } else {
          _scrollController.jumpTo(target);
        }

        if (!mounted ||
            opId != _currentScrollOpId ||
            !_scrollController.hasClients) {
          return;
        }

        // Wait for next frame so any newly mounted bottom items have laid out.
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted ||
            opId != _currentScrollOpId ||
            !_scrollController.hasClients) {
          return;
        }

        final newTarget = _scrollController.position.maxScrollExtent;
        if ((newTarget - _scrollController.position.pixels).abs() <= 1.0) {
          break;
        }
      }

      if (mounted && opId == _currentScrollOpId) {
        _onScroll();
      }
    });
  }

  bool _isWidgetFullyVisible(BuildContext targetContext) {
    final renderObject = targetContext.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return false;
    final viewport = RenderAbstractViewport.of(renderObject);
    if (!_scrollController.hasClients ||
        !_scrollController.position.hasContentDimensions) {
      return false;
    }

    final offsetToReveal = viewport.getOffsetToReveal(renderObject, 0.0);
    final itemTop = offsetToReveal.offset;
    final itemBottom = itemTop + renderObject.size.height;
    final viewportTop = _scrollController.offset;
    final viewportBottom =
        viewportTop + _scrollController.position.viewportDimension;

    return itemTop >= viewportTop && itemBottom <= viewportBottom;
  }

  Future<void> _scrollToQuotedMessage(int targetMessageId) async {
    if (targetMessageId <= 0) return;

    final opId = ++_currentScrollOpId;
    _isNavigatingToReply = true;

    try {
      final conversationId = widget.conversationId;
      var convoState = ref
          .read(conversationControllerProvider(conversationId))
          .value;
      if (convoState == null) return;

      // 1. If not yet loaded in messages, fetch older history via existing pagination.
      int attempts = 0;
      while (convoState != null &&
          !convoState.messages.any((m) => m.id == targetMessageId) &&
          convoState.hasMore &&
          attempts < 10) {
        if (!mounted || opId != _currentScrollOpId) return;
        attempts++;
        await ref
            .read(conversationControllerProvider(conversationId).notifier)
            .loadOlder();
        if (!mounted || opId != _currentScrollOpId) return;
        convoState = ref
            .read(conversationControllerProvider(conversationId))
            .value;
      }

      if (convoState == null || !mounted || opId != _currentScrollOpId) return;

      final grouped = groupMediaBatchMessages(convoState.messages);
      final targetGroup = grouped
          .where(
            (m) =>
                m.id == targetMessageId ||
                m.memberMessageIds.contains(targetMessageId),
          )
          .firstOrNull;

      if (targetGroup == null) {
        // Referenced message does not exist or was deleted; graceful exit.
        return;
      }

      final resolvedMessageId = targetGroup.id;
      final targetKey = _bubbleKeyFor(resolvedMessageId);

      // Wait for layout to settle after potential pagination
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || opId != _currentScrollOpId) return;

      // 2. If the message is already mounted and completely visible in viewport.
      var targetContext = targetKey.currentContext;
      if (targetContext != null &&
          targetContext.mounted &&
          _isWidgetFullyVisible(targetContext)) {
        ref
            .read(highlightedMessageProvider.notifier)
            .highlight(resolvedMessageId);
        return;
      }

      if (!_scrollController.hasClients ||
          !_scrollController.position.hasContentDimensions) {
        return;
      }

      // 3. If mounted but partially/fully out of the viewport.
      if (targetContext != null && targetContext.mounted) {
        final renderObject = targetContext.findRenderObject();
        if (renderObject is RenderBox && renderObject.hasSize) {
          final viewport = RenderAbstractViewport.of(renderObject);
          final offsetToReveal = viewport
              .getOffsetToReveal(renderObject, 0.25)
              .offset
              .clamp(0.0, _scrollController.position.maxScrollExtent);
          await _scrollController.animateTo(
            offsetToReveal,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutCubic,
          );
          if (!mounted || opId != _currentScrollOpId) return;
          await WidgetsBinding.instance.endOfFrame;
          if (!mounted || opId != _currentScrollOpId) return;

          // Verify visibility after layout settle and adjust if needed
          final updatedContext = targetKey.currentContext;
          if (updatedContext != null && updatedContext.mounted) {
            if (!_isWidgetFullyVisible(updatedContext)) {
              final ro2 = updatedContext.findRenderObject();
              if (ro2 is RenderBox && ro2.hasSize) {
                final vp2 = RenderAbstractViewport.of(ro2);
                final adjOffset = vp2
                    .getOffsetToReveal(ro2, 0.25)
                    .offset
                    .clamp(0.0, _scrollController.position.maxScrollExtent);
                _scrollController.jumpTo(adjOffset);
                await WidgetsBinding.instance.endOfFrame;
              }
            }
          }

          ref
              .read(highlightedMessageProvider.notifier)
              .highlight(resolvedMessageId);
          return;
        }
      }

      // 4. Target message is loaded in memory but not currently mounted in ListView.
      // Progressively move towards it using measured average heights of mounted items
      // until the target message enters the viewport and becomes mounted.
      final notes =
          ref.read(notesControllerProvider(conversationId)).value ?? const [];
      final entries = <_TimelineEntry>[
        for (final m in grouped) _TimelineEntry(message: m, time: m.sentAt),
        for (final n in notes) _TimelineEntry(note: n, time: n.createdAt),
      ]..sort((a, b) => a.time.compareTo(b.time));

      final targetIdx = entries.indexWhere(
        (e) =>
            e.message != null &&
            (e.message!.id == resolvedMessageId ||
                e.message!.memberMessageIds.contains(resolvedMessageId)),
      );
      if (targetIdx < 0) return;

      int mountAttempts = 0;
      while (mountAttempts < 8 &&
          mounted &&
          opId == _currentScrollOpId &&
          (targetKey.currentContext == null ||
              !targetKey.currentContext!.mounted)) {
        mountAttempts++;

        // Find mounted entries range and measure average height
        int? firstMountedIdx;
        int? lastMountedIdx;
        double totalMountedHeight = 0.0;
        int mountedCount = 0;

        for (int i = 0; i < entries.length; i++) {
          final m = entries[i].message;
          if (m != null && m.id > 0) {
            final ctx = _bubbleKeys[m.id]?.currentContext;
            if (ctx != null && ctx.mounted) {
              firstMountedIdx ??= i;
              lastMountedIdx = i;
              final ro = ctx.findRenderObject();
              if (ro is RenderBox && ro.hasSize) {
                totalMountedHeight += ro.size.height;
                mountedCount++;
              }
            }
          }
        }

        final avgHeight = mountedCount > 0
            ? (totalMountedHeight / mountedCount).clamp(30.0, 400.0)
            : 80.0;
        final currentOffset = _scrollController.offset;
        final maxOffset = _scrollController.position.maxScrollExtent;
        double nextOffset;

        if (firstMountedIdx != null && targetIdx < firstMountedIdx) {
          // Target is above mounted items
          final itemsAway = firstMountedIdx - targetIdx;
          final estimatedDistance = itemsAway * avgHeight;
          nextOffset =
              (currentOffset -
                      estimatedDistance -
                      _scrollController.position.viewportDimension * 0.25)
                  .clamp(0.0, maxOffset);
        } else if (lastMountedIdx != null && targetIdx > lastMountedIdx) {
          // Target is below mounted items
          final itemsAway = targetIdx - lastMountedIdx;
          final estimatedDistance = itemsAway * avgHeight;
          nextOffset =
              (currentOffset +
                      estimatedDistance +
                      _scrollController.position.viewportDimension * 0.25)
                  .clamp(0.0, maxOffset);
        } else {
          // Fallback if no mounted items found
          final fraction = (targetIdx / entries.length).clamp(0.0, 1.0);
          nextOffset = (fraction * maxOffset).clamp(0.0, maxOffset);
        }

        // Jump towards the target to trigger layout of items around nextOffset
        _scrollController.jumpTo(nextOffset);
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted || opId != _currentScrollOpId) return;
      }

      // Now the target is mounted.
      final finalContext = targetKey.currentContext;
      if (finalContext != null && finalContext.mounted) {
        final ro = finalContext.findRenderObject();
        if (ro is RenderBox && ro.hasSize) {
          final viewport = RenderAbstractViewport.of(ro);
          final exactOffset = viewport
              .getOffsetToReveal(ro, 0.25)
              .offset
              .clamp(0.0, _scrollController.position.maxScrollExtent);
          await _scrollController.animateTo(
            exactOffset,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOutCubic,
          );
          if (!mounted || opId != _currentScrollOpId) return;
          await WidgetsBinding.instance.endOfFrame;
          if (!mounted || opId != _currentScrollOpId) return;

          // Post-layout settlement verification: ensure target is visible
          final settledContext = targetKey.currentContext;
          if (settledContext != null && settledContext.mounted) {
            if (!_isWidgetFullyVisible(settledContext)) {
              final settledRo = settledContext.findRenderObject();
              if (settledRo is RenderBox && settledRo.hasSize) {
                final settledVp = RenderAbstractViewport.of(settledRo);
                final adj = settledVp
                    .getOffsetToReveal(settledRo, 0.25)
                    .offset
                    .clamp(0.0, _scrollController.position.maxScrollExtent);
                _scrollController.jumpTo(adj);
                await WidgetsBinding.instance.endOfFrame;
              }
            }
          }
        }

        ref
            .read(highlightedMessageProvider.notifier)
            .highlight(resolvedMessageId);
      }
    } finally {
      if (opId == _currentScrollOpId) {
        _isNavigatingToReply = false;
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _container = ProviderScope.containerOf(context);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    final activeNotifier = _activeNotifier;
    final inboxNotifier = _inboxNotifier;
    final container = _container;
    final conversationId = widget.conversationId;
    // The badge as the server last reported it. Leaving a thread does not
    // mean it was read: opening one only clears the badge for the person
    // responsible for it (see ConversationController.markReadAndSync).
    int? unreadCount;
    try {
      unreadCount = container
          .read(conversationControllerProvider(conversationId))
          .value
          ?.conversation
          .unreadCount;
    } catch (_) {}

    Future.microtask(() {
      try {
        if (unreadCount != null) {
          inboxNotifier.setUnreadCount(conversationId, unreadCount);
        }
        container.refreshInboxCounts();
        inboxNotifier.refreshQuietly();
        activeNotifier.closed(conversationId);
      } catch (_) {
        // Provider or scope unmounted/disposed during tear down.
      }
    });

    // A voice note playing is deliberately left playing: it belongs to the
    // app-wide player (voicePlaybackProvider), not to this conversation.
    try {
      container.read(highlightedMessageProvider.notifier).clear();
    } catch (_) {}

    _bubbleKeys.clear();
    _composerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// [attachmentId] is a draft already staged (uploaded) via the
  /// attachment/voice flow in [_Composer] — this method only ever
  /// references it, never uploads anything itself. [attachmentPreview]
  /// renders that same local file in the optimistic bubble.
  ///
  /// The quote preview ([_replyingTo]) is cleared as soon as the send is
  /// attempted, win or lose — same as the composer text already clearing
  /// immediately: a failed send keeps the quote on the failed bubble itself
  /// (via [Message.replyTo]), so there is nothing left to show above the
  /// composer either way.
  Future<void> _send({
    List<String>? attachmentIds,
    List<MessageAttachment>? attachmentPreviews,
    String? attachmentId,
    MessageAttachment? attachmentPreview,
  }) async {
    final text = _composerController.text.trim();
    final ids = (attachmentIds != null && attachmentIds.isNotEmpty)
        ? attachmentIds
        : [if (attachmentId != null && attachmentId.isNotEmpty) attachmentId];
    final previews =
        (attachmentPreviews != null && attachmentPreviews.isNotEmpty)
        ? attachmentPreviews
        : [?attachmentPreview];
    final hasAttachment = ids.isNotEmpty;
    if ((text.isEmpty && !hasAttachment) || _sending) return;

    final replyTo = _replyingTo;
    // Read before the composer is cleared: clearing it ends the suggestion.
    // Only a reply with text carries it — the draft is text.
    final suggestionId = text.isEmpty
        ? null
        : ref
              .read(
                aiSuggestionControllerProvider(widget.conversationId).notifier,
              )
              .takeForSend();
    setState(() {
      _sending = true;
      _replyingTo = null;
    });
    _composerController.clear();

    try {
      await ref
          .read(conversationControllerProvider(widget.conversationId).notifier)
          .send(
            text,
            attachmentIds: ids,
            attachmentPreviews: previews,
            replyTo: replyTo == null
                ? null
                : QuotedMessage.fromMessage(replyTo),
            suggestionId: suggestionId,
          );
      _scrollToBottom(animated: true);
    } on ApiException catch (error) {
      if (!mounted) return;
      // The failed bubble already carries the detail; the snackbar is for the
      // case where the agent has scrolled away from it.
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// The composer's "Contact" option: pick a number, preview, send — as a
  /// reply to the quoted message when there is one.
  Future<void> _shareContact() async {
    final replyTo = _replyingTo;
    await shareContact(
      context,
      ref,
      conversationId: widget.conversationId,
      replyTo: replyTo == null ? null : QuotedMessage.fromMessage(replyTo),
      onSent: () {
        if (!mounted) return;
        setState(() => _replyingTo = null);
        _scrollToBottom(animated: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(
      conversationControllerProvider(widget.conversationId),
    );
    final canReply = ref.watch(canProvider(Perm.conversationReply));
    final canChangeCategory = ref.watch(
      canProvider(Perm.conversationChangeCategory),
    );
    final canAssignAny = ref.watch(canProvider(Perm.conversationAssignAny));

    async.whenData((state) {
      final convoIdStr = widget.conversationId.toString();
      final lastMsg = state.messages.isNotEmpty ? state.messages.last : null;
      final active = ref.read(activeConversationProvider);
      final trace = RealtimeLogger.findTraceByMessageOrConvo(
        lastMsg?.id.toString(),
        convoIdStr,
      );
      final traceId = trace?.traceId ?? 'ui_$convoIdStr';

      RealtimeLogger.markStep(
        traceId,
        'UI_STATE_RECEIVED',
        conversationId: convoIdStr,
        messageId: lastMsg?.id.toString(),
      );
      RealtimeLogger.log(
        'UI',
        'CONVERSATION_SCREEN_STATE_RECEIVED',
        traceId: traceId,
        conversationId: convoIdStr,
        messageId: lastMsg?.id.toString(),
        activeConversationId: active?.toString() ?? 'null',
        data: {
          'messageCount': state.messages.length,
          'lastMessageId': lastMsg?.id ?? 'none',
        },
      );
    });

    // Scroll decisions on message-count changes — the one place that reacts
    // to messages being added, whether that's a new message appended at the
    // bottom (realtime/send) or older history prepended at the top
    // (pagination). Centralized here rather than in `_MessageList` so a
    // rebuild of the list widget itself never independently decides to
    // scroll.
    ref.listen(conversationControllerProvider(widget.conversationId), (
      previous,
      next,
    ) {
      final prevMessages = previous?.value?.messages ?? const [];
      final nextMessages = next.value?.messages ?? const [];

      // The source card is inserted above everything. When it arrives
      // together with the oldest page, the prepend compensation below already
      // measures it; when it arrives on its own (attribution on a later
      // detail refresh), compensate the same way so the thread stays put.
      final cardAppeared =
          !_showsSourceCard(previous?.value) && _showsSourceCard(next.value);
      if (cardAppeared &&
          _initialScrollDone &&
          _prependedCount(prevMessages, nextMessages) == 0) {
        _preserveScrollPositionAfterPrepend();
      }

      if (nextMessages.length <= prevMessages.length) return;

      final prependedCount = _prependedCount(prevMessages, nextMessages);
      if (prependedCount > 0) {
        // Older history loaded at the top. The list keeps `pixels` constant
        // by default, which visually shoves the messages the user was
        // reading downward by the height of everything just inserted above
        // them — compensate after the new items are laid out so the same
        // content stays under the user's eyes instead of drifting.
        _preserveScrollPositionAfterPrepend();
        return;
      }

      if (!_initialScrollDone) {
        _jumpToBottomInitial();
      } else if (!_isNavigatingToReply && _isNearBottom()) {
        _scrollToBottom(animated: true);
      } else {
        _onScroll();
      }
    });

    // This conversation is no longer this employee's to see — a realtime
    // `conversation.access_revoked`, or a 404 when it was loaded — leave,
    // saying why, rather than keep showing (and re-requesting) a thread that
    // is gone. Opened from a link with nothing to go back to: the inbox.
    ref.listen<int?>(revokedConversationProvider, (previous, next) {
      if (next != widget.conversationId) return;
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.maybeOf(context);
      final router = GoRouter.maybeOf(context);
      final message = context.l10n.conversationNoLongerAvailable;
      Future.microtask(() {
        if (!mounted) return;
        ref.read(revokedConversationProvider.notifier).clear();
        messenger?.showSnackBar(SnackBar(content: Text(message)));
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          router?.go(Routes.inbox);
        }
      });
    });

    // Every action in the header's first row shares one touch size — a
    // little smaller on the narrowest phones, so all of them (pin included)
    // fit beside the back button without one being pushed off.
    final narrowHeader = MediaQuery.sizeOf(context).width < 360;
    final actionExtent = narrowHeader ? 40.0 : Sizes.touchTarget;
    final markersEnabled =
        ref.watch(currentEmployeeProvider)?.conversationMarkersEnabled ?? false;

    void openDetails() => showConversationActionsSheet(
      context,
      conversationId: widget.conversationId,
    );

    return Scaffold(
      // The header's first row: back, and the conversation's actions. Who
      // the conversation is with — name, phone, channel, account, team,
      // assignee — is the row below ([ConversationHeaderDetails]), so none
      // of it has to share this row's width with the actions and be cut.
      appBar: AppBar(
        titleSpacing: 0,
        // The details row below carries the header's bottom line, and keeps
        // one colour with this row when the thread scrolls under it.
        shape: const Border(),
        notificationPredicate: (_) => false,
        leadingWidth: narrowHeader ? 44 : null,
        actions: [
          async.maybeWhen(
            data: (state) => state.conversation.hasUnread
                ? _MarkReadButton(
                    conversationId: widget.conversationId,
                    extent: actionExtent,
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
          async.maybeWhen(
            // "تم البيع": confirms the customer's purchase claim
            // (`conversation.confirm_purchase`). Resolving is in the actions
            // sheet's Status section.
            //
            // With conversation markers switched on for the organization,
            // this place is the conversation's primary marker instead — the
            // web's header does the same — and confirming a purchase is in
            // the actions sheet. A marker is an annotation; it confirms no
            // purchase.
            data: (state) => markersEnabled
                ? ConversationPrimaryMarkerButton(
                    conversation: state.conversation,
                    maxWidth: _primaryMarkerRoom(
                      context,
                      narrow: narrowHeader,
                      actionExtent: actionExtent,
                      hasUnread: state.conversation.hasUnread,
                    ),
                  )
                : ConversationSoldButton(conversation: state.conversation),
            orElse: () => const ConversationActionSkeleton(),
          ),
          // Pin / unpin — moved here from the conversation sheet.
          async.maybeWhen(
            data: (state) => ConversationPinButton(
              conversation: state.conversation,
              extent: actionExtent,
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          async.maybeWhen(
            data: (state) => _FollowUpButton(
              conversation: state.conversation,
              canChange: canChangeCategory,
              extent: actionExtent,
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          async.maybeWhen(
            data: (state) => _AssigneeAvatar(
              conversation: state.conversation,
              canAssignAny: canAssignAny,
              extent: actionExtent,
            ),
            orElse: () => const ConversationAssigneeSkeleton(),
          ),
          // The same details and actions the customer row opens, where a
          // menu is expected.
          async.maybeWhen(
            data: (_) => IconButton(
              key: const Key('conversation_header_more_button'),
              tooltip: context.l10n.moreActionsTooltip,
              onPressed: openDetails,
              padding: EdgeInsets.zero,
              constraints: BoxConstraints.tightFor(
                width: actionExtent,
                height: actionExtent,
              ),
              icon: const Icon(Icons.more_vert_rounded),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
          const SizedBox(width: Space.xxs),
        ],
      ),
      body: async.when(
        loading: () => const Column(
          children: [
            _HeaderDetailsSkeleton(),
            Expanded(child: ConversationThreadSkeleton()),
          ],
        ),
        error: (error, _) => ErrorStateView(
          error: error,
          onRetry: () => ref.invalidate(
            conversationControllerProvider(widget.conversationId),
          ),
        ),
        data: (state) => LayoutBuilder(
          builder: (context, body) => Column(
            children: [
              // The rest of the header. Its height is whatever its rows need;
              // the thread below takes what is left. Folded to one line while
              // the screen is short (the keyboard is up), so the reply box
              // always fits.
              ConversationHeaderDetails(
                conversation: state.conversation,
                onOpenDetails: openDetails,
                teamFirst:
                    ref
                        .watch(currentEmployeeProvider)
                        ?.teamFirstAssignmentEnabled ??
                    false,
                markersEnabled: markersEnabled,
                compact:
                    body.maxHeight <
                    ConversationHeaderDetails.compactBelowBodyHeight,
                markHandledAction: _canMarkHandled(state)
                    ? _MarkHandledButton(
                        conversationId: widget.conversationId,
                        compact:
                            body.maxHeight <
                            ConversationHeaderDetails.compactBelowBodyHeight,
                      )
                    : null,
              ),
              // Above the thread, never in the composer's place: a pending
              // review leaves replying exactly as it was.
              if (state.conversation.review case final review?)
                ConversationReviewBanner(
                  conversationId: widget.conversationId,
                  review: review,
                ),
              // Pinned above the thread rather than scrolled with it, so the
              // AI's state stays in view while reading back.
              if (state.conversation.aiState case final ai?)
                ConversationAiBanner(
                  conversationId: widget.conversationId,
                  state: ai,
                ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child:
                          (state.messages.isEmpty &&
                              (ref
                                          .watch(
                                            notesControllerProvider(
                                              widget.conversationId,
                                            ),
                                          )
                                          .value ??
                                      const [])
                                  .isEmpty)
                          ? EmptyState(
                              title: context.l10n.noMessagesYetTitle,
                              message: context.l10n.noMessagesYetMessage,
                              icon: Icons.chat_bubble_outline,
                            )
                          : Opacity(
                              // Kept in the tree and laid out either way, so
                              // maxScrollExtent is measurable — only visibility
                              // is gated. This is what keeps the initial jump
                              // to the latest message invisible: the user's
                              // first painted frame is the positioned one, not
                              // an unpositioned frame followed by a jump.
                              opacity: _initialScrollDone ? 1 : 0,
                              child: NotificationListener<ScrollNotification>(
                                onNotification: (notification) {
                                  if ((notification
                                              is ScrollStartNotification &&
                                          notification.dragDetails != null) ||
                                      (notification is UserScrollNotification &&
                                          notification.direction !=
                                              ScrollDirection.idle)) {
                                    _onUserScroll();
                                  }
                                  return false;
                                },
                                // An image tapped in this thread opens the
                                // gallery over the whole conversation.
                                child: ConversationGalleryScope(
                                  conversationId: widget.conversationId,
                                  child: _MessageList(
                                    state: state,
                                    controller: _scrollController,
                                    conversationId: widget.conversationId,
                                    onInitialLayout: _initialScrollDone
                                        ? null
                                        : _jumpToBottomInitial,
                                    onReply: canReply ? _startReplyingTo : null,
                                    onQuoteTap: _scrollToQuotedMessage,
                                    keyForMessage: _bubbleKeyFor,
                                    sourceCardKey: _sourceCardKey,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    if (state.conversation.attribution != null &&
                        state.messages.isNotEmpty &&
                        _initialScrollDone &&
                        !_sourceCardVisible)
                      Positioned(
                        top: Space.sm,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: ConversationSourceJumpButton(
                            key: const ValueKey('conversationSourceJump'),
                            onPressed: _jumpToSource,
                          ),
                        ),
                      ),
                    PositionedDirectional(
                      end: Space.md,
                      bottom: Space.sm,
                      child: _ScrollToBottomButton(
                        visible: _showScrollToBottom,
                        onPressed: () => _scrollToBottom(animated: true),
                      ),
                    ),
                  ],
                ),
              ),
              if (canReply)
                _Composer(
                  conversationId: widget.conversationId,
                  controller: _composerController,
                  sending: _sending,
                  onSend: _send,
                  isWhatsApp:
                      async.value?.conversation.provider.toUpperCase() ==
                      'WHATSAPP',
                  replyingTo: _replyingTo,
                  onCancelReply: _cancelReply,
                  onShareContact: _shareContact,
                )
              else
                const _ReadOnlyNotice(),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Mark as read", in the header while the thread still shows an unread
/// badge — as web offers it whenever `unread_count > 0`.
///
/// A badge still standing on an open thread is the server saying it is not
/// this viewer's to clear by looking, and ADMIN and SUPERVISOR never clear
/// one by looking at all ([Employee.marksReadExplicitly]). This is how they
/// clear it on purpose. The button disappears once the server confirms;
/// on failure it stays, with the badge, and says so.
/// How wide the primary marker may be in the header's first row: the screen
/// less the back button and the other actions (mark read when it shows, pin,
/// follow-up, assignee and more), so all of them always fit beside it.
double _primaryMarkerRoom(
  BuildContext context, {
  required bool narrow,
  required double actionExtent,
  required bool hasUnread,
}) {
  final leading = narrow ? 44.0 : kToolbarHeight;
  final others = (hasUnread ? 5 : 4) * actionExtent;
  // The row's trailing gap, the marker's own padding and a little air.
  const spacing = Space.xxs + 4 + Space.sm;
  final room = MediaQuery.sizeOf(context).width - leading - others - spacing;
  return room.clamp(0.0, 168.0);
}

/// Whether the header offers "Mark as handled": the server says a customer
/// is waiting for an answer (`needs_reply`) and the newest customer message
/// is loaded, which is what the action acknowledges — the web's own rule.
bool _canMarkHandled(ConversationState state) =>
    state.conversation.needsReply &&
    ConversationController.latestCustomerMessageId(state.messages) != null;

/// "Mark as handled" — the web's "تم الرد" — in the header's customer row
/// while the conversation needs a reply: the customer's last message needs
/// no answer ("تمام"), so the conversation leaves Needs reply without a
/// message being sent. Not in the action row above: beside Mark as read it
/// would not fit a narrow phone. A labelled button there; an icon with the
/// same tooltip while the header is folded to one line ([compact]), or when
/// the label would not fit the room the row gives it (a narrow phone with
/// large text).
///
/// One tap, no confirmation (the web asks none). While the request runs the
/// button shows a spinner and takes no further taps. Once the server
/// confirms, the conversation no longer needs a reply and the button goes;
/// a short message says so. If the customer has written since, nothing is
/// recorded and the thread is re-read. On any other failure everything stays
/// as it was, and the message offers to try again.
class _MarkHandledButton extends ConsumerStatefulWidget {
  const _MarkHandledButton({
    required this.conversationId,
    this.compact = false,
  });

  final int conversationId;
  final bool compact;

  @override
  ConsumerState<_MarkHandledButton> createState() => _MarkHandledButtonState();
}

class _MarkHandledButtonState extends ConsumerState<_MarkHandledButton> {
  bool _busy = false;

  Future<void> _markHandled() async {
    if (_busy) return;
    setState(() => _busy = true);
    // Taken now: on success this button leaves the header with the state it
    // depends on.
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final errorColor = Theme.of(context).colorScheme.error;
    try {
      final result = await ref
          .read(conversationControllerProvider(widget.conversationId).notifier)
          .markHandled();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            result == MarkHandledResult.handled
                ? l10n.markedAsHandled
                : l10n.markAsHandledStale,
          ),
        ),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            error is ApiException && error.message.isNotEmpty
                ? error.message
                : l10n.markAsHandledFailed,
          ),
          backgroundColor: errorColor,
          action: SnackBarAction(
            label: l10n.retryButton,
            onPressed: () {
              if (mounted) _markHandled();
            },
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.markAsHandledAction;
    final icon = _busy
        ? const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Icon(Icons.task_alt_rounded, size: 18);
    final onPressed = _busy ? null : _markHandled;
    Widget iconOnly() => IconButton(
      key: const ValueKey('markAsHandledButton'),
      tooltip: label,
      color: Theme.of(context).colorScheme.primary,
      icon: icon,
      onPressed: onPressed,
    );
    if (widget.compact) return iconOnly();
    return LayoutBuilder(
      builder: (context, box) => _labelledWidth(context, label) > box.maxWidth
          ? iconOnly()
          : _labelled(label, icon, onPressed),
    );
  }

  static const _labelPadding = EdgeInsetsDirectional.fromSTEB(
    Space.sm,
    0,
    Space.md,
    0,
  );

  /// What the labelled button needs: padding, icon, gap and the label at
  /// the user's text size.
  static double _labelledWidth(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: Theme.of(context).textTheme.labelLarge,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return _labelPadding.horizontal + 18 + 8 + width + 1;
  }

  Widget _labelled(String label, Widget icon, VoidCallback? onPressed) {
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: FilledButton.tonalIcon(
        key: const ValueKey('markAsHandledButton'),
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: _labelPadding,
          visualDensity: VisualDensity.compact,
        ),
        icon: icon,
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        onPressed: onPressed,
      ),
    );
  }
}

class _MarkReadButton extends ConsumerStatefulWidget {
  const _MarkReadButton({
    required this.conversationId,
    this.extent = Sizes.touchTarget,
  });

  final int conversationId;
  final double extent;

  @override
  ConsumerState<_MarkReadButton> createState() => _MarkReadButtonState();
}

class _MarkReadButtonState extends ConsumerState<_MarkReadButton> {
  bool _busy = false;

  Future<void> _markRead() async {
    setState(() => _busy = true);
    try {
      await ref
          .read(conversationControllerProvider(widget.conversationId).notifier)
          .markReadExplicitly();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.markAsReadFailed),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IconButton(
      key: const ValueKey('markAsReadButton'),
      tooltip: context.l10n.markAsReadAction,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints.tightFor(
        width: widget.extent,
        height: widget.extent,
      ),
      icon: _busy
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              Icons.mark_chat_read_outlined,
              color: theme.colorScheme.primary,
              size: Sizes.iconMd + 2,
            ),
      onPressed: _busy ? null : _markRead,
    );
  }
}

/// Standalone Follow-up Flag button in the conversation header.
class _FollowUpButton extends ConsumerWidget {
  const _FollowUpButton({
    required this.conversation,
    required this.canChange,
    this.extent = Sizes.touchTarget,
  });

  final Conversation conversation;
  final bool canChange;
  final double extent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isFollowUp = conversation.isFollowUp;

    final dateStr = conversation.followUpDate != null
        ? ' (${DateFormat('yyyy-MM-dd').format(conversation.followUpDate!)})'
        : '';
    final tooltip = isFollowUp
        ? '${context.l10n.followUpTooltip}$dateStr'
        : context.l10n.followUpTooltip;

    final flagColor = isFollowUp
        ? const Color(0xFFEAB308)
        : theme.colorScheme.onSurfaceVariant;

    return IconButton(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints.tightFor(width: extent, height: extent),
      icon: Icon(
        isFollowUp ? Icons.flag_rounded : Icons.flag_outlined,
        color: flagColor,
        size: Sizes.iconMd + 2,
      ),
      onPressed: canChange
          ? () => _showFollowUpDialog(context, ref, conversation)
          : null,
    );
  }
}

/// Compact Assignee Avatar in the conversation header.
///
/// For an employee holding `conversation.assign_any` this is also the entry
/// point to the assignment picker — the mobile stand-in for the web header's
/// "Assign" dropdown. Without that capability it stays exactly what it was:
/// a passive, tooltipped avatar of whoever currently holds the thread.
class _AssigneeAvatar extends StatelessWidget {
  const _AssigneeAvatar({
    required this.conversation,
    required this.canAssignAny,
    this.extent = Sizes.touchTarget,
  });

  final Conversation conversation;
  final bool canAssignAny;

  /// The touch target around the 26 px avatar.
  final double extent;

  @override
  Widget build(BuildContext context) {
    final assignedTo = conversation.assignedTo;

    // Nothing to show and nothing to open.
    if (assignedTo == null && !canAssignAny) return const SizedBox.shrink();

    final avatar = assignedTo != null
        ? InitialsAvatar(
            initials: assignedTo.initials,
            imageUrl: assignedTo.avatarUrl,
            size: 26,
          )
        : const Icon(Icons.person_add_alt, size: 22);

    final label = assignedTo?.fullName ?? context.l10n.assignAction;

    if (!canAssignAny) {
      return Tooltip(
        message: label,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: avatar,
        ),
      );
    }

    return Tooltip(
      message: label,
      child: InkWell(
        key: const Key('conversation_header_assign_button'),
        customBorder: const CircleBorder(),
        onTap: () => showAssignConversationSheet(
          context,
          conversationId: conversation.id,
          conversation: conversation,
        ),
        child: Padding(
          // 26 px avatar + 9 px each side = a 44 px target (7 px: 40 px).
          padding: EdgeInsets.all((extent - 26) / 2),
          child: avatar,
        ),
      ),
    );
  }
}

Future<void> _showFollowUpDialog(
  BuildContext context,
  WidgetRef ref,
  Conversation conversation,
) async {
  DateTime? selectedDate = conversation.followUpDate;
  bool isFollowUp = conversation.isFollowUp ? true : true;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) {
        final theme = Theme.of(context);
        final dateFormatted = selectedDate != null
            ? DateFormat('yyyy-MM-dd').format(selectedDate!)
            : context.l10n.noFollowUpDate;

        return AlertDialog(
          title: Text(
            conversation.isFollowUp
                ? context.l10n.editFollowUpTitle
                : context.l10n.markFollowUpTitle,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  context.l10n.followUpSwitchLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                value: isFollowUp,
                onChanged: (val) => setDialogState(() => isFollowUp = val),
              ),
              if (isFollowUp) ...[
                const SizedBox(height: Space.sm),
                Text(
                  context.l10n.followUpDateLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Space.xs),
                InkWell(
                  borderRadius: BorderRadius.circular(Radii.sm),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2040),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.md,
                      vertical: Space.sm,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: theme.colorScheme.outline.withValues(alpha: 0.4),
                      ),
                      borderRadius: BorderRadius.circular(Radii.sm),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: Space.sm),
                        Expanded(
                          child: Text(
                            dateFormatted,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        if (selectedDate != null)
                          IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            tooltip: context.l10n.clearDate,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () =>
                                setDialogState(() => selectedDate = null),
                          )
                        else
                          Icon(
                            Icons.arrow_drop_down,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            if (conversation.isFollowUp)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                onPressed: () async {
                  Navigator.of(dialogContext).pop();
                  try {
                    await ref
                        .read(
                          conversationControllerProvider(
                            conversation.id,
                          ).notifier,
                        )
                        .updateFollowUp(isFollowUp: false);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(context.l10n.followUpClearedMessage),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.toString()),
                          backgroundColor: theme.colorScheme.error,
                        ),
                      );
                    }
                  }
                },
                child: Text(context.l10n.removeFollowUp),
              ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(context.l10n.discardAction),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 36)),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                final dateStr = selectedDate != null
                    ? DateFormat('yyyy-MM-dd').format(selectedDate!)
                    : null;
                final clearDate =
                    conversation.followUpDate != null && selectedDate == null;
                try {
                  await ref
                      .read(
                        conversationControllerProvider(
                          conversation.id,
                        ).notifier,
                      )
                      .updateFollowUp(
                        isFollowUp: isFollowUp,
                        followUpDate: isFollowUp ? dateStr : null,
                        clearFollowUpDate: isFollowUp ? clearDate : false,
                      );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isFollowUp
                              ? context.l10n.followUpUpdatedMessage
                              : context.l10n.followUpClearedMessage,
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(e.toString()),
                        backgroundColor: theme.colorScheme.error,
                      ),
                    );
                  }
                }
              },
              child: Text(context.l10n.saveFollowUp),
            ),
          ],
        );
      },
    ),
  );
}

/// Floating WhatsApp-style scroll-to-latest button.
class _ScrollToBottomButton extends StatelessWidget {
  const _ScrollToBottomButton({required this.visible, required this.onPressed});

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedSlide(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      offset: visible ? Offset.zero : const Offset(0, 1.5),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        opacity: visible ? 1.0 : 0.0,
        child: IgnorePointer(
          ignoring: !visible,
          child: Material(
            elevation: 4,
            shadowColor: Colors.black.withValues(alpha: isDark ? 0.4 : 0.15),
            shape: const CircleBorder(),
            color: isDark
                ? theme.colorScheme.surfaceContainerHighest
                : Colors.white,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? theme.colorScheme.outline
                        : AppColors.of(context).border,
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 24,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The details row's placeholder while the conversation loads, on the same
/// surface and with the same bottom line.
class _HeaderDetailsSkeleton extends StatelessWidget {
  const _HeaderDetailsSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.appBarTheme.backgroundColor ?? theme.colorScheme.surface,
      shape: Border(bottom: BorderSide(color: AppColors.of(context).border)),
      child: const Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          Space.md,
          Space.xs,
          Space.md,
          Space.sm,
        ),
        child: AppShimmer(child: ConversationHeaderSkeleton()),
      ),
    );
  }
}

class _TimelineEntry {
  const _TimelineEntry({this.message, this.note, required this.time});

  final Message? message;
  final InternalNote? note;
  final DateTime time;
}

class _MessageList extends ConsumerWidget {
  const _MessageList({
    required this.state,
    required this.controller,
    required this.conversationId,
    this.onInitialLayout,
    this.onReply,
    this.onQuoteTap,
    this.keyForMessage,
    this.sourceCardKey,
  });

  final ConversationState state;
  final ScrollController controller;
  final int conversationId;
  final VoidCallback? onInitialLayout;

  /// Null hides the affordance entirely — the caller only supplies this when
  /// the signed-in employee holds `conversation.reply` (there is nothing to
  /// quote a message *into* without it).
  final ValueChanged<Message>? onReply;

  /// Invoked when the user taps a reply preview inside any message bubble.
  final ValueChanged<int>? onQuoteTap;

  /// Provides stable GlobalKeys for message bubbles so they can be scrolled to.
  final GlobalKey Function(int messageId)? keyForMessage;

  /// Key for the conversation-source card, so the screen can find it.
  final GlobalKey? sourceCardKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canDelete = ref.watch(canProvider(Perm.conversationDeleteMessage));
    // Forwarding is sending: it needs what replying needs.
    final canForward = ref.watch(canProvider(Perm.conversationReply));
    final notes =
        ref.watch(notesControllerProvider(conversationId)).value ?? const [];

    final groupedMessages = groupMediaBatchMessages(state.messages);
    final entries = <_TimelineEntry>[
      for (final m in groupedMessages)
        _TimelineEntry(message: m, time: m.sentAt),
      for (final n in notes) _TimelineEntry(note: n, time: n.createdAt),
    ]..sort((a, b) => a.time.compareTo(b.time));

    // Where the customer came from — shown once the history is loaded back to
    // its start (no older page left), which is where it belongs. With older
    // pages still unloaded the card waits: its place is above messages the
    // list does not have yet.
    final attribution = state.hasMore ? null : state.conversation.attribution;

    if (onInitialLayout != null && entries.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onInitialLayout!();
      });
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        // Older history loads when the agent reaches the top.
        if (notification.metrics.pixels <= 80 && state.hasMore) {
          ref
              .read(conversationControllerProvider(conversationId).notifier)
              .loadOlder();
        }
        return false;
      },
      child: ListView.builder(
        controller: controller,
        padding: const EdgeInsets.symmetric(vertical: Space.md),
        addAutomaticKeepAlives: false,
        itemCount:
            entries.length +
            (state.isLoadingMore ? 1 : 0) +
            (attribution != null ? 1 : 0),
        itemBuilder: (context, index) {
          if (state.isLoadingMore && index == 0) {
            return const Padding(
              padding: EdgeInsets.all(Space.md),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }

          // Conversation-level, not a message: one card above the oldest
          // message, keyed so a rebuild reuses it rather than adding another.
          if (attribution != null && index == 0) {
            return KeyedSubtree(
              key: sourceCardKey ?? const ValueKey('conversation_source'),
              child: ConversationSourceCard(attribution: attribution),
            );
          }

          final offset =
              index -
              (state.isLoadingMore ? 1 : 0) -
              (attribution != null ? 1 : 0);
          final entry = entries[offset];
          final previous = offset > 0 ? entries[offset - 1] : null;
          final showDay =
              previous == null || !_sameDay(previous.time, entry.time);
          final previousMessage = previous?.message;
          final isContinuation =
              !showDay &&
              entry.message != null &&
              previousMessage != null &&
              !previousMessage.isSystem &&
              previousMessage.isOutbound == entry.message!.isOutbound &&
              entry.time.difference(previous.time).abs() < _runGap;

          // Stable identity so prepending older history (pagination) or
          // inserting a realtime message reuses existing elements instead of
          // rebuilding the whole visible range — keeps scroll-position
          // compensation and reconciliation cheap during a drag.
          final entryKey = entry.note != null
              ? ValueKey('note_${entry.note!.id}')
              : ValueKey('msg_${entry.message!.localId ?? entry.message!.id}');

          return Column(
            key: entryKey,
            children: [
              if (showDay) _DayDivider(date: entry.time),
              if (entry.note != null)
                _InternalNoteTimelineCard(note: entry.note!)
              else if (entry.message != null)
                MessageBubble(
                  key: entry.message!.id > 0
                      ? keyForMessage?.call(entry.message!.id)
                      : null,
                  message: entry.message!,
                  isContinuation: isContinuation,
                  provider: state.conversation.provider,
                  onRetry: _retryHandlerFor(
                    ref,
                    conversationId,
                    entry.message!,
                  ),
                  onDiscard:
                      entry.message!.hasFailed && entry.message!.localId != null
                      ? () => ref
                            .read(
                              conversationControllerProvider(
                                conversationId,
                              ).notifier,
                            )
                            .discardFailed(entry.message!.localId!)
                      : null,
                  onDelete:
                      canDelete &&
                          !entry.message!.isSystem &&
                          !entry.message!.isPending &&
                          !entry.message!.hasFailed &&
                          entry.message!.id >= 0
                      ? () => _confirmDeleteMessage(
                          context,
                          ref,
                          conversationId,
                          entry.message!,
                        )
                      : null,
                  onReply:
                      onReply != null &&
                          !entry.message!.isSystem &&
                          !entry.message!.isPending &&
                          !entry.message!.hasFailed &&
                          entry.message!.id >= 0
                      ? () => onReply!(entry.message!)
                      : null,
                  // Offered for any stored message; one that cannot be
                  // forwarded says why when it is chosen.
                  onForward:
                      canForward &&
                          !entry.message!.isSystem &&
                          !entry.message!.isPending &&
                          !entry.message!.hasFailed &&
                          entry.message!.id >= 0
                      ? () => startForwardMessage(
                          context,
                          conversationId: conversationId,
                          message: entry.message!,
                        )
                      : null,
                  onQuoteTap: onQuoteTap,
                ),
            ],
          );
        },
      ),
    );
  }

  /// Messages from the same side closer together than this read as one run.
  static const _runGap = Duration(minutes: 5);

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _InternalNoteTimelineCard extends StatelessWidget {
  const _InternalNoteTimelineCard({required this.note});

  final InternalNote note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final copyText = copyableMessageText(note.body);

    return GestureDetector(
      onLongPressStart: copyText != null
          ? (details) => showMessageActionsMenu(
              context,
              position: details.globalPosition,
              copyText: copyText,
            )
          : null,
      child: _noteCard(context, theme, isDark),
    );
  }

  Widget _noteCard(BuildContext context, ThemeData theme, bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF241B08) : const Color(0xFFFEFCE8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF78350F) : const Color(0xFFFDE68A),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: const Color(0xFFEAB308)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(Space.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 15,
                          color: isDark
                              ? const Color(0xFFFBBF24)
                              : const Color(0xFF854D0E),
                        ),
                        const SizedBox(width: Space.xs),
                        Text(
                          context.l10n.internalNoteTab,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                            color: isDark
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFF713F12),
                          ),
                        ),
                        if (note.authorName.isNotEmpty) ...[
                          Flexible(
                            child: Text(
                              ' · ${note.authorName} · ${formatTime(context, note.createdAt)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 11,
                                color: isDark
                                    ? const Color(0xFFFDE68A)
                                    : const Color(0xFF854D0E),
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF78350F).withValues(alpha: 0.4)
                                : const Color(0xFFFEF08A),
                            borderRadius: BorderRadius.circular(Radii.pill),
                          ),
                          child: Text(
                            context.l10n.notVisibleToCustomer,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? const Color(0xFFFDE68A)
                                  : const Color(0xFF854D0E),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      note.body.isNotEmpty ? note.body : '—',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark
                            ? const Color(0xFFFEF9C3)
                            : const Color(0xFF451A03),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Picks which retry a failed bubble's button should perform.
///
/// A message that never reached the server ([Message.hasFailed], identified
/// by [Message.localId]) resends through the local send path — the same one
/// [Message.pending] used originally, since nothing server-side has any
/// record of it yet. A message the server accepted and later marked `FAILED`
/// ([Message.isDeliveryFailure] with a real server [Message.id]) instead
/// calls the dedicated retry endpoint, which claims that stored row
/// atomically rather than sending a fresh `reply()`.
VoidCallback? _retryHandlerFor(
  WidgetRef ref,
  int conversationId,
  Message message,
) {
  ConversationController controller() =>
      ref.read(conversationControllerProvider(conversationId).notifier);

  if (message.hasFailed && message.localId != null) {
    return () => controller().retry(message.localId!);
  }
  if (message.isDeliveryFailure && !message.hasFailed && message.id >= 0) {
    return () async {
      final ids = message.memberMessageIds.isNotEmpty
          ? message.memberMessageIds
          : [message.id];
      for (final id in ids) {
        await controller().retryStoredMessage(id);
      }
    };
  }
  return null;
}

/// Confirms, then soft-deletes a message. ADMIN/SUPERVISOR only.
Future<void> _confirmDeleteMessage(
  BuildContext context,
  WidgetRef ref,
  int conversationId,
  Message message,
) async {
  final reasonController = TextEditingController();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(dialogContext.l10n.deleteMessageConfirmTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(dialogContext.l10n.deleteMessageConfirmBody),
          const SizedBox(height: Space.md),
          TextField(
            controller: reasonController,
            decoration: InputDecoration(
              labelText: dialogContext.l10n.deleteMessageReasonLabel,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(dialogContext.l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 36),
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(dialogContext.l10n.deleteMessageAction),
        ),
      ],
    ),
  );
  final reason = reasonController.text.trim();
  if (confirmed != true) return;

  try {
    final idsToDelete = message.memberMessageIds.isNotEmpty
        ? message.memberMessageIds
        : [message.id];
    for (final id in idsToDelete) {
      await ref
          .read(conversationRepositoryProvider)
          .deleteMessage(conversationId, id, reason: reason);
      if (!context.mounted) return;
      ref
          .read(conversationControllerProvider(conversationId).notifier)
          .removeMessage(id);
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.deleteMessageDeletedSnackbar)),
    );
  } on ApiException catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}

class _DayDivider extends StatelessWidget {
  const _DayDivider({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // A small centred label on the page, not a full-width rule: it marks the
    // day without looking like part of the bubble above or below it.
    return Padding(
      padding: const EdgeInsets.only(top: Space.lg, bottom: Space.sm),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.xs,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(Radii.pill),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Semantics(
            header: true,
            child: Text(
              formatDayHeading(context, date),
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 11.5,
                height: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _ComposerMode { reply, internalNote, template }

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.icon,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.pill),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: const BoxConstraints(minHeight: 34),
            padding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: active
                  ? activeColor.withValues(alpha: isDark ? 0.25 : 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(Radii.pill),
              border: Border.all(
                color: active
                    ? activeColor.withValues(alpha: isDark ? 0.5 : 0.3)
                    : Colors.transparent,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: Sizes.iconSm,
                  color: active
                      ? activeColor
                      : theme.textTheme.bodySmall?.color,
                ),
                const SizedBox(width: Space.xs + 2),
                Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active
                        ? activeColor
                        : theme.textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The quote preview shown above the composer while replying to a message —
/// mirrors [_QuoteBlock]'s content summary (in `message_bubble.dart`) so the
/// agent sees the same thing here that the sent bubble will show.
class _ReplyPreviewBar extends StatelessWidget {
  const _ReplyPreviewBar({required this.message, this.onCancel});

  final Message message;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = message.text.isNotEmpty
        ? message.text
        : switch (message.messageType) {
            'IMAGE' => context.l10n.photoMessageLabel,
            'AUDIO' => context.l10n.voiceMessageLabel,
            _ => context.l10n.attachmentMessageLabel,
          };

    return Container(
      margin: const EdgeInsets.only(bottom: Space.xs),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.xs,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(color: theme.colorScheme.primary, width: 3),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.replyingToLabel(
                    message.senderName.isNotEmpty
                        ? message.senderName
                        : context.l10n.customerTitle,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  summary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (onCancel != null)
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              tooltip: context.l10n.cancelReplyTooltip,
              onPressed: onCancel,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
        ],
      ),
    );
  }
}

/// Sends the composer's current text, plus optional attachments already
/// staged (uploaded) via [ConversationRepository.stageAttachment].
typedef ComposerSendCallback =
    void Function({
      List<String>? attachmentIds,
      List<MessageAttachment>? attachmentPreviews,
      String? attachmentId,
      MessageAttachment? attachmentPreview,
    });

class _Composer extends ConsumerStatefulWidget {
  const _Composer({
    required this.conversationId,
    required this.controller,
    required this.sending,
    required this.onSend,
    this.isWhatsApp = false,
    this.replyingTo,
    this.onCancelReply,
    this.onShareContact,
  });

  final int conversationId;
  final TextEditingController controller;
  final bool sending;
  final ComposerSendCallback onSend;
  final bool isWhatsApp;

  /// The message currently quoted, shown as a preview bar above the
  /// composer. Null hides the bar entirely.
  final Message? replyingTo;
  final VoidCallback? onCancelReply;
  final VoidCallback? onShareContact;

  @override
  ConsumerState<_Composer> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<_Composer> {
  _ComposerMode _mode = _ComposerMode.reply;
  WhatsAppTemplate? _selectedTemplate;
  bool _savingNote = false;
  bool _sendingTemplate = false;
  bool _userToggledMode = false;

  /// Files picked for this message — uploading, uploaded or failed — each
  /// shown as its own card until sent or removed. Voice notes skip this
  /// entirely — recording finishes and sends in one motion, matching
  /// WhatsApp's own behavior, rather than sitting as a staged preview the
  /// agent could otherwise edit alongside typed text.
  late final ComposerUploadQueue _uploads;
  bool _isRecording = false;
  final _voiceRecorderKey = GlobalKey<ComposerVoiceRecorderState>();

  /// The reply box, focused once an AI draft is placed in it.
  final _replyFocus = FocusNode(debugLabel: 'composer_reply');

  /// The tab the composer last showed — where an AI draft that arrives may
  /// go (only the reply box takes one).
  _ComposerMode _shownMode = _ComposerMode.reply;

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void initState() {
    super.initState();
    // Created up front, never lazily: dispose() must not be the first
    // touch, when `ref` can no longer be read.
    _uploads = ComposerUploadQueue(
      repository: ref.read(conversationRepositoryProvider),
      conversationId: widget.conversationId,
      onFailed: _explainUploadFailure,
    )..addListener(_onUploadsChanged);
    widget.controller.addListener(_onComposerTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onComposerTextChanged);
    _replyFocus.dispose();
    _uploads
      ..removeListener(_onUploadsChanged)
      ..dispose();
    super.dispose();
  }

  /// An emptied reply box holds nothing of an AI draft any more, so the
  /// next message is not sent as that suggestion — as on the web.
  void _onComposerTextChanged() {
    if (!mounted || widget.controller.text.trim().isNotEmpty) return;
    ref
        .read(aiSuggestionControllerProvider(widget.conversationId).notifier)
        .composerCleared();
  }

  /// Asks for an AI draft for this conversation and puts it in the reply
  /// box. Never sends: the employee reviews, edits and presses Send.
  Future<void> _requestAiSuggestion({required bool regenerate}) async {
    final conversationId = widget.conversationId;
    final notifier = ref.read(
      aiSuggestionControllerProvider(conversationId).notifier,
    );
    final suggestion = await notifier.request(regenerate: regenerate);
    // Dropped when this composer has gone or now shows another
    // conversation: a draft only ever lands where it was asked for.
    if (suggestion == null ||
        !mounted ||
        conversationId != widget.conversationId) {
      return;
    }
    await _placeAiSuggestion(notifier, suggestion);
  }

  /// "Use reply" on a draft that arrived while another tab was open.
  Future<void> _useReadyAiSuggestion() async {
    final provider = aiSuggestionControllerProvider(widget.conversationId);
    final suggestion = ref.read(provider).suggestion;
    if (suggestion == null || !suggestion.hasDraft) return;
    await _placeAiSuggestion(ref.read(provider.notifier), suggestion);
  }

  Future<void> _placeAiSuggestion(
    AiSuggestionController notifier,
    AiSuggestion suggestion,
  ) async {
    final conversationId = widget.conversationId;
    // The reply box is shared with the note tab; a draft never goes into
    // an internal note. It waits to be used instead.
    if (_shownMode != _ComposerMode.reply || _isRecording) {
      notifier.park(suggestion);
      return;
    }
    final current = widget.controller.text;
    final placedText = ref
        .read(aiSuggestionControllerProvider(conversationId))
        .placedText;
    // Nothing of the employee's own would be lost: the box is empty, or
    // still holds exactly the previous draft, unedited.
    final untouched =
        current.trim().isEmpty || (placedText != null && current == placedText);
    var placement = AiDraftPlacement.replace;
    if (!untouched) {
      placement = await askAiDraftPlacement(context, suggestion.draft);
      if (!mounted || conversationId != widget.conversationId) return;
    }
    if (placement == AiDraftPlacement.keep) {
      notifier.declined(suggestion);
      return;
    }
    final value = placeAiDraft(
      widget.controller.text,
      suggestion.draft,
      placement,
    );
    widget.controller.value = value;
    notifier.placed(suggestion, value.text);
    _replyFocus.requestFocus();
  }

  /// A card was added, removed or changed state — the only upload events
  /// the composer itself cares about (the card count, and whether Send has
  /// to wait). Byte progress repaints the card alone.
  void _onUploadsChanged() {
    if (mounted) setState(() {});
  }

  /// The card says a file failed; this says why.
  void _explainUploadFailure(ComposerUpload upload) {
    final error = upload.error;
    _showMessage(
      error == null || error.message.isEmpty
          ? context.l10n.attachmentUploadFailedError
          : error.statusCode == 413
          ? context.l10n.attachmentTooLargeError
          : error.message,
    );
  }

  /// Put a saved reply into the reply box, at the caret.
  ///
  /// Never sends: the agent edits the text and sends it with the ordinary Send
  /// button, through `ConversationRepository.reply()`. Variables are filled
  /// from what this screen already holds, and an unknown customer name is
  /// dropped rather than shown to the customer.
  Future<void> _insertSavedReply() async {
    final reply = await showSavedReplyPicker(context);
    if (reply == null || !mounted) return;

    final conversation = ref
        .read(conversationControllerProvider(widget.conversationId))
        .value
        ?.conversation;
    final text = renderSavedReply(
      reply.body,
      customerName: conversation?.customer.displayName,
      agentName: ref.read(currentEmployeeProvider)?.fullName,
    );

    final value = widget.controller.value;
    final result = insertAtSelection(
      value.text,
      value.selection.start,
      value.selection.end,
      text,
    );
    widget.controller.value = TextEditingValue(
      text: result.text,
      selection: TextSelection.collapsed(offset: result.caret),
    );

    // Its file joins the composer as an attachment card: the server copies
    // it into a draft (nothing is uploaded from the phone), it can be
    // removed before sending, and Send carries it with the text like any
    // attached file. Never pasted in as a link.
    final asset = reply.asset;
    if (asset == null) return;
    if (!(conversation?.outboundMedia ?? true)) {
      // This channel takes no files from an agent: the text is in, the
      // file is not — and the agent is told so.
      _showMessage(context.l10n.savedReplyMediaNotSupportedOnChannel);
      return;
    }
    if (_uploads.count >= maxComposerAttachments) {
      _showMessage(context.l10n.attachmentLimitReached);
      return;
    }
    final repository = ref.read(conversationRepositoryProvider);
    _uploads.addRemote(
      preview: asset.toAttachment(),
      stage: () =>
          repository.attachmentFromSavedReply(widget.conversationId, reply.id),
    );
  }

  /// The newest stored (server-confirmed) message, for telling a draft
  /// written against an older one.
  static int? _newestMessageId(List<Message>? messages) {
    int? newest;
    for (final m in messages ?? const <Message>[]) {
      if (m.id > 0 && (newest == null || m.id > newest)) newest = m.id;
    }
    return newest;
  }

  void _onVoiceStaged(StagedAttachment staged) {
    // A voice note sends immediately on finishing recording rather than
    // sitting in the composer for a separate Send tap — matching the "Stop
    // and send" affordance the recording bar itself already promises. Any
    // text already typed goes along as the same message's caption — the
    // `Reply` endpoint accepts `text` alongside `attachment_ids` in one
    // call, the same combination an image send already uses.
    widget.onSend(
      attachmentIds: [staged.draftId],
      attachmentPreviews: [staged.attachment],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final canNote = ref.watch(canProvider(Perm.conversationNote));
    final threadState = ref
        .watch(conversationControllerProvider(widget.conversationId))
        .value;
    final convo = threadState?.conversation;
    // Watched here, where the composer lives, so a request in flight
    // survives switching tabs — and ends with this conversation's composer.
    final aiSuggestion = ref.watch(
      aiSuggestionControllerProvider(widget.conversationId),
    );
    // Offered exactly where the server would answer: the channel is in
    // `SUGGEST` mode (the web composer's own test). Anything else is a 404.
    final offersAiSuggestion =
        convo?.aiAssistMode.toUpperCase() == 'SUGGEST' &&
        aiSuggestion.phase != AiSuggestionPhase.hidden;
    final isWhatsApp = convo != null
        ? (convo.provider.toUpperCase() == 'WHATSAPP')
        : widget.isWhatsApp;
    final isConversationClosed = convo?.isClosed ?? false;
    final isMessagingWindowClosed = convo?.isMessagingWindowClosed ?? false;
    final messagingPolicy = convo?.messagingPolicy;
    final outboundMedia = convo?.outboundMedia ?? true;

    // Web useEffect equivalence:
    // y && t === "reply" && u && n("template")
    // When WhatsApp messaging window is closed, automatically route the agent
    // to Template mode unless they explicitly tapped a mode.
    if (isWhatsApp &&
        isMessagingWindowClosed &&
        !_userToggledMode &&
        _mode == _ComposerMode.reply) {
      _mode = _ComposerMode.template;
    }

    final currentMode = (!isWhatsApp && _mode == _ComposerMode.template)
        ? _ComposerMode.reply
        : _mode;

    _shownMode = currentMode;
    final isInternal = currentMode == _ComposerMode.internalNote;
    final composerBackground = isInternal
        ? (isDark ? const Color(0xFF231B06) : const Color(0xFFFEFCE8))
        : theme.colorScheme.surface;
    final composerBorder = isInternal
        ? (isDark ? const Color(0xFF78350F) : const Color(0xFFFDE68A))
        : theme.colorScheme.outline;

    return SafeArea(
      top: false,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.fromLTRB(
          Space.md,
          Space.xs,
          Space.md,
          Space.sm,
        ),
        decoration: BoxDecoration(
          color: composerBackground,
          border: Border(top: BorderSide(color: composerBorder)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
              blurRadius: 4,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.replyingTo != null && currentMode == _ComposerMode.reply)
              _ReplyPreviewBar(
                message: widget.replyingTo!,
                onCancel: widget.onCancelReply,
              ),
            // Mode selector row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _SegmentTab(
                    label: context.l10n.replyTab,
                    icon: Icons.chat_bubble_outline_rounded,
                    active: currentMode == _ComposerMode.reply,
                    activeColor: theme.colorScheme.primary,
                    onTap: () {
                      _userToggledMode = true;
                      setState(() => _mode = _ComposerMode.reply);
                    },
                  ),
                  if (canNote) ...[
                    const SizedBox(width: Space.xs),
                    _SegmentTab(
                      label: context.l10n.internalNoteTab,
                      icon: Icons.sticky_note_2_outlined,
                      active: currentMode == _ComposerMode.internalNote,
                      activeColor: isDark
                          ? const Color(0xFFFBBF24)
                          : const Color(0xFFD97706),
                      onTap: () {
                        _userToggledMode = true;
                        setState(() => _mode = _ComposerMode.internalNote);
                      },
                    ),
                  ],
                  if (isWhatsApp) ...[
                    const SizedBox(width: Space.xs),
                    _SegmentTab(
                      label: context.l10n.templateTab,
                      icon: Icons.description_outlined,
                      active: currentMode == _ComposerMode.template,
                      activeColor: theme.colorScheme.primary,
                      onTap: () {
                        _userToggledMode = true;
                        setState(() => _mode = _ComposerMode.template);
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Space.xs),

            // Mode Content
            if (currentMode == _ComposerMode.reply) ...[
              if (isConversationClosed)
                const _ConversationClosedNotice()
              else if (messagingPolicy != null && !messagingPolicy.allowed)
                _MessagingLimitNotice(policy: messagingPolicy)
              else if (isMessagingWindowClosed)
                _WhatsAppWindowClosedCallout(
                  customerName: convo?.customer.displayName ?? '',
                  onSwitchToTemplate: () {
                    _userToggledMode = true;
                    setState(() => _mode = _ComposerMode.template);
                  },
                )
              else ...[
                if (messagingPolicy != null &&
                    messagingPolicy.state != 'active' &&
                    messagingPolicy.remainingCount != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.xs),
                    child: Text(
                      context.l10n.tiktokMessagesRemaining(
                        messagingPolicy.remainingCount!,
                      ),
                      key: const Key('tiktokMessagesRemaining'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                // "AI Suggest": drafts a reply into the box below, never
                // sends it.
                if (offersAiSuggestion && !_isRecording)
                  AiSuggestionStrip(
                    state: aiSuggestion,
                    enabled: !widget.sending,
                    newestMessageId: _newestMessageId(threadState?.messages),
                    onSuggest: _requestAiSuggestion,
                    onUseReady: _useReadyAiSuggestion,
                    onDismiss: ref
                        .read(
                          aiSuggestionControllerProvider(
                            widget.conversationId,
                          ).notifier,
                        )
                        .dismiss,
                  ),
                if (_uploads.count > 0)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ComposerAttachmentsPreviewBar(uploads: _uploads),
                  ),
                if (_isRecording)
                  ComposerVoiceRecorder(
                    key: _voiceRecorderKey,
                    conversationId: widget.conversationId,
                    enabled: !widget.sending && !_uploads.hasActiveUploads,
                    onStaged: _onVoiceStaged,
                    onError: _showMessage,
                    onRecordingChanged: (recording) {
                      if (mounted) setState(() => _isRecording = recording);
                    },
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Attachment button on the far left, only where the
                      // platform accepts files, so it never offers a send
                      // that is certain to fail.
                      if (outboundMedia)
                        // Stays usable while files upload: each card shows
                        // its own progress, and more can be added.
                        ComposerAttachmentButton(
                          conversationId: widget.conversationId,
                          enabled: !widget.sending,
                          currentStagedCount: _uploads.count,
                          onPicked: _uploads.add,
                          onError: _showMessage,
                          onShareContact: widget.onShareContact,
                        ),
                      // Saved replies: inserts text for the agent to edit,
                      // never sends. Only in this row, which exists only while
                      // an ordinary reply can reach the customer — past
                      // WhatsApp's 24-hour window the composer shows the
                      // template route instead.
                      SizedBox(
                        width: Sizes.touchTarget,
                        height: Sizes.touchTarget,
                        child: IconButton(
                          key: const Key('savedRepliesButton'),
                          tooltip: context.l10n.savedRepliesTooltip,
                          padding: EdgeInsets.zero,
                          onPressed: widget.sending ? null : _insertSavedReply,
                          icon: const Icon(Icons.quickreply_outlined, size: 22),
                        ),
                      ),
                      const SizedBox(width: Space.xs),
                      // Text input in the middle
                      Expanded(
                        // Runs in the direction of what is typed: Arabic
                        // right-to-left in the English app, and the reverse.
                        child: ValueListenableBuilder<TextEditingValue>(
                          valueListenable: widget.controller,
                          builder: (context, value, _) => TextField(
                            key: const ValueKey('composer_reply_input'),
                            controller: widget.controller,
                            focusNode: _replyFocus,
                            textDirection: inputDirectionOf(value.text),
                            minLines: 1,
                            maxLines: 5,
                            textCapitalization: TextCapitalization.sentences,
                            keyboardType: TextInputType.multiline,
                            style: theme.textTheme.bodyLarge,
                            decoration: InputDecoration(
                              hintText: context.l10n.writeReplyHint,
                              isDense: true,
                              filled: true,
                              fillColor: isDark
                                  ? theme.colorScheme.surfaceContainerHighest
                                  : theme.scaffoldBackgroundColor,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: Space.lg,
                                vertical: 12,
                              ),
                              border: _composerFieldBorder(
                                theme.colorScheme.outlineVariant,
                              ),
                              enabledBorder: _composerFieldBorder(
                                theme.colorScheme.outlineVariant,
                              ),
                              focusedBorder: _composerFieldBorder(
                                theme.colorScheme.primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: Space.xs),
                      // Microphone button immediately before Send
                      if (outboundMedia)
                        ComposerVoiceRecorder(
                          key: _voiceRecorderKey,
                          conversationId: widget.conversationId,
                          enabled:
                              !widget.sending && !_uploads.hasActiveUploads,
                          onStaged: _onVoiceStaged,
                          onError: _showMessage,
                          onRecordingChanged: (recording) {
                            if (mounted) {
                              setState(() => _isRecording = recording);
                            }
                          },
                        ),
                      const SizedBox(width: Space.xxs),
                      // Send button fixed at far right
                      SizedBox(
                        width: 44,
                        height: 44,
                        child: IconButton.filled(
                          // Waits only for files still uploading, so a
                          // message never leaves without one. Failed cards
                          // are not sent and stay put to retry or remove.
                          onPressed:
                              (widget.sending || _uploads.hasActiveUploads)
                              ? null
                              : () {
                                  final staged = _uploads.takeUploaded();
                                  widget.onSend(
                                    attachmentIds: staged
                                        .map((s) => s.draftId)
                                        .toList(),
                                    attachmentPreviews: staged
                                        .map((s) => s.attachment)
                                        .toList(),
                                  );
                                },
                          icon: widget.sending
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 20),
                        ),
                      ),
                    ],
                  ),
              ],
            ] else if (currentMode == _ComposerMode.internalNote) ...[
              Column(
                children: [
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: widget.controller,
                    builder: (context, value, _) => TextField(
                      key: const ValueKey('composer_internal_note_input'),
                      controller: widget.controller,
                      textDirection: inputDirectionOf(value.text),
                      minLines: 2,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        filled: true,
                        hintText: context.l10n.internalNoteInputHint,
                        fillColor: isDark
                            ? ScenarioColors.warning.withValues(alpha: 0.1)
                            : const Color(0xFFFFFBEB),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(Radii.md),
                          borderSide: BorderSide(
                            color: isDark
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFFEAB308),
                            width: 1.5,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(Radii.md),
                          borderSide: BorderSide(
                            color: isDark
                                ? ScenarioColors.warning.withValues(alpha: 0.3)
                                : const Color(0xFFFDE68A),
                            width: 1,
                          ),
                        ),
                        contentPadding: const EdgeInsets.all(Space.md),
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                  Row(
                    children: [
                      // Takes what the button leaves and wraps if it must,
                      // so Save note always fits beside it.
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 13,
                              color: isDark
                                  ? const Color(0xFFFBBF24)
                                  : const Color(0xFFB45309),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                context.l10n.notSentToCustomer,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? const Color(0xFFFBBF24)
                                      : const Color(0xFFB45309),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: Space.sm),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          backgroundColor: isDark
                              ? const Color(0xFFD97706)
                              : const Color(0xFFEAB308),
                          foregroundColor: isDark
                              ? Colors.white
                              : const Color(0xFF451A03),
                          padding: const EdgeInsets.symmetric(
                            horizontal: Space.md,
                            vertical: 8,
                          ),
                        ),
                        onPressed: _savingNote
                            ? null
                            : () async {
                                final text = widget.controller.text.trim();
                                if (text.isEmpty) return;
                                setState(() => _savingNote = true);
                                try {
                                  await ref
                                      .read(
                                        notesControllerProvider(
                                          widget.conversationId,
                                        ).notifier,
                                      )
                                      .addNote(text);
                                  widget.controller.clear();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(context.l10n.saveNote),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(e.toString())),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() => _savingNote = false);
                                  }
                                }
                              },
                        icon: _savingNote
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded, size: 16),
                        label: Text(
                          context.l10n.saveNote,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ] else if (currentMode == _ComposerMode.template) ...[
              if (isConversationClosed)
                const _ConversationClosedNotice()
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.approvedTemplate,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: Space.xs),
                    ref
                        .watch(
                          conversationTemplatesProvider(widget.conversationId),
                        )
                        .when(
                          loading: () => Row(
                            children: [
                              Expanded(
                                child:
                                    DropdownButtonFormField<WhatsAppTemplate>(
                                      isExpanded: true,
                                      items: const [],
                                      onChanged: null,
                                      hint: Row(
                                        children: [
                                          const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                          const SizedBox(width: Space.sm),
                                          Expanded(
                                            child: Text(
                                              context.l10n.loadingTemplates,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                              ),
                            ],
                          ),
                          error: (err, _) => Row(
                            children: [
                              Expanded(
                                child: Text(
                                  context.l10n.genericErrorFallbackMessage,
                                  style: TextStyle(
                                    color: ScenarioColors.danger,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  ref
                                    ..invalidate(
                                      conversationTemplatesProvider(
                                        widget.conversationId,
                                      ),
                                    )
                                    ..invalidate(templatesForChannelProvider);
                                },
                                child: Text(context.l10n.retryButton),
                              ),
                            ],
                          ),
                          data: (templates) {
                            if (templates.isEmpty) {
                              return Row(
                                children: [
                                  Expanded(
                                    child:
                                        DropdownButtonFormField<
                                          WhatsAppTemplate
                                        >(
                                          isExpanded: true,
                                          items: const [],
                                          onChanged: null,
                                          hint: Text(
                                            context.l10n.noTemplatesAvailable,
                                          ),
                                        ),
                                  ),
                                  const SizedBox(width: Space.xs),
                                  IconButton(
                                    tooltip: context.l10n.refreshAction,
                                    icon: const Icon(Icons.refresh_rounded),
                                    onPressed: () {
                                      ref
                                        ..invalidate(
                                          conversationTemplatesProvider(
                                            widget.conversationId,
                                          ),
                                        )
                                        ..invalidate(
                                          templatesForChannelProvider,
                                        );
                                    },
                                  ),
                                ],
                              );
                            }

                            final validSelection =
                                templates.any(
                                  (t) => t.id == _selectedTemplate?.id,
                                )
                                ? _selectedTemplate
                                : null;

                            return Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<WhatsAppTemplate>(
                                    isExpanded: true,
                                    initialValue: validSelection,
                                    hint: Text(context.l10n.chooseTemplate),
                                    items: [
                                      for (final t in templates)
                                        DropdownMenuItem(
                                          value: t,
                                          child: Text(
                                            '${t.name} · ${t.body.isNotEmpty ? t.body : t.language}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                    ],
                                    onChanged: (val) =>
                                        setState(() => _selectedTemplate = val),
                                  ),
                                ),
                                const SizedBox(width: Space.xs),
                                IconButton(
                                  tooltip: context.l10n.refreshAction,
                                  icon: const Icon(Icons.refresh_rounded),
                                  onPressed: () {
                                    setState(() => _selectedTemplate = null);
                                    ref
                                      ..invalidate(
                                        conversationTemplatesProvider(
                                          widget.conversationId,
                                        ),
                                      )
                                      ..invalidate(templatesForChannelProvider);
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                    const SizedBox(height: Space.sm),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: SizedBox(
                        height: 36,
                        child: FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(
                              horizontal: Space.md,
                            ),
                            textStyle: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              inherit: false,
                            ),
                          ),
                          onPressed:
                              (_selectedTemplate == null ||
                                  widget.sending ||
                                  _sendingTemplate ||
                                  isConversationClosed)
                              ? null
                              : () async {
                                  final template = _selectedTemplate!;
                                  setState(() => _sendingTemplate = true);
                                  try {
                                    await ref
                                        .read(
                                          conversationControllerProvider(
                                            widget.conversationId,
                                          ).notifier,
                                        )
                                        .sendTemplate(template);
                                    if (mounted) {
                                      setState(() => _selectedTemplate = null);
                                    }
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            context.l10n.templateSentSnackbar,
                                          ),
                                        ),
                                      );
                                    }
                                  } on ApiException catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(e.message),
                                          backgroundColor:
                                              theme.colorScheme.error,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(e.toString()),
                                          backgroundColor:
                                              theme.colorScheme.error,
                                        ),
                                      );
                                    }
                                  } finally {
                                    if (mounted) {
                                      setState(() => _sendingTemplate = false);
                                    }
                                  }
                                },
                          icon: _sendingTemplate
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.send_rounded, size: 16),
                          label: Text(context.l10n.sendTemplate),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The reply field's outline: a fully rounded field, so it reads as the
/// place to type rather than as one more form box.
OutlineInputBorder _composerFieldBorder(Color color, {double width = 1}) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radii.xl + 4),
      borderSide: BorderSide(color: color, width: width),
    );

class _WhatsAppWindowClosedCallout extends StatelessWidget {
  const _WhatsAppWindowClosedCallout({
    required this.customerName,
    required this.onSwitchToTemplate,
  });

  final String customerName;
  final VoidCallback onSwitchToTemplate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: Space.xs),
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2E1C0A) : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(
          color: isDark ? const Color(0xFF78350F) : const Color(0xFFFDE68A),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 20,
                color: isDark
                    ? const Color(0xFFFBBF24)
                    : const Color(0xFFD97706),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.whatsappWindowClosedTitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? const Color(0xFFFEF3C7)
                            : const Color(0xFF78350F),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      context.l10n.whatsappWindowClosedDetail(customerName),
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: isDark
                            ? const Color(0xFFFDE68A)
                            : const Color(0xFF92400E),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.sm),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 32),
                backgroundColor: isDark
                    ? const Color(0xFF78350F)
                    : const Color(0xFFFDE68A),
                foregroundColor: isDark
                    ? const Color(0xFFFEF3C7)
                    : const Color(0xFF78350F),
                padding: const EdgeInsets.symmetric(horizontal: Space.md),
              ),
              onPressed: onSwitchToTemplate,
              icon: const Icon(Icons.description_outlined, size: 14),
              label: Text(
                context.l10n.useTemplateAction,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// TikTok will not accept another message here right now, and why.
///
/// Replaces the input row, as the closed-conversation notice does: an agent is
/// not invited to type what the server will refuse. The words say what reopens
/// the conversation (the customer writing) rather than "wait".
class _MessagingLimitNotice extends StatelessWidget {
  const _MessagingLimitNotice({required this.policy});

  final MessagingPolicy policy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final noCustomer = policy.reason == 'tiktok_no_customer_message';

    return Container(
      key: const Key('tiktokMessagingLimitNotice'),
      margin: const EdgeInsets.symmetric(vertical: Space.xs),
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: ScenarioColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(
          color: ScenarioColors.warning.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            noCustomer
                ? context.l10n.tiktokNoCustomerMessageNotice
                : context.l10n.tiktokLimitReachedNotice,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!noCustomer) ...[
            const SizedBox(height: 2),
            Text(
              context.l10n.tiktokLimitReachedDetail,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _ConversationClosedNotice extends StatelessWidget {
  const _ConversationClosedNotice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: Space.xs),
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: isDark
            ? theme.colorScheme.surfaceContainerHighest
            : AppColors.of(context).muted,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Text(
              context.l10n.conversationClosedNotice,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown to QA and anyone else the backend does not grant reply permission.
class _ReadOnlyNotice extends StatelessWidget {
  const _ReadOnlyNotice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          border: Border(top: BorderSide(color: theme.colorScheme.outline)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.visibility_outlined,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: Space.sm),
            Text(context.l10n.readOnlyLabel, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
