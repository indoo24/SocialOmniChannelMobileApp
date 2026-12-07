/// Async reads for the directory, reporting and settings screens.
///
/// `FutureProvider` rather than `AsyncNotifier` throughout: none of these hold
/// local state beyond the fetch itself, and pull-to-refresh is
/// `ref.invalidate` + `ref.read(...future)`. The inbox is the exception and
/// keeps its `AsyncNotifier`, because it paginates and merges realtime updates;
/// the routing policy is one too, so a save can hand back the saved policy.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/conversation.dart';
import '../../core/models/customer_detail.dart';
import '../../core/models/customer_fields.dart';
import '../../core/models/directory.dart';
import '../../core/models/employee.dart';
import '../../core/models/performance.dart';
import '../../core/models/routing_policy.dart';
import '../../core/models/routing_workload.dart';
import '../../core/models/team_workflow.dart';
import '../../core/providers.dart';
import '../authentication/auth_controller.dart';
import '../dashboard/dashboard_cache.dart';
import '../dashboard/dashboard_date_filter_state.dart';
import 'customer_field_filter_state.dart';
import 'employee_filter_state.dart';

/// The dashboard summary for the active date range, served from
/// [DashboardCache] when that exact query has already been fetched.
///
/// Switching back to a range seen earlier this session is a cache hit and
/// costs no request; the provider still rebuilds, so the UI updates
/// immediately with the stored value rather than flashing a loading state.
///
/// Refresh is driven from the other side: pull-to-refresh calls
/// [DashboardCache.invalidateFilter] for the active range and then invalidates
/// this provider, so the re-run finds no entry and fetches. That keeps "is
/// this a refresh?" out of the provider, where the two cases are otherwise
/// indistinguishable.
///
/// One period answers the whole page, the Team workload table included, as
/// on the web: the date filter is the only source of the period.
final dashboardProvider = FutureProvider<DashboardSummary>((ref) {
  final filter = ref.watch(dashboardDateFilterProvider);
  final repository = ref.watch(directoryRepositoryProvider);
  final cache = ref.watch(dashboardCacheProvider);

  return cache.summary.run(
    dashboardSummaryKey(filter),
    () => repository.dashboard(
      preset: filter.preset?.apiValue,
      from: filter.fromApiString,
      to: filter.toApiString,
    ),
  );
});

/// The organization's routing policy. An `AsyncNotifier` rather than a
/// `FutureProvider` only so a save can [RoutingPolicyController.confirm] the
/// policy the backend returned — the PATCH response is the policy as saved,
/// so the screen shows it at once instead of the pre-save copy while a
/// refetch runs. Every read and refresh still comes from `GET`.
class RoutingPolicyController extends AsyncNotifier<RoutingPolicy> {
  @override
  Future<RoutingPolicy> build() =>
      ref.watch(directoryRepositoryProvider).routingPolicy();

  /// Replaces the policy with [saved], the backend's response to a PATCH.
  void confirm(RoutingPolicy saved) => state = AsyncData(saved);
}

final routingPolicyProvider =
    AsyncNotifierProvider<RoutingPolicyController, RoutingPolicy>(
      RoutingPolicyController.new,
    );

/// Received-vs-held figures for the policy's workload window. Auto-disposed:
/// the figures are live, so each visit to the Routing tab fetches fresh ones
/// (as the web's `staleTime: 0` does) and none outlive the screen — or the
/// signed-in employee.
final routingWorkloadProvider = FutureProvider.autoDispose<WorkloadPreview>((
  ref,
) {
  return ref.watch(directoryRepositoryProvider).routingWorkload();
});

/// Every routing-responsibility rule in the organization — the team form
/// filters this down to one team's rows itself, since the endpoint carries
/// no team filter of its own.
final routingResponsibilitiesProvider =
    FutureProvider<List<RoutingResponsibility>>((ref) {
      return ref.watch(directoryRepositoryProvider).routingResponsibilities();
    });

/// The same rules, read fresh each time a team form opens — the form seeds
/// its channel choices from them once, so a copy cached from before some
/// other edit would show (and then save back) an out-of-date selection.
final teamFormResponsibilitiesProvider =
    FutureProvider.autoDispose<List<RoutingResponsibility>>((ref) {
      return ref.watch(directoryRepositoryProvider).routingResponsibilities();
    });

/// Every active employee, for the team form's member and leader picker —
/// as the web form lists them (`is_active=true`). Deliberately not
/// [employeeDirectoryProvider]: that one follows whatever search and
/// filters the Employees screen has applied, and a team form must not hide
/// people because of them.
final teamFormEmployeesProvider =
    FutureProvider.autoDispose<List<DirectoryEmployee>>((ref) async {
      final repository = ref.watch(directoryRepositoryProvider);
      final employees = <DirectoryEmployee>[];
      for (var page = 1; ; page++) {
        final batch = await repository.employees(isActive: true, page: page);
        employees.addAll(batch.results);
        if (!batch.hasMore || batch.results.isEmpty || page >= 20) break;
      }
      return employees;
    });

/// Whether [employee] gets the Team workflow report — the web's rule:
/// `analytics.view`, in an organization on team-first routing (the endpoint
/// 404s for any other).
bool teamWorkflowAvailable(Employee? employee) =>
    employee != null &&
    employee.teamFirstAssignmentEnabled &&
    employee.can(Perm.analyticsView);

/// `GET /dashboard/team-workflow/` for the shared Dashboard/Analytics date
/// filter, through [DashboardCache] like the summary: one request per range,
/// however many widgets read it. Read only where [teamWorkflowAvailable].
final teamWorkflowProvider = FutureProvider<TeamWorkflowReport>(
  retry: _retryTeamWorkflow,
  (ref) {
    final filter = ref.watch(dashboardDateFilterProvider);
    final repository = ref.watch(directoryRepositoryProvider);
    final cache = ref.watch(dashboardCacheProvider);

    return cache.teamWorkflow.run(
      dashboardTeamWorkflowKey(filter),
      () => repository.teamWorkflow(
        preset: filter.preset?.apiValue,
        from: filter.fromApiString,
        to: filter.toApiString,
      ),
    );
  },
);

/// Riverpod retries a failed provider on its own, which is worth it for a
/// network failure or a 5xx. A 4xx will not change on asking again — 400 is
/// a range the backend does not accept, 403 a missing permission, 404 an
/// organization outside the team-first rollout — so it is not asked again.
Duration? _retryTeamWorkflow(int retryCount, Object error) =>
    error is ApiException && error.statusCode >= 400 && error.statusCode < 500
    ? null
    : ProviderContainer.defaultRetry(retryCount, error);

/// Volume per connected channel, served from [AnalyticsCache].
///
/// Takes no date parameters, so it occupies a single cache entry and is
/// fetched once per session unless the user refreshes Analytics.
final channelVolumeProvider = FutureProvider<List<ChannelVolume>>((ref) {
  final repository = ref.watch(directoryRepositoryProvider);
  final cache = ref.watch(analyticsCacheProvider);

  return cache.channelVolume.run(
    channelVolumeKey(),
    () => repository.channelVolume(),
  );
});

final teamsProvider = FutureProvider<List<Team>>((ref) async {
  final page = await ref.watch(directoryRepositoryProvider).teams();
  return page.results;
});

/// Every account, across all pages: the inbox shows only the accounts listed
/// here (`eligibleInboxAccounts`), so a list cut short would hide real ones.
///
/// The endpoint is chosen from the employee's permissions *before* asking:
/// `GET /channels/` needs `channel.view`, so anyone without it (an AGENT) is
/// sent straight to `GET /conversations/channels/`, the list every employee
/// may read. Asking `/channels/` first and falling back on its 403 put tens
/// of thousands of refused requests a day on the server.
///
/// The permission is *read*, not watched: the inbox depends on this list,
/// and the auth controller ends a session by invalidating the inbox — a
/// dependency on the signed-in employee here would make that circular.
/// Nothing is lost: every sign-in and sign-out invalidates this provider
/// (`clearSessionScopedState`), so it is rebuilt for whoever is signed in.
final channelsProvider = FutureProvider<List<ChannelConnection>>((ref) async {
  final repository = ref.watch(directoryRepositoryProvider);
  final canViewChannels =
      ref.read(currentEmployeeProvider)?.can(Perm.channelView) ?? false;
  if (!canViewChannels) {
    return repository.inboxChannels();
  }
  final channels = <ChannelConnection>[];
  for (var page = 1; ; page++) {
    final batch = await repository.channels(page: page);
    channels.addAll(batch.results);
    if (!batch.hasMore || batch.results.isEmpty || page >= 20) break;
  }
  return channels;
});

final categoriesProvider = FutureProvider<List<ConversationCategory>>((ref) {
  return ref.watch(directoryRepositoryProvider).categories();
});

/// Channels the signed-in employee has collapsed out of view this session.
///
/// There is no backend field for "hidden" — [ChannelConnection.isMuted] is a
/// different, server-known concept (stop routing/surfacing conversations) and
/// [ChannelConnection.isActive] is the channel's connection state, whose
/// write path (`PATCH /channels/{id}/`) the API docs tie to archival
/// ("an archived channel is a 404 on every route"), not a lightweight
/// per-viewer collapse. So this is purely local, in-memory UI state — reset
/// on app restart — mirroring what a "Hide" affordance means in the web
/// screenshot: fold the card out of the way, nothing more.
class HiddenChannelsController extends Notifier<Set<int>> {
  @override
  Set<int> build() => const {};

  void toggle(int channelId) {
    final next = Set<int>.from(state);
    if (!next.remove(channelId)) next.add(channelId);
    state = next;
  }
}

final hiddenChannelsProvider =
    NotifierProvider<HiddenChannelsController, Set<int>>(
      HiddenChannelsController.new,
    );

/// Search text for a directory screen.
///
/// One controller class, two providers: the two directories are searched
/// independently, so opening Customers must not inherit whatever was typed
/// into Employees.
class SearchQueryController extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;
  void clear() => state = '';
}

final employeeSearchProvider = NotifierProvider<SearchQueryController, String>(
  SearchQueryController.new,
);

final customerSearchProvider = NotifierProvider<SearchQueryController, String>(
  SearchQueryController.new,
);

final employeeDirectoryProvider = FutureProvider<List<DirectoryEmployee>>((
  ref,
) async {
  final filters = ref.watch(employeeFiltersProvider);
  final page = await ref
      .watch(directoryRepositoryProvider)
      .employees(
        search: ref.watch(employeeSearchProvider),
        role: filters.role,
        teamId: filters.teamId,
        isActive: filters.isActive,
      );
  return page.results;
});

/// Currently-available agents — the whole set, not a client-side filter over
/// whichever page of [employeeDirectoryProvider] happens to be loaded.
final onlineEmployeesProvider = FutureProvider<List<DirectoryEmployee>>((ref) {
  return ref.watch(directoryRepositoryProvider).onlineEmployees();
});

final customerDirectoryProvider = FutureProvider<List<Customer>>((ref) async {
  final fieldFilter = ref.watch(customerFieldFilterProvider);
  final page = await ref
      .watch(directoryRepositoryProvider)
      .customers(
        search: ref.watch(customerSearchProvider),
        fieldFilter: fieldFilter?.toQueryParams() ?? const {},
      );
  return page.results;
});

/// `autoDispose` so reopening a profile refetches: a customer's identities
/// (and the WhatsApp number derived from them) can change while no profile is
/// open, and a cached copy would keep showing the old ones.
final customerDetailProvider = FutureProvider.autoDispose
    .family<CustomerDetail, int>((ref, customerId) {
      return ref.watch(directoryRepositoryProvider).customerDetail(customerId);
    });

final customerConversationsProvider =
    FutureProvider.family<List<Conversation>, int>((ref, id) async {
      final page = await ref
          .watch(directoryRepositoryProvider)
          .customerConversations(id);
      return page.results;
    });

// --------------------------------------------------------------------------- //
// Performance
// --------------------------------------------------------------------------- //
/// Reporting window in days. Kept in a provider so the Analytics screen's
/// 7/14/30 switch refetches without threading state through the widget tree.
class PerformanceWindowController extends Notifier<int> {
  @override
  int build() => 14;

  void update(int days) => state = days;
}

final performanceWindowProvider =
    NotifierProvider<PerformanceWindowController, int>(
      PerformanceWindowController.new,
    );

final performanceProvider = FutureProvider<PerformanceReport>((ref) {
  return ref
      .watch(directoryRepositoryProvider)
      .performance(days: ref.watch(performanceWindowProvider));
});

/// Performance metrics filtered by the Dashboard's active date-range filter.
///
/// Driven by [dashboardDateFilterProvider] so when the user selects any
/// preset (see [DashboardPreset]) or a Custom range,
/// the performance numbers update synchronously with the rest of the Dashboard.
final dashboardPerformanceProvider = FutureProvider<PerformanceReport>((ref) {
  final filter = ref.watch(dashboardDateFilterProvider);
  final repository = ref.watch(directoryRepositoryProvider);
  final cache = ref.watch(dashboardCacheProvider);

  return cache.performance.run(
    dashboardPerformanceKey(filter),
    () => repository.performance(
      preset: filter.preset?.apiValue,
      from: filter.fromApiString,
      to: filter.toApiString,
    ),
  );
});

/// The signed-in employee's own row, or null before it arrives.
///
/// Every employee is entitled to their own numbers, so this needs no
/// permission check — the endpoint returns exactly one row for an agent.
final myPerformanceProvider = Provider<EmployeePerformance?>((ref) {
  final me = ref.watch(currentEmployeeProvider);
  final report = ref.watch(dashboardPerformanceProvider).value;
  if (me == null || report == null) return null;

  for (final row in report.results) {
    if (row.employeeId == me.id) return row;
  }
  return null;
});

// --------------------------------------------------------------------------- //
// Orders and captured details
// --------------------------------------------------------------------------- //
final conversationOrdersProvider = FutureProvider.family<List<Order>, int>((
  ref,
  conversationId,
) {
  return ref
      .watch(directoryRepositoryProvider)
      .conversationOrders(conversationId);
});

/// Every order for one customer, across every conversation — what the
/// Customer Details screen's Orders section shows, unlike
/// [conversationOrdersProvider] which is scoped to a single thread.
final customerOrdersProvider = FutureProvider.family<List<Order>, int>((
  ref,
  customerId,
) {
  return ref.watch(directoryRepositoryProvider).customerOrders(customerId);
});

final customerFactsProvider = FutureProvider.family<List<CustomerFact>, int>((
  ref,
  customerId,
) {
  return ref.watch(directoryRepositoryProvider).customerFacts(customerId);
});

/// The organization's active custom fields for one customer, with values.
final customerFieldsProvider =
    FutureProvider.family<List<CustomerFieldRow>, int>((ref, customerId) {
      return ref.watch(directoryRepositoryProvider).customerFields(customerId);
    });

/// Every custom field definition the organization has, active or disabled —
/// the admin management list, not one customer's values.
final customerFieldDefinitionsProvider =
    FutureProvider<List<CustomerFieldDefinition>>((ref) {
      return ref
          .watch(directoryRepositoryProvider)
          .customerFieldDefinitions(includeInactive: true);
    });

/// Active fields only — what the Customers screen's "Filter by field…"
/// picker offers. A disabled field is a 400 from the filter endpoint, so
/// unlike [customerFieldDefinitionsProvider] this never includes inactive
/// ones.
final activeCustomerFieldDefinitionsProvider =
    FutureProvider<List<CustomerFieldDefinition>>((ref) {
      return ref.watch(directoryRepositoryProvider).customerFieldDefinitions();
    });
