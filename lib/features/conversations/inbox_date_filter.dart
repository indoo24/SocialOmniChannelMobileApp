/// The inbox's date range control: a compact dropdown beside the sort order,
/// as the web inbox has beside its own.
///
/// The menu offers All time, the web's presets and Custom range, which asks
/// for two dates in a sheet. What a range means and how it is sent is
/// [InboxDateRange]'s; this only picks one.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/l10n_extensions.dart';
import 'inbox_controller.dart';
import 'inbox_date_range.dart';

/// The look of the dropdowns in the row above the list (sort order, date
/// range): an icon, the current choice and a ▾. Outlined in the primary
/// colour while it narrows the inbox, like the channel and account filters.
class InboxControlPill extends StatelessWidget {
  const InboxControlPill({
    required this.icon,
    required this.label,
    this.labelKey,
    this.active = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final Key? labelKey;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: Sizes.pill),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.of(context).muted,
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(
          color: active ? scheme.primary : scheme.outlineVariant,
          width: active ? 1.5 : 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: Sizes.iconSm,
            color: active ? scheme.primary : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: Space.xs),
          Flexible(
            child: Text(
              label,
              key: labelKey,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: Space.xxs),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// One line of the menu: All time (no preset, not custom), a preset, or
/// Custom range.
typedef _DateChoice = ({InboxDatePreset? preset, bool custom});

class InboxDateFilterButton extends ConsumerWidget {
  const InboxDateFilterButton({super.key});

  Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    _DateChoice choice,
  ) async {
    // Taken now: the sheet may outlast this button.
    final filters = ref.read(inboxFiltersProvider.notifier);
    if (!choice.custom) {
      final preset = choice.preset;
      filters.setDateRange(
        preset == null ? null : InboxDateRange(preset: preset),
      );
      return;
    }
    final picked = await showInboxCustomDateSheet(
      context,
      initial: ref.read(inboxFiltersProvider).dateRange,
    );
    if (picked != null) filters.setDateRange(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(inboxFiltersProvider.select((f) => f.dateRange));
    final l10n = context.l10n;
    final _DateChoice current = (
      preset: range?.preset,
      custom: range?.isCustom ?? false,
    );

    PopupMenuItem<_DateChoice> item(
      String name,
      _DateChoice choice,
      String label,
    ) {
      final theme = Theme.of(context);
      final primary = theme.colorScheme.primary;
      final selected = choice == current;
      return PopupMenuItem(
        key: Key('inbox_date_$name'),
        value: choice,
        child: Semantics(
          selected: selected,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? primary : null,
                  ),
                ),
              ),
              if (selected) ...[
                const SizedBox(width: Space.sm),
                Icon(Icons.check_rounded, size: 18, color: primary),
              ],
            ],
          ),
        ),
      );
    }

    return PopupMenuButton<_DateChoice>(
      key: const Key('inbox_date_menu'),
      tooltip: l10n.dateFilterTitle,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      onSelected: (choice) => _select(context, ref, choice),
      itemBuilder: (context) => [
        item('all_time', (preset: null, custom: false), l10n.inboxDateAllTime),
        for (final preset in InboxDatePreset.offered)
          item(preset.apiValue, (
            preset: preset,
            custom: false,
          ), preset.inboxLabel(context)),
        const PopupMenuDivider(),
        item('custom', (preset: null, custom: true), l10n.inboxDateCustom),
      ],
      child: InboxControlPill(
        icon: Icons.calendar_month_outlined,
        label: range?.inboxLabel(context) ?? l10n.inboxDateAllTime,
        labelKey: const Key('inbox_date_current'),
        active: range != null,
      ),
    );
  }
}

/// Asks for two dates, starting from [initial] when that is a custom range.
/// The range applied, or null when it was cancelled.
Future<InboxDateRange?> showInboxCustomDateSheet(
  BuildContext context, {
  InboxDateRange? initial,
}) => showModalBottomSheet<InboxDateRange>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => _CustomDateSheet(initial: initial),
);

class _CustomDateSheet extends StatefulWidget {
  const _CustomDateSheet({this.initial});

  final InboxDateRange? initial;

  @override
  State<_CustomDateSheet> createState() => _CustomDateSheetState();
}

class _CustomDateSheetState extends State<_CustomDateSheet> {
  // The dashboard's date picker limits.
  static final _first = DateTime(2020);
  static final _last = DateTime(2035);

  late DateTime? _from = widget.initial?.customFrom;
  late DateTime? _to = widget.initial?.customTo;

  /// Opened from the other end when this one is still empty: the days picked
  /// are usually close.
  Future<DateTime?> _pick(DateTime? current, DateTime? other) => showDatePicker(
    context: context,
    initialDate: current ?? other ?? DateTime.now(),
    firstDate: _first,
    lastDate: _last,
  );

  Future<void> _pickFrom() async {
    final picked = await _pick(_from, _to);
    if (picked != null && mounted) setState(() => _from = picked);
  }

  Future<void> _pickTo() async {
    final picked = await _pick(_to, _from);
    if (picked != null && mounted) setState(() => _to = picked);
  }

  void _apply() => Navigator.of(
    context,
  ).pop(InboxDateRange(preset: null, customFrom: _from, customTo: _to));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final problem = inboxDateRangeProblem(_from, _to);
    final error = switch (problem) {
      InboxDateRangeProblem.inverted => l10n.inboxDateInvalidRange,
      InboxDateRangeProblem.tooLong => l10n.dateFilterRangeExceedsLimit,
      // Nothing wrong yet: Apply just waits for the other date.
      InboxDateRangeProblem.incomplete || null => null,
    };

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.xl),
        child: Column(
          key: const Key('inbox_date_sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.inboxDateCustom,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: Space.md),
            Row(
              children: [
                Expanded(
                  child: _DateField(
                    key: const Key('inbox_date_from'),
                    label: l10n.dateFilterFrom,
                    value: _from,
                    onTap: _pickFrom,
                  ),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: _DateField(
                    key: const Key('inbox_date_to'),
                    label: l10n.dateFilterTo,
                    value: _to,
                    onTap: _pickTo,
                  ),
                ),
              ],
            ),
            if (error != null) ...[
              const SizedBox(height: Space.sm),
              Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  key: const Key('inbox_date_error'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
            const SizedBox(height: Space.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  key: const Key('inbox_date_cancel'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancel),
                ),
                const SizedBox(width: Space.sm),
                FilledButton(
                  key: const Key('inbox_date_apply'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(80, 40),
                  ),
                  onPressed: problem == null ? _apply : null,
                  child: Text(l10n.dateFilterApply),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A date and what it is for; opens the date picker.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
    super.key,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(Radii.md);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: InputDecorator(
          isEmpty: value == null,
          decoration: InputDecoration(
            labelText: label,
            isDense: true,
            border: OutlineInputBorder(borderRadius: radius),
            suffixIcon: const Icon(
              Icons.calendar_today_outlined,
              size: Sizes.iconSm,
            ),
          ),
          child: value == null
              ? null
              : Text(
                  DateFormat('d MMM y', context.l10n.localeName).format(value!),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
        ),
      ),
    );
  }
}
