/// Swipe a Needs reply row towards the start — left in English, right in
/// Arabic, the way a row's trailing action is revealed in either direction —
/// to mark it as replied ("تم الرد") without opening it.
///
/// The row follows the finger over a green "Mark as replied" action. Let go
/// past [SwipeToMarkHandled.completeAt] of its width and it is marked at
/// once, ahead of the server: it slides away, its space closes
/// ([SwipeToMarkHandled.exitDuration]) and the Needs reply count drops,
/// while the request runs behind ([InboxMarkHandledController]). Short of
/// the threshold it springs back and nothing is sent. No confirmation: the
/// web asks none for this action either.
///
/// * Confirmed: it stays gone; nothing is reloaded.
/// * The customer has written since: nothing is recorded, the row comes
///   back where it was and a message says so.
/// * Any other failure: the row and the count come back as they were, and
///   the message offers to try again.
///
/// The drag starts only once the finger has moved the touch slop
/// horizontally, so a tap, a long press or a vertical scroll is never taken
/// for a swipe; while a request runs the row takes no further swipes.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/conversation.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/l10n_extensions.dart';
import '../messages/conversation_controller.dart';
import 'inbox_controller.dart';
import 'inbox_mark_handled.dart';

class SwipeToMarkHandled extends ConsumerStatefulWidget {
  const SwipeToMarkHandled({
    required this.conversation,
    required this.child,
    super.key,
  });

  /// The row's conversation, as the row shows it.
  final Conversation conversation;

  /// The row.
  final Widget child;

  /// How far the row must be dragged, as a share of its width, for letting
  /// go to mark it — the same share at which a [Dismissible] dismisses.
  static const completeAt = 0.4;

  /// How long a marked row takes to leave: it slides off, then the space it
  /// took closes. It leaves the list when this has passed.
  static const exitDuration = Duration(milliseconds: 300);

  @override
  ConsumerState<SwipeToMarkHandled> createState() => _SwipeToMarkHandledState();
}

class _SwipeToMarkHandledState extends ConsumerState<SwipeToMarkHandled>
    with TickerProviderStateMixin {
  static const _slideAway = Duration(milliseconds: 140);
  static const _closeUp = Duration(milliseconds: 160);
  static const _slideBack = Duration(milliseconds: 260);

  /// How far the row has moved towards the start, as a share of its width.
  late final _slide = AnimationController(vsync: this);

  /// How much of its height the row still takes: 1 until it leaves.
  late final _height = AnimationController(vsync: this, value: 1);
  late final _heightCurve = CurvedAnimation(
    parent: _height,
    curve: Curves.easeInOut,
  );

  double _width = 1;
  bool _dragging = false;

  bool get _pending =>
      ref.read(inboxMarkHandledProvider).contains(widget.conversation.id);

  @override
  void dispose() {
    _heightCurve.dispose();
    _height.dispose();
    _slide.dispose();
    super.dispose();
  }

  bool get _ltr => Directionality.of(context) == TextDirection.ltr;

  void _onDragStart(DragStartDetails details) {
    if (_pending) return;
    _slide.stop();
    _dragging = true;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_dragging) return;
    final delta = details.primaryDelta ?? 0;
    final towardsStart = _ltr ? -delta : delta;
    final before = _slide.value;
    _slide.value = (before + towardsStart / _width).clamp(0.0, 1.0);
    if (before < SwipeToMarkHandled.completeAt &&
        _slide.value >= SwipeToMarkHandled.completeAt) {
      unawaited(HapticFeedback.selectionClick());
    }
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_dragging) return;
    _dragging = false;
    if (_slide.value >= SwipeToMarkHandled.completeAt) {
      _commit();
    } else {
      _springBack();
    }
  }

  void _onDragCancel() {
    if (!_dragging) return;
    _dragging = false;
    _springBack();
  }

  void _springBack() {
    unawaited(_height.animateTo(1, duration: _closeUp));
    unawaited(
      _slide.animateBack(0, duration: _slideBack, curve: Curves.easeOutCubic),
    );
  }

  /// Slides the row off, then closes the space it took — together
  /// [SwipeToMarkHandled.exitDuration], after which the inbox drops it.
  Future<void> _leave() async {
    try {
      await _slide
          .animateTo(1, duration: _slideAway, curve: Curves.easeOutCubic)
          .orCancel;
      await _height.animateTo(0, duration: _closeUp).orCancel;
    } on TickerCanceled {
      // Put back meanwhile, or gone: nothing more to play.
    }
  }

  void _commit() {
    if (_pending) return;
    unawaited(_leave());
    unawaited(
      markHandledFromInbox(
        context,
        ref.read(inboxMarkHandledProvider.notifier),
        widget.conversation,
        hideAfter: SwipeToMarkHandled.exitDuration,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.conversation.id;
    final pending = ref.watch(
      inboxMarkHandledProvider.select((ids) => ids.contains(id)),
    );
    // Started elsewhere too (a Retry from the message): the row leaves the
    // same way. Settled while it is still listed: confirmed, it goes on
    // leaving; put back, it springs back into place.
    ref.listen(inboxMarkHandledProvider.select((ids) => ids.contains(id)), (
      _,
      now,
    ) {
      if (now) {
        if (_slide.value < 1 || _height.value > 0) unawaited(_leave());
      } else if (!_dragging &&
          !ref.read(inboxControllerProvider.notifier).isLeaving(id)) {
        _springBack();
      }
    });

    final l10n = context.l10n;
    final cover = Theme.of(context).scaffoldBackgroundColor;
    return Semantics(
      customSemanticsActions: pending
          ? null
          : {CustomSemanticsAction(label: l10n.swipeMarkAsReplied): _commit},
      child: LayoutBuilder(
        builder: (context, box) {
          _width = box.maxWidth > 0 ? box.maxWidth : 1;
          return GestureDetector(
            key: ValueKey('inbox-swipe-handle-$id'),
            excludeFromSemantics: true,
            onHorizontalDragStart: _onDragStart,
            onHorizontalDragUpdate: _onDragUpdate,
            onHorizontalDragEnd: _onDragEnd,
            onHorizontalDragCancel: _onDragCancel,
            child: SizeTransition(
              sizeFactor: _heightCurve,
              axisAlignment: -1,
              child: ClipRect(
                child: AnimatedBuilder(
                  animation: _slide,
                  builder: (context, row) {
                    final shift = _slide.value;
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: shift > 0
                              ? _MarkRepliedAction(
                                  armed:
                                      pending ||
                                      shift >= SwipeToMarkHandled.completeAt,
                                  label: l10n.swipeMarkAsReplied,
                                )
                              : const SizedBox.shrink(),
                        ),
                        FractionalTranslation(
                          translation: Offset(_ltr ? -shift : shift, 0),
                          child: row,
                        ),
                      ],
                    );
                  },
                  // Opaque, so the action shows only where the row has moved
                  // off it; a Material, so the row's own ink still shows.
                  child: Material(color: cover, child: widget.child),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// What the swipe reveals at the row's end: a check and "Mark as replied" on
/// green — a lighter green until letting go would mark it.
class _MarkRepliedAction extends StatelessWidget {
  const _MarkRepliedAction({required this.armed, required this.label});

  final bool armed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final green = AppColors.of(context).success;
    const onGreen = Colors.white;
    return AnimatedContainer(
      key: const ValueKey('inbox-swipe-action'),
      duration: const Duration(milliseconds: 120),
      color: armed ? green : green.withValues(alpha: 0.7),
      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
      alignment: AlignmentDirectional.centerEnd,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedScale(
            scale: armed ? 1.15 : 1,
            duration: const Duration(milliseconds: 120),
            child: const Icon(Icons.check_rounded, color: onGreen, size: 22),
          ),
          const SizedBox(width: Space.sm),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: onGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Marks [row] from the inbox and tells the agent what came of it, for the
/// swipe and its Retry: nothing when confirmed (the row leaving says it), a
/// short message when the customer has written since, and on failure the
/// server's explanation — or a general one — with Try again. The row leaves
/// after [hideAfter] without waiting for the answer
/// ([InboxMarkHandledController.markHandled]).
Future<void> markHandledFromInbox(
  BuildContext context,
  InboxMarkHandledController controller,
  Conversation row, {
  Duration hideAfter = Duration.zero,
}) => _markHandled(
  controller,
  row,
  ScaffoldMessenger.maybeOf(context),
  context.l10n,
  Theme.of(context).colorScheme.error,
  hideAfter,
);

Future<void> _markHandled(
  InboxMarkHandledController controller,
  Conversation row,
  ScaffoldMessengerState? messenger,
  AppLocalizations l10n,
  Color errorColor,
  Duration hideAfter,
) async {
  void show(SnackBar bar) {
    if (messenger == null || !messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(bar);
  }

  try {
    final result = await controller.markHandled(row, hideAfter: hideAfter);
    if (result == MarkHandledResult.stale) {
      show(SnackBar(content: Text(l10n.markAsHandledStale)));
    }
  } catch (error) {
    show(
      SnackBar(
        content: Text(
          error is ApiException && error.message.isNotEmpty
              ? error.message
              : l10n.markAsHandledFailed,
        ),
        backgroundColor: errorColor,
        action: SnackBarAction(
          label: l10n.retryButton,
          onPressed: () => unawaited(
            _markHandled(
              controller,
              row,
              messenger,
              l10n,
              errorColor,
              hideAfter,
            ),
          ),
        ),
      ),
    );
  }
}
