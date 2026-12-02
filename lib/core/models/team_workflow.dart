/// `GET /api/dashboard/team-workflow/` — the team-first workflow report
/// (`TeamWorkflowReport` in the API schema), as the web's Analytics page
/// reads it.
///
/// Every figure is the backend's: team ownership is read from the recorded
/// `TEAM_ASSIGNED` / `TEAM_TRANSFERRED` history, never from who owns a
/// conversation now, and nothing here is computed on the device. Parsing is
/// lenient in the app's usual way — a missing count reads as 0, a missing
/// list as empty — so one odd row never costs the agent the whole report.
library;

import '../utils/json_safe.dart';

/// A team as the report names it. `id` is null for conversations with no
/// recorded team, which the backend reports under a name of its own
/// (`Unknown / legacy`) rather than crediting anybody.
class WorkflowTeam {
  const WorkflowTeam({
    required this.id,
    required this.name,
    this.isSystemDefault = false,
  });

  factory WorkflowTeam.fromJson(Object? json) {
    final map = JsonSafe.asMap(json);
    return WorkflowTeam(
      id: JsonSafe.asIntOrNull(map['id']),
      name: JsonSafe.asString(map['name']),
      isSystemDefault: JsonSafe.asBool(map['is_system_default']),
    );
  }

  final int? id;
  final String name;
  final bool isSystemDefault;

  /// The "no recorded team" bucket.
  bool get isUnknown => id == null;
}

/// What the report can see (`WorkflowCoverage`).
class WorkflowCoverage {
  const WorkflowCoverage({
    required this.historyFrom,
    required this.conversations,
    required this.conversationsWithoutTeam,
    required this.complete,
  });

  factory WorkflowCoverage.fromJson(Object? json) {
    final map = JsonSafe.asMap(json);
    final from = JsonSafe.asStringOrNull(map['history_from']);
    return WorkflowCoverage(
      historyFrom: from == null ? null : DateTime.tryParse(from),
      conversations: JsonSafe.asInt(map['conversations']),
      conversationsWithoutTeam: JsonSafe.asInt(
        map['conversations_without_team'],
      ),
      complete: JsonSafe.asBool(map['complete']),
    );
  }

  /// When team history starts; null when none has ever been recorded.
  final DateTime? historyFrom;
  final int conversations;
  final int conversationsWithoutTeam;
  final bool complete;
}

/// One team's funnel over the conversations it was given in the window
/// (`TeamWorkflowRow`). Every count after [received] is over those same
/// conversations, so each is a subset of it.
class TeamWorkflowRow {
  const TeamWorkflowRow({
    required this.team,
    required this.received,
    required this.replied,
    required this.resolved,
    required this.marked,
    required this.transferredAway,
    required this.customers,
    required this.customersFinished,
    required this.customersOpen,
  });

  factory TeamWorkflowRow.fromJson(Object? json) {
    final map = JsonSafe.asMap(json);
    return TeamWorkflowRow(
      team: WorkflowTeam.fromJson(map['team']),
      received: JsonSafe.asInt(map['received']),
      replied: JsonSafe.asInt(map['replied']),
      resolved: JsonSafe.asInt(map['resolved']),
      marked: JsonSafe.asInt(map['marked']),
      transferredAway: JsonSafe.asInt(map['transferred_away']),
      customers: JsonSafe.asInt(map['customers']),
      customersFinished: JsonSafe.asInt(map['customers_finished']),
      customersOpen: JsonSafe.asInt(map['customers_open']),
    );
  }

  final WorkflowTeam team;
  final int received;
  final int replied;
  final int resolved;
  final int marked;
  final int transferredAway;
  final int customers;

  /// In the response, not shown by the web's report.
  final int customersFinished;

  /// In the response, not shown by the web's report.
  final int customersOpen;
}

/// How one channel's arrivals were spread across entry teams
/// (`ChannelDistribution`).
class WorkflowChannel {
  const WorkflowChannel({
    required this.connectionId,
    required this.displayName,
    required this.provider,
    required this.conversations,
    required this.teams,
  });

  factory WorkflowChannel.fromJson(Object? json) {
    final map = JsonSafe.asMap(json);
    return WorkflowChannel(
      connectionId: JsonSafe.asIntOrNull(map['connection_id']),
      displayName: JsonSafe.asString(map['display_name']),
      provider: JsonSafe.asString(map['provider']),
      conversations: JsonSafe.asInt(map['conversations']),
      teams: [
        for (final row in JsonSafe.asMapList(map['teams']))
          WorkflowTeamCount(
            team: WorkflowTeam.fromJson(row['team']),
            count: JsonSafe.asInt(row['conversations']),
          ),
      ],
    );
  }

  final int? connectionId;
  final String displayName;
  final String provider;
  final int conversations;
  final List<WorkflowTeamCount> teams;
}

/// A team and one count of it: a channel's arrivals into the team
/// (`ChannelTeamShare.conversations`) or the team's resolutions
/// (`ResolutionByTeam.resolved`).
class WorkflowTeamCount {
  const WorkflowTeamCount({required this.team, required this.count});

  final WorkflowTeam team;
  final int count;
}

/// A marker's use in the window, under the label it was applied with
/// (`MarkerUsage`).
class WorkflowMarkerUsage {
  const WorkflowMarkerUsage({
    required this.team,
    required this.label,
    required this.applied,
    required this.conversations,
    required this.actors,
  });

  factory WorkflowMarkerUsage.fromJson(Object? json) {
    final map = JsonSafe.asMap(json);
    return WorkflowMarkerUsage(
      team: WorkflowTeam.fromJson(map['team']),
      label: JsonSafe.asString(map['label']),
      applied: JsonSafe.asInt(map['applied']),
      conversations: JsonSafe.asInt(map['conversations']),
      actors: JsonSafe.asInt(map['actors']),
    );
  }

  final WorkflowTeam team;
  final String label;

  /// Times it was applied.
  final int applied;

  /// Conversations it was applied to.
  final int conversations;

  /// In the response, not shown by the web's report.
  final int actors;
}

/// A deliberate handoff from one team to another (`TeamTransition`).
class WorkflowTransition {
  const WorkflowTransition({
    required this.from,
    required this.to,
    required this.transfers,
    required this.conversations,
  });

  factory WorkflowTransition.fromJson(Object? json) {
    final map = JsonSafe.asMap(json);
    return WorkflowTransition(
      from: WorkflowTeam.fromJson(map['from_team']),
      to: WorkflowTeam.fromJson(map['to_team']),
      transfers: JsonSafe.asInt(map['transfers']),
      conversations: JsonSafe.asInt(map['conversations']),
    );
  }

  final WorkflowTeam from;
  final WorkflowTeam to;
  final int transfers;

  /// In the response, not shown by the web's report.
  final int conversations;
}

/// Resolve, undo and reopen, counted separately and never netted off
/// (`ResolutionTotals`).
class WorkflowResolution {
  const WorkflowResolution({
    required this.resolved,
    required this.undone,
    required this.reopened,
    required this.byTeam,
  });

  factory WorkflowResolution.fromJson(Object? json) {
    final map = JsonSafe.asMap(json);
    return WorkflowResolution(
      resolved: JsonSafe.asInt(map['resolved']),
      undone: JsonSafe.asInt(map['undone']),
      reopened: JsonSafe.asInt(map['reopened']),
      byTeam: [
        for (final row in JsonSafe.asMapList(map['by_team']))
          WorkflowTeamCount(
            team: WorkflowTeam.fromJson(row['team']),
            count: JsonSafe.asInt(row['resolved']),
          ),
      ],
    );
  }

  final int resolved;
  final int undone;
  final int reopened;

  /// Resolutions credited to the team that held the conversation then.
  final List<WorkflowTeamCount> byTeam;
}

/// The whole report: one window, the views of it the web shows.
class TeamWorkflowReport {
  const TeamWorkflowReport({
    required this.coverage,
    required this.teams,
    required this.channels,
    required this.markers,
    required this.transitions,
    required this.resolution,
  });

  factory TeamWorkflowReport.fromJson(Object? json) {
    final map = JsonSafe.asMap(json);
    return TeamWorkflowReport(
      coverage: WorkflowCoverage.fromJson(map['coverage']),
      teams: [
        for (final row in JsonSafe.asMapList(map['teams']))
          TeamWorkflowRow.fromJson(row),
      ],
      channels: [
        for (final row in JsonSafe.asMapList(map['channels']))
          WorkflowChannel.fromJson(row),
      ],
      markers: [
        for (final row in JsonSafe.asMapList(map['markers']))
          WorkflowMarkerUsage.fromJson(row),
      ],
      transitions: [
        for (final row in JsonSafe.asMapList(map['transitions']))
          WorkflowTransition.fromJson(row),
      ],
      resolution: WorkflowResolution.fromJson(map['resolution']),
    );
  }

  final WorkflowCoverage coverage;

  /// In the backend's order.
  final List<TeamWorkflowRow> teams;
  final List<WorkflowChannel> channels;
  final List<WorkflowMarkerUsage> markers;
  final List<WorkflowTransition> transitions;
  final WorkflowResolution resolution;

  /// What the backend calls the "no recorded team" bucket, for the coverage
  /// line — read from the report itself, as the web does: from the team
  /// rows, else from the resolution rows, else nothing.
  String get unknownTeamName {
    for (final row in teams) {
      if (row.team.isUnknown) return row.team.name;
    }
    for (final row in resolution.byTeam) {
      if (row.team.isUnknown) return row.team.name;
    }
    return '';
  }
}
