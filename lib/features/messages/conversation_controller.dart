/// One conversation's messages, plus sending.
///
/// The send path is the part that matters most. A message the server did not
/// accept is shown as **failed**, never as sent — an agent who believes they
/// answered a customer and did not is the worst outcome this app can produce.
library;

import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/conversation.dart';
import '../../core/models/conversation_review.dart';
import '../../core/models/intelligence.dart';
import '../../core/models/message.dart';
import '../../core/models/template.dart';
import '../../core/providers.dart';
import '../../core/realtime/realtime_bridge.dart';
import '../../core/realtime/realtime_logger.dart';
import '../authentication/auth_controller.dart';
import '../conversations/conversation_repository.dart'
    show ConversationRepository;
import '../conversations/inbox_controller.dart';
import '../templates/templates_providers.dart';
import 'intelligence_providers.dart';

class ConversationState {
  const ConversationState({
    required this.conversation,
    this.messages = const [],
    this.hasMore = false,
    this.nextPage = 2,
    this.isLoadingMore = false,
  });

  final Conversation conversation;

  /// Oldest first — chat order.
  final List<Message> messages;
  final bool hasMore;
  final int nextPage;
  final bool isLoadingMore;

  ConversationState copyWith({
    Conversation? conversation,
    List<Message>? messages,
    bool? hasMore,
    int? nextPage,
    bool? isLoadingMore,
  }) => ConversationState(
    conversation: conversation ?? this.conversation,
    messages: messages ?? this.messages,
    hasMore: hasMore ?? this.hasMore,
    nextPage: nextPage ?? this.nextPage,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );
}

/// What [ConversationController.markHandled] did.
enum MarkHandledResult {
  /// Recorded: the conversation no longer needs a reply.
  handled,

  /// Not recorded: the customer has written since the message that was
  /// acknowledged. The thread is re-read.
  stale,
}

/// "Mark as handled" (the web's "تم الرد") itself — the one operation behind
/// the conversation header's button ([ConversationController.markHandled])
/// and the inbox's swipe on a Needs reply row
/// (`InboxMarkHandledController`). Each finds the customer message to
/// acknowledge its own way; what is sent, and what the inbox does with the
/// answer, is this.
abstract final class MarkHandledOperation {
  /// `POST …/mark-handled/` for [customerMessageId], which must be the newest
  /// customer message ([ConversationRepository.markHandled]).
  ///
  /// The conversation as the server now holds it — or null when the
  /// acknowledgement was stale (409 `LATEST_CUSTOMER_MESSAGE_CHANGED`: the
  /// customer has written since). Then nothing was recorded, and the inbox
  /// is re-read so the new message shows. Any other refusal is rethrown with
  /// nothing changed.
  static Future<Conversation?> send(
    Ref ref,
    int conversationId, {
    required int customerMessageId,
  }) async {
    try {
      return await ref
          .read(conversationRepositoryProvider)
          .markHandled(conversationId, customerMessageId: customerMessageId);
    } on ApiException catch (error) {
      if (error.code != 'LATEST_CUSTOMER_MESSAGE_CHANGED') rethrow;
      if (ref.mounted) {
        unawaited(ref.read(inboxControllerProvider.notifier).refreshQuietly());
      }
      return null;
    }
  }

  /// Shows [updated], as confirmed for [conversationId], in the inbox at once — in Needs reply its
  /// row leaves, elsewhere it no longer needs a reply, and the Needs reply
  /// count drops with it ([InboxController.markedHandled]) — then re-reads
  /// the server's own list and counts behind it, queued after any refresh
  /// already running so an older answer cannot be the last word.
  ///
  /// Without [resync] nothing is re-read: for the inbox's swipe, which has
  /// already shown the change and keeps older answers from undoing it.
  static void showInInbox(
    Ref ref,
    int conversationId,
    Conversation updated, {
    bool resync = true,
  }) {
    if (!ref.mounted) return;
    final inbox = ref.read(inboxControllerProvider.notifier);
    if (!updated.needsReply) inbox.markedHandled(conversationId);
    if (resync) unawaited(inbox.refreshQuietly());
  }
}

class ConversationController extends AsyncNotifier<ConversationState> {
  ConversationController(this.conversationId);

  /// Riverpod 3 hands a family's argument to the constructor rather than to
  /// `build`, so the id is a field and `build` takes none.
  final int conversationId;

  /// Guards [refreshFromServer] against concurrent executions. Without this,
  /// two identical refresh calls (e.g. from _apply and a listener) would both
  /// snapshot the same `state.value`, fetch the same data, and the slower one
  /// would overwrite the faster one's merge with a stale base.
  bool _isRefreshing = false;

  /// Bumped by every successful [markReadExplicitly]. A detail or `read/`
  /// response requested before then carries the badge as it stood before
  /// the person cleared it, so it must not put that count back.
  int _readEpoch = 0;

  /// The explicit mark-read request in flight, joined by repeated taps.
  Future<void>? _explicitRead;

  /// Bumped by every successful [markHandled], which records
  /// [_handledMessageId]. A detail requested before then still says the
  /// conversation needs a reply, so it must not bring that back.
  int _handledEpoch = 0;
  int? _handledMessageId;

  /// The mark-handled request in flight, joined by repeated taps.
  Future<MarkHandledResult>? _markHandled;

  /// Both epochs, captured when a detail request starts.
  ({int read, int handled}) get _epochs =>
      (read: _readEpoch, handled: _handledEpoch);

  @override
  Future<ConversationState> build() async {
    return _fetchAndMergeOnOpen();
  }

  /// The server answered 404 for this conversation: it is not this
  /// employee's to see any more (reassigned elsewhere, access revoked), or
  /// it is gone. That answer is authoritative, so the inbox row goes — with
  /// the counts it was in — and the screen, if open, is told to leave
  /// (the same one-shot signal `conversation.access_revoked` uses), instead
  /// of a stale row that 404s every time it is tapped.
  void _lostAccess() {
    if (!ref.mounted) return;
    RealtimeLogger.log(
      'CONTROLLER',
      'CONVERSATION_NOT_FOUND',
      conversationId: conversationId.toString(),
    );
    ref.read(inboxControllerProvider.notifier).lostAccess(conversationId);
    if (ref.read(activeConversationProvider) == conversationId) {
      ref.read(revokedConversationProvider.notifier).revoke(conversationId);
    }
  }

  /// Called every time the conversation screen is opened to guarantee a fresh
  /// server refresh and cache merge.
  Future<void> refreshOnOpen() async {
    try {
      final newState = await _fetchAndMergeOnOpen();
      state = AsyncData(newState);
    } catch (_) {
      // Fallback: existing build handles state
    }
  }

  Future<ConversationState> _fetchAndMergeOnOpen() async {
    final convoIdStr = conversationId.toString();
    RealtimeLogger.log(
      'CONTROLLER',
      'CONVERSATION_OPENED',
      conversationId: convoIdStr,
    );
    RealtimeLogger.log(
      'CONTROLLER',
      'REFRESH_ON_OPEN_START',
      conversationId: convoIdStr,
    );

    final repository = ref.read(conversationRepositoryProvider);
    final epoch = _epochs;

    final List<Object> results;
    try {
      results = await Future.wait([
        repository.detail(conversationId),
        repository.messages(conversationId),
      ]);
    } on ApiException catch (error) {
      if (error.statusCode == 404) _lostAccess();
      rethrow;
    }

    final conversation = _sinceLocalActions(
      results[0] as Conversation,
      epoch,
    );
    final page = results[1] as Paginated<Message>;

    RealtimeLogger.log(
      'CONTROLLER',
      'REFRESH_ON_OPEN_RESPONSE',
      conversationId: convoIdStr,
      data: {'count': page.results.length},
    );

    final current = state.value;
    final Map<dynamic, Message> mergedMap = {};

    if (current != null) {
      for (final m in current.messages) {
        final key = m.localId ?? m.id;
        mergedMap[key] = m;
      }
    }

    for (final m in page.results) {
      _reconcile(mergedMap, m);
    }

    final cached = ref
        .read(realtimeMessageCacheProvider.notifier)
        .getAndClear(conversationId);

    if (cached.isNotEmpty) {
      for (final m in cached) {
        _reconcile(mergedMap, m);
      }
    }

    final mergedMessages = _chronological(mergedMap.values.toList());

    // Do not let page-1 refresh overwrite a larger paginated in-memory list
    final finalMessages =
        (current != null && mergedMessages.length < current.messages.length)
        ? current.messages
        : mergedMessages;

    RealtimeLogger.log(
      'CONTROLLER',
      'REFRESH_ON_OPEN_MERGED',
      conversationId: convoIdStr,
      data: {
        'serverCount': page.results.length,
        'cachedMergedCount': cached.length,
        'totalMessages': finalMessages.length,
      },
    );

    RealtimeLogger.log(
      'CONTROLLER',
      'STATE_UPDATED',
      conversationId: convoIdStr,
      data: {'totalMessages': finalMessages.length},
    );

    markReadAndSync(conversation);

    return ConversationState(
      conversation: conversation,
      messages: finalMessages,
      hasMore: current?.hasMore ?? page.hasMore,
    );
  }

  static List<Message> _chronological(List<Message> messages) {
    final sorted = [...messages]
      ..sort((a, b) {
        final timeCmp = a.sentAt.compareTo(b.sentAt);
        if (timeCmp != 0) return timeCmp;
        return a.id.compareTo(b.id);
      });
    return sorted;
  }

  /// The one place that decides whether [incoming] — a message from an
  /// authoritative source (a REST response, a realtime event, a refresh) —
  /// is the *same logical message* as something already in [mergedMap].
  /// Mutates [mergedMap] in place.
  ///
  /// Matching priority:
  /// 1. Exact key (`localId` or server `id`) — the common case once a
  ///    message already has its real id.
  /// 2. Content match against an orphaned local-only row: still pending,
  ///    already marked failed, or carrying a negative (client-generated)
  ///    id — same direction, same trimmed text. This is a fallback, not the
  ///    primary mechanism: `POST /conversations/:id/reply/` does not accept
  ///    or echo back a client-supplied correlation id today (see
  ///    `ConversationRepository.reply` — body is `{"text": text}` only), so
  ///    there is no server-issued id to match an optimistic row against
  ///    until the REST response or a realtime event arrives with the real
  ///    one. If the backend ever adds a client-message-id/idempotency-key
  ///    field, prefer matching on that over content.
  ///
  /// Every call site that merges server-sourced messages into state must
  /// route through this — that is what keeps a still-in-flight optimistic
  /// row from being left behind as an orphan (a permanent duplicate) when
  /// something *other* than the `send()` call that created it is the one
  /// that ends up merging in the confirmed copy.
  ///
  /// Returns the key of the orphaned row it matched and replaced, or null
  /// for a clean add / same-key overwrite.
  static dynamic _reconcile(Map<dynamic, Message> mergedMap, Message incoming) {
    final key = incoming.localId ?? incoming.id;
    if (mergedMap.containsKey(key)) {
      mergedMap[key] = incoming;
      return null;
    }

    dynamic matchKey;
    for (final entry in mergedMap.entries) {
      final existing = entry.value;
      if (existing.isPending &&
          incoming.baseClientMessageId != null &&
          existing.baseClientMessageId == incoming.baseClientMessageId) {
        matchKey = entry.key;
        break;
      }
      if ((existing.isPending || existing.hasFailed || existing.id < 0) &&
          existing.direction == incoming.direction &&
          existing.text.trim() == incoming.text.trim()) {
        matchKey = entry.key;
        break;
      }
    }
    if (matchKey != null) mergedMap.remove(matchKey);
    mergedMap[key] = incoming;
    return matchKey;
  }

  /// Updates the follow-up state of the conversation on the backend and updates
  /// current state and inbox list immediately.
  Future<void> updateFollowUp({
    required bool isFollowUp,
    String? followUpDate,
    bool clearFollowUpDate = false,
  }) async {
    final updated = await ref
        .read(conversationRepositoryProvider)
        .followUp(
          conversationId,
          isFollowUp: isFollowUp,
          followUpDate: followUpDate,
          clearFollowUpDate: clearFollowUpDate,
        );
    final current = state.value;
    if (current != null) {
      state = AsyncData(current.copyWith(conversation: updated));
    }
    ref.read(inboxControllerProvider.notifier).refreshQuietly();
  }

  /// Shows the pin state the server confirmed. Only `isPinned` changes; the
  /// rest of the loaded detail is kept as it is.
  void applyPinned({required bool isPinned}) {
    final current = state.value;
    if (current == null || current.conversation.isPinned == isPinned) return;
    state = AsyncData(
      current.copyWith(
        conversation: current.conversation.copyWith(isPinned: isPinned),
      ),
    );
  }

  /// Shows the review the server confirmed — [review] null when it reports
  /// none. Only the review changes; assignment, claim, status and unread
  /// state stay as loaded.
  void applyReview(ConversationReview? review) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        conversation: current.conversation.copyWith(
          review: review,
          clearReview: review == null,
        ),
      ),
    );
  }

  /// Updates the status of the conversation on the backend and updates
  /// current state and inbox list immediately.
  Future<void> updateStatus(String status) async {
    await ref
        .read(conversationRepositoryProvider)
        .changeStatus(conversationId, status);
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        current.copyWith(
          // A built-in status ends any custom state the conversation was in.
          conversation: current.conversation.copyWith(
            status: status,
            clearCustomState: true,
          ),
        ),
      );
    }
    ref.read(inboxControllerProvider.notifier).refreshQuietly();
  }

  /// The employee confirms that the customer's purchase claim actually
  /// happened: `POST /conversations/{id}/confirm-purchase/` with
  /// `{confirmed: true, note}` (needs `conversation.confirm_purchase`).
  ///
  /// The server decides everything that follows — `AGENT_CONFIRMED`, the
  /// stage, who confirmed and when — and returns the updated intelligence,
  /// which this hands back. Nothing changes here until it has answered; no
  /// order is created or touched. It is not a status change: the
  /// conversation's status is left as it is.
  ///
  /// On success the answer is shown straight away as the conversation's
  /// intelligence (Customer Information's confirmed banner), the
  /// intelligence and confirmation history are read again, the conversation's
  /// own summary (stage, purchase status) is refreshed and the inbox folds
  /// the change in. A 404 means this conversation is no longer the
  /// employee's to see: handled as lost access, then rethrown with every
  /// other refusal for the caller to explain.
  Future<ConversationIntelligence> confirmPurchase({String note = ''}) async {
    final ConversationIntelligence result;
    try {
      result = await ref
          .read(conversationRepositoryProvider)
          .confirmPurchase(conversationId, confirmed: true, note: note);
    } on ApiException catch (error) {
      if (error.isNotFound) _lostAccess();
      rethrow;
    }
    if (!ref.mounted) return result;
    // The answer is the intelligence read itself: Customer Information shows
    // it — the confirmed banner — at once, then the read is taken again
    // (shown in place, no flicker) in case the answer left anything out.
    ref
        .read(conversationIntelligenceProvider(conversationId).notifier)
        .applyServerAnswer(result);
    ref
      ..invalidate(conversationIntelligenceProvider(conversationId))
      ..invalidate(purchaseConfirmationsProvider(conversationId));
    unawaited(_refreshConversationDetail());
    ref.read(inboxControllerProvider.notifier).refreshQuietly();
    return result;
  }

  /// Send a reply, showing it immediately as pending.
  ///
  /// The optimistic row carries a [Message.localId]; the server's response
  /// replaces it. On failure the row stays, marked failed, holding the text so
  /// the agent does not lose what they typed.
  ///
  /// [attachmentId] is a draft id already returned by `POST
  /// /conversations/{id}/attachments/` (see
  /// `ConversationRepository.stageAttachment`) — this method never uploads
  /// anything itself, only references what the composer already staged.
  /// [attachmentPreview] renders that same file locally in the optimistic
  /// bubble; it carries no server data and is discarded once [sent] arrives.
  /// [replyTo], when set, must snapshot a server-confirmed message (a real,
  /// non-negative id) — the backend refuses an optimistic id here, so
  /// quoting another still-pending bubble is not offered by the UI in the
  /// first place.
  ///
  /// [reuseLocalId] is for [retry] only: resending under the failed attempt's own
  /// id keeps the same `client_message_id`, which is what lets the backend
  /// recognise a retry of a send that actually landed (response lost to a
  /// timeout or a dropped connection) and return that message instead of
  /// sending the customer a second copy. A fresh send gets a fresh id.
  Future<void> send(
    String text, {
    String? attachmentId,
    MessageAttachment? attachmentPreview,
    List<String>? attachmentIds,
    List<MessageAttachment>? attachmentPreviews,
    QuotedMessage? replyTo,
    String? reuseLocalId,
    List<ContactCard> contacts = const [],
    String? suggestionId,
  }) async {
    final current = state.value;
    // A shared contact is a message on its own: no text, no files.
    final isContact = contacts.isNotEmpty;
    final trimmed = isContact ? '' : text.trim();

    final ids = (attachmentIds != null && attachmentIds.isNotEmpty)
        ? attachmentIds
        : [if (attachmentId != null && attachmentId.isNotEmpty) attachmentId];
    final previews =
        (attachmentPreviews != null && attachmentPreviews.isNotEmpty)
        ? attachmentPreviews
        : [?attachmentPreview];

    final hasAttachments = ids.isNotEmpty;
    if (current == null || (trimmed.isEmpty && !hasAttachments && !isContact)) {
      return;
    }

    final employee = ref.read(currentEmployeeProvider);
    final localId =
        reuseLocalId ?? 'local-${DateTime.now().microsecondsSinceEpoch}';

    final pending = Message.pending(
      localId: localId,
      text: trimmed,
      senderName: employee?.fullName ?? 'You',
      senderInitials: employee?.initials ?? '',
      previewAttachments: previews,
      pendingAttachmentIds: isContact ? const [] : ids,
      replyTo: replyTo,
      contacts: contacts,
    );

    // No phone numbers or names in the log: only that a contact was sent.
    RealtimeLogger.log(
      'CONTROLLER',
      'SEND_START',
      conversationId: conversationId.toString(),
      data: {
        'localId': localId,
        'textLength': trimmed.length,
        'hasAttachment': hasAttachments,
        'attachmentCount': ids.length,
        'isContact': isContact,
      },
    );

    state = AsyncData(
      current.copyWith(messages: [...current.messages, pending]),
    );

    try {
      final sent = await ref
          .read(conversationRepositoryProvider)
          .reply(
            current.conversation.id,
            trimmed,
            attachmentIds: isContact ? const [] : ids,
            clientMessageId: localId,
            replyToId: replyTo?.id,
            contacts: contacts,
            suggestionId: suggestionId,
          );

      RealtimeLogger.log(
        'CONTROLLER',
        'SEND_SUCCESS',
        conversationId: conversationId.toString(),
        messageId: sent.id.toString(),
        data: {'localId': localId},
      );
      _replaceLocal(localId, sent);

      // When multiple attachments were sent together, the backend creates one
      // message per attachment (e.g. `client_message_id`, `client_message_id:1`, ...).
      // Immediately refresh from server so all messages in the batch are in state.
      if (ids.length > 1) {
        await refreshFromServer();
      }
    } on ApiException catch (error) {
      RealtimeLogger.log(
        'CONTROLLER',
        'SEND_FAILED',
        conversationId: conversationId.toString(),
        data: {'localId': localId, 'error': error.message},
      );
      _replaceLocal(
        localId,
        pending.copyWith(
          sendState: SendState.failed,
          deliveryError: error.message,
        ),
      );
      if (error.message.toLowerCase().contains('window') ||
          error.message.toLowerCase().contains('whatsapp') ||
          error.message.toLowerCase().contains('closed')) {
        _refreshConversationDetail();
      }
      rethrow;
    } catch (error, stack) {
      // Anything other than ApiException — a malformed response body, a
      // torn-down ref, ... — must still resolve the pending row. Otherwise
      // it is orphaned forever on the clock icon: nothing else in this class
      // ever revisits a pending row by content once send() stops watching
      // it, so an uncaught exception here previously meant a permanently
      // stuck bubble even though the message may have gone through
      // server-side (surfacing later as a second, separate confirmed row).
      RealtimeLogger.log(
        'CONTROLLER',
        'SEND_UNEXPECTED_FAILURE',
        conversationId: conversationId.toString(),
        data: {
          'localId': localId,
          'error': error.toString(),
          'stack': stack.toString(),
        },
      );
      _replaceLocal(
        localId,
        pending.copyWith(
          sendState: SendState.failed,
          deliveryError: 'Something went wrong sending this message.',
        ),
      );
      rethrow;
    }
  }

  /// Sends an approved WhatsApp template into this conversation.
  ///
  /// Calls `POST /api/conversations/{id}/send-template/`. This is the
  /// only permitted way to message a customer after the WhatsApp 24-hour
  /// service window closes.
  Future<void> sendTemplate(
    WhatsAppTemplate template, {
    List<String> parameters = const [],
  }) async {
    final current = state.value;
    if (current == null) return;

    final repo = ref.read(templatesRepositoryProvider);
    await repo.sendConversationTemplate(
      current.conversation.id,
      templateName: template.name,
      language: template.language,
      parameters: parameters,
    );

    // Refresh messages and conversation state to show the template message
    await refreshFromServer();
  }

  /// The AI action (policy change or resume) in flight, if any. One at a
  /// time per conversation: a second tap is not sent, so a resume can never
  /// be asked twice and answer the same message twice.
  Future<void>? _aiAction;

  /// Whether an AI action is on its way for this conversation.
  bool get isAiActionPending => _aiAction != null;

  /// Sets this conversation's automatic-reply policy and shows the server's
  /// answer. Throws the [ApiException] when refused; nothing on screen
  /// changes before the server confirms.
  Future<void> setAiPolicy(String policy) => _runAiAction(
    (repository) => repository.setAiPolicy(conversationId, policy),
  );

  /// Lets the AI answer again — and with [answerLatest], answer the waiting
  /// message too, after which the thread is re-read for the reply.
  Future<void> resumeAi({bool answerLatest = false}) => _runAiAction(
    (repository) =>
        repository.resumeAi(conversationId, answerLatest: answerLatest),
    refreshMessages: answerLatest,
  );

  Future<void> _runAiAction(
    Future<Conversation> Function(ConversationRepository repository) call, {
    bool refreshMessages = false,
  }) {
    final running = _aiAction;
    if (running != null) return running;
    final action = () async {
      final epoch = _epochs;
      try {
        final updated = await call(ref.read(conversationRepositoryProvider));
        if (!ref.mounted) return;
        final current = state.value;
        if (current != null) {
          state = AsyncData(
            current.copyWith(conversation: _sinceLocalActions(updated, epoch)),
          );
        }
        if (refreshMessages) await refreshFromServer();
      } on ApiException catch (error) {
        // A conflict or refusal means the state on screen is out of date
        // (someone else resumed, the message was answered): show the
        // server's before the agent decides again.
        if (ref.mounted &&
            (error.statusCode == 409 || error.statusCode == 400)) {
          await _refreshConversationDetail();
        }
        rethrow;
      }
    }();
    _aiAction = action;
    return action.whenComplete(() => _aiAction = null);
  }

  /// Puts marker [markerId] on this conversation
  /// (`POST /conversations/{id}/markers/`), then reads the conversation
  /// again so its `markers` and `primary_marker` are the server's — nothing
  /// is shown as applied before it answers. An annotation only: status,
  /// priority, assignment and purchase state are untouched.
  ///
  /// A refusal is rethrown for the caller to explain. A 404 here means the
  /// *marker* is not this employee's to apply (another team's, another
  /// organization's) as often as a lost conversation, so it is not taken as
  /// lost access — the detail read below settles that on its own.
  Future<void> applyMarker(int markerId) async {
    await ref
        .read(conversationRepositoryProvider)
        .applyMarker(conversationId, markerId);
    if (!ref.mounted) return;
    await _refreshConversationDetail();
  }

  /// Takes marker [markerId] off (`DELETE …/markers/{marker_id}/`), then
  /// reads the conversation again. See [applyMarker].
  Future<void> removeMarker(int markerId) async {
    await ref
        .read(conversationRepositoryProvider)
        .removeMarker(conversationId, markerId);
    if (!ref.mounted) return;
    await _refreshConversationDetail();
  }

  Future<void> _refreshConversationDetail() async {
    try {
      final epoch = _epochs;
      final updated = await ref
          .read(conversationRepositoryProvider)
          .detail(conversationId);
      final current = state.value;
      if (current != null) {
        state = AsyncData(
          current.copyWith(conversation: _sinceLocalActions(updated, epoch)),
        );
      }
    } catch (_) {}
  }

  /// Retry a failed send.
  ///
  /// The failed row is removed before resending rather than kept alongside,
  /// so a retry can never leave two copies of the same reply on screen — and
  /// the backend's own `client_message_id` idempotency covers the case
  /// where the first attempt actually landed but the response was lost. That
  /// only holds because the retry reuses the failed row's [Message.localId]
  /// as its `client_message_id`; a fresh id would read as a new message.
  ///
  /// If the failed row carried an attachment, its draft id
  /// ([Message.pendingAttachmentId]) is resent against — the draft itself
  /// was already uploaded and survives a failed `reply()`, so a retry never
  /// re-uploads the file, matching the equivalent server-stored-message
  /// `POST .../messages/{id}/retry/` behavior one level up.
  Future<void> retry(String localId) async {
    final current = state.value;
    if (current == null) return;

    final failed = current.messages
        .where((m) => m.localId == localId && m.hasFailed)
        .firstOrNull;
    if (failed == null) return;

    state = AsyncData(
      current.copyWith(
        messages: current.messages.where((m) => m.localId != localId).toList(),
      ),
    );

    await send(
      failed.text,
      attachmentIds: failed.pendingAttachmentIds,
      attachmentPreviews: failed.attachments,
      replyTo: failed.replyTo,
      reuseLocalId: localId,
      contacts: failed.contacts,
    );
  }

  /// Retry a message the server already holds and has marked `FAILED` —
  /// distinct from [retry], which resends a message that never reached the
  /// server at all (identified by a local id, not a server one).
  ///
  /// Calls the dedicated `POST .../messages/{id}/retry/` endpoint rather than
  /// resending through `reply()`: the server's claim on a stored `FAILED`
  /// message is atomic, so this can never double-send even if the agent taps
  /// retry twice in quick succession. A `409` means the message was already
  /// retried or has since succeeded (e.g. a concurrent retry, or a delivery
  /// update that arrived first) — not a failure to report, just refreshed
  /// away.
  Future<void> retryStoredMessage(int messageId) async {
    final current = state.value;
    if (current == null) return;

    RealtimeLogger.log(
      'CONTROLLER',
      'RETRY_STORED_START',
      conversationId: conversationId.toString(),
      messageId: messageId.toString(),
    );

    try {
      final retried = await ref
          .read(conversationRepositoryProvider)
          .retryMessage(conversationId, messageId);

      RealtimeLogger.log(
        'CONTROLLER',
        'RETRY_STORED_SUCCESS',
        conversationId: conversationId.toString(),
        messageId: messageId.toString(),
      );

      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(
        latest.copyWith(
          messages: latest.messages
              .map((m) => m.id == messageId ? retried : m)
              .toList(growable: false),
        ),
      );
    } on ApiException catch (error) {
      RealtimeLogger.log(
        'CONTROLLER',
        'RETRY_STORED_FAILED',
        conversationId: conversationId.toString(),
        messageId: messageId.toString(),
        data: {'statusCode': error.statusCode.toString()},
      );
      if (error.statusCode == 409) {
        // Already resolved one way or another — pick up whatever the server
        // now says rather than surfacing this as an error.
        await refreshFromServer();
        return;
      }
      rethrow;
    }
  }

  void discardFailed(String localId) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        messages: current.messages.where((m) => m.localId != localId).toList(),
      ),
    );
  }

  /// Removes a message the employee just soft-deleted on the server.
  ///
  /// Optimistic, like [discardFailed]: the realtime `message.deleted` event
  /// (already handled in `realtime_bridge.dart`) will also refresh this
  /// conversation, but this makes the removal feel immediate rather than
  /// waiting on that round trip.
  void removeMessage(int messageId) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        messages: current.messages.where((m) => m.id != messageId).toList(),
      ),
    );
  }

  /// Replaces the conversation object in state with one already fetched by
  /// the caller — e.g. `assign_conversation_sheet.dart` applies the response
  /// of its own assign/release call directly, since [refreshFromServer] only
  /// re-fetches messages, not the conversation object itself, and reusing the
  /// fetch already in hand is both more correct and one round trip cheaper
  /// than triggering a second, message-only refresh.
  void updateConversation(Conversation conversation) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(conversation: conversation));
  }

  void _replaceLocal(String localId, Message replacement) {
    final current = state.value;
    if (current == null) return;

    var foundPending = false;
    final Map<dynamic, Message> mergedMap = {};

    final existingPending = current.messages.firstWhere(
      (m) => m.localId == localId,
      orElse: () => replacement,
    );
    final effectiveReplacement =
        (existingPending.attachments.length > 1 &&
            replacement.attachments.length == 1)
        ? replacement.copyWith(attachments: existingPending.attachments)
        : replacement;

    for (final m in current.messages) {
      final isMatch = m.localId == localId;
      if (isMatch) foundPending = true;
      final key = isMatch
          ? (effectiveReplacement.localId ?? effectiveReplacement.id)
          : (m.localId ?? m.id);
      mergedMap[key] = isMatch ? effectiveReplacement : m;
    }
    if (!mergedMap.containsKey(
      effectiveReplacement.localId ?? effectiveReplacement.id,
    )) {
      mergedMap[effectiveReplacement.localId ?? effectiveReplacement.id] =
          effectiveReplacement;
    }

    // A miss here means the pending row this call was meant to resolve is
    // already gone from state (e.g. a WS-delivered upsert matched it first
    // by content) — not an error, but worth seeing if a duplicate is ever
    // reported again, since it narrows down which path actually resolved it.
    RealtimeLogger.log(
      'CONTROLLER',
      foundPending ? 'REPLACE_LOCAL_MATCHED' : 'REPLACE_LOCAL_NO_MATCH',
      conversationId: conversationId.toString(),
      messageId: replacement.id.toString(),
      data: {'localId': localId},
    );

    state = AsyncData(
      current.copyWith(messages: _chronological(mergedMap.values.toList())),
    );
  }

  /// Immediately upserts a message received directly from a WebSocket event,
  /// replacing matching pending local messages or appending new ones.
  void upsertRealtimeMessage(
    Message message, {
    String? traceId,
    String? socketId,
  }) {
    final current = state.value;
    if (current == null) return;

    final convoIdStr = conversationId.toString();
    final trace = traceId != null
        ? RealtimeLogger.getOrCreateTrace(traceId, conversationId: convoIdStr)
        : RealtimeLogger.findTraceByMessageOrConvo(
            message.id.toString(),
            convoIdStr,
          );
    final currentTraceId = trace?.traceId ?? 'ws_${message.id}';
    final active = ref.read(activeConversationProvider);

    RealtimeLogger.log(
      'STATE',
      'UPSERT_START',
      traceId: currentTraceId,
      socketId: socketId,
      conversationId: convoIdStr,
      messageId: message.id.toString(),
      activeConversationId: active?.toString() ?? 'null',
    );

    final Map<dynamic, Message> mergedMap = {};
    for (final m in current.messages) {
      final key = m.localId ?? m.id;
      mergedMap[key] = m;
    }

    final isDuplicate = mergedMap.containsKey(message.id);
    if (isDuplicate) {
      RealtimeLogger.log(
        'STATE',
        'MESSAGE_DUPLICATE',
        traceId: currentTraceId,
        socketId: socketId,
        conversationId: convoIdStr,
        messageId: message.id.toString(),
        activeConversationId: active?.toString() ?? 'null',
      );
    }

    final matchKey = _reconcile(mergedMap, message);

    if (matchKey != null) {
      RealtimeLogger.log(
        'STATE',
        'MESSAGE_MATCHED_PENDING',
        traceId: currentTraceId,
        socketId: socketId,
        conversationId: convoIdStr,
        messageId: message.id.toString(),
        activeConversationId: active?.toString() ?? 'null',
        data: {'matchedKey': matchKey.toString()},
      );
    }

    final isReplacement = matchKey != null;
    final mergedMessages = _chronological(mergedMap.values.toList());

    if (isReplacement) {
      RealtimeLogger.log(
        'STATE',
        'MESSAGE_REPLACED',
        traceId: currentTraceId,
        socketId: socketId,
        conversationId: convoIdStr,
        messageId: message.id.toString(),
        activeConversationId: active?.toString() ?? 'null',
      );
    } else if (!isDuplicate) {
      RealtimeLogger.log(
        'STATE',
        'MESSAGE_ADDED',
        traceId: currentTraceId,
        socketId: socketId,
        conversationId: convoIdStr,
        messageId: message.id.toString(),
        activeConversationId: active?.toString() ?? 'null',
      );
    }

    Conversation updatedConvo = current.conversation;
    if (message.direction.toUpperCase() == 'INBOUND' ||
        message.senderType.toUpperCase() == 'CUSTOMER') {
      updatedConvo = updatedConvo.copyWith(
        lastCustomerMessageAt: message.sentAt,
      );
    }

    state = AsyncData(
      current.copyWith(conversation: updatedConvo, messages: mergedMessages),
    );

    RealtimeLogger.log(
      'STATE',
      'STATE_UPDATED',
      traceId: currentTraceId,
      socketId: socketId,
      conversationId: convoIdStr,
      messageId: message.id.toString(),
      activeConversationId: active?.toString() ?? 'null',
      data: {
        'oldCount': current.messages.length,
        'newCount': mergedMessages.length,
      },
    );
  }

  /// Patches delivery status/timestamps on already-loaded messages from a
  /// `message.updated` delivery-status realtime event, in place of a full
  /// refetch — the one deliberate exception to "an event never patches
  /// state" (see the realtime bridge's own doc comment): delivery status is
  /// per-message and self-contained, so there is nothing for a refetch to
  /// reconcile that this payload does not already say directly.
  ///
  /// Entries for messages not currently in state (not yet loaded, on another
  /// page) are silently skipped rather than fetched — the next full refresh
  /// picks them up with the status already correct.
  void applyDeliveryUpdate(List<Map<String, dynamic>> updates) {
    final current = state.value;
    if (current == null || updates.isEmpty) return;

    final byId = <int, Map<String, dynamic>>{
      for (final update in updates)
        if (update['id'] is int) update['id'] as int: update,
    };
    if (byId.isEmpty) return;

    var changed = false;
    final patched = current.messages
        .map((m) {
          final update = byId[m.id];
          if (update == null) return m;
          changed = true;
          return m.withDeliveryUpdate(update);
        })
        .toList(growable: false);

    if (!changed) return;
    state = AsyncData(current.copyWith(messages: patched));
  }

  /// A realtime event said this conversation changed. Refetch rather than
  /// patch — one authority, no divergence.
  ///
  /// Guarded against concurrent calls: if a refresh is already in flight, a
  /// second request is silently dropped. The in-flight call will fetch the
  /// latest data, so the second call would produce the same result anyway.
  Future<void> refreshFromServer({String? triggerTraceId}) async {
    final current = state.value;
    if (current == null || _isRefreshing) return;

    final convoIdStr = conversationId.toString();
    final trace = triggerTraceId != null
        ? RealtimeLogger.getOrCreateTrace(
            triggerTraceId,
            conversationId: convoIdStr,
          )
        : RealtimeLogger.findTraceByMessageOrConvo(null, convoIdStr);
    final traceId =
        trace?.traceId ??
        'refresh_${convoIdStr}_${DateTime.now().microsecondsSinceEpoch}';

    RealtimeLogger.markStep(
      traceId,
      'REFRESH_START',
      conversationId: convoIdStr,
    );
    RealtimeLogger.log(
      'REALTIME',
      'REFRESH_START',
      traceId: traceId,
      conversationId: convoIdStr,
    );

    final refreshStart = DateTime.now();

    _isRefreshing = true;
    try {
      final repository = ref.read(conversationRepositoryProvider);
      final epoch = _epochs;
      Conversation? freshConvo;
      try {
        freshConvo = _sinceLocalActions(
          await repository.detail(current.conversation.id),
          epoch,
        );
      } on ApiException catch (error) {
        // Gone for this employee (reassigned elsewhere, access revoked):
        // nothing to refresh — drop it and leave.
        if (error.statusCode == 404) {
          _lostAccess();
          return;
        }
      } catch (_) {}
      final serverPage = await repository.messages(current.conversation.id);

      // Re-read state rather than reusing the pre-await `current` snapshot.
      // This refresh runs concurrently with `send()`'s own await on the
      // reply POST — both are triggered by the same outbound message (the
      // WS event fires for the sender's own socket too). If `send()`'s
      // `_replaceLocal()` finishes first and swaps the pending row for the
      // real one, merging on the stale `current` here would still contain
      // that now-superseded pending row, re-add it under its old localId
      // key (distinct from the server row's real id), and — since this is
      // the last write — leave a duplicate bubble stuck in "sending" forever
      // with no further trigger to reconcile it.
      final latest = state.value ?? current;

      RealtimeLogger.markStep(
        traceId,
        'MESSAGE_STATE_UPDATE_START',
        conversationId: convoIdStr,
      );
      RealtimeLogger.log(
        'STATE',
        'MESSAGE_STATE_UPDATE_START',
        traceId: traceId,
        conversationId: convoIdStr,
        data: {'oldCount': latest.messages.length},
      );

      final Map<dynamic, Message> mergedMap = {};

      for (final m in latest.messages) {
        final key = m.localId ?? m.id;
        mergedMap[key] = m;
      }

      var newAddedCount = 0;
      for (final m in serverPage.results) {
        final key = m.localId ?? m.id;
        final alreadyPresent = mergedMap.containsKey(key);
        final matchKey = _reconcile(mergedMap, m);

        if (matchKey != null) {
          RealtimeLogger.log(
            'STATE',
            'MESSAGE_RECONCILED',
            traceId: traceId,
            conversationId: convoIdStr,
            messageId: m.id.toString(),
            data: {'matchedKey': matchKey.toString()},
          );
        }

        if (!alreadyPresent) {
          newAddedCount++;
          RealtimeLogger.markStep(
            traceId,
            'MESSAGE_ADDED',
            conversationId: convoIdStr,
            messageId: m.id.toString(),
          );
          RealtimeLogger.log(
            'STATE',
            'MESSAGE_ADDED',
            traceId: traceId,
            conversationId: convoIdStr,
            messageId: m.id.toString(),
          );
        } else {
          RealtimeLogger.log(
            'STATE',
            'MESSAGE_ALREADY_EXISTS',
            traceId: traceId,
            conversationId: convoIdStr,
            messageId: m.id.toString(),
          );
        }
      }

      final mergedMessages = _chronological(mergedMap.values.toList());
      final finalMessages = mergedMessages.length >= latest.messages.length
          ? mergedMessages
          : latest.messages;

      state = AsyncData(
        latest.copyWith(
          conversation: freshConvo ?? latest.conversation,
          messages: finalMessages,
          hasMore: latest.hasMore || serverPage.hasMore,
        ),
      );

      RealtimeLogger.markStep(
        traceId,
        'MESSAGE_STATE_UPDATE_END',
        conversationId: convoIdStr,
      );
      RealtimeLogger.log(
        'STATE',
        'MESSAGE_STATE_UPDATE_END',
        traceId: traceId,
        conversationId: convoIdStr,
        data: {
          'oldCount': current.messages.length,
          'newCount': mergedMessages.length,
          'newAdded': newAddedCount,
        },
      );

      final duration = DateTime.now().difference(refreshStart).inMilliseconds;
      RealtimeLogger.markStep(
        traceId,
        'REFRESH_END',
        conversationId: convoIdStr,
      );
      RealtimeLogger.log(
        'REALTIME',
        'REFRESH_END',
        traceId: traceId,
        conversationId: convoIdStr,
        data: {'duration': '${duration}ms'},
      );

      // If the refreshed conversation has unread messages and is currently
      // being viewed, mark it as read. This handles the case where a new
      // message arrives while the conversation is open — the agent is already
      // looking at it, so it should be marked read immediately. For ADMIN and
      // SUPERVISOR this only shows the badge the server reported.
      final viewed = freshConvo ?? latest.conversation;
      if (current.conversation.hasUnread || viewed.hasUnread) {
        markReadAndSync(viewed);
      }
    } on ApiException catch (e) {
      RealtimeLogger.log(
        'REALTIME',
        'REFRESH_FAILED',
        traceId: traceId,
        conversationId: convoIdStr,
        data: {'error': e.message},
      );
    } finally {
      _isRefreshing = false;
    }
  }

  /// What viewing this thread does to its unread badge, given the
  /// [conversation] detail the server just returned.
  ///
  /// That detail's `unread_count` is already the server's answer: every
  /// `GET /conversations/{id}/` clears the badge for the assignee, whoever
  /// claimed the thread, or a conversation nobody holds, and leaves anyone
  /// else's alone. So the inbox row shows that count instead of being zeroed
  /// regardless.
  ///
  /// Every role but ADMIN and SUPERVISOR then also sends `POST …/read/`
  /// without a body, as the app always has; the server applies the same
  /// rule, so its answer goes to the inbox row and the thread keeps the
  /// detail's own count. ADMIN and SUPERVISOR never mark a thread read by
  /// viewing it ([Employee.marksReadExplicitly]) — they use
  /// [markReadExplicitly].
  ///
  /// Safe to call multiple times — the server treats repeated mark-read as a
  /// no-op, and the local updates are idempotent.
  void markReadAndSync(Conversation conversation) {
    RealtimeLogger.log(
      'CONTROLLER',
      'MARK_AS_READ',
      conversationId: conversationId.toString(),
    );
    final viewOnly =
        ref.read(currentEmployeeProvider)?.marksReadExplicitly ?? false;
    Future.microtask(() async {
      _showInInbox(conversation.unreadCount);
      if (viewOnly) return;
      final epoch = _readEpoch;
      try {
        final remaining = await ref
            .read(conversationRepositoryProvider)
            .markRead(conversationId);
        if (epoch == _readEpoch) _showInInbox(remaining);
      } catch (_) {
        // The row stays as the detail reported it.
      }
    });
  }

  /// The "Mark as read" action: `POST …/read/` with `explicit: true`, which
  /// clears the badge whoever the thread belongs to.
  ///
  /// A call while one is already in flight joins it instead of sending a
  /// second request. On failure nothing changes locally and the error is
  /// rethrown for the caller to report, so the badge stays as it was.
  Future<void> markReadExplicitly() => _explicitRead ??= _sendExplicitRead()
      .whenComplete(() => _explicitRead = null);

  Future<void> _sendExplicitRead() async {
    RealtimeLogger.log(
      'CONTROLLER',
      'MARK_AS_READ_EXPLICIT',
      conversationId: conversationId.toString(),
    );
    final remaining = await ref
        .read(conversationRepositoryProvider)
        .markRead(conversationId, explicit: true);
    _readEpoch++;
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        current.copyWith(
          conversation: current.conversation.copyWith(unreadCount: remaining),
        ),
      );
    }
    _showInInbox(remaining);
  }

  /// [fresh], less what it cannot know: it was requested at [epoch], and an
  /// action that succeeded since then is kept as that action left it.
  ///
  /// * An explicit mark-read: the badge stays as it left it.
  /// * A mark-handled: the conversation stays out of Needs reply — unless a
  ///   customer message newer than the one handled has arrived here since,
  ///   which makes the acknowledgement stale on the server too.
  Conversation _sinceLocalActions(
    Conversation fresh,
    ({int read, int handled}) epoch,
  ) {
    final current = state.value;
    if (current == null) return fresh;
    var result = fresh;
    if (epoch.read != _readEpoch) {
      result = result.copyWith(unreadCount: current.conversation.unreadCount);
    }
    if (epoch.handled != _handledEpoch && result.needsReply) {
      final newest = latestCustomerMessageId(current.messages);
      if (newest == null || newest == _handledMessageId) {
        result = result.copyWith(
          needsReply: false,
          acknowledgedCustomerMessageId: _handledMessageId,
        );
      }
    }
    return result;
  }

  /// The newest customer (inbound) message among [messages] — latest
  /// `sent_at`, then highest id — or null when none is loaded. What "Mark as
  /// handled" acknowledges, chosen as the web chooses it.
  static int? latestCustomerMessageId(List<Message> messages) {
    Message? newest;
    for (final m in messages) {
      if (m.direction != 'INBOUND' || m.id <= 0) continue;
      if (newest == null ||
          m.sentAt.isAfter(newest.sentAt) ||
          (m.sentAt.isAtSameMomentAs(newest.sentAt) && m.id > newest.id)) {
        newest = m;
      }
    }
    return newest?.id;
  }

  /// "Mark as handled" (the web's "تم الرد"): the newest customer message
  /// needs no reply, so the conversation leaves Needs reply without a message
  /// being sent — `POST …/mark-handled/` with that message's id.
  ///
  /// A call while one is in flight joins it rather than sending again.
  ///
  /// * [MarkHandledResult.handled]: the server's answer is shown at once —
  ///   here, and on the inbox row, which leaves the Needs reply view — and
  ///   the inbox and its counts are re-read behind it.
  /// * [MarkHandledResult.stale]: the customer has written since (409
  ///   `LATEST_CUSTOMER_MESSAGE_CHANGED`). Nothing was recorded; the thread
  ///   and the inbox are re-read so the new message shows.
  ///
  /// Any other refusal is rethrown with nothing changed (a 404 is lost
  /// access, as everywhere else).
  ///
  /// [resyncInbox] false leaves the inbox list and counts un-reread after
  /// success — for the inbox's swipe, which has already shown it. A call
  /// joining one in flight gets that one's choice.
  Future<MarkHandledResult> markHandled({bool resyncInbox = true}) =>
      _markHandled ??= _sendMarkHandled(
        resyncInbox,
      ).whenComplete(() => _markHandled = null);

  Future<MarkHandledResult> _sendMarkHandled(bool resyncInbox) async {
    final current = state.value;
    final messageId = current == null
        ? null
        : latestCustomerMessageId(current.messages);
    if (messageId == null) {
      throw StateError('No customer message is loaded to mark as handled.');
    }
    RealtimeLogger.log(
      'CONTROLLER',
      'MARK_HANDLED',
      conversationId: conversationId.toString(),
      messageId: messageId.toString(),
    );
    final epoch = _epochs;
    final Conversation? updated;
    try {
      updated = await MarkHandledOperation.send(
        ref,
        conversationId,
        customerMessageId: messageId,
      );
    } on ApiException catch (error) {
      if (ref.mounted && error.statusCode == 404) _lostAccess();
      rethrow;
    }
    if (updated == null) {
      if (ref.mounted) unawaited(refreshFromServer());
      return MarkHandledResult.stale;
    }
    _handledEpoch++;
    _handledMessageId = messageId;
    if (!ref.mounted) return MarkHandledResult.handled;
    final latest = state.value;
    if (latest != null) {
      // This answer is the server's word on the handled state; only a
      // mark-read since it was asked for is kept over it.
      final since = (read: epoch.read, handled: _handledEpoch);
      state = AsyncData(
        latest.copyWith(conversation: _sinceLocalActions(updated, since)),
      );
    }
    MarkHandledOperation.showInInbox(
      ref,
      conversationId,
      updated,
      resync: resyncInbox,
    );
    return MarkHandledResult.handled;
  }

  /// Shows [unreadCount] as this thread's badge on its inbox row and in the
  /// inbox counts.
  void _showInInbox(int unreadCount) {
    ref
        .read(inboxControllerProvider.notifier)
        .setUnreadCount(conversationId, unreadCount);
    ref.refreshInboxCounts();
  }

  Future<void> loadOlder() async {
    final current = state.value;
    if (current == null || current.isLoadingMore || !current.hasMore) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final page = await ref
          .read(conversationRepositoryProvider)
          .messages(current.conversation.id, page: current.nextPage);

      final seen = current.messages.map((m) => m.id).toSet();
      final older = page.results.where((m) => seen.add(m.id)).toList();

      state = AsyncData(
        current.copyWith(
          messages: _chronological([...older, ...current.messages]),
          hasMore: page.hasMore,
          nextPage: current.nextPage + 1,
          isLoadingMore: false,
        ),
      );
    } on ApiException {
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }
}

final conversationControllerProvider =
    AsyncNotifierProvider.family<
      ConversationController,
      ConversationState,
      int
    >(ConversationController.new, retry: conversationRetry);

/// Riverpod retries a failed load by default — up to ten times, backing off.
/// A 4xx is the server's answer, not a glitch: a 404 means this conversation
/// is not this employee's to see, and asking again only repeats the 404 (it
/// once did, several times per tap on a stale row). Those are not retried;
/// a dropped connection or a 5xx still is, as before.
Duration? conversationRetry(int retryCount, Object error) {
  if (error is ApiException &&
      error.statusCode >= 400 &&
      error.statusCode < 500) {
    return null;
  }
  if (retryCount >= 10) return null;
  return Duration(milliseconds: (200 * (1 << retryCount)).clamp(200, 6400));
}
