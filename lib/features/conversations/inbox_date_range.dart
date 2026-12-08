/// The inbox's date range ("All time", "Last hour", … or two dates).
///
/// It is the dashboard's period, as it is on the web: the same names, sent the
/// same way. `null` is All time — nothing is sent, the server's default.
///
/// The server does all of the date work. A preset goes by name and is resolved
/// there, in the organization's own timezone; custom dates go as the calendar
/// days that were picked, both included. It keeps the conversations whose
/// `last_message_at` — the newest message, in either direction — falls inside.
library;

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../l10n/l10n_extensions.dart';
import '../dashboard/dashboard_date_filter_state.dart';

typedef InboxDateRange = DashboardDateFilterState;
typedef InboxDatePreset = DashboardPreset;

/// The longest custom range the server takes: `to` at most this many days
/// after `from`.
const inboxDateRangeMaxDays = 366;

/// Why a custom range cannot be applied yet.
enum InboxDateRangeProblem { incomplete, inverted, tooLong }

/// What is wrong with the calendar days [from]–[to] as a custom range; null
/// when nothing is. The same day twice is a range of one day.
InboxDateRangeProblem? inboxDateRangeProblem(DateTime? from, DateTime? to) {
  if (from == null || to == null) return InboxDateRangeProblem.incomplete;
  // As UTC days: a day a clock change makes 23 hours long is still a day.
  final start = DateTime.utc(from.year, from.month, from.day);
  final end = DateTime.utc(to.year, to.month, to.day);
  if (start.isAfter(end)) return InboxDateRangeProblem.inverted;
  if (end.difference(start).inDays > inboxDateRangeMaxDays) {
    return InboxDateRangeProblem.tooLong;
  }
  return null;
}

extension InboxDatePresetX on InboxDatePreset {
  /// As the web inbox names it.
  String inboxLabel(BuildContext context) => this == InboxDatePreset.last30Days
      ? context.l10n.inboxDateLast30Days
      : label(context);
}

extension InboxDateRangeX on InboxDateRange {
  /// `preset`, or `from` and `to` — never both — for the list, its grouped
  /// form and its counts.
  Map<String, String> toQuery() => {
    if (preset case final preset?)
      'preset': preset.apiValue
    else if (isCustom) ...{
      'from': fromApiString!,
      'to': toApiString!,
    },
  };

  /// The range in few words: a preset's name, or the dates — "1 Dec – 7 Dec",
  /// with the year only when one of them is not this year's.
  String inboxLabel(BuildContext context) {
    if (preset case final preset?) return preset.inboxLabel(context);
    if (!isCustom) return context.l10n.inboxDateAllTime;
    final from = customFrom!;
    final to = customTo!;
    final year = DateTime.now().year;
    final format = DateFormat(
      from.year == year && to.year == year ? 'd MMM' : 'd MMM yy',
      context.l10n.localeName,
    );
    return from == to
        ? format.format(from)
        : '${format.format(from)} – ${format.format(to)}';
  }
}
