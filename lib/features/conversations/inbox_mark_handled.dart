/// "Mark as handled" — the web's "تم الرد" — from a Needs reply row in the
/// inbox, which the agent swipes ([SwipeToMarkHandled]).
///
/// It is the header's operation, not a second one ([MarkHandledOperation]):
/// the same `POST …/mark-handled/`, the same handling of the answer, the
/// same inbox update. What differs is only how the customer message to
/// acknowledge is found, because an inbox row does not carry its id:
///
///  * The thread has been opened: its controller holds the messages the
///    agent read there, and [ConversationController.markHandled] does the
///    rest — joining a tap on the header's button already in flight.
///  * Otherwise the end of the thread is read (`GET …/messages/`, newest
///    first — a plain read, which neither opens the conversation nor marks
///    it read) and its newest customer message acknowledged. But only if it
///    is the one the row showed: if the customer has written since the row
///    was drawn, that message has not been seen, so nothing is sent and the
///    inbox is re-read — the server's own rule for a stale acknowledgement
///    (409 `LATEST_CUSTOMER_MESSAGE_CHANGED`), applied one step earlier.
///
/// The inbox shows it ahead of the server (optimistic): the moment the swipe
/// completes the Needs reply count drops and the row is kept off every list
/// answer ([InboxController.beginHandled]); once its exit animation has
/// played the row leaves the list ([InboxController.dropHandledRow]). The
/// request runs behind that. Confirmed, nothing is reloaded
/// ([InboxController.confirmHandled]); refused or stale, the row and the
/// count come back as they were ([InboxController.restoreHandled]).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/conversation.dart';
import '../../core/models/message.dart';
import '../../core/providers.dart';
import '../messages/conversation_controller.dart';
import 'inbox_controller.dart';

/// The conversations being marked from the inbox right now: sent, not yet
/// answered. Their rows are already shown as handled.
class InboxMarkHandledController extends Notifier<Set<int>> {
  /// The request per conversation, joined by a repeat (a second swipe, a
  /// Retry while the first still runs) — never a second request.
  final _inFlight = <int, Future<MarkHandledResult>>{};

  /// The rows waiting for their exit animation to end before they leave.
  final _exits = <int, Timer>{};

  @override
  Set<int> build() {
    ref.onDispose(() {
      for (final exit in _exits.values) {
        exit.cancel();
      }
      _exits.clear();
    });
    return const {};
  }

  /// Marks [row]'s conversation as needing no reply. Once per conversation
  /// at a time: a call while one runs gets that one's result.
  ///
  /// The inbox shows it at once, without waiting for the server: the Needs
  /// reply count drops now and the row leaves the list after [hideAfter] —
  /// the time its exit animation takes.
  ///
  /// [MarkHandledResult.handled]: the server confirmed it; it stays so and
  /// nothing is reloaded. [MarkHandledResult.stale]: the customer has
  /// written since; nothing was recorded, the row is back and the inbox is
  /// being re-read. Anything else is thrown, with the row and the count back
  /// as they were.
  Future<MarkHandledResult> markHandled(
    Conversation row, {
    Duration hideAfter = Duration.zero,
  }) {
    final id = row.id;
    final running = _inFlight[id];
    if (running != null) return running;

    final inbox = ref.read(inboxControllerProvider.notifier)..beginHandled(id);
    if (hideAfter <= Duration.zero) {
      inbox.dropHandledRow(id);
    } else {
      _exits[id]?.cancel();
      _exits[id] = Timer(hideAfter, () {
        _exits.remove(id);
        if (ref.mounted) {
          ref.read(inboxControllerProvider.notifier).dropHandledRow(id);
        }
      });
    }
    state = {...state, id};
    return _inFlight[id] = _settle(row).whenComplete(() {
      // A block, not `=>`: remove() returns this very future, and
      // whenComplete would wait on it — waiting on itself forever.
      _inFlight.remove(id);
      if (ref.mounted) state = {...state}..remove(id);
    });
  }

  /// Runs the request and settles what the inbox shows on its answer.
  Future<MarkHandledResult> _settle(Conversation row) async {
    final id = row.id;
    try {
      final result = await _run(row);
      // A confirmed row still sliding away leaves when that ends: the exit
      // timer is left to run.
      if (result != MarkHandledResult.handled) _exits.remove(id)?.cancel();
      if (ref.mounted) {
        final inbox = ref.read(inboxControllerProvider.notifier);
        if (result == MarkHandledResult.handled) {
          inbox.confirmHandled(id);
        } else {
          inbox.restoreHandled(id);
        }
      }
      return result;
    } catch (_) {
      _exits.remove(id)?.cancel();
      if (ref.mounted) {
        ref.read(inboxControllerProvider.notifier).restoreHandled(id);
      }
      rethrow;
    }
  }

  Future<MarkHandledResult> _run(Conversation row) async {
    final id = row.id;
    final thread = conversationControllerProvider(id);
    if (ref.exists(thread)) {
      final loaded = ref.read(thread).value;
      if (loaded != null &&
          ConversationController.latestCustomerMessageId(loaded.messages) !=
              null) {
        // The inbox already shows it: no list or count re-read after.
        return ref.read(thread.notifier).markHandled(resyncInbox: false);
      }
    }

    final List<Message> messages;
    try {
      messages =
          (await ref.read(conversationRepositoryProvider).messages(id)).results;
    } on ApiException catch (error) {
      _lostAccessOn(error, id);
      rethrow;
    }
    final messageId = ConversationController.latestCustomerMessageId(messages);
    if (messageId == null) {
      throw StateError('No customer message to mark as handled.');
    }
    if (!shownOnRow(row, messages.firstWhere((m) => m.id == messageId))) {
      if (ref.mounted) {
        unawaited(ref.read(inboxControllerProvider.notifier).refreshQuietly());
      }
      return MarkHandledResult.stale;
    }

    final Conversation? updated;
    try {
      updated = await MarkHandledOperation.send(
        ref,
        id,
        customerMessageId: messageId,
      );
    } on ApiException catch (error) {
      _lostAccessOn(error, id);
      rethrow;
    }
    if (updated == null) return MarkHandledResult.stale;
    // Shown already: confirmed in place, nothing re-read.
    MarkHandledOperation.showInInbox(ref, id, updated, resync: false);
    return MarkHandledResult.handled;
  }

  /// Whether [newest], the thread's newest customer message, is the one
  /// [row] was drawn with — not one the customer sent after it, which the
  /// agent has not seen. The row's `last_customer_message_at` is that
  /// message's `sent_at` (as the thread itself keeps it when a message
  /// arrives), compared to the millisecond: a second message moments after
  /// the first is still a message nobody has read. A row that does not say
  /// when the customer last wrote is taken at its word.
  static bool shownOnRow(Conversation row, Message newest) {
    final shown = row.lastCustomerMessageAt ?? row.lastMessageAt;
    if (shown == null) return true;
    return newest.sentAt.millisecondsSinceEpoch <= shown.millisecondsSinceEpoch;
  }

  /// A 404 is lost access, as everywhere else: the row goes.
  void _lostAccessOn(ApiException error, int conversationId) {
    if (!ref.mounted || error.statusCode != 404) return;
    ref.read(inboxControllerProvider.notifier).lostAccess(conversationId);
  }
}

final inboxMarkHandledProvider =
    NotifierProvider<InboxMarkHandledController, Set<int>>(
      InboxMarkHandledController.new,
    );
