/// Analytics → Team workflow: the web's team-first workflow report
/// (`GET /api/dashboard/team-workflow/`), on the phone.
///
/// Shown only where the web shows it — the organization runs team-first
/// assignment and the employee holds `analytics.view` — so nobody else ever
/// sends the request. It reads the shared Analytics/Dashboard date range and
/// sends it exactly as the other dashboard reports do.
///
/// Every figure is the backend's. Nothing is counted from the conversations
/// the app has loaded: team ownership comes from the recorded team history,
/// which only the backend has.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api/api_exception.dart';
import '../../core/cache/cached_async_value.dart';
import '../../core/models/team_workflow.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/section_scaffold.dart';
import '../../core/widgets/states.dart';
import '../../l10n/l10n_extensions.dart';
import '../authentication/auth_controller.dart';
import '../dashboard/dashboard_cache.dart';
import '../dashboard/dashboard_date_filter_state.dart';
import '../directory/directory_providers.dart';

/// The section as the Analytics screen places it, leading space included, so
/// that when it is not shown it leaves no gap behind.
class TeamWorkflowSection extends ConsumerWidget {
  const TeamWorkflowSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!teamWorkflowAvailable(ref.watch(currentEmployeeProvider))) {
      return const SizedBox.shrink();
    }
    final report = ref.watch(teamWorkflowProvider);

    // 404 is the backend saying the organization is outside the team-first
    // rollout: there is no report to show, which is not an error the agent
    // can do anything about.
    final error = report.error;
    if (!report.hasValue && error is ApiException && error.isNotFound) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Space.xl),
        SectionHeading(context.l10n.teamWorkflowTitle),
        report.whenCached(
          loading: () => const Padding(
            padding: EdgeInsets.all(Space.xl),
            child: LoadingState(),
          ),
          onError: (error, _) => ErrorStateView(
            error: error,
            onRetry: () {
              ref
                  .read(dashboardCacheProvider)
                  .teamWorkflow
                  .invalidate(
                    dashboardTeamWorkflowKey(
                      ref.read(dashboardDateFilterProvider),
                    ),
                  );
              ref.invalidate(teamWorkflowProvider);
            },
          ),
          data: (data) => TeamWorkflowReportView(report: data),
        ),
      ],
    );
  }
}

/// One report, drawn. Takes the report rather than reading a provider, so it
/// renders the same for any report handed to it.
class TeamWorkflowReportView extends StatelessWidget {
  const TeamWorkflowReportView({required this.report, super.key});

  final TeamWorkflowReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final coverage = report.coverage;
    final historyFrom = coverage.historyFrom;

    final coverageLine = [
      if (coverage.complete)
        l10n.teamWorkflowCoverageComplete
      else
        l10n.teamWorkflowCoveragePartial(
          coverage.conversationsWithoutTeam,
          coverage.conversations,
          report.unknownTeamName,
        ),
      if (historyFrom != null)
        l10n.teamWorkflowHistoryFrom(
          DateFormat('d MMM y', l10n.localeName).format(historyFrom.toLocal()),
        ),
    ].join(' ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.teamWorkflowSubtitle,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
        const SizedBox(height: Space.xs),
        Text(
          coverageLine,
          style: theme.textTheme.labelSmall?.copyWith(color: muted),
        ),
        if (historyFrom == null) ...[
          const SizedBox(height: Space.md),
          _Note(l10n.teamWorkflowNoHistory),
        ],

        // A. Team performance.
        const SizedBox(height: Space.lg),
        _SubHeading(l10n.teamWorkflowTeamsTitle),
        if (report.teams.isEmpty)
          _Note(l10n.teamWorkflowEmpty)
        else
          for (final (i, row) in report.teams.indexed) ...[
            if (i > 0) const SizedBox(height: Space.sm),
            _TeamCard(
              key: ValueKey('team-workflow-team-${row.team.id ?? 'unknown'}'),
              row: row,
            ),
          ],

        // B. Channel to team.
        const SizedBox(height: Space.md),
        _Collapsible(
          storageKey: 'teamWorkflow.channels',
          title: l10n.teamWorkflowChannels,
          hint: l10n.teamWorkflowChannelsHint,
          children: [
            for (final channel in report.channels)
              _ChannelRow(channel: channel),
          ],
        ),

        // C. Markers used.
        const SizedBox(height: Space.md),
        _Collapsible(
          storageKey: 'teamWorkflow.markers',
          title: l10n.teamWorkflowMarkers,
          hint: l10n.teamWorkflowMarkersHint,
          children: [
            for (final marker in report.markers) _MarkerRow(marker: marker),
          ],
        ),

        // D. Handoffs between teams.
        const SizedBox(height: Space.md),
        _Collapsible(
          storageKey: 'teamWorkflow.transitions',
          title: l10n.teamWorkflowTransitions,
          children: [
            for (final transition in report.transitions)
              _TransitionRow(transition: transition),
          ],
        ),

        // E. Resolution.
        const SizedBox(height: Space.md),
        _Collapsible(
          storageKey: 'teamWorkflow.resolution',
          title: l10n.teamWorkflowResolution,
          header: _ResolutionTotals(resolution: report.resolution),
          hint: l10n.teamWorkflowResolutionHint,
          children: [
            for (final row in report.resolution.byTeam)
              _ListRow(leading: _TeamName(row.team), trailing: '${row.count}'),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// A. Team performance
// ---------------------------------------------------------------------------

class _TeamCard extends StatelessWidget {
  const _TeamCard({required this.row, super.key});

  final TeamWorkflowRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final team = row.team;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The "no recorded team" bucket is set apart the way the web
            // sets it apart: a muted badge rather than a team's name.
            if (team.isUnknown)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: StatusBadge(label: team.name),
              )
            else
              Text(
                team.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            const SizedBox(height: Space.sm),
            _MetricGrid(
              metrics: [
                (l10n.teamWorkflowReceived, row.received),
                (l10n.teamWorkflowReplied, row.replied),
                (l10n.teamWorkflowResolved, row.resolved),
                (l10n.teamWorkflowMarked, row.marked),
                (l10n.teamWorkflowTransferredAway, row.transferredAway),
                (l10n.teamWorkflowCustomers, row.customers),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Labelled counts, three to a row as on the web's narrow layout, all in one
/// row when there is room.
class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.metrics});

  final List<(String, int)> metrics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final perRow = constraints.maxWidth >= 560 ? metrics.length : 3;
        return Column(
          children: [
            for (var start = 0; start < metrics.length; start += perRow) ...[
              if (start > 0) const SizedBox(height: Space.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = start; i < start + perRow; i++)
                    Expanded(
                      child: i < metrics.length
                          ? _Metric(label: metrics[i].$1, value: metrics[i].$2)
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: Space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: Space.xxs),
          // A large count shrinks to its cell rather than breaking in two.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              '$value',
              maxLines: 1,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// B. Channel to team
// ---------------------------------------------------------------------------

class _ChannelRow extends StatelessWidget {
  const _ChannelRow({required this.channel});

  final WorkflowChannel channel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // The web names a channel by its connection's display name, falling back
    // to the provider.
    final name = channel.displayName.isNotEmpty
        ? channel.displayName
        : ConversationBadges.providerLabel(context, channel.provider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ListRow(
          leading: Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: '${channel.conversations}',
        ),
        if (channel.teams.isNotEmpty) ...[
          const SizedBox(height: Space.xs),
          Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            children: [
              for (final share in channel.teams)
                _TeamCountChip(team: share.team, count: share.count),
            ],
          ),
        ],
      ],
    );
  }
}

/// "team · count", the count kept whole however long the name.
class _TeamCountChip extends StatelessWidget {
  const _TeamCountChip({required this.team, required this.count});

  final WorkflowTeam team;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w600,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 3),
      decoration: BoxDecoration(
        // Muted for the "no recorded team" bucket, outlined for a team.
        color: team.isUnknown
            ? theme.colorScheme.surfaceContainerHighest
            : null,
        border: team.isUnknown
            ? null
            : Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              team.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          Text(' · $count', style: style),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// C. Markers used
// ---------------------------------------------------------------------------

class _MarkerRow extends StatelessWidget {
  const _MarkerRow({required this.marker});

  final WorkflowMarkerUsage marker;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: marker.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              TextSpan(
                text: ' · ${marker.team.name}',
                style: TextStyle(color: muted),
              ),
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: Space.xxs),
        // The web's "applied / conversations", with each number named.
        Text(
          '${l10n.teamWorkflowMarkerApplied(marker.applied)} · '
          '${l10n.channelConversationCount(marker.conversations)}',
          style: theme.textTheme.labelSmall?.copyWith(color: muted),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// D. Handoffs between teams
// ---------------------------------------------------------------------------

class _TransitionRow extends StatelessWidget {
  const _TransitionRow({required this.transition});

  final WorkflowTransition transition;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      label: context.l10n.teamWorkflowTransitionSemantics(
        transition.from.name,
        transition.to.name,
        transition.transfers,
      ),
      excludeSemantics: true,
      child: _ListRow(
        leading: Row(
          children: [
            Flexible(child: _TeamName(transition.from)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xs),
              // Points from the source to the destination in either reading
              // direction: `arrow_forward` mirrors under RTL.
              child: Icon(
                Icons.arrow_forward,
                size: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Flexible(child: _TeamName(transition.to)),
          ],
        ),
        trailing: '${transition.transfers}',
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// E. Resolution
// ---------------------------------------------------------------------------

class _ResolutionTotals extends StatelessWidget {
  const _ResolutionTotals({required this.resolution});

  final WorkflowResolution resolution;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: _MetricGrid(
        metrics: [
          (l10n.teamWorkflowResolved, resolution.resolved),
          (l10n.teamWorkflowUndone, resolution.undone),
          (l10n.teamWorkflowReopened, resolution.reopened),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared pieces
// ---------------------------------------------------------------------------

/// A subsection that folds away. Open to begin with, and it stays as the
/// agent left it while they scroll.
class _Collapsible extends StatelessWidget {
  const _Collapsible({
    required this.storageKey,
    required this.title,
    required this.children,
    this.hint,
    this.header,
  });

  final String storageKey;
  final String title;
  final String? hint;

  /// Shown above the hint, as the resolution totals are.
  final Widget? header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: PageStorageKey<String>(storageKey),
        initiallyExpanded: true,
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsetsDirectional.only(
          start: Space.lg,
          end: Space.sm,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          Space.lg,
          0,
          Space.lg,
          Space.lg,
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        title: Text(
          title.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            letterSpacing: 0.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        children: [
          if (header != null) ...[header!, const SizedBox(height: Space.sm)],
          if (hint != null) ...[
            Text(
              hint!,
              style: theme.textTheme.labelSmall?.copyWith(color: muted),
            ),
            const SizedBox(height: Space.sm),
          ],
          // The resolution totals are content of their own: an empty team
          // breakdown under them is not "nothing recorded".
          if (children.isEmpty && header == null)
            Text(
              context.l10n.teamWorkflowNothingRecorded,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            )
          else
            for (final (i, child) in children.indexed) ...[
              if (i > 0) const Divider(height: Space.lg),
              child,
            ],
        ],
      ),
    );
  }
}

/// A name on the start side, a count on the end side.
class _ListRow extends StatelessWidget {
  const _ListRow({required this.leading, required this.trailing});

  final Widget leading;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: leading),
        const SizedBox(width: Space.md),
        Text(
          trailing,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _TeamName extends StatelessWidget {
  const _TeamName(this.team);

  final WorkflowTeam team;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      team.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: team.isUnknown ? theme.colorScheme.onSurfaceVariant : null,
      ),
    );
  }
}

class _SubHeading extends StatelessWidget {
  const _SubHeading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          letterSpacing: 0.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// An empty or nothing-yet state, in the Analytics screen's own style.
class _Note extends StatelessWidget {
  const _Note(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: Center(
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ),
    );
  }
}
