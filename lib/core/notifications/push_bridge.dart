/// Wires FCM into the app's lifecycle, mirroring how `RealtimeBridge` wires
/// the WebSocket: mounted once above the router, reacting to auth state and
/// `AppLifecycleState` rather than being invoked from screens.
///
/// Three jobs, matching `NOTIFICATIONS_INTEGRATION.md` §3–§5:
/// * register/refresh the device row while signed in, heartbeat on resume;
/// * treat a foreground push exactly like a socket event — a signal to
///   refetch, never a data source (§5's "both fire" note applies to push vs.
///   socket too);
/// * deep-link a notification tap to its conversation, backgrounded or
///   killed (§4) — FCM-drawn notifications and, on Android, the app's own
///   grouped message notifications (`message_notifications.dart`), whose
///   summary opens the inbox's Unread view instead;
/// * clear the app's message notifications when the agent opens the app or
///   signs out, so a burst's counts start again from zero.
library;

import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logging/app_log.dart';

import '../../app/router.dart';
import '../../features/authentication/auth_controller.dart';
import '../../features/conversations/inbox_controller.dart';
import '../../features/conversations/review_count.dart';
import '../../features/messages/conversation_controller.dart';
import '../../l10n/l10n_extensions.dart';
import '../api/api_exception.dart';
import '../preferences/preferences_controller.dart';
import '../providers.dart';
import '../realtime/realtime_bridge.dart';
import '../session/session_epoch.dart';
import '../theme/app_palette.dart';
import '../theme/tokens.dart';
import 'message_notifications.dart';
import 'notification_content.dart';
import 'push_payload.dart';
import 'push_service.dart';

export 'push_payload.dart' show conversationIdFromPushData;

// `conversationIdFromPushData` lives in push_payload.dart (re-exported
// above). Any push type that names a conversation opens it on tap, whatever
// its `type`: a review request needs no special case.

/// What a push that arrived while the app was open asks of the app. Decided
/// from the payload alone, so it can be tested without Firebase.
class ForegroundPushPlan {
  const ForegroundPushPlan({
    required this.refreshInbox,
    required this.reconcileReviews,
    this.conversationId,
  });

  /// A message or assignment push: refresh the list and the counts, and show
  /// the banner unless that conversation is the one on screen.
  final bool refreshInbox;

  /// A push of a type this app does not know. It is neither shown nor acted
  /// on, but it says something changed on the server — a review request, say,
  /// which the server pushes without sending the socket an event — so the
  /// review count is read again. Never adjusted from the payload.
  final bool reconcileReviews;

  final int? conversationId;
}

ForegroundPushPlan planForegroundPush(Map<String, dynamic> data) {
  // `data` is server-controlled; a non-string value must not throw.
  final type = data[PushDataKeys.type]?.toString();
  final known =
      type == PushDataKeys.typeNewMessage ||
      type == PushDataKeys.typeConversationAssigned;
  final conversationId = conversationIdFromPushData(data);
  return ForegroundPushPlan(
    refreshInbox: known && conversationId != null,
    reconcileReviews: !known,
    conversationId: conversationId,
  );
}

/// Where a tap on one of the app's own notifications navigates: a
/// conversation notification to that conversation, the burst summary to the
/// inbox (shown on its Unread view by the caller). Null for a payload the app
/// did not write — such a tap only brings the app forward.
String? routeForTapTarget(NotificationTapTarget? target) => switch (target) {
  OpenConversation(:final conversationId) => Routes.conversation(
    conversationId,
  ),
  OpenUnreadInbox() => Routes.inbox,
  null => null,
};

class PushBridge extends ConsumerStatefulWidget {
  const PushBridge({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PushBridge> createState() => _PushBridgeState();
}

class _PushBridgeState extends ConsumerState<PushBridge>
    with WidgetsBindingObserver {
  bool _streamsAttached = false;
  bool _initialMessageChecked = false;
  bool _localLaunchChecked = false;

  /// A foreground push for a conversation other than the one on screen.
  /// Null hides the banner. Set by [_handleForegroundPush], cleared by a tap,
  /// the close button, or the auto-dismiss timer.
  RemoteMessage? _bannerMessage;
  int? _bannerConversationId;
  Timer? _bannerTimer;

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundMessageSub;
  StreamSubscription<RemoteMessage>? _messageOpenedAppSub;

  /// FCM's own delivery id (`RemoteMessage.messageId`) of every tap already
  /// handled this session.
  ///
  /// `firebase_messaging`'s Android plugin re-delivers the same tapped
  /// message through `onMessageOpenedApp` on every `onAttachedToActivity`
  /// call — not just cold start, but any later reattachment (e.g. resuming
  /// from background) — because it re-reads the still-set launch `Intent`
  /// and its own persisted message store is never purged after first
  /// delivery. That is a plugin/OS-interaction quirk, not a second server
  /// push: confirmed by matching `messageId` across both firings in a real
  /// device log. `messageId` is unique per FCM delivery and always present,
  /// unlike the backend's own `message_id` data field (only guaranteed on
  /// `new_message`), so it is the key this guards on.
  final Set<String> _handledNotificationIds = {};

  static void _log(String message) => AppLog.debug('PushBridge', message);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setUpLocalNotifications();
      if (ref.read(authControllerProvider).isAuthenticated) {
        _log('initState() — already authenticated, setting up push.');
        _setUpForSignedInAgent();
      } else {
        _log('initState() — not authenticated yet, waiting for login.');
      }
    });
  }

  /// Android only: the app's own (grouped) message notifications. Independent
  /// of sign-in — the tap handler must exist before a tap can arrive, and a
  /// cold-start tap is routed like an FCM one (the router's auth guard keeps
  /// it as the `next` target if the session has lapsed).
  Future<void> _setUpLocalNotifications() async {
    if (!drawsNotificationsLocally) return;
    await MessageNotifications.instance.initializeForApp(
      onTap: (response) => _openTapTarget(tapTargetOf(response)),
      locale: ref.read(localeProvider),
    );
    if (!mounted) return;

    if (!_localLaunchChecked) {
      _localLaunchChecked = true;
      final launch = await MessageNotifications.instance.launchTapTarget();
      _log(
        '_setUpLocalNotifications() — launch tap: '
        '${launch == null ? 'none' : launch.runtimeType}',
      );
      if (mounted && launch != null) _openTapTarget(launch);
    }

    // Opening the app ends the burst, whether it was opened from a
    // notification or the launcher.
    if (ref.read(authControllerProvider).isAuthenticated) {
      await MessageNotifications.instance.clearAfterAppOpened();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bannerTimer?.cancel();
    _tokenRefreshSub?.cancel();
    _foregroundMessageSub?.cancel();
    _messageOpenedAppSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        ref.read(authControllerProvider).isAuthenticated) {
      _log('didChangeAppLifecycleState() — resumed, heartbeating.');
      _heartbeat();
      // The agent is looking at the app now: the notifications that brought
      // them here have done their job, and the next burst counts from zero.
      if (drawsNotificationsLocally) {
        MessageNotifications.instance.clearAfterAppOpened();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (next.isAuthenticated && !(previous?.isAuthenticated ?? false)) {
        _log('auth transition -> authenticated, setting up push.');
        _setUpForSignedInAgent();
      } else if (!next.isAuthenticated &&
          (previous?.isAuthenticated ?? false) &&
          drawsNotificationsLocally) {
        // A signed-out device must not keep showing a customer's messages.
        _log('auth transition -> signed out, clearing message notifications.');
        MessageNotifications.instance.clearForSignOut();
      }
    });
    if (drawsNotificationsLocally) {
      // Channel names are shown in Android's settings in the app language.
      ref.listen<Locale>(localeProvider, (previous, next) {
        if (previous != next) {
          MessageNotifications.instance.updateChannelLanguage(next);
        }
      });
    }

    final message = _bannerMessage;
    final conversationId = _bannerConversationId;
    final bannerPush = message == null ? null : pushPayloadOf(message);

    return Stack(
      children: [
        widget.child,
        if (message != null && conversationId != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ForegroundPushBanner(
              // The `notification` block today; the same text in `data` once
              // the backend sends message pushes data-only.
              title: (bannerPush?.title.isNotEmpty ?? false)
                  ? bannerPush!.title
                  : context.l10n.newActivityBannerTitle,
              body: bannerPush?.body ?? '',
              onTap: () => _openBannerConversation(conversationId),
              onDismiss: _dismissBanner,
            ),
          ),
      ],
    );
  }

  /// True while the session this setup started under is still the current
  /// one (and this widget is still mounted).
  bool _isCurrent(int epoch) =>
      mounted && ref.read(sessionEpochProvider).isCurrent(epoch);

  /// Runs on first launch with a restored session, and on every fresh login.
  /// Registration is idempotent and cheap, so this is safe to repeat.
  ///
  /// Bound to the session it started for. Several of these awaits can take a
  /// long time — Firebase start-up, the OS permission dialog, the token
  /// fetch — and the session can end (or be replaced) during any of them.
  /// Every step re-checks, so an old session's setup stops instead of
  /// registering the device, or sending requests, under a later session.
  Future<void> _setUpForSignedInAgent() async {
    final epoch = ref.read(sessionEpochProvider).value;
    _log('_setUpForSignedInAgent() start');
    await PushService.instance.ensureInitialized();
    if (!_isCurrent(epoch)) return _abandoned('after initialize');
    await _registerDevice(epoch: epoch);
    if (!_isCurrent(epoch)) return _abandoned('after register');

    if (!PushService.instance.isAvailable) {
      _log('_setUpForSignedInAgent() — Firebase unavailable, push stays off.');
      return;
    }

    final granted = await PushService.instance.requestPermission();
    if (!_isCurrent(epoch)) return _abandoned('after permission');
    _log('_setUpForSignedInAgent() — permission granted: $granted');
    final token = await PushService.instance.getToken();
    if (!_isCurrent(epoch)) return _abandoned('after token');
    if (token != null) await _registerDevice(token: token, epoch: epoch);
    if (!_isCurrent(epoch)) return _abandoned('after token register');

    if (!_streamsAttached) {
      _streamsAttached = true;
      _log('_setUpForSignedInAgent() — attaching message streams.');
      _tokenRefreshSub = PushService.instance.onTokenRefresh.listen((newToken) {
        _log('onTokenRefresh fired — re-registering device.');
        if (ref.read(authControllerProvider).isAuthenticated) {
          _registerDevice(
            token: newToken,
            epoch: ref.read(sessionEpochProvider).value,
          );
        } else {
          _log('onTokenRefresh — not authenticated, skipping register.');
        }
      });
      _foregroundMessageSub = PushService.instance.onForegroundMessage.listen(
        _handleForegroundPush,
      );
      _messageOpenedAppSub = PushService.instance.onMessageOpenedApp.listen(
        _handleNotificationTap,
      );
    }

    // Only meaningful once: a non-null result means this launch was a cold
    // start from a notification tap.
    if (!_initialMessageChecked) {
      _initialMessageChecked = true;
      final initial = await PushService.instance.getInitialMessage();
      _log(
        '_setUpForSignedInAgent() — getInitialMessage() -> '
        '${initial == null ? 'none (normal launch)' : 'cold start from tap'}',
      );
      if (initial != null) _handleNotificationTap(initial);
    }
  }

  void _abandoned(String stage) => _log(
    '_setUpForSignedInAgent() — session changed ($stage); stopping setup.',
  );

  /// Registers this device for the session identified by [epoch] — skipped
  /// if that session is no longer current by the time the device id has been
  /// read, so a registration can never go out under a session that already
  /// ended.
  Future<void> _registerDevice({String? token, required int epoch}) async {
    final deviceId = await ref.read(secureStoreProvider).deviceId();
    if (!_isCurrent(epoch)) return;
    try {
      await ref
          .read(deviceRepositoryProvider)
          .register(
            deviceIdentifier: deviceId,
            platform: PushService.platformName,
            pushToken: token,
          );
    } on ApiException catch (error) {
      _log(
        '_registerDevice() — best-effort failure, will retry on next '
        'launch/resume/token refresh: ${error.message}',
      );
    }
  }

  Future<void> _heartbeat() async {
    final epoch = ref.read(sessionEpochProvider).value;
    final deviceId = await ref.read(secureStoreProvider).deviceId();
    if (!_isCurrent(epoch)) return;
    try {
      final token = await PushService.instance.getToken();
      if (!_isCurrent(epoch)) return;
      await ref
          .read(deviceRepositoryProvider)
          .heartbeat(deviceIdentifier: deviceId, pushToken: token);
    } on ApiException catch (error) {
      if (error.code == 'not_registered') {
        _log('_heartbeat() — device row gone, re-registering.');
        await _registerDevice(epoch: epoch);
      } else {
        _log('_heartbeat() failed: ${error.message}');
      }
    }
  }

  /// A push arrived while the app was open. The socket already carries this
  /// signal (§5); treat this identically in case it arrives first or the
  /// socket had briefly dropped — never as a second source of truth.
  void _handleForegroundPush(RemoteMessage message) {
    // Keys only, never values. Scenario's own pushes carry just `type` and
    // `conversation_id`, but a notification payload is server-controlled and
    // whatever it grows to carry would land in the device log verbatim.
    _log(
      '_handleForegroundPush() — messageId: '
      '${AppLog.redact(message.messageId)}, '
      'dataKeys: ${message.data.keys.join(',')}',
    );

    if (!ref.read(authControllerProvider).isAuthenticated) {
      _log('_handleForegroundPush() — not authenticated, ignoring.');
      return;
    }

    final plan = planForegroundPush(message.data);
    if (plan.reconcileReviews) {
      _log(
        '_handleForegroundPush() — unrecognised type, not shown; '
        're-reading the review count.',
      );
      ref.invalidate(reviewCountProvider);
      return;
    }
    final conversationId = plan.conversationId;
    if (!plan.refreshInbox || conversationId == null) {
      _log(
        '_handleForegroundPush() — missing/invalid conversation_id, ignoring.',
      );
      return;
    }

    _log(
      '_handleForegroundPush() — conversationId: $conversationId, refreshing.',
    );
    if (drawsNotificationsLocally) {
      // Shown in-app; an FCM retry of it later must not count it again.
      MessageNotifications.instance.rememberDelivered(pushPayloadOf(message));
    }
    ref.read(inboxControllerProvider.notifier).refreshQuietly();
    ref.refreshInboxCounts();

    final active = ref.read(activeConversationProvider);
    if (active == conversationId) {
      // Already looking at it — the silent refresh above is the whole
      // story. A banner on top of the screen the agent is already reading
      // would only be noise.
      ref
          .read(conversationControllerProvider(conversationId).notifier)
          .refreshFromServer();
    } else {
      _showBanner(message, conversationId);
    }
  }

  /// Surfaces a foreground push as an in-app banner. Foreground is the one
  /// state neither the OS notification tray (no `notification` UI is shown
  /// while the app has focus) nor the socket's silent refetch covers with
  /// anything visible — until now this was a signal with no presenter.
  void _showBanner(RemoteMessage message, int conversationId) {
    if (!mounted) return;
    _bannerTimer?.cancel();
    setState(() {
      _bannerMessage = message;
      _bannerConversationId = conversationId;
    });
    _bannerTimer = Timer(const Duration(seconds: 6), _dismissBanner);
  }

  void _dismissBanner() {
    _bannerTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _bannerMessage = null;
      _bannerConversationId = null;
    });
  }

  void _openBannerConversation(int conversationId) {
    _dismissBanner();
    ref.read(routerProvider).go(Routes.conversation(conversationId));
  }

  /// A tap on one of the app's own notifications (Android). A conversation
  /// notification opens that conversation, exactly like an FCM tap; the
  /// burst summary stands for several conversations, so it opens the inbox
  /// on its Unread view rather than picking one of them arbitrarily.
  void _openTapTarget(NotificationTapTarget? target) {
    _log('_openTapTarget() — ${target?.runtimeType ?? 'unrecognised payload'}');
    final route = routeForTapTarget(target);
    if (route == null) return;
    if (target is OpenUnreadInbox) {
      // The agent's own unread, not whichever employee's inbox was open —
      // and not a date range ("Yesterday") that would hide what just arrived.
      ref.read(inboxFiltersProvider.notifier)
        ..clearEmployee()
        ..setDateRange(null)
        ..selectQuickFilter(InboxQuickFilter.unread);
    }
    ref.read(routerProvider).go(route);
  }

  /// The agent tapped a notification (backgrounded or cold-started). Every
  /// push that names a conversation deep-links to the same place: the
  /// conversation, whose detail fetch also marks it read (§4) and carries its
  /// current `review` — so a review since withdrawn or completed is shown as
  /// it now is, not as the push left it.
  void _handleNotificationTap(RemoteMessage message) {
    _log(
      '_handleNotificationTap() — messageId: '
      '${AppLog.redact(message.messageId)}, '
      'dataKeys: ${message.data.keys.join(',')}',
    );

    final notificationId = message.messageId;
    if (notificationId != null &&
        !_handledNotificationIds.add(notificationId)) {
      // Already processed this exact delivery — the plugin replayed it
      // (see _handledNotificationIds' doc comment). Not a second message.
      _log(
        '_handleNotificationTap() — duplicate delivery of '
        '${AppLog.redact(notificationId)}, ignoring.',
      );
      return;
    }

    final conversationId = conversationIdFromPushData(message.data);
    if (conversationId == null) {
      _log(
        '_handleNotificationTap() — missing/invalid conversation_id, ignoring.',
      );
      return;
    }

    _log(
      '_handleNotificationTap() — navigating to conversation $conversationId.',
    );
    // Works even if the session has since expired: the router's auth guard
    // redirects to login and preserves this as the `next` target.
    ref.read(routerProvider).go(Routes.conversation(conversationId));
  }
}

/// A dismissible in-app banner for a foreground push, styled to match the
/// existing `SnackBarThemeData` (`AppColors.of(context).sidebar`, white text) rather
/// than reaching for an unconfigured Material color this app doesn't
/// otherwise use.
///
/// Public (unlike the rest of this file's helpers) so it can be pumped and
/// tested directly — `PushBridge`'s own wiring runs off the real
/// `FirebaseMessaging.onMessage` stream, which nothing in this codebase
/// fakes, so this presentational widget is the part of the feature that can
/// actually be exercised in a test.
class ForegroundPushBanner extends StatelessWidget {
  const ForegroundPushBanner({
    required this.title,
    required this.body,
    required this.onTap,
    required this.onDismiss,
    super.key,
  });

  final String title;
  final String body;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Space.sm),
        child: Material(
          color: AppColors.of(context).sidebar,
          elevation: 4,
          borderRadius: BorderRadius.circular(Radii.md),
          child: InkWell(
            borderRadius: BorderRadius.circular(Radii.md),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.sm,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.chat_bubble_outline,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (body.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onDismiss,
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 18,
                    ),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
