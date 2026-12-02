/// Settings → More → Team markers: the organization's marker vocabulary,
/// after the web's "Team labels" section — offered, as there, while the
/// organization uses markers (`conversation_markers_enabled`) to employees
/// with `team.manage`.
///
/// `/conversation-markers/`: the organization's own markers ("Everyone")
/// first, then each team's. Add one — for everyone or for one team, chosen
/// when it is made — rename and recolour it, make it its team's main
/// conversation button, archive it (the API's delete: conversations wearing
/// it keep it) and restore it. A marker of one team needs authority over
/// that team as well; the server decides, and its refusal is shown.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/conversation_marker.dart';
import '../../core/models/conversation_state.dart' show customStateColors;
import '../../core/models/employee.dart';
import '../../core/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/states.dart';
import '../../l10n/l10n_extensions.dart';
import '../authentication/auth_controller.dart';
import '../directory/directory_providers.dart';
import '../messages/conversation_markers.dart' show markerColor, markerInk;
import '../messages/custom_states.dart' show ColorSwatchPicker;

/// The marker vocabulary — archived ones too when asked. Auto-disposed:
/// read fresh whenever the page opens.
final markerDefinitionsProvider = FutureProvider.autoDispose
    .family<List<ConversationMarker>, bool>((ref, includeArchived) {
      return ref
          .watch(directoryRepositoryProvider)
          .markerDefinitions(includeArchived: includeArchived);
    });

/// A new marker's colour until another is chosen — the web's.
const _defaultMarkerColor = '#64748b';

/// Why a marker change was refused: the field the server named, else its
/// message — as the web reads it.
String _markerError(BuildContext context, ApiException error) {
  final l10n = context.l10n;
  if (error.isForbidden) return l10n.markersForbidden;
  for (final field in ['label', 'team', 'color', 'detail']) {
    final message = error.fieldError(field);
    if (message != null && message.trim().isNotEmpty) return message;
  }
  return error.message.trim().isNotEmpty ? error.message : l10n.markersFailed;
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

class TeamMarkersSettings extends ConsumerStatefulWidget {
  const TeamMarkersSettings({super.key});

  @override
  ConsumerState<TeamMarkersSettings> createState() =>
      _TeamMarkersSettingsState();
}

class _TeamMarkersSettingsState extends ConsumerState<TeamMarkersSettings> {
  bool _showArchived = false;

  /// The marker a request is out for.
  int? _busy;

  void _refresh() => ref.invalidate(markerDefinitionsProvider);

  Future<void> _openForm({ConversationMarker? editing}) async {
    final l10n = context.l10n;
    final saved = await showMarkerForm(context, editing: editing);
    if (saved == null || !mounted) return;
    _refresh();
    _say(context, editing == null ? l10n.markersCreated : l10n.markersUpdated);
  }

  Future<void> _run(
    ConversationMarker marker,
    Future<void> Function() action,
    String done,
  ) async {
    if (_busy != null) return;
    setState(() => _busy = marker.id);
    try {
      await action();
      _refresh();
      if (mounted) _say(context, done);
    } on SessionExpiredException {
      // On its way back to sign-in already.
    } on ApiException catch (error) {
      if (mounted) _say(context, _markerError(context, error), error: true);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _archive(ConversationMarker marker) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('markerArchiveDialog'),
        title: Text(l10n.customStateArchiveTitle(marker.label)),
        content: Text(
          [
            l10n.markersArchivedNote,
            if (marker.assignmentCount > 0)
              l10n.markersInUse(marker.assignmentCount),
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('markerArchiveConfirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.customStateArchive),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(
      marker,
      () => ref.read(directoryRepositoryProvider).archiveMarkerDefinition(
        marker.id,
      ),
      l10n.markersArchivedToast,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final canManage = ref.watch(canProvider(Perm.teamManage));
    final async = ref.watch(markerDefinitionsProvider(_showArchived));

    return RefreshIndicator(
      onRefresh: () async {
        _refresh();
        await ref
            .read(markerDefinitionsProvider(_showArchived).future)
            .catchError((_) => <ConversationMarker>[]);
      },
      child: ListView(
        key: const ValueKey('teamMarkersSettings'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          Space.lg,
          Space.lg,
          Space.lg,
          Space.xxl,
        ),
        children: [
          Text(
            l10n.moreTabTeamMarkers,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: Space.xs),
          Text(
            l10n.markersSectionHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.mutedForeground,
            ),
          ),
          const SizedBox(height: Space.md),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              if (canManage)
                FilledButton.icon(
                  key: const ValueKey('markersAdd'),
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l10n.markersAdd),
                ),
              FilterChip(
                key: const ValueKey('markersShowArchived'),
                selected: _showArchived,
                showCheckmark: true,
                label: Text(l10n.markersShowArchived),
                onSelected: (value) => setState(() => _showArchived = value),
              ),
            ],
          ),
          if (_showArchived) ...[
            const SizedBox(height: Space.sm),
            Text(
              l10n.markersArchivedNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.mutedForeground,
              ),
            ),
          ],
          const SizedBox(height: Space.lg),
          async.when(
            skipLoadingOnRefresh: true,
            skipLoadingOnReload: true,
            loading: () => const Padding(
              padding: EdgeInsets.all(Space.xl),
              child: LoadingState(),
            ),
            error: (error, _) => ErrorStateView(
              error: error,
              onRetry: _refresh,
            ),
            data: (markers) {
              if (markers.isEmpty) {
                return Container(
                  key: const ValueKey('markersEmpty'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.md,
                    vertical: Space.xl,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Radii.lg),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.markersEmpty,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: Space.xs),
                      Text(
                        l10n.markersEmptyHint,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                );
              }
              // The web's grouping: Everyone's first, then each team's, in
              // the order the server lists them.
              final global = [
                for (final m in markers)
                  if (m.scope == markerScopeOrganization) m,
              ];
              final teams = <int, List<ConversationMarker>>{};
              for (final m in markers) {
                if (m.scope != markerScopeTeam || m.teamId == null) continue;
                teams.putIfAbsent(m.teamId!, () => []).add(m);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (global.isNotEmpty)
                    _MarkerGroup(
                      key: const ValueKey('markerGroup_everyone'),
                      heading: l10n.markersEveryone,
                      markers: global,
                      canManage: canManage,
                      busy: _busy,
                      onEdit: (m) => _openForm(editing: m),
                      onArchive: _archive,
                      onRestore: (m) => _run(
                        m,
                        () => ref
                            .read(directoryRepositoryProvider)
                            .restoreMarkerDefinition(m.id),
                        l10n.markersRestoredToast,
                      ),
                    ),
                  for (final entry in teams.entries)
                    _MarkerGroup(
                      key: ValueKey('markerGroup_${entry.key}'),
                      heading: entry.value.first.teamName.trim().isEmpty
                          ? '#${entry.key}'
                          : entry.value.first.teamName,
                      markers: entry.value,
                      canManage: canManage,
                      busy: _busy,
                      onEdit: (m) => _openForm(editing: m),
                      onArchive: _archive,
                      onRestore: (m) => _run(
                        m,
                        () => ref
                            .read(directoryRepositoryProvider)
                            .restoreMarkerDefinition(m.id),
                        l10n.markersRestoredToast,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MarkerGroup extends StatelessWidget {
  const _MarkerGroup({
    required this.heading,
    required this.markers,
    required this.canManage,
    required this.busy,
    required this.onEdit,
    required this.onArchive,
    required this.onRestore,
    super.key,
  });

  final String heading;
  final List<ConversationMarker> markers;
  final bool canManage;
  final int? busy;
  final void Function(ConversationMarker) onEdit;
  final void Function(ConversationMarker) onArchive;
  final void Function(ConversationMarker) onRestore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: Text(
              heading.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.mutedForeground,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final marker in markers)
            Container(
              key: ValueKey('markerSetting_${marker.id}'),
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
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: markerColor(marker.color, colors.primary),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          marker.label,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: marker.isActive
                                ? colors.foreground
                                : colors.mutedForeground,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Wrap(
                          spacing: Space.xs + 2,
                          runSpacing: Space.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (marker.isPrimary)
                              StatusBadge(
                                key: ValueKey('markerPrimary_${marker.id}'),
                                label: l10n.markersPrimaryBadge,
                                tone: BadgeTone.info,
                                dense: true,
                              ),
                            if (!marker.isActive)
                              StatusBadge(
                                key: ValueKey('markerArchived_${marker.id}'),
                                label: l10n.statesArchived,
                                tone: BadgeTone.warning,
                                dense: true,
                              ),
                            Text(
                              marker.assignmentCount > 0
                                  ? l10n.markersInUse(marker.assignmentCount)
                                  : l10n.markersInUseNone,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (busy == marker.id)
                    const Padding(
                      padding: EdgeInsets.all(Space.md),
                      child: SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (canManage && marker.isActive)
                    PopupMenuButton<String>(
                      key: ValueKey('markerMenu_${marker.id}'),
                      enabled: busy == null,
                      tooltip: l10n.moreActionsTooltip,
                      icon: const Icon(Icons.more_vert_rounded),
                      onSelected: (action) => action == 'edit'
                          ? onEdit(marker)
                          : onArchive(marker),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(l10n.customStateEditAction),
                        ),
                        PopupMenuItem(
                          value: 'archive',
                          child: Text(l10n.customStateArchive),
                        ),
                      ],
                    )
                  else if (canManage)
                    TextButton(
                      key: ValueKey('markerRestore_${marker.id}'),
                      onPressed: busy == null ? () => onRestore(marker) : null,
                      child: Text(l10n.statesRestore),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The marker form: a new marker, or — with [editing] — the same form to
/// rename and recolour one and change whether it is the main button. Who
/// uses it (everyone or one team) is chosen when it is made, as on the web.
/// Resolves to the marker the server answered with, or null when cancelled.
Future<ConversationMarker?> showMarkerForm(
  BuildContext context, {
  ConversationMarker? editing,
}) {
  return showModalBottomSheet<ConversationMarker>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _MarkerForm(editing: editing),
  );
}

class _MarkerForm extends ConsumerStatefulWidget {
  const _MarkerForm({this.editing});

  final ConversationMarker? editing;

  @override
  ConsumerState<_MarkerForm> createState() => _MarkerFormState();
}

class _MarkerFormState extends ConsumerState<_MarkerForm> {
  late final _name = TextEditingController(text: widget.editing?.label ?? '');
  late String _color = _initialColor();
  late bool _forTeam = widget.editing?.isTeamScoped ?? false;
  late int? _teamId = widget.editing?.teamId;
  late bool _primary = widget.editing?.isPrimary ?? false;
  bool _submitting = false;
  String? _nameError;
  String? _teamError;
  String? _error;

  bool get _editing => widget.editing != null;

  String _initialColor() {
    final existing = widget.editing?.color.trim().toLowerCase() ?? '';
    return existing.isEmpty ? _defaultMarkerColor : existing;
  }

  List<String> get _palette => [
    if (!customStateColors.contains(_color)) _color,
    ...customStateColors,
  ];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final l10n = context.l10n;
    final label = _name.text.trim();
    setState(() {
      _nameError = label.isEmpty ? l10n.markersNameRequired : null;
      _teamError = !_editing && _forTeam && _teamId == null
          ? l10n.markersTeamRequired
          : null;
      _error = null;
    });
    if (_nameError != null || _teamError != null) return;

    setState(() => _submitting = true);
    final repository = ref.read(directoryRepositoryProvider);
    try {
      final saved = _editing
          ? await repository.updateMarkerDefinition(
              widget.editing!.id,
              label: label,
              color: _color,
              isPrimary: _primary,
            )
          : await repository.createMarkerDefinition(
              label: label,
              color: _color,
              teamId: _forTeam ? _teamId : null,
              isPrimary: _primary,
            );
      if (mounted) Navigator.of(context).pop(saved);
    } on SessionExpiredException {
      // On its way back to sign-in already.
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = _markerError(context, error));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final base = markerColor(_color, colors.primary);
    final tint = base.withValues(alpha: 0.1);
    final preview = _name.text.trim().isEmpty
        ? l10n.markersNamePlaceholder
        : _name.text.trim();
    final teams = ref.watch(teamsProvider);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        key: const ValueKey('markerForm'),
        padding: const EdgeInsets.fromLTRB(
          Space.lg,
          0,
          Space.lg,
          Space.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _editing ? l10n.markersEditTitle : l10n.markersCreateTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (!_editing) ...[
              const SizedBox(height: Space.xs),
              Text(
                l10n.markersCreateBody,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.mutedForeground,
                ),
              ),
            ],
            const SizedBox(height: Space.lg),
            Text(l10n.customStateName, style: theme.textTheme.labelLarge),
            const SizedBox(height: Space.xs),
            TextField(
              key: const ValueKey('markerNameField'),
              controller: _name,
              autofocus: !_editing,
              enabled: !_submitting,
              maxLength: 80,
              onChanged: (_) => setState(() => _nameError = null),
              decoration: InputDecoration(
                hintText: l10n.markersNamePlaceholder,
                errorText: _nameError,
                isDense: true,
              ),
            ),
            if (!_editing) ...[
              const SizedBox(height: Space.sm),
              Text(l10n.markersScopeLabel, style: theme.textTheme.labelLarge),
              const SizedBox(height: Space.xs),
              SegmentedButton<bool>(
                key: const ValueKey('markerScope'),
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.groups_outlined, size: 18),
                    label: Text(l10n.markersEveryone),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.group_work_outlined, size: 18),
                    label: Text(l10n.markersScopeTeam),
                  ),
                ],
                selected: {_forTeam},
                onSelectionChanged: _submitting
                    ? null
                    : (value) => setState(() {
                        _forTeam = value.first;
                        _teamId = null;
                        _teamError = null;
                      }),
              ),
              if (_forTeam) ...[
                const SizedBox(height: Space.md),
                Text(
                  l10n.teamAssignTeamLabel,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: Space.xs),
                teams.when(
                  loading: () => const LinearProgressIndicator(minHeight: 2),
                  error: (error, _) => Text(
                    l10n.teamAssignLoadFailed,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                  data: (all) {
                    final active = [
                      for (final t in all)
                        if (t.isActive) t,
                    ];
                    if (active.isEmpty) {
                      return Text(
                        l10n.markersNoTeamsForScope,
                        style: theme.textTheme.bodySmall,
                      );
                    }
                    return DropdownButtonFormField<int>(
                      key: const ValueKey('markerTeamField'),
                      initialValue: _teamId,
                      isExpanded: true,
                      hint: Text(l10n.markersTeamPlaceholder),
                      decoration: InputDecoration(
                        isDense: true,
                        errorText: _teamError,
                      ),
                      items: [
                        for (final team in active)
                          DropdownMenuItem(
                            value: team.id,
                            child: Text(
                              team.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: _submitting
                          ? null
                          : (value) => setState(() {
                              _teamId = value;
                              _teamError = null;
                            }),
                    );
                  },
                ),
              ],
            ],
            const SizedBox(height: Space.lg),
            Text(l10n.customStateColor, style: theme.textTheme.labelLarge),
            const SizedBox(height: Space.sm),
            ColorSwatchPicker(
              colors: _palette,
              selected: _color,
              keyPrefix: 'markerColor_',
              onSelected: _submitting
                  ? null
                  : (hex) => setState(() => _color = hex),
            ),
            const SizedBox(height: Space.md),
            SwitchListTile(
              key: const ValueKey('markerPrimary'),
              contentPadding: EdgeInsets.zero,
              value: _primary,
              onChanged: _submitting
                  ? null
                  : (value) => setState(() => _primary = value),
              title: Text(
                _forTeam
                    ? l10n.markersPrimaryLabel
                    : l10n.markersPrimaryLabelGlobal,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                l10n.markersPrimaryHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.mutedForeground,
                ),
              ),
            ),
            const SizedBox(height: Space.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.sm + 2,
              ),
              decoration: BoxDecoration(
                color: colors.muted.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(Radii.md),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                children: [
                  Text(
                    l10n.customStatePreview,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.mutedForeground,
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  Flexible(
                    child: Container(
                      key: const ValueKey('markerPreviewChip'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: tint,
                        borderRadius: BorderRadius.circular(Radii.pill),
                        border: Border.all(color: base.withValues(alpha: 0.33)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.sell_outlined,
                            size: 13,
                            color: markerInk(
                              base,
                              Color.alphaBlend(tint, colors.surface),
                              colors.foreground,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              preview,
                              key: const ValueKey('markerPreviewText'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: markerInk(
                                  base,
                                  Color.alphaBlend(tint, colors.surface),
                                  colors.foreground,
                                ),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: Space.md),
              InlineError(
                key: const ValueKey('markerFormError'),
                message: _error!,
              ),
            ],
            const SizedBox(height: Space.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey('markerCancel'),
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('markerSave'),
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(l10n.saveAction),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

