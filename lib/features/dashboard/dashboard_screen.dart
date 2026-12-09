/// Dashboard — the same live queue view the web client opens on.
///
/// Every figure is scoped by the backend to what the caller may see, so an
/// agent's "Open" is their own queue while a supervisor's is the whole
/// organization. The one exception is Team workload, which reports on *other
/// people*: the server sends its `team` block only to `analytics.view` roles,
/// and omits it (null) for everyone else, so the table is simply absent.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/models/conversation.dart';
import '../../core/models/directory.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/cache/cached_async_value.dart';
import '../../core/widgets/section_scaffold.dart';
import '../../core/widgets/states.dart';
import '../../l10n/l10n_extensions.dart';
import '../authentication/auth_controller.dart';
import '../conversations/inbox_controller.dart' show inboxFiltersProvider;
import '../conversations/inbox_screen.dart';
import '../directory/directory_providers.dart';
import '../performance/performance_card.dart';
import 'dashboard_cache.dart';
import 'dashboard_date_filter_sheet.dart';
import 'dashboard_date_filter_state.dart';
import 'dashboard_skeleton.dart';
import 'team_distribution_section.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employee = ref.watch(currentEmployeeProvider);
    final summary = ref.watch(dashboardProvider);
    final filter = ref.watch(dashboardDateFilterProvider);
    final firstName = employee?.fullName.split(' ').first ?? 'there';

    // An explicit ask for fresh data for the selected period.
    void retry() {
      ref.read(dashboardCacheProvider).invalidateFilter(filter);
      ref
        ..invalidate(dashboardProvider)
        ..invalidate(dashboardPerformanceProvider);
    }

    return SectionScaffold(
      title: context.l10n.dashboardGreeting(firstName),
      onRefresh: () async {
        // Explicit refresh: drop this range's cached entries first so the
        // providers refetch instead of replaying what they already have.
        // Other ranges stay cached. RefreshIndicator keeps the current
        // content on screen while this runs.
        ref
            .read(dashboardCacheProvider)
            .invalidateFilter(ref.read(dashboardDateFilterProvider));
        ref
          ..invalidate(dashboardProvider)
          ..invalidate(dashboardPerformanceProvider);
        await Future.wait([
          ref.read(dashboardProvider.future),
          ref.read(dashboardPerformanceProvider.future),
        ]);
      },
      // whenCached, not when: a cache hit resolves on the next microtask, and
      // plain `when` would render one frame of skeleton over data that was
      // never gone. It also keeps the current numbers on screen during a
      // pull-to-refresh instead of blanking them.
      body: summary.whenCached(
        loading: () => const DashboardSkeleton(),
        onError: (error, _) => ListView(
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.6,
              child: ErrorStateView(
                error: error,
                onRetry: () {
                  // Retry after an error is an explicit ask for fresh data,
                  // same as a pull — a failed fetch stored nothing, but the
                  // range may hold an older successful result.
                  ref
                      .read(dashboardCacheProvider)
                      .invalidateFilter(ref.read(dashboardDateFilterProvider));
                  ref
                    ..invalidate(dashboardProvider)
                    ..invalidate(dashboardPerformanceProvider);
                },
              ),
            ),
          ],
        ),
        data: (data) {
          // The figures on screen are for some other period while a newly
          // selected one loads (or failed to): every section says so the
          // same way, instead of passing old numbers off as the new period's.
          final stale = !dashboardAnswers(
            data,
            filter,
            loading: summary.isLoading,
          );
          return ListView(
            padding: const EdgeInsets.all(Space.lg),
            children: [
              SectionHeading(
                context.l10n.conversationsSectionTitle,
                trailing: const DashboardDateFilterButton(),
              ),
              if (stale)
                _PeriodStatus(loading: summary.isLoading, onRetry: retry),
              // Each section dimmed on its own, so the list stays lazy.
              for (final section in <Widget>[
                _MetricGrid(
                  tiles: [
                    MetricTile(
                      label: context.l10n.openMetric,
                      value: '${data.conversations.open}',
                      icon: Icons.inbox_outlined,
                      onTap: () => context.go('/inbox'),
                    ),
                    MetricTile(
                      label: context.l10n.unassignedBadge,
                      value: '${data.conversations.unassigned}',
                      icon: Icons.person_off_outlined,
                      tone: data.conversations.unassigned > 0
                          ? MetricTone.warning
                          : MetricTone.neutral,
                      onTap: () => context.go('/inbox'),
                    ),
                    MetricTile(
                      label: context.l10n.waitingMetric,
                      value: '${data.conversations.waiting}',
                      icon: Icons.schedule_outlined,
                    ),
                    MetricTile(
                      label: context.l10n.resolvedTodayMetric,
                      value: '${data.conversations.resolvedToday}',
                      icon: Icons.check_circle_outline,
                      tone: MetricTone.success,
                    ),
                  ],
                ),

                const SizedBox(height: Space.xl),
                SectionHeading(context.l10n.customerIntelligenceSectionTitle),
                _MetricGrid(
                  tiles: [
                    MetricTile(
                      label: context.l10n.qualifiedLeadsMetric,
                      value: '${data.intelligence.qualifiedLeads}',
                      icon: Icons.verified_user_outlined,
                    ),
                    MetricTile(
                      label: context.l10n.hotLeadsMetric,
                      value: '${data.intelligence.hotLeads}',
                      icon: Icons.local_fire_department_outlined,
                      tone: MetricTone.danger,
                    ),
                    MetricTile(
                      label: context.l10n.purchaseClaimsMetric,
                      value: '${data.intelligence.purchaseClaims}',
                      icon: Icons.warning_amber_outlined,
                      tone: MetricTone.warning,
                      hint: context.l10n.purchaseClaimsHint,
                    ),
                    MetricTile(
                      label: context.l10n.confirmedMetric,
                      value: '${data.intelligence.agentConfirmedPurchases}',
                      icon: Icons.task_alt_outlined,
                      tone: MetricTone.success,
                      hint: context.l10n.confirmedHint,
                    ),
                  ],
                ),

                if (data.intelligence.pendingReview > 0) ...[
                  const SizedBox(height: Space.lg),
                  _ReviewCallout(count: data.intelligence.pendingReview),
                ],

                // Every employee is entitled to their own numbers — being measured
                // without being allowed to see the measurement is not a defensible
                // default. The endpoint returns one row for an agent, so this needs
                // no permission check.
                const _MyPerformance(),

                // The web's Team workload table, from this same response.
                // Omitted by the server for roles without analytics.view.
                if (data.team case final team?)
                  TeamWorkloadSection(team: team, interactive: !stale),

                const SizedBox(height: Space.xl),
                SectionHeading(
                  context.l10n.recentActivityTitle,
                  trailing: TextButton(
                    onPressed: () {
                      // The normal inbox, never an employee's left open earlier.
                      ref.read(inboxFiltersProvider.notifier).clearEmployee();
                      context.go(Routes.inbox);
                    },
                    child: Text(context.l10n.openInboxButton),
                  ),
                ),
                _RecentActivityCard(
                  conversations: data.recentConversations,
                  currentEmployeeId: employee?.id,
                ),
              ])
                _StaleFade(stale: stale, child: section),

              const SizedBox(height: Space.xxl),
            ],
          );
        },
      ),
    );
  }
}

/// True when [data] answers [filter] — the period the response echoes
/// (`period.preset`, or `from`/`to` for a custom range) is the one selected.
/// A response without an echoed period cannot be checked, and counts as
/// current unless a request is in flight.
@visibleForTesting
bool dashboardAnswers(
  DashboardSummary data,
  DashboardDateFilterState filter, {
  required bool loading,
}) {
  final period = data.period;
  if (period == null || period.preset.isEmpty) return !loading;
  if (filter.isCustom) {
    return period.preset == 'custom' &&
        period.from == filter.fromApiString &&
        period.to == filter.toApiString;
  }
  return period.preset == filter.preset?.apiValue;
}

/// One dashboard section, dimmed while it shows another period's figures.
class _StaleFade extends StatelessWidget {
  const _StaleFade({required this.stale, required this.child});

  final bool stale;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: stale ? 0.45 : 1,
    duration: const Duration(milliseconds: 150),
    child: child,
  );
}

/// Under the date filter while the figures below are not the selected
/// period's: a thin progress bar while it loads, or what went wrong with a
/// retry.
class _PeriodStatus extends StatelessWidget {
  const _PeriodStatus({required this.loading, required this.onRetry});

  final bool loading;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (loading) {
      return Padding(
        key: const ValueKey('dashboardPeriodUpdating'),
        padding: const EdgeInsets.only(bottom: Space.md),
        child: Semantics(
          label: l10n.dashboardPeriodUpdating,
          child: const LinearProgressIndicator(minHeight: 2),
        ),
      );
    }
    final colors = AppColors.of(context);
    final theme = Theme.of(context);
    return Container(
      key: const ValueKey('dashboardPeriodFailed'),
      margin: const EdgeInsets.only(bottom: Space.md),
      padding: const EdgeInsetsDirectional.only(start: Space.md, end: Space.xs),
      decoration: BoxDecoration(
        color: colors.warningSurface,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: colors.warning.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.sm),
              child: Text(
                l10n.dashboardPeriodFailed,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.foreground,
                ),
              ),
            ),
          ),
          TextButton(
            key: const ValueKey('dashboardPeriodRetry'),
            onPressed: onRetry,
            child: Text(l10n.retryButton),
          ),
        ],
      ),
    );
  }
}

/// The signed-in employee's own performance.
///
/// Renders nothing until there is something to show. A brand-new account with
/// no replies, no hours and no orders would otherwise get a card of dashes that
/// reads as a bad review rather than an empty one.
class _MyPerformance extends ConsumerWidget {
  const _MyPerformance();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myPerformanceProvider);
    if (mine == null || !mine.hasActivity) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: Space.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(context.l10n.myLast14DaysTitle),
          PerformanceCard(row: mine, showIdentity: false),
        ],
      ),
    );
  }
}

/// Two columns on a phone, four on a tablet. The web grid's breakpoints do not
/// transfer — 4-up at 390pt would give each tile 90pt and clip every number.
class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 720 ? 4 : 2;
    final ratio = width < 360 ? 1.2 : 1.45;
    return GridView.count(
      crossAxisCount: columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: Space.md,
      mainAxisSpacing: Space.md,
      childAspectRatio: ratio,
      children: tiles,
    );
  }
}

class _ReviewCallout extends StatelessWidget {
  const _ReviewCallout({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    // Text in the theme's own foreground: the light tint's fixed black text
    // was unreadable once the banner follows dark mode.
    final ink = colors.foreground.withValues(alpha: 0.75);
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: colors.warningSurface,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: colors.warning.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, size: 20, color: colors.warning),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.reviewNeededMessage(count),
                  style: theme.textTheme.titleSmall?.copyWith(color: ink),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.reviewNeededDescription,
                  style: theme.textTheme.bodySmall,
                ),
                SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      elevation: 3,
                      shape: BeveledRectangleBorder(
                        side: BorderSide(color: ink),
                      ),
                      backgroundColor: colors.warningSurface,
                    ),
                    onPressed: () {
                      context.go('/inbox');
                    },
                    child: Text(
                      context.l10n.checkInboxButton,
                      style: TextStyle(color: ink),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentActivityCard extends StatelessWidget {
  const _RecentActivityCard({
    required this.conversations,
    required this.currentEmployeeId,
  });

  final List<Conversation> conversations;
  final int? currentEmployeeId;

  @override
  Widget build(BuildContext context) {
    if (conversations.isEmpty) {
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(Space.xl),
          child: Center(
            child: Text(
              context.l10n.noRecentActivityMessage,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < conversations.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 68),
            ConversationRow(
              conversation: conversations[i],
              currentEmployeeId: currentEmployeeId,
              onTap: () =>
                  context.push(Routes.conversation(conversations[i].id)),
            ),
          ],
        ],
      ),
    );
  }
}
