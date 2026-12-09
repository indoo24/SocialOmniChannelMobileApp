/// Dashboard → Team workload → tap a Received or Replied figure: the web's
/// hover breakdown of that figure, as a draggable bottom sheet.
///
/// ## Data — the same `team.workload` row the table shows, nothing else
///
/// Every figure here is a field of that employee's row in the
/// `GET /api/dashboard/` response already on screen (`still_assigned`,
/// `unreplied_expired`, `cohort_needs_reply_now`, …), shown as sent. Nothing
/// is fetched, derived or summed here — the totals are the row's own
/// `received` and `replied`.
///
/// Labels, order and visibility follow the web tooltips (`dashboard` bundle)
/// line for line:
///
/// * Received: still assigned · reassigned elsewhere · currently unassigned
///   (only when above 0) · total received · hint.
/// * Replied: "out of N received" · personally replied · "of those not
///   personally replied to" · needs their reply · reassigned · unassigned ·
///   expired · handled (with its three causes, each only when above 0, under
///   it when handled is above 0) · total received · live "needs a reply now"
///   · hint.
///
/// The sheet never outlives the figures it was opened from: the table hands
/// it a [ValueListenable] of the row, updated when the Dashboard's response
/// changes and closed when the row is gone or the figures stop being the
/// selected period's.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/directory.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/l10n_extensions.dart';
import 'dashboard_date_filter_state.dart';
import 'team_distribution_section.dart' show TeamAvatar;

/// The two figures with a web breakdown. Sold has none, on the web or here.
enum TeamBreakdownMetric { received, replied }

/// Opens the sheet for [metric] of the row [row] holds, and returns the
/// route so the caller can take it down when the figures change. The future
/// of the route ([ModalRoute.popped]) completes when it closes, however it
/// closes.
ModalBottomSheetRoute<void> showTeamBreakdownSheet(
  BuildContext context, {
  required ValueListenable<WorkloadEntry> row,
  required TeamBreakdownMetric metric,
}) {
  final navigator = Navigator.of(context);
  final localizations = MaterialLocalizations.of(context);
  final route = ModalBottomSheetRoute<void>(
    settings: const RouteSettings(name: 'teamBreakdown'),
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    barrierLabel: localizations.scrimLabel,
    barrierOnTapHint: localizations.scrimOnTapHint(
      localizations.bottomSheetLabel,
    ),
    capturedThemes: InheritedTheme.capture(
      from: context,
      to: navigator.context,
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: switch (metric) {
        TeamBreakdownMetric.received => 0.55,
        TeamBreakdownMetric.replied => 0.8,
      },
      minChildSize: 0.3,
      maxChildSize: 0.95,
      builder: (context, controller) => ValueListenableBuilder(
        valueListenable: row,
        builder: (context, current, _) => TeamBreakdownSheet(
          row: current,
          metric: metric,
          controller: controller,
        ),
      ),
    ),
  );
  navigator.push(route);
  return route;
}

/// The sheet's content: header, the breakdown lines, then the web's hint.
class TeamBreakdownSheet extends ConsumerWidget {
  const TeamBreakdownSheet({
    required this.row,
    required this.metric,
    this.controller,
    super.key,
  });

  final WorkloadEntry row;
  final TeamBreakdownMetric metric;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // The Dashboard's selection, worded as its filter and the table header
    // word it. The table closes this sheet the moment its figures stop being
    // that selection's, so the two always agree.
    final period = ref.watch(dashboardDateFilterProvider).displayLabel(context);
    final received = metric == TeamBreakdownMetric.received;
    return ListView(
      key: const ValueKey('teamBreakdownSheet'),
      controller: controller,
      padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.xl),
      children: [
        _Header(
          title: received
              ? l10n.receivedBreakdownTitle
              : l10n.repliedBreakdownTitle,
          row: row,
          period: l10n.teamWorkloadPeriod(period),
        ),
        const SizedBox(height: Space.md),
        _Card(
          children: received ? _receivedLines(context) : _repliedLines(context),
        ),
        const SizedBox(height: Space.md),
        _Hint(
          received ? l10n.receivedBreakdownHint : l10n.repliedBreakdownLiveHint,
        ),
      ],
    );
  }

  /// The web's `ReceivedBreakdown`, in its order.
  List<Widget> _receivedLines(BuildContext context) {
    final l10n = context.l10n;
    final unassigned = row.currentlyUnassigned ?? 0;
    return [
      _Line('still', l10n.receivedBreakdownStill, row.stillAssigned),
      _Line(
        'elsewhere',
        l10n.receivedBreakdownElsewhere,
        row.reassignedElsewhere,
      ),
      if (unassigned > 0)
        _Line(
          'unassigned',
          l10n.receivedBreakdownUnassigned,
          row.currentlyUnassigned,
        ),
      const _Rule(),
      _Line(
        'total',
        l10n.receivedBreakdownTotal,
        row.received,
        tone: _Tone.total,
      ),
    ];
  }

  /// The web's `RepliedBreakdown`, in its order.
  List<Widget> _repliedLines(BuildContext context) {
    final l10n = context.l10n;
    final handled = row.unrepliedHandled ?? 0;
    return [
      _Caption('outOf', l10n.repliedBreakdownOutOf(_figure(row.received))),
      _Line(
        'personally',
        l10n.repliedBreakdownPersonally,
        row.replied,
        tone: _Tone.strong,
      ),
      _Caption('ofUnreplied', l10n.repliedBreakdownOfUnreplied),
      _Line(
        'needsTheirReply',
        l10n.repliedBreakdownNeedsTheirReply,
        row.unrepliedStillNeedsReply,
      ),
      _Line(
        'replyElsewhere',
        l10n.repliedBreakdownElsewhere,
        row.unrepliedReassignedElsewhere,
      ),
      _Line(
        'replyUnassigned',
        l10n.repliedBreakdownUnassigned,
        row.unrepliedCurrentlyUnassigned,
      ),
      _Line('expired', l10n.repliedBreakdownExpired, row.unrepliedExpired),
      _Line('handled', l10n.repliedBreakdownHandled, row.unrepliedHandled),
      if (handled > 0) ...[
        if ((row.unrepliedHandledAcknowledged ?? 0) > 0)
          _Line(
            'handledAcknowledged',
            l10n.repliedBreakdownHandledAcknowledged,
            row.unrepliedHandledAcknowledged,
            tone: _Tone.sub,
          ),
        if ((row.unrepliedHandledReplied ?? 0) > 0)
          _Line(
            'handledReplied',
            l10n.repliedBreakdownHandledReplied,
            row.unrepliedHandledReplied,
            tone: _Tone.sub,
          ),
        if ((row.unrepliedHandledClosed ?? 0) > 0)
          _Line(
            'handledClosed',
            l10n.repliedBreakdownHandledClosed,
            row.unrepliedHandledClosed,
            tone: _Tone.sub,
          ),
      ],
      const _Rule(),
      _Line(
        'total',
        l10n.receivedBreakdownTotal,
        row.received,
        tone: _Tone.total,
      ),
      const _Rule(),
      _Line('liveNow', l10n.repliedBreakdownLiveNow, row.cohortNeedsReplyNow),
    ];
  }
}

/// A figure as the table writes it: a dash when the server sent none.
String _figure(int? value) => value == null ? '—' : '$value';

/// Title, then who and when, with a close button at the end.
class _Header extends StatelessWidget {
  const _Header({required this.title, required this.row, required this.period});

  final String title;
  final WorkloadEntry row;
  final String period;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  key: const ValueKey('teamBreakdownTitle'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: Space.sm),
              Row(
                children: [
                  TeamAvatar(
                    name: row.fullName,
                    imageUrl: row.avatarUrl,
                    size: 28,
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.fullName,
                          key: const ValueKey('teamBreakdownEmployee'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          period,
                          key: const ValueKey('teamBreakdownPeriod'),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          key: const ValueKey('teamBreakdownClose'),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.close, size: Sizes.iconMd),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

/// The bordered box the lines sit in.
class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      key: const ValueKey('teamBreakdownLines'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: colors.border),
      ),
      padding: const EdgeInsets.symmetric(vertical: Space.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// The web's line weights: a plain line, a strong one, an indented sub-line,
/// and the total, set apart on a tinted band.
enum _Tone { plain, strong, sub, total }

/// One "label … figure" line.
class _Line extends StatelessWidget {
  const _Line(this.id, this.label, this.value, {this.tone = _Tone.plain});

  /// Names the line for tests: `breakdown_<id>`, its figure
  /// `breakdownValue_<id>`.
  final String id;
  final String label;
  final int? value;
  final _Tone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final sub = tone == _Tone.sub;
    final bold = tone == _Tone.strong || tone == _Tone.total;
    final base = sub ? theme.textTheme.bodySmall : theme.textTheme.bodyMedium;
    final labelStyle = base?.copyWith(
      color: sub ? colors.mutedForeground : colors.foreground,
      fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
    );
    final figureStyle =
        (sub ? theme.textTheme.bodySmall : theme.textTheme.titleSmall)
            ?.copyWith(
              color: sub ? colors.mutedForeground : colors.foreground,
              fontWeight: sub ? FontWeight.w500 : FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            );
    return MergeSemantics(
      child: Container(
        key: ValueKey('breakdown_$id'),
        color: tone == _Tone.total ? colors.muted : null,
        padding: EdgeInsetsDirectional.only(
          start: sub ? Space.md + Space.lg : Space.md,
          end: Space.md,
          top: sub ? Space.xs : Space.sm,
          bottom: sub ? Space.xs : Space.sm,
        ),
        child: Row(
          children: [
            Expanded(child: Text(label, style: labelStyle)),
            const SizedBox(width: Space.md),
            Text(
              _figure(value),
              key: ValueKey('breakdownValue_$id'),
              textAlign: TextAlign.end,
              style: figureStyle,
            ),
          ],
        ),
      ),
    );
  }
}

/// The web's muted lead-in lines ("Out of 162 received conversations:").
class _Caption extends StatelessWidget {
  const _Caption(this.id, this.text);

  final String id;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    key: ValueKey('breakdown_$id'),
    padding: const EdgeInsetsDirectional.only(
      start: Space.md,
      end: Space.md,
      top: Space.sm,
      bottom: Space.xxs,
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: AppColors.of(context).mutedForeground,
      ),
    ),
  );
}

/// The web's dividers between groups of lines.
class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => Divider(
    height: Space.sm + 1,
    thickness: 1,
    indent: Space.md,
    endIndent: Space.md,
    color: AppColors.of(context).border,
  );
}

/// The web's closing note, in a quiet info box.
class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Container(
      key: const ValueKey('teamBreakdownHint'),
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: colors.muted,
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: Sizes.iconSm,
            color: colors.mutedForeground,
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
