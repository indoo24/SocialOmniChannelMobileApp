/// Settings → More → Conversation states, after the web's page of the same
/// name (offered, as there, with `team.manage`).
///
///  * **Built-in states** (`GET|PATCH /conversation-states/system/`): hide or
///    show each in the status menus, rename it, restore its default name.
///    The PATCH carries the complete set each time — `hidden` the full list,
///    `labels` every name the organization has given — as the web does. A
///    hidden or renamed status keeps working everywhere else, and the server
///    refuses hiding the last way to finish or reopen a conversation.
///  * **Who may resolve** (`GET|PUT /conversation-states/resolve-policy/`),
///    in a team-first organization only, as on the web: the complete set of
///    owning teams whose conversations may be finished.
///  * **Your states** (`/conversation-states/`): the organization's own, with
///    how many conversations are in each (`…/distribution/`); add, rename and
///    recolour, archive (the API's delete — conversations in it keep it) and
///    restore. Its base status is fixed once it exists.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/conversation_state.dart';
import '../../core/models/employee.dart';
import '../../core/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/states.dart';
import '../../l10n/l10n_extensions.dart';
import '../authentication/auth_controller.dart';
import '../messages/conversation_markers.dart' show markerColor, markerInk;
import '../messages/custom_states.dart';

/// The organization's own states for this page — archived ones too when
/// asked. Auto-disposed: read fresh whenever the page opens.
final settingsCustomStatesProvider = FutureProvider.autoDispose
    .family<List<ConversationCustomState>, bool>((ref, includeArchived) {
      return ref
          .watch(directoryRepositoryProvider)
          .conversationStates(includeArchived: includeArchived);
    });

/// Every built-in status, whether it is offered and what it is called.
final systemStatesProvider =
    FutureProvider.autoDispose<List<SystemStateVisibility>>((ref) {
      return ref.watch(directoryRepositoryProvider).systemStates();
    });

/// How many conversations are in each of the organization's own states.
final customStateCountsProvider = FutureProvider.autoDispose<Map<int, int>>((
  ref,
) {
  return ref.watch(directoryRepositoryProvider).conversationStateCounts();
});

/// Which owning teams may finish a conversation.
final resolvePolicyProvider = FutureProvider.autoDispose<ResolvePolicy>((ref) {
  return ref.watch(directoryRepositoryProvider).resolvePolicy();
});

/// Why a change was refused, in the employee's terms.
String _reason(BuildContext context, ApiException error) {
  final l10n = context.l10n;
  if (error.isForbidden) return l10n.customStateForbidden;
  return error.message.trim().isNotEmpty
      ? error.message
      : l10n.customStateUpdateFailed;
}

void _say(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Theme.of(context).colorScheme.error : null,
      ),
    );
}

class ConversationStatesSettings extends ConsumerStatefulWidget {
  const ConversationStatesSettings({super.key});

  @override
  ConsumerState<ConversationStatesSettings> createState() =>
      _ConversationStatesSettingsState();
}

class _ConversationStatesSettingsState
    extends ConsumerState<ConversationStatesSettings> {
  bool _showArchived = false;

  /// Everything a change here can move, read again.
  void _refreshStates() {
    ref
      ..invalidate(settingsCustomStatesProvider)
      ..invalidate(customStateCountsProvider)
      // The conversation sheet's selector reads the same states.
      ..invalidate(conversationStatesProvider);
  }

  Future<void> _addState() async {
    final l10n = context.l10n;
    final created = await showCustomStateForm(
      context,
      createLabel: l10n.statesCreate,
    );
    if (created == null || !mounted) return;
    _refreshStates();
    _say(context, l10n.customStateSaved);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final teamFirst =
        ref.watch(currentEmployeeProvider)?.teamFirstAssignmentEnabled ??
        false;

    return RefreshIndicator(
      onRefresh: () async {
        _refreshStates();
        ref
          ..invalidate(systemStatesProvider)
          ..invalidate(resolvePolicyProvider);
        await ref.read(systemStatesProvider.future).catchError((_) => <SystemStateVisibility>[]);
      },
      child: ListView(
        key: const ValueKey('conversationStatesSettings'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          Space.lg,
          Space.lg,
          Space.lg,
          Space.xxl,
        ),
        children: [
          Text(
            l10n.customStateManageTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Space.xs),
          Text(
            l10n.statesLifecycleNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.mutedForeground,
            ),
          ),
          const SizedBox(height: Space.xxs),
          Text(
            l10n.customStateManageBody,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.mutedForeground,
            ),
          ),
          const SizedBox(height: Space.md),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              FilledButton.icon(
                key: const ValueKey('statesAdd'),
                onPressed: _addState,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.statesAddState),
              ),
              FilterChip(
                key: const ValueKey('statesShowArchived'),
                selected: _showArchived,
                showCheckmark: true,
                label: Text(l10n.statesShowArchived),
                onSelected: (value) => setState(() => _showArchived = value),
              ),
            ],
          ),
          const SizedBox(height: Space.xl),
          _GroupLabel(l10n.statesSystemSection),
          const _SystemStatesList(),
          if (teamFirst) ...[
            const SizedBox(height: Space.xl),
            _GroupLabel(l10n.statesResolveSection),
            const _ResolvePolicySection(),
          ],
          const SizedBox(height: Space.xl),
          _GroupLabel(l10n.statesCustomSection),
          _CustomStatesList(
            includeArchived: _showArchived,
            onChanged: _refreshStates,
          ),
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.sm),
    child: Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: AppColors.of(context).mutedForeground,
        letterSpacing: 0.6,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// A row of this page: a quiet bordered surface.
class _RowCard extends StatelessWidget {
  const _RowCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: Space.sm),
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.md,
        Space.sm,
        Space.xs,
        Space.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: colors.border),
      ),
      child: child,
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.xs),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: AppColors.of(context).mutedForeground,
        fontSize: 11.5,
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Built-in states
// ---------------------------------------------------------------------------

/// What a built-in state is called here: the organization's own name for it
/// when it gave one, otherwise the app's own name for that status, in the
/// reader's language — the name every status menu and badge in the app uses,
/// so this page and the rest of the app agree.
String _systemName(BuildContext context, SystemStateVisibility state) =>
    state.customLabel.trim().isNotEmpty
    ? state.customLabel.trim()
    : ConversationBadges.status(context, state.status).$1;

class _SystemStatesList extends ConsumerStatefulWidget {
  const _SystemStatesList();

  @override
  ConsumerState<_SystemStatesList> createState() => _SystemStatesListState();
}

class _SystemStatesListState extends ConsumerState<_SystemStatesList> {
  bool _saving = false;
  String? _error;

  Future<void> _patch({List<String>? hidden, Map<String, String>? labels}) async {
    if (_saving) return;
    final l10n = context.l10n;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(directoryRepositoryProvider)
          .updateSystemStates(hidden: hidden, labels: labels);
      ref.invalidate(systemStatesProvider);
      if (mounted) _say(context, l10n.customStateSaved);
    } on SessionExpiredException {
      // On its way back to sign-in already.
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = _reason(context, error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// The complete hidden set, with [status] shown or hidden.
  void _toggle(List<SystemStateVisibility> all, SystemStateVisibility state) {
    final hidden = {
      for (final s in all)
        if (!s.isVisible) s.status,
    };
    if (state.isVisible) {
      hidden.add(state.status);
    } else {
      hidden.remove(state.status);
    }
    _patch(hidden: hidden.toList());
  }

  /// The complete names map, with [status] renamed (empty: the default).
  void _rename(
    List<SystemStateVisibility> all,
    SystemStateVisibility state,
    String name,
  ) {
    final labels = {
      for (final s in all)
        if (s.customLabel.trim().isNotEmpty) s.status: s.customLabel,
    };
    labels[state.status] = name.trim();
    _patch(labels: labels);
  }

  Future<void> _askName(
    List<SystemStateVisibility> all,
    SystemStateVisibility state,
  ) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(state: state),
    );
    if (name != null && mounted) _rename(all, state, name);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final async = ref.watch(systemStatesProvider);

    return async.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      loading: () => const Padding(
        padding: EdgeInsets.all(Space.lg),
        child: LoadingState(),
      ),
      error: (error, _) => ErrorStateView(
        error: error,
        onRetry: () => ref.invalidate(systemStatesProvider),
      ),
      data: (all) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final state in all)
            _RowCard(
              key: ValueKey('systemState_${state.status}'),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: Space.xs + 2,
                      runSpacing: Space.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge(
                          label: _systemName(context, state),
                          tone: ConversationBadges.status(
                            context,
                            state.status,
                          ).$2,
                          dense: true,
                        ),
                        if (state.customLabel.trim().isNotEmpty)
                          Text(
                            l10n.statesDefaultName(
                              ConversationBadges.status(
                                context,
                                state.status,
                              ).$1,
                            ),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.mutedForeground,
                            ),
                          ),
                        if (!state.isVisible)
                          StatusBadge(
                            key: ValueKey('systemStateHidden_${state.status}'),
                            label: l10n.statesHidden,
                            dense: true,
                            subtle: true,
                          ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    key: ValueKey('systemStateMenu_${state.status}'),
                    enabled: !_saving,
                    tooltip: l10n.moreActionsTooltip,
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (action) => switch (action) {
                      'rename' => _askName(all, state),
                      'default' => _rename(all, state, ''),
                      _ => _toggle(all, state),
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'rename',
                        child: Text(l10n.statesRename),
                      ),
                      if (state.customLabel.trim().isNotEmpty)
                        PopupMenuItem(
                          value: 'default',
                          child: Text(l10n.statesRestoreDefaultName),
                        ),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(
                          state.isVisible ? l10n.statesHide : l10n.statesShow,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          if (_saving) const LinearProgressIndicator(minHeight: 2),
          if (_error != null) ...[
            const SizedBox(height: Space.sm),
            InlineError(
              key: const ValueKey('systemStatesError'),
              message: _error!,
            ),
          ],
          _Note(l10n.statesSystemExplained),
          _Note(l10n.statesRenameExplained),
        ],
      ),
    );
  }
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.state});

  final SystemStateVisibility state;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _name = TextEditingController(text: widget.state.customLabel);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = _systemName(context, widget.state);
    return AlertDialog(
      key: const ValueKey('systemStateRenameDialog'),
      title: Text(l10n.statesRenameTitle(current)),
      content: TextField(
        key: const ValueKey('systemStateRenameField'),
        controller: _name,
        autofocus: true,
        maxLength: 80,
        decoration: InputDecoration(
          labelText: l10n.customStateName,
          hintText: ConversationBadges.status(
            context,
            widget.state.status,
          ).$1,
        ),
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey('systemStateRenameSave'),
          onPressed: () => Navigator.of(context).pop(_name.text),
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Who may resolve
// ---------------------------------------------------------------------------

class _ResolvePolicySection extends ConsumerStatefulWidget {
  const _ResolvePolicySection();

  @override
  ConsumerState<_ResolvePolicySection> createState() =>
      _ResolvePolicySectionState();
}

class _ResolvePolicySectionState extends ConsumerState<_ResolvePolicySection> {
  bool _saving = false;
  String? _error;

  Future<void> _save(Set<int> allowed) async {
    if (_saving) return;
    final l10n = context.l10n;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(directoryRepositoryProvider)
          .setResolvePolicy(allowed.toList());
      ref.invalidate(resolvePolicyProvider);
      if (mounted) _say(context, l10n.customStateSaved);
    } on SessionExpiredException {
      // On its way back to sign-in already.
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = _reason(context, error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final canManage = ref.watch(canProvider(Perm.teamManage));
    final async = ref.watch(resolvePolicyProvider);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: colors.mutedForeground,
    );

    return async.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      loading: () => const Padding(
        padding: EdgeInsets.all(Space.lg),
        child: LoadingState(),
      ),
      error: (error, _) => ErrorStateView(
        error: error,
        onRetry: () => ref.invalidate(resolvePolicyProvider),
      ),
      data: (policy) => Column(
        key: const ValueKey('resolvePolicy'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.statesResolveBody, style: muted),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.xs + 2,
            runSpacing: Space.xs,
            children: [
              for (final team in policy.teams)
                FilterChip(
                  key: ValueKey('resolveTeam_${team.id}'),
                  selected: policy.allowedTeamIds.contains(team.id),
                  onSelected: !canManage || _saving
                      ? null
                      : (on) {
                          final next = {...policy.allowedTeamIds};
                          if (on) {
                            next.add(team.id);
                          } else {
                            next.remove(team.id);
                          }
                          _save(next);
                        },
                  label: Text(
                    [
                      team.name,
                      // Not "Global · Global" when that is its name.
                      if (team.isSystemDefault &&
                          team.name.trim().toLowerCase() !=
                              l10n.statesResolveGlobalTeam.toLowerCase())
                        l10n.statesResolveGlobalTeam,
                      if (!team.isActive) l10n.statesResolveArchivedTeam,
                    ].join(' · '),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Space.sm),
          if (policy.restricted)
            Row(
              children: [
                Expanded(
                  child: Text(l10n.statesResolveRestrictedBody, style: muted),
                ),
                if (canManage)
                  TextButton(
                    key: const ValueKey('resolveClear'),
                    onPressed: _saving ? null : () => _save(const {}),
                    child: Text(l10n.statesResolveClear),
                  ),
              ],
            )
          else
            Wrap(
              spacing: Space.xs + 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusBadge(
                  label: l10n.statesResolveNoRestriction,
                  dense: true,
                  subtle: true,
                ),
                Text(l10n.statesResolveNoRestrictionBody, style: muted),
              ],
            ),
          if (_saving) ...[
            const SizedBox(height: Space.sm),
            const LinearProgressIndicator(minHeight: 2),
          ],
          if (_error != null) ...[
            const SizedBox(height: Space.sm),
            InlineError(
              key: const ValueKey('resolvePolicyError'),
              message: _error!,
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Your states
// ---------------------------------------------------------------------------

class _CustomStatesList extends ConsumerStatefulWidget {
  const _CustomStatesList({
    required this.includeArchived,
    required this.onChanged,
  });

  final bool includeArchived;
  final VoidCallback onChanged;

  @override
  ConsumerState<_CustomStatesList> createState() => _CustomStatesListState();
}

class _CustomStatesListState extends ConsumerState<_CustomStatesList> {
  /// The state a request is out for.
  int? _busy;

  Future<void> _run(
    ConversationCustomState state,
    Future<void> Function() action,
    String done,
  ) async {
    if (_busy != null) return;
    setState(() => _busy = state.id);
    try {
      await action();
      widget.onChanged();
      if (mounted) _say(context, done);
    } on SessionExpiredException {
      // On its way back to sign-in already.
    } on ApiException catch (error) {
      if (mounted) _say(context, _reason(context, error), error: true);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _edit(ConversationCustomState state) async {
    final l10n = context.l10n;
    final saved = await showCustomStateForm(context, editing: state);
    if (saved == null || !mounted) return;
    widget.onChanged();
    _say(context, l10n.customStateSaved);
  }

  Future<void> _archive(ConversationCustomState state, int count) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('stateArchiveDialog'),
        title: Text(l10n.customStateArchiveTitle(state.label)),
        content: Text(
          [
            l10n.customStateArchiveExplained,
            if (count > 0) l10n.customStateInUse(count),
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('stateArchiveConfirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.customStateArchive),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(
      state,
      () => ref.read(directoryRepositoryProvider).archiveConversationState(
        state.id,
      ),
      l10n.customStateArchived,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final async = ref.watch(
      settingsCustomStatesProvider(widget.includeArchived),
    );
    final counts =
        ref.watch(customStateCountsProvider).value ?? const <int, int>{};

    return async.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      loading: () => const Padding(
        padding: EdgeInsets.all(Space.lg),
        child: LoadingState(),
      ),
      error: (error, _) => ErrorStateView(
        error: error,
        onRetry: () => ref.invalidate(settingsCustomStatesProvider),
      ),
      data: (states) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (states.isEmpty)
            Container(
              key: const ValueKey('customStatesEmpty'),
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.xl,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radii.lg),
                border: Border.all(color: colors.border),
              ),
              child: Text(
                l10n.statesEmpty,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.mutedForeground,
                ),
              ),
            ),
          for (final state in states)
            _RowCard(
              key: ValueKey('customStateSetting_${state.id}'),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: Space.xs + 2,
                      runSpacing: Space.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _StateChip(state: state),
                        StatusBadge(
                          label: ConversationBadges.status(
                            context,
                            state.baseStatus,
                          ).$1,
                          tone: ConversationBadges.status(
                            context,
                            state.baseStatus,
                          ).$2,
                          dense: true,
                          subtle: true,
                        ),
                        Text(
                          l10n.customStateInUse(counts[state.id] ?? 0),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.mutedForeground,
                          ),
                        ),
                        if (!state.isActive)
                          StatusBadge(
                            key: ValueKey('customStateArchived_${state.id}'),
                            label: l10n.statesArchived,
                            tone: BadgeTone.warning,
                            dense: true,
                          ),
                      ],
                    ),
                  ),
                  if (_busy == state.id)
                    const Padding(
                      padding: EdgeInsets.all(Space.md),
                      child: SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (state.isActive)
                    PopupMenuButton<String>(
                      key: ValueKey('customStateMenu_${state.id}'),
                      enabled: _busy == null,
                      tooltip: l10n.moreActionsTooltip,
                      icon: const Icon(Icons.more_vert_rounded),
                      onSelected: (action) => action == 'edit'
                          ? _edit(state)
                          : _archive(state, counts[state.id] ?? 0),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(l10n.statesRename),
                        ),
                        PopupMenuItem(
                          value: 'archive',
                          child: Text(l10n.customStateArchive),
                        ),
                      ],
                    )
                  else
                    TextButton(
                      key: ValueKey('customStateRestore_${state.id}'),
                      onPressed: _busy == null
                          ? () => _run(
                              state,
                              () => ref
                                  .read(directoryRepositoryProvider)
                                  .restoreConversationState(state.id),
                              l10n.customStateSaved,
                            )
                          : null,
                      child: Text(l10n.statesRestore),
                    ),
                ],
              ),
            ),
          _Note(l10n.customStateArchiveExplained),
        ],
      ),
    );
  }
}

/// A state's own word in its own colour.
class _StateChip extends StatelessWidget {
  const _StateChip({required this.state});

  final ConversationCustomState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final base = markerColor(state.color, colors.primary);
    final fill = base.withValues(alpha: 0.1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 2),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: base.withValues(alpha: 0.33)),
      ),
      child: Text(
        state.label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: markerInk(
            base,
            Color.alphaBlend(fill, colors.surface),
            colors.foreground,
          ),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
