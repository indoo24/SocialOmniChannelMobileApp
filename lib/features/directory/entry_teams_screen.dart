/// Incoming routing — which teams receive the conversations that start on
/// each connected account (its *receiving teams*), after the web's panel on
/// the Teams page.
///
/// Offered only where the web offers it: the organization is in the
/// team-first rollout (`/auth/me/`'s `team_first_assignment_enabled`) and
/// the employee holds `routing.manage`. Nothing here names an organization.
///
/// Everything shown is the server's (`GET /routing/entry-teams/`), in its
/// three states — set here, inherited from the channel's rule, not
/// configured — and nothing is ever filled in for an account the server
/// reports as not configured.
///
/// An account may feed several teams (each conversation still belongs to
/// one, the least-loaded staffed team of the set), so the teams are chips
/// that toggle, as on the web. The web saves on every tap; here the taps
/// build the account's new set and one Save sends it —
/// `PUT /routing/entry-teams/{connection_id}/` with `{team_ids}` — so a
/// phone's stray tap changes nothing, choosing three teams is one request,
/// an unchanged set sends none, and a refused save keeps what was chosen.
/// An empty set clears the setting made here: the account follows its
/// channel's rule again. Only where *new* conversations enter changes —
/// existing ones keep their team — and the screen says so.
library;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/directory.dart';
import '../../core/models/employee.dart';
import '../../core/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/states.dart';
import '../../l10n/l10n_extensions.dart';
import '../authentication/auth_controller.dart';
import '../messages/conversation_header.dart' show ConversationChannelChip;
import 'directory_providers.dart';

/// Whether this employee may see and change incoming routing: the web's own
/// test — `routing.manage` and the team-first rollout together.
final canManageEntryTeamsProvider = Provider<bool>((ref) {
  final employee = ref.watch(currentEmployeeProvider);
  return employee != null &&
      employee.teamFirstAssignmentEnabled &&
      employee.can(Perm.routingManage);
});

/// The incoming-routing rows. Auto-disposed: read fresh on every visit, and
/// never kept past the screen or the signed-in employee.
final entryTeamsProvider =
    AsyncNotifierProvider.autoDispose<
      EntryTeamsController,
      List<ConnectionRouting>
    >(EntryTeamsController.new);

class EntryTeamsController extends AsyncNotifier<List<ConnectionRouting>> {
  /// Bumped by every save, so a list read that started before one cannot
  /// put the row back as it was.
  int _generation = 0;

  @override
  Future<List<ConnectionRouting>> build() =>
      ref.watch(directoryRepositoryProvider).entryTeams();

  /// Saves [teamIds] as the complete set of teams account [connectionId]
  /// feeds (empty: follow the channel's rule again), shows the row the
  /// server answers with, then reads the whole list again — as the web does
  /// — along with the teams and their channel rules, which the save can
  /// change.
  Future<ConnectionRouting> setTeams(
    int connectionId,
    List<int> teamIds,
  ) async {
    final saved = await ref
        .read(directoryRepositoryProvider)
        .setEntryTeams(connectionId, teamIds: teamIds);
    if (!ref.mounted) return saved;
    final generation = ++_generation;
    final rows = state.value;
    if (rows != null) {
      state = AsyncData([
        for (final row in rows)
          row.channelConnectionId == connectionId ? saved : row,
      ]);
    }
    ref
      ..invalidate(teamsProvider)
      ..invalidate(routingResponsibilitiesProvider);
    _reloadQuietly(generation);
    return saved;
  }

  Future<void> _reloadQuietly(int generation) async {
    try {
      final rows = await ref.read(directoryRepositoryProvider).entryTeams();
      if (ref.mounted && generation == _generation) state = AsyncData(rows);
    } catch (_) {
      // The saved row is already shown; the next visit reads the rest.
    }
  }
}

/// The rows grouped by channel, channels by name; in each, live accounts
/// first, then by name — the web's order.
List<(String, List<ConnectionRouting>)> groupEntryTeams(
  List<ConnectionRouting> rows,
  String Function(String provider) providerLabel,
) {
  final byProvider = <String, List<ConnectionRouting>>{};
  for (final row in rows) {
    byProvider.putIfAbsent(row.provider, () => []).add(row);
  }
  for (final list in byProvider.values) {
    list.sort((a, b) {
      if (a.isLive != b.isLive) return a.isLive ? -1 : 1;
      return a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
    });
  }
  final providers = byProvider.keys.toList()
    ..sort((a, b) => providerLabel(a).compareTo(providerLabel(b)));
  return [for (final p in providers) (p, byProvider[p]!)];
}

/// Whether [selection] would leave account [row] routed as it is now: the
/// same teams, or — on an account that has no setting of its own — nothing
/// chosen, which is just "keep following the channel's rule".
bool entryTeamsUnchanged(ConnectionRouting row, Set<int> selection) =>
    setEquals(selection, row.selectableTeamIds) ||
    (!row.explicit && selection.isEmpty);

class EntryTeamsScreen extends ConsumerStatefulWidget {
  const EntryTeamsScreen({super.key});

  @override
  ConsumerState<EntryTeamsScreen> createState() => _EntryTeamsScreenState();
}

class _EntryTeamsScreenState extends ConsumerState<EntryTeamsScreen> {
  /// Per account, the set of teams being chosen and not saved yet. Kept
  /// through a refused save, so nothing chosen is lost.
  final _drafts = <int, Set<int>>{};

  /// Accounts whose save is out; their chips and Save wait for the answer.
  final _saving = <int>{};

  /// Per account, why its last save was refused.
  final _errors = <int, String>{};

  Set<int> _selectionOf(ConnectionRouting row) =>
      _drafts[row.channelConnectionId] ?? row.selectableTeamIds;

  bool _dirty(ConnectionRouting row) {
    final draft = _drafts[row.channelConnectionId];
    return draft != null && !entryTeamsUnchanged(row, draft);
  }

  void _toggle(ConnectionRouting row, int teamId) {
    final id = row.channelConnectionId;
    if (_saving.contains(id)) return;
    final inheritedOnly =
        !row.explicit && !_dirty(row) && row.selectableTeamIds.contains(teamId);
    final next = {..._selectionOf(row)};
    if (!next.remove(teamId)) next.add(teamId);
    setState(() {
      _errors.remove(id);
      if (entryTeamsUnchanged(row, next)) {
        _drafts.remove(id);
      } else {
        _drafts[id] = next;
      }
    });
    // Taking away the only team the channel's rule gives would still leave
    // the account on that rule: say so rather than seem to do nothing.
    if (inheritedOnly && !_drafts.containsKey(id)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.entryTeamsInheritedCaption)),
        );
    }
  }

  void _cancel(ConnectionRouting row) => setState(() {
    _drafts.remove(row.channelConnectionId);
    _errors.remove(row.channelConnectionId);
  });

  Future<void> _save(ConnectionRouting row) async {
    final id = row.channelConnectionId;
    final draft = _drafts[id];
    // Nothing changed, or this account's save is already out: no request.
    if (draft == null || !_dirty(row) || _saving.contains(id)) return;

    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final errorColor = Theme.of(context).colorScheme.error;
    setState(() {
      _saving.add(id);
      _errors.remove(id);
    });
    try {
      await ref
          .read(entryTeamsProvider.notifier)
          .setTeams(id, draft.toList());
      if (mounted) setState(() => _drafts.remove(id));
      messenger.showSnackBar(
        SnackBar(
          content: _TwoLines(
            title: l10n.entryTeamsSaved,
            body: l10n.entryTeamsNewOnly,
          ),
        ),
      );
    } on SessionExpiredException {
      // On its way back to sign-in already.
    } on RequestCancelledException {
      // Abandoned on purpose; the choice is still there to save.
    } on ApiException catch (error) {
      final reason = error.isForbidden
          ? l10n.entryTeamsForbidden
          : error.message.trim().isNotEmpty
          ? error.message
          : l10n.genericErrorFallbackMessage;
      if (mounted) setState(() => _errors[id] = reason);
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: errorColor,
          content: _TwoLines(title: l10n.entryTeamsSaveFailed, body: reason),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!ref.watch(canManageEntryTeamsProvider)) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.entryTeamsTitle)),
        body: EmptyState(
          key: const ValueKey('entryTeamsNotAvailable'),
          icon: Icons.lock_outline_rounded,
          title: l10n.entryTeamsNotAvailable,
        ),
      );
    }

    final async = ref.watch(entryTeamsProvider);
    final teams = ref.watch(teamsProvider);
    Future<void> refresh() async {
      ref
        ..invalidate(entryTeamsProvider)
        ..invalidate(teamsProvider);
      await ref.read(entryTeamsProvider.future);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.entryTeamsTitle)),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: async.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const Center(
            key: ValueKey('entryTeamsLoading'),
            child: LoadingState(),
          ),
          error: (error, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              Padding(
                padding: const EdgeInsets.all(Space.lg),
                child: _ErrorBlock(
                  error: error,
                  onRetry: () => ref.invalidate(entryTeamsProvider),
                ),
              ),
            ],
          ),
          data: (rows) => _EntryTeamsList(
            rows: rows,
            teams: teams,
            cardFor: (row) => _AccountCard(
              row: row,
              teams: teams,
              selection: _selectionOf(row),
              dirty: _dirty(row),
              saving: _saving.contains(row.channelConnectionId),
              error: _errors[row.channelConnectionId],
              onToggle: (teamId) => _toggle(row, teamId),
              onSave: () => _save(row),
              onCancel: () => _cancel(row),
              onRetryTeams: () => ref.invalidate(teamsProvider),
            ),
          ),
        ),
      ),
    );
  }
}

class _EntryTeamsList extends StatelessWidget {
  const _EntryTeamsList({
    required this.rows,
    required this.teams,
    required this.cardFor,
  });

  final List<ConnectionRouting> rows;
  final AsyncValue<List<Team>> teams;
  final Widget Function(ConnectionRouting row) cardFor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final isDark = theme.brightness == Brightness.dark;
    final groups = groupEntryTeams(
      rows,
      (p) => ConversationChannelChip.providerInfo(context, p, isDark).$3,
    );
    final notConfigured = rows
        .where((r) => r.source == EntryTeamSource.notConfigured)
        .length;

    return ListView(
      key: const ValueKey('entryTeamsList'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.md,
        Space.lg,
        Space.xxl,
      ),
      children: [
        // What this page changes, and what it never touches.
        Container(
          padding: const EdgeInsets.all(Space.md),
          decoration: BoxDecoration(
            color: colors.infoSurface,
            borderRadius: BorderRadius.circular(Radii.lg),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.alt_route_rounded, size: 18, color: colors.info),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.entryTeamsBody, style: theme.textTheme.bodySmall),
                    const SizedBox(height: Space.xs),
                    Text(
                      l10n.entryTeamsNewOnly,
                      key: const ValueKey('entryTeamsNewOnly'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (notConfigured > 0) ...[
          const SizedBox(height: Space.sm),
          Container(
            key: const ValueKey('entryTeamsNotConfiguredSummary'),
            padding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: Space.sm,
            ),
            decoration: BoxDecoration(
              color: colors.warningSurface,
              borderRadius: BorderRadius.circular(Radii.md),
              border: Border.all(color: colors.warning.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: colors.warning,
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: Text(
                    l10n.entryTeamsNotConfiguredCount(notConfigured),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Color.lerp(colors.warning, colors.foreground, 0.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Space.xxl),
            child: EmptyState(
              key: const ValueKey('entryTeamsEmpty'),
              icon: Icons.inbox_outlined,
              title: l10n.entryTeamsNoConnections,
            ),
          ),
        for (final (provider, accounts) in groups) ...[
          const SizedBox(height: Space.lg),
          _ProviderHeader(provider: provider, count: accounts.length),
          const SizedBox(height: Space.sm),
          for (final row in accounts)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: cardFor(row),
            ),
        ],
      ],
    );
  }
}

class _ProviderHeader extends StatelessWidget {
  const _ProviderHeader({required this.provider, required this.count});

  final String provider;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final (icon, color, label) = ConversationChannelChip.providerInfo(
      context,
      provider,
      theme.brightness == Brightness.dark,
    );
    return Semantics(
      header: true,
      child: Row(
        key: ValueKey('entryTeamsChannel_$provider'),
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: Space.xs + 2),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: Space.xs + 2),
          Text(
            '$count',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

/// One account: its channel, name and whether it is live; where its teams
/// come from; the teams as chips to toggle; what needs attention; and, once
/// the chosen teams differ from what is saved, Save and Cancel.
class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.row,
    required this.teams,
    required this.selection,
    required this.dirty,
    required this.saving,
    required this.error,
    required this.onToggle,
    required this.onSave,
    required this.onCancel,
    required this.onRetryTeams,
  });

  final ConnectionRouting row;
  final AsyncValue<List<Team>> teams;
  final Set<int> selection;
  final bool dirty;
  final bool saving;
  final String? error;
  final void Function(int teamId) onToggle;
  final VoidCallback onSave;
  final VoidCallback onCancel;
  final VoidCallback onRetryTeams;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final id = row.channelConnectionId;
    final name = row.displayName.trim().isEmpty ? '#$id' : row.displayName;
    final warningInk = Color.lerp(colors.warning, colors.foreground, 0.55)!;
    final (channelIcon, channelColor, channelLabel) =
        ConversationChannelChip.providerInfo(
          context,
          row.provider,
          theme.brightness == Brightness.dark,
        );

    final (sourceIcon, sourceLabel, sourceColor) = switch (row.source) {
      EntryTeamSource.explicit => (
        Icons.check_circle_outline_rounded,
        l10n.entryTeamsExplicit,
        colors.success,
      ),
      EntryTeamSource.inherited => (
        Icons.call_split_rounded,
        l10n.entryTeamsInherited,
        colors.mutedForeground,
      ),
      EntryTeamSource.notConfigured => (
        Icons.warning_amber_rounded,
        l10n.entryTeamsNotConfigured,
        colors.warning,
      ),
    };
    final sourceText = row.configured && row.teams.length > 1
        ? '$sourceLabel · ${l10n.entryTeamsTeamCount(row.teams.length)}'
        : sourceLabel;
    // The chips show the channel rule's teams, not this account's own.
    final showsInherited = row.source == EntryTeamSource.inherited && !dirty;
    final standIn = row.team;

    return Material(
      key: ValueKey('entryTeamCard_$id'),
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
        side: BorderSide(
          color: dirty
              ? colors.primary.withValues(alpha: 0.6)
              : row.source == EntryTeamSource.notConfigured
              ? colors.warning.withValues(alpha: 0.55)
              : colors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.md,
              Space.md,
              Space.md,
              Space.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Tooltip(
                      message: channelLabel,
                      child: Icon(channelIcon, size: 16, color: channelColor),
                    ),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Text(
                        name,
                        key: ValueKey('entryTeamAccount_$id'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.sm),
                    StatusBadge(
                      key: ValueKey('entryTeamLive_$id'),
                      label: row.isLive
                          ? l10n.entryTeamsLive
                          : l10n.entryTeamsNotLive,
                      tone: row.isLive ? BadgeTone.success : BadgeTone.neutral,
                      dense: true,
                      subtle: !row.isLive,
                    ),
                  ],
                ),
                const SizedBox(height: Space.xs),
                Row(
                  key: ValueKey('entryTeamSource_$id'),
                  children: [
                    Icon(sourceIcon, size: 14, color: sourceColor),
                    const SizedBox(width: Space.xs),
                    Flexible(
                      child: Text(
                        sourceText,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: row.source == EntryTeamSource.notConfigured
                              ? warningInk
                              : colors.mutedForeground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Space.md),
                Text(
                  l10n.entryTeamsReceivingTeams,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.mutedForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: Space.xs),
                _TeamChips(
                  row: row,
                  teams: teams,
                  selection: selection,
                  inherited: showsInherited,
                  enabled: !saving,
                  onToggle: onToggle,
                  onRetry: onRetryTeams,
                ),
                if (showsInherited) ...[
                  const SizedBox(height: Space.xs),
                  Text(
                    l10n.entryTeamsInheritedCaption,
                    key: ValueKey('entryTeamInheritedCaption_$id'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.mutedForeground,
                    ),
                  ),
                ],
                if (standIn != null && row.routableEmployeeCount == 0) ...[
                  const SizedBox(height: Space.sm),
                  _Attention(
                    key: ValueKey('entryTeamRoutableNone_$id'),
                    text: l10n.entryTeamsRoutableNone,
                    ink: warningInk,
                    icon: Icons.person_off_outlined,
                  ),
                ],
                if (row.source == EntryTeamSource.notConfigured) ...[
                  const SizedBox(height: Space.sm),
                  _Attention(
                    key: ValueKey('entryTeamNotConfiguredHint_$id'),
                    text: l10n.entryTeamsNotConfiguredHint(
                      standIn == null
                          ? l10n.entryTeamsNotConfigured
                          : standIn.name.trim().isEmpty
                          ? '#${standIn.id}'
                          : standIn.name,
                    ),
                    ink: warningInk,
                    icon: Icons.info_outline_rounded,
                  ),
                ],
                if (error != null) ...[
                  const SizedBox(height: Space.sm),
                  _Attention(
                    key: ValueKey('entryTeamError_$id'),
                    text: '${l10n.entryTeamsSaveFailed} $error',
                    ink: theme.colorScheme.error,
                    icon: Icons.error_outline_rounded,
                  ),
                ],
              ],
            ),
          ),
          if (dirty) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                Space.md,
                Space.xs,
                Space.sm,
                Space.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selection.isEmpty
                          ? l10n.entryTeamsInheritHint
                          : l10n.entryTeamsPendingCount(selection.length),
                      key: ValueKey('entryTeamPending_$id'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: Space.xs),
                  TextButton(
                    key: ValueKey('entryTeamCancel_$id'),
                    onPressed: saving ? null : onCancel,
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: Space.xs),
                  FilledButton(
                    key: ValueKey('entryTeamSave_$id'),
                    onPressed: saving ? null : onSave,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(72, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.md,
                      ),
                    ),
                    child: saving
                        ? const SizedBox(
                            key: ValueKey('entryTeamSaving'),
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(l10n.saveAction),
                  ),
                ],
              ),
            ),
          ],
          if (saving) const LinearProgressIndicator(minHeight: 2),
        ],
      ),
    );
  }
}

/// The teams an account can feed, as chips that wrap onto as many lines as
/// they need: every active team but the system one (which stands in on its
/// own and cannot be named), then any team the account still routes to that
/// is no longer offered — an archived one — so it can be seen and taken off.
class _TeamChips extends StatelessWidget {
  const _TeamChips({
    required this.row,
    required this.teams,
    required this.selection,
    required this.inherited,
    required this.enabled,
    required this.onToggle,
    required this.onRetry,
  });

  final ConnectionRouting row;
  final AsyncValue<List<Team>> teams;
  final Set<int> selection;

  /// The selected chips are the channel rule's, not this account's own.
  final bool inherited;
  final bool enabled;
  final void Function(int teamId) onToggle;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final id = row.channelConnectionId;
    return teams.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: Space.sm),
        child: LinearProgressIndicator(minHeight: 2),
      ),
      error: (_, _) => Row(
        children: [
          Expanded(
            child: Text(
              l10n.teamAssignLoadFailed,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.retryButton)),
        ],
      ),
      data: (all) {
        final offered = [
          for (final t in all)
            if (t.isActive && !t.isSystemDefault)
              (id: t.id, name: t.name, active: true),
        ];
        final offeredIds = {for (final t in offered) t.id};
        final extra = [
          for (final t in row.teams)
            if (!t.isSystemDefault && !offeredIds.contains(t.id))
              (id: t.id, name: t.name, active: t.isActive),
        ];
        final options = [...offered, ...extra];
        if (options.isEmpty) {
          return Text(
            l10n.teamAssignNoTeams,
            key: ValueKey('entryTeamNoTeams_$id'),
            style: theme.textTheme.bodySmall,
          );
        }
        return Wrap(
          key: ValueKey('entryTeamChips_$id'),
          spacing: Space.xs + 2,
          runSpacing: 0,
          children: [
            for (final team in options)
              _TeamChip(
                key: ValueKey('entryTeamChip_${id}_${team.id}'),
                name: team.name.trim().isEmpty ? '#${team.id}' : team.name,
                active: team.active,
                selected: selection.contains(team.id),
                inherited:
                    inherited && row.selectableTeamIds.contains(team.id),
                // Known to have nobody to give work to — only what the
                // server counted for a team the account feeds now.
                nobodyRoutable:
                    row.selectableTeamIds.contains(team.id) &&
                    row.routableByTeam[team.id] == 0,
                onTap: enabled ? () => onToggle(team.id) : null,
              ),
          ],
        );
      },
    );
  }
}

class _TeamChip extends StatelessWidget {
  const _TeamChip({
    required this.name,
    required this.active,
    required this.selected,
    required this.inherited,
    required this.nobodyRoutable,
    required this.onTap,
    super.key,
  });

  final String name;
  final bool active;
  final bool selected;
  final bool inherited;
  final bool nobodyRoutable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final accent = colors.primary;
    final label = active ? name : '$name · ${l10n.inactiveBadge}';
    final ink = selected ? accent : colors.mutedForeground;
    final tooltip = [
      if (selected)
        inherited
            ? l10n.entryTeamsInheritedChip(name)
            : l10n.entryTeamsSelectedChip(name),
      if (selected && nobodyRoutable) l10n.entryTeamsRoutableNone,
    ].join(' · ');

    return FilterChip(
      selected: selected,
      onSelected: onTap == null ? null : (_) => onTap!(),
      tooltip: tooltip.isEmpty ? null : tooltip,
      // A tick on what is chosen here; the channel-rule glyph on what the
      // rule chose.
      showCheckmark: selected && !inherited,
      checkmarkColor: accent,
      avatar: selected && inherited
          ? Icon(Icons.call_split_rounded, size: 15, color: accent)
          : null,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (selected && nobodyRoutable) ...[
            const SizedBox(width: Space.xs),
            Icon(
              Icons.warning_amber_rounded,
              size: 14,
              color: colors.warning,
            ),
          ],
        ],
      ),
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        color: ink,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      backgroundColor: colors.surface,
      selectedColor: accent.withValues(alpha: inherited ? 0.05 : 0.12),
      disabledColor: selected
          ? accent.withValues(alpha: 0.08)
          : colors.muted.withValues(alpha: 0.5),
      side: BorderSide(
        color: selected
            ? accent.withValues(alpha: inherited ? 0.4 : 1)
            : colors.border,
      ),
      shape: const StadiumBorder(),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _Attention extends StatelessWidget {
  const _Attention({
    required this.text,
    required this.ink,
    required this.icon,
    super.key,
  });

  final String text;
  final Color ink;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 1),
        child: Icon(icon, size: 14, color: ink),
      ),
      const SizedBox(width: Space.xs),
      Expanded(
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ink),
        ),
      ),
    ],
  );
}

/// A failed read: the web's words, the server's reason, and a retry.
class _ErrorBlock extends StatelessWidget {
  const _ErrorBlock({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final api = error is ApiException ? error as ApiException : null;
    final forbidden = api?.isForbidden ?? false;
    return Column(
      key: const ValueKey('entryTeamsError'),
      children: [
        const SizedBox(height: Space.xl),
        Icon(
          forbidden ? Icons.lock_outline_rounded : Icons.error_outline_rounded,
          size: 40,
          color: theme.colorScheme.error,
        ),
        const SizedBox(height: Space.md),
        Text(
          forbidden ? l10n.entryTeamsForbidden : l10n.entryTeamsLoadFailed,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        if (!forbidden && (api?.message.trim().isNotEmpty ?? false)) ...[
          const SizedBox(height: Space.sm),
          Text(
            api!.message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
        if (!forbidden) ...[
          const SizedBox(height: Space.lg),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(l10n.retryButton),
          ),
        ],
      ],
    );
  }
}

class _TwoLines extends StatelessWidget {
  const _TwoLines({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      if (body.trim().isNotEmpty) Text(body),
    ],
  );
}
