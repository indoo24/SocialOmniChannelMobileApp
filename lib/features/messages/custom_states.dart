/// The organization's own conversation states on mobile, after the web's
/// status menu and its "Create custom state" dialog.
///
///  * [CustomStatesGroup] — "Custom states" under the built-in statuses in
///    the conversation sheet: each state in its own colour, chosen like a
///    built-in one (`POST /conversations/{id}/status/` with
///    `custom_state_id`), then "Create custom state" and "Manage".
///  * [showCustomStateForm] — the create dialog (name, "Behaves as", colour,
///    live preview), and the same form to rename or recolour a state.
///  * [showCustomStatesManager] — rename, recolour or archive a state.
///
/// Reading the states is open to everyone who can see a conversation.
/// Creating, editing and archiving are the organization's configuration:
/// offered with `team.manage`, as the web offers them, and the server has
/// the last word. Archiving is the API's delete — conversations already in a
/// state keep it.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/conversation.dart';
import '../../core/models/conversation_state.dart';
import '../../core/models/employee.dart';
import '../../core/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/states.dart';
import '../../l10n/l10n_extensions.dart';
import '../authentication/auth_controller.dart';
import 'conversation_markers.dart' show markerColor, markerInk;

/// `GET /conversation-states/` — the organization's states. Auto-disposed:
/// read fresh each time the sheet that offers them opens, and never kept
/// past it (or the signed-in employee).
final conversationStatesProvider =
    FutureProvider.autoDispose<List<ConversationCustomState>>((ref) {
      return ref.watch(directoryRepositoryProvider).conversationStates();
    });

/// Text that reads on [background]: white when it does, the page's text
/// colour otherwise.
Color _onColor(Color background, Color foreground) {
  final l = background.computeLuminance();
  final whiteContrast = 1.05 / (l + 0.05);
  return whiteContrast >= 3 ? Colors.white : foreground;
}

/// "Custom states" in the conversation sheet's Status section.
///
/// Nothing at all for an employee who cannot manage states when the
/// organization has none.
class CustomStatesGroup extends ConsumerWidget {
  const CustomStatesGroup({
    required this.conversation,
    required this.enabled,
    required this.onSelect,
    required this.onCreated,
    required this.onManaged,
    super.key,
  });

  final Conversation conversation;
  final bool enabled;

  /// A state was chosen for the conversation.
  final void Function(ConversationCustomState state) onSelect;

  /// A state was just created from here — to be applied, as the web's
  /// "Create and apply" does.
  final void Function(ConversationCustomState state) onCreated;

  /// A state was renamed, recoloured or archived.
  final VoidCallback onManaged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final canManage = ref.watch(canProvider(Perm.teamManage));
    final async = ref.watch(conversationStatesProvider);
    final current = conversation.customState;
    final active = [
      for (final s in async.value ?? const <ConversationCustomState>[])
        if (s.isActive) s,
    ];
    // The conversation's own state, even when it is no longer offered.
    final shown = [
      if (current != null && !active.any((s) => s.id == current.id)) current,
      ...active,
    ];
    final loading = async.isLoading && !async.hasValue;
    final failed = async.hasError && !async.hasValue;

    if (!canManage && shown.isEmpty && !failed) return const SizedBox.shrink();

    Future<void> create() async {
      final created = await showCustomStateForm(context);
      if (created != null) onCreated(created);
    }

    return Padding(
      key: const ValueKey('customStatesGroup'),
      padding: const EdgeInsets.only(top: Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: Text(
              l10n.customStatesSection.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                letterSpacing: 0.6,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: Space.sm),
              child: LinearProgressIndicator(minHeight: 2),
            ),
          if (failed)
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.customStatesLoadFailed,
                    key: const ValueKey('customStatesLoadFailed'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(conversationStatesProvider),
                  child: Text(l10n.retryButton),
                ),
              ],
            ),
          if (shown.isNotEmpty)
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final state in shown)
                  CustomStateChip(
                    key: ValueKey('custom_state_chip_${state.id}'),
                    state: state,
                    selected: current?.id == state.id,
                    enabled: enabled && state.isActive,
                    onSelected: () => onSelect(state),
                  ),
              ],
            ),
          if (canManage)
            Padding(
              padding: const EdgeInsets.only(top: Space.xs),
              child: Wrap(
                spacing: Space.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton.icon(
                    key: const ValueKey('customStateCreate'),
                    onPressed: enabled ? create : null,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.customStateCreateAction),
                  ),
                  if (active.isNotEmpty)
                    TextButton.icon(
                      key: const ValueKey('customStateManage'),
                      onPressed: enabled
                          ? () => showCustomStatesManager(
                              context,
                              onChanged: onManaged,
                            )
                          : null,
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: Text(l10n.customStateManage),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One state as a chip, in its own colour: tinted until chosen, filled once
/// it is the conversation's.
class CustomStateChip extends StatelessWidget {
  const CustomStateChip({
    required this.state,
    required this.selected,
    required this.enabled,
    required this.onSelected,
    super.key,
  });

  final ConversationCustomState state;
  final bool selected;
  final bool enabled;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final base = markerColor(state.color, colors.primary);
    final tint = base.withValues(
      alpha: theme.brightness == Brightness.dark ? 0.2 : 0.1,
    );
    final background = selected ? base : tint;
    final foreground = selected
        ? _onColor(base, colors.foreground)
        : markerInk(base, Color.alphaBlend(tint, colors.surface), colors.foreground);
    final shape = StadiumBorder(
      side: BorderSide(color: selected ? base : base.withValues(alpha: 0.4)),
    );
    final label = state.label.trim().isEmpty ? '#${state.id}' : state.label;

    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Opacity(
        opacity: enabled || selected ? 1 : 0.6,
        child: Material(
          color: background,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: shape,
            onTap: enabled && !selected ? onSelected : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: Space.md + 2,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected) ...[
                      Icon(Icons.check_rounded, size: 16, color: foreground),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: foreground,
                          fontSize: 13.5,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The create dialog, or — with [editing] — the same form to rename and
/// recolour a state (its base status stays as it is). Resolves to the state
/// the server answered with, or null when cancelled. The list is read again
/// before it resolves.
///
/// [createLabel] names the create button where nothing is applied after it
/// (Settings); by default it is "Create and apply", for a conversation.
Future<ConversationCustomState?> showCustomStateForm(
  BuildContext context, {
  ConversationCustomState? editing,
  String? createLabel,
}) {
  return showModalBottomSheet<ConversationCustomState>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) =>
        _CustomStateForm(editing: editing, createLabel: createLabel),
  );
}

class _CustomStateForm extends ConsumerStatefulWidget {
  const _CustomStateForm({this.editing, this.createLabel});

  final ConversationCustomState? editing;
  final String? createLabel;

  @override
  ConsumerState<_CustomStateForm> createState() => _CustomStateFormState();
}

class _CustomStateFormState extends ConsumerState<_CustomStateForm> {
  late final _name = TextEditingController(text: widget.editing?.label ?? '');
  late String _color = _initialColor();
  late String _baseStatus = widget.editing?.baseStatus.isNotEmpty == true
      ? widget.editing!.baseStatus
      : 'OPEN';
  bool _submitting = false;
  String? _nameError;
  String? _error;

  bool get _editing => widget.editing != null;

  String _initialColor() {
    final existing = widget.editing?.color.trim().toLowerCase() ?? '';
    return existing.isEmpty ? customStateColors.first : existing;
  }

  /// The palette, and an edited state's own colour when it is not in it.
  List<String> get _palette => [
    if (!customStateColors.contains(_color) && _editing) _color,
    ...customStateColors,
  ];

  /// The base statuses on offer — and, when editing, the state's own even
  /// if it is not one of them (it is shown, not changed).
  List<String> get _baseStatuses => [
    ...customStateBaseStatuses,
    if (_editing && !customStateBaseStatuses.contains(_baseStatus))
      _baseStatus,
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
    if (label.isEmpty) {
      setState(() {
        _nameError = l10n.customStateNameRequired;
        _error = null;
      });
      return;
    }
    setState(() {
      _submitting = true;
      _nameError = null;
      _error = null;
    });
    final repository = ref.read(directoryRepositoryProvider);
    try {
      final saved = _editing
          ? await repository.updateConversationState(
              widget.editing!.id,
              label: label,
              color: _color,
            )
          : await repository.createConversationState(
              label: label,
              color: _color,
              baseStatus: _baseStatus,
            );
      ref.invalidate(conversationStatesProvider);
      if (mounted) Navigator.of(context).pop(saved);
    } on SessionExpiredException {
      // On its way back to sign-in already.
    } on RequestCancelledException {
      // Abandoned on purpose.
    } on ApiException catch (error) {
      if (!mounted) return;
      final fallback = _editing
          ? l10n.customStateUpdateFailed
          : l10n.customStateCreateFailed;
      setState(() {
        _nameError = error.fieldError('label');
        _error = error.isForbidden
            ? l10n.customStateForbidden
            : _nameError != null
            ? null
            : error.message.trim().isNotEmpty
            ? error.message
            : fallback;
      });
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
    final previewTint = base.withValues(alpha: 0.1);
    final previewText = _name.text.trim().isEmpty
        ? l10n.customStatePreviewPlaceholder
        : _name.text.trim();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        key: const ValueKey('customStateForm'),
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
              _editing ? l10n.customStateEditTitle : l10n.customStateCreateTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (!_editing) ...[
              const SizedBox(height: Space.xs),
              Text(
                l10n.customStateCreateBody,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.mutedForeground,
                ),
              ),
            ],
            const SizedBox(height: Space.lg),
            Text(l10n.customStateName, style: theme.textTheme.labelLarge),
            const SizedBox(height: Space.xs),
            TextField(
              key: const ValueKey('customStateNameField'),
              controller: _name,
              autofocus: true,
              enabled: !_submitting,
              maxLength: 80,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() => _nameError = null),
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                errorText: _nameError,
                isDense: true,
              ),
            ),
            const SizedBox(height: Space.sm),
            Text(l10n.customStateBaseStatus, style: theme.textTheme.labelLarge),
            const SizedBox(height: Space.xs),
            DropdownButtonFormField<String>(
              key: const ValueKey('customStateBaseField'),
              initialValue: _baseStatus,
              isExpanded: true,
              decoration: const InputDecoration(isDense: true),
              items: [
                for (final status in _baseStatuses)
                  DropdownMenuItem(
                    value: status,
                    child: Text(ConversationBadges.status(context, status).$1),
                  ),
              ],
              // Fixed once the state exists.
              onChanged: _editing || _submitting
                  ? null
                  : (value) {
                      if (value != null) setState(() => _baseStatus = value);
                    },
            ),
            const SizedBox(height: Space.xs),
            Text(
              l10n.customStateBaseStatusHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.mutedForeground,
              ),
            ),
            const SizedBox(height: Space.lg),
            Text(l10n.customStateColor, style: theme.textTheme.labelLarge),
            const SizedBox(height: Space.sm),
            ColorSwatchPicker(
              colors: _palette,
              selected: _color,
              keyPrefix: 'customStateColor_',
              onSelected: _submitting
                  ? null
                  : (hex) => setState(() => _color = hex),
            ),
            const SizedBox(height: Space.lg),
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
                      key: const ValueKey('customStatePreviewChip'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: previewTint,
                        borderRadius: BorderRadius.circular(Radii.pill),
                        border: Border.all(
                          color: base.withValues(alpha: 0.33),
                        ),
                      ),
                      child: Text(
                        previewText,
                        key: const ValueKey('customStatePreviewText'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: markerInk(
                            base,
                            Color.alphaBlend(previewTint, colors.surface),
                            colors.foreground,
                          ),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: Space.md),
              InlineError(
                key: const ValueKey('customStateFormError'),
                message: _error!,
              ),
            ],
            const SizedBox(height: Space.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey('customStateCancel'),
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('customStateSubmit'),
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              ),
                              if (!_editing) ...[
                                const SizedBox(width: Space.sm),
                                Flexible(
                                  child: Text(
                                    l10n.customStateCreating,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ],
                          )
                        : Text(
                            _editing
                                ? l10n.saveAction
                                : widget.createLabel ?? l10n.customStateCreate,
                          ),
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

/// A form's colour choices, laid out evenly: all on one row when they fit,
/// otherwise in rows of equal length — never one swatch left alone on a row
/// of its own. Each swatch is keyed `<keyPrefix><hex>`.
class ColorSwatchPicker extends StatelessWidget {
  const ColorSwatchPicker({
    required this.colors,
    required this.selected,
    required this.keyPrefix,
    required this.onSelected,
    super.key,
  });

  final List<String> colors;
  final String selected;
  final String keyPrefix;

  /// Null while the form is busy.
  final ValueChanged<String>? onSelected;

  /// The narrowest a swatch's tap target gets before the row is split.
  static const double _minTile = 40;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final count = math.max(1, colors.length);
      final fit = math.max(1, (constraints.maxWidth / _minTile).floor());
      final rows = (count / fit).ceil();
      final perRow = (count / rows).ceil();
      final tile = (constraints.maxWidth / perRow).floorToDouble();
      return Wrap(
        children: [
          for (final hex in colors)
            SizedBox(
              width: tile,
              child: _Swatch(
                key: ValueKey('$keyPrefix$hex'),
                hex: hex,
                selected: hex == selected,
                onTap: onSelected == null ? null : () => onSelected!(hex),
              ),
            ),
        ],
      );
    },
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.hex,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String hex;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final color = markerColor(hex, colors.primary);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: context.l10n.customStateColorOption(hex),
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: selected ? 34 : 30,
              height: selected ? 34 : 30,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? colors.foreground : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: selected
                  ? Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: _onColor(color, colors.foreground),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// The organization's active states, each to rename / recolour or archive.
/// [onChanged] runs after either, so what is on screen can be read again.
Future<void> showCustomStatesManager(
  BuildContext context, {
  VoidCallback? onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _CustomStatesManager(onChanged: onChanged),
  );
}

class _CustomStatesManager extends ConsumerStatefulWidget {
  const _CustomStatesManager({this.onChanged});

  final VoidCallback? onChanged;

  @override
  ConsumerState<_CustomStatesManager> createState() =>
      _CustomStatesManagerState();
}

class _CustomStatesManagerState extends ConsumerState<_CustomStatesManager> {
  /// The state an archive request is out for.
  int? _archiving;

  Future<void> _edit(ConversationCustomState state) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final saved = await showCustomStateForm(context, editing: state);
    if (saved == null) return;
    messenger.showSnackBar(SnackBar(content: Text(l10n.customStateSaved)));
    widget.onChanged?.call();
  }

  Future<void> _archive(ConversationCustomState state) async {
    if (_archiving != null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final errorColor = Theme.of(context).colorScheme.error;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('customStateArchiveDialog'),
        title: Text(l10n.customStateArchiveTitle(state.label)),
        content: Text(
          [
            l10n.customStateArchiveExplained,
            if (state.conversationCount > 0)
              l10n.customStateInUse(state.conversationCount),
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('customStateArchiveConfirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.customStateArchive),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _archiving = state.id);
    try {
      await ref
          .read(directoryRepositoryProvider)
          .archiveConversationState(state.id);
      ref.invalidate(conversationStatesProvider);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.customStateArchived)),
      );
      widget.onChanged?.call();
    } on SessionExpiredException {
      // On its way back to sign-in already.
    } on RequestCancelledException {
      // Abandoned on purpose.
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: errorColor,
          content: Text(
            error.isForbidden
                ? l10n.customStateForbidden
                : error.message.trim().isNotEmpty
                ? error.message
                : l10n.customStateUpdateFailed,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _archiving = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final async = ref.watch(conversationStatesProvider);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: ListView(
        key: const ValueKey('customStatesManager'),
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: Space.xl),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            child: Text(
              l10n.customStateManageTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.lg,
              Space.xs,
              Space.lg,
              Space.sm,
            ),
            child: Text(
              l10n.customStateManageBody,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.mutedForeground,
              ),
            ),
          ),
          ...async.when(
            loading: () => const [
              Padding(padding: EdgeInsets.all(Space.lg), child: LoadingState()),
            ],
            error: (error, _) => [
              ErrorStateView(
                error: error,
                onRetry: () => ref.invalidate(conversationStatesProvider),
              ),
            ],
            data: (all) {
              final active = [
                for (final s in all)
                  if (s.isActive) s,
              ];
              if (active.isEmpty) {
                return [
                  Padding(
                    padding: const EdgeInsets.all(Space.lg),
                    child: Text(
                      l10n.customStatesEmpty,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ];
              }
              return [
                for (final state in active)
                  ListTile(
                    key: ValueKey('customStateRow_${state.id}'),
                    leading: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: markerColor(state.color, colors.primary),
                        shape: BoxShape.circle,
                      ),
                    ),
                    title: Text(
                      state.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${ConversationBadges.status(context, state.baseStatus).$1}'
                      ' · ${l10n.customStateInUse(state.conversationCount)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          key: ValueKey('customStateEdit_${state.id}'),
                          tooltip: l10n.customStateEditAction,
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: _archiving == null
                              ? () => _edit(state)
                              : null,
                        ),
                        _archiving == state.id
                            ? const Padding(
                                padding: EdgeInsets.all(Space.md),
                                child: SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : IconButton(
                                key: ValueKey('customStateArchive_${state.id}'),
                                tooltip: l10n.customStateArchive,
                                icon: const Icon(Icons.archive_outlined),
                                onPressed: _archiving == null
                                    ? () => _archive(state)
                                    : null,
                              ),
                      ],
                    ),
                  ),
              ];
            },
          ),
        ],
      ),
    );
  }
}
