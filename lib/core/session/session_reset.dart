/// Drops every piece of the signed-out agent's data the app was holding.
///
/// ## Why this exists
///
/// Riverpod providers in this app are keep-alive: nothing here is
/// `autoDispose`, because the inbox and open conversations are meant to
/// survive a screen being popped. That is right for navigation and wrong for
/// sign-out — a provider that survives a screen also survives the person.
///
/// Signing out used to clear the cookie jar, the secure store and
/// `AuthState`, and nothing else. Everything the previous agent had loaded —
/// the inbox list with its unread previews, every opened conversation's
/// messages, the customer directory, the dashboard — stayed resident in the
/// provider container. The router then sent the next agent to `/inbox`, which
/// rendered that retained state immediately and only replaced it when the
/// refetch resolved.
///
/// [login_screen.dart] notes that agents share devices between shifts, so
/// "the next agent" is the expected case, not a contrived one. Between two
/// employees whose server-side `visible_to()` scopes may not overlap at all,
/// that is a cross-account disclosure of customer PII performed entirely by
/// the client.
///
/// ## What is deliberately kept
///
/// Theme, locale and the device id belong to the *installation*, not the
/// person — see `SecureStore.clearSession`. Regenerating the device id on
/// every sign-out would orphan a push registration server-side for each one.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/conversations/inbox_controller.dart';
import '../../features/conversations/review_count.dart';
import '../../features/dashboard/dashboard_cache.dart';
import '../../features/dashboard/dashboard_date_filter_state.dart';
import '../../features/devices/mobile_devices_controller.dart';
import '../../features/directory/directory_providers.dart';
import '../../features/directory/employee_filter_state.dart';
import '../../features/messages/conversation_controller.dart';
import '../../features/messages/voice_playback_service.dart';
import '../logging/app_log.dart';
import '../realtime/realtime_bridge.dart';
import '../realtime/realtime_logger.dart';

/// Invalidate everything scoped to the employee who just went away.
///
/// Called from both sign-out paths — the deliberate one and the 401 — because
/// an expired session leaves exactly as much behind as a tapped Sign out.
///
/// `ref.invalidate` rather than `ref.refresh`: invalidation drops the cached
/// value and does **not** eagerly rebuild, so nothing here fires an
/// authenticated request on the way out of the session. Each provider refetches
/// when a widget next watches it, which is after the next sign-in.
void clearSessionScopedState(Ref ref) {
  AppLog.debug('SessionReset', 'clearing session-scoped provider state');

  // Conversation data.
  ref.invalidate(inboxControllerProvider);
  ref.invalidate(inboxFiltersProvider);
  // A hard reload, so no one is shown the previous numbers while the next
  // employee's are read: a plain invalidation keeps the last answer on
  // screen meanwhile. (The counts read the signed-in employee rather than
  // watch it, so this invalidation is what moves them to the next one.)
  ref.invalidate(conversationCountsProvider, asReload: true);
  ref.invalidate(allTimeCountsProvider, asReload: true);
  ref.invalidate(reviewCountProvider);
  ref.invalidate(conversationControllerProvider);

  // Realtime working set: cached message bodies and the open-conversation
  // marker the socket subscribes on.
  ref.invalidate(realtimeMessageCacheProvider);
  ref.invalidate(activeConversationProvider);
  // The next session's first connect is its startup connect, not a
  // reconnect; and no resync of the previous inbox may still be pending.
  ref.invalidate(inboxResyncProvider);

  // Dashboard/Analytics session caches. These outlive `ref.invalidate` by
  // design — the whole point is that a provider rebuild replays a stored
  // answer instead of refetching — so invalidating the providers alone would
  // hand the next agent the previous one's numbers, which is the disclosure
  // this function exists to prevent. Clear the stores themselves first.
  ref.read(dashboardCacheProvider).clear();
  ref.read(analyticsCacheProvider).clear();

  // Directory, reporting and settings reads. Each holds customer or employee
  // records for the previous agent's visibility scope.
  ref.invalidate(dashboardProvider);
  ref.invalidate(dashboardDateFilterProvider);
  ref.invalidate(dashboardPerformanceProvider);
  ref.invalidate(teamWorkflowProvider);
  ref.invalidate(channelVolumeProvider);
  ref.invalidate(teamsProvider);
  ref.invalidate(channelsProvider);
  ref.invalidate(employeeDirectoryProvider);
  ref.invalidate(customerDirectoryProvider);
  ref.invalidate(customerConversationsProvider);
  ref.invalidate(conversationOrdersProvider);
  ref.invalidate(customerFactsProvider);
  // Custom field definitions belong to the previous agent's organization.
  ref.invalidate(customerFieldsProvider);
  ref.invalidate(performanceProvider);
  ref.invalidate(performanceWindowProvider);

  // Registered devices, the signed-in employee's and anyone else's opened.
  ref.invalidate(mobileDevicesProvider);

  // Typed search terms are themselves customer identifiers.
  ref.invalidate(employeeSearchProvider);
  ref.invalidate(customerSearchProvider);

  // Team/role/status selections are scoped to the previous org's team list
  // and would otherwise silently narrow the next agent's Employees screen.
  ref.invalidate(employeeFiltersProvider);

  // The app-wide voice-note player outlives every screen on purpose, so it
  // would outlive the person too: a customer's recording must not keep
  // playing for the next agent. Invalidating it disposes the player.
  ref.invalidate(voicePlaybackProvider);

  // Latency traces hold conversation and message ids.
  RealtimeLogger.reset();
}
