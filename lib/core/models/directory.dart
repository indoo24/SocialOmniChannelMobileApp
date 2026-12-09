/// Models for the directory and reporting screens.
///
/// Deliberately thin: each is a decode of a payload the web client already
/// consumes, with no derived state. Anything the backend chose not to send —
/// the dashboard's `team` block for a role without `analytics.view`, for
/// instance — stays absent here rather than being defaulted to zero, because
/// "you may not see this" and "this is zero" are different answers and the UI
/// has to tell them apart.
library;

import '../utils/json_safe.dart';
import 'conversation.dart';
import 'customer_detail.dart' show CustomerIdentity, whatsappPhoneOf;
import 'employee.dart';

class Team {
  const Team({
    required this.id,
    required this.name,
    required this.color,
    required this.language,
    required this.isActive,
    required this.memberCount,
    required this.leaderNames,
    this.description = '',
    this.memberIds = const [],
    this.leaderIds = const [],
    this.members = const [],
    this.leaders = const [],
    this.isSystemDefault = false,
    this.incoming = const [],
  });

  final int id;
  final String name;
  final String color;
  final String language;
  final bool isActive;
  final int memberCount;
  final List<String> leaderNames;
  final String description;

  /// IDs of members and leaders for pre-filling the team editor sheet.
  final List<int> memberIds;
  final List<int> leaderIds;

  /// The members and leaders as the list sends them (`TeamMember`: id, name,
  /// initials, avatar) — what a card shows, with no request of its own.
  final List<EmployeeBrief> members;
  final List<EmployeeBrief> leaders;

  /// The organization's system-managed default team (`is_system_default`) —
  /// "Global". Managed by the server: every eligible active employee belongs
  /// to it (so its [members] are not a roster anyone edits), it cannot be
  /// archived, and it owns the accounts no team is explicitly responsible
  /// for. Only an organization in the team-first rollout has one.
  final bool isSystemDefault;

  /// Every account that routes to this team (`incoming`) — what its card
  /// lists under "Incoming", as the web's does. The server reads it from the
  /// same routing overview as `GET /routing/entry-teams/`, so each entry is
  /// one of those rows; the web shows its `display_name` (or
  /// `#channel_connection_id`) and whether it `is_live`. Kept in the server's
  /// order. Empty when the response carries none.
  final List<ConnectionRouting> incoming;

  factory Team.fromJson(Map<String, dynamic> json) {
    List<String> names(String key) => JsonSafe.asObjectList(json[key])
        .map((m) => m is Map ? JsonSafe.asString(m['full_name']) : m.toString())
        .where((n) => n.isNotEmpty)
        .toList();

    List<int> ids(String key, String fallbackKey) {
      final explicit = json[key];
      if (explicit is List) {
        return explicit
            .map(
              (m) => m is int
                  ? m
                  : (m is Map
                        ? JsonSafe.asIntOrNull(m['id'])
                        : int.tryParse(m.toString())),
            )
            .whereType<int>()
            .toList();
      }
      return JsonSafe.asObjectList(json[fallbackKey])
          .map(
            (m) => m is Map
                ? JsonSafe.asIntOrNull(m['id'])
                : (m is int ? m : int.tryParse(m.toString())),
          )
          .whereType<int>()
          .toList();
    }

    // Member and leader records, when the list carries them as objects; an
    // older payload of bare ids yields none (the card then shows only counts).
    List<EmployeeBrief> people(String key) => [
      for (final item in JsonSafe.asObjectList(json[key]))
        if (item is Map) EmployeeBrief.fromJson(JsonSafe.asMap(item)),
    ];

    final members = json['members'];
    return Team(
      id: JsonSafe.asInt(json['id'], fallback: -1),
      name: JsonSafe.asString(json['name']),
      color: JsonSafe.asString(json['color']),
      language: JsonSafe.asString(json['language']),
      isActive: JsonSafe.asBool(json['is_active'], fallback: true),
      memberCount: members is List
          ? members.length
          : JsonSafe.asInt(json['member_count']),
      leaderNames: names('leaders'),
      description: JsonSafe.asString(json['description']),
      memberIds: ids('member_ids', 'members'),
      leaderIds: ids('leader_ids', 'leaders'),
      members: people('members'),
      leaders: people('leaders'),
      isSystemDefault: JsonSafe.asBool(json['is_system_default']),
      incoming: JsonSafe.parseList(
        json['incoming'],
        ConnectionRouting.fromJson,
      ),
    );
  }
}

class Customer {
  const Customer({
    required this.id,
    required this.displayName,
    required this.lifecycleStage,
    required this.conversationCount,
    this.avatarUrl = '',
    this.email = '',
    this.phone = '',
    this.city = '',
    this.country = '',
    this.preferredLanguage = '',
    this.providers = const [],
    this.identities = const [],
    this.lastSeenAt,
  });

  final int id;
  final String displayName;
  final String lifecycleStage;
  final int conversationCount;
  final String avatarUrl;
  final String email;
  final String phone;
  final String city;
  final String country;
  final String preferredLanguage;

  /// Channels this customer has been seen on, for the row's provider icons.
  final List<String> providers;

  /// The channel accounts behind [providers]; the WhatsApp number lives here
  /// (`identities[].external_id`) when the backend has no stored [phone].
  final List<CustomerIdentity> identities;
  final DateTime? lastSeenAt;

  /// A stored [phone] if there is one, else the WhatsApp identity's number.
  /// The same rule as `CustomerDetail.displayPhone`, over the same helper.
  String get displayPhone =>
      phone.trim().isNotEmpty ? phone : whatsappPhoneOf(identities);

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    id: JsonSafe.asInt(json['id'], fallback: -1),
    displayName: JsonSafe.asString(json['display_name']),
    lifecycleStage: JsonSafe.asString(
      json['lifecycle_stage'],
      fallback: 'UNKNOWN',
    ),
    conversationCount: JsonSafe.asInt(json['conversation_count']),
    avatarUrl: JsonSafe.asString(json['avatar_url']),
    email: JsonSafe.asString(json['email']),
    phone: JsonSafe.asString(json['phone']),
    city: JsonSafe.asString(json['city']),
    country: JsonSafe.asString(json['country']),
    preferredLanguage: JsonSafe.asString(json['preferred_language']),
    providers: JsonSafe.asObjectList(json['identities'])
        .map((i) => i is Map ? JsonSafe.asString(i['provider']) : '')
        .where((p) => p.isNotEmpty)
        .toSet()
        .toList(),
    identities: JsonSafe.asObjectList(json['identities'])
        .whereType<Map>()
        .map((i) => CustomerIdentity.fromJson(Map<String, dynamic>.from(i)))
        .toList(),
    lastSeenAt: DateTime.tryParse(JsonSafe.asString(json['last_seen_at'])),
  );

  /// Whether [subtitle] is the phone number (no email to take precedence).
  bool get subtitleIsPhone => email.isEmpty && displayPhone.isNotEmpty;

  String get subtitle {
    if (email.isNotEmpty) return email;
    if (displayPhone.isNotEmpty) return displayPhone;
    if (city.isNotEmpty) return city;
    return '—';
  }
}

class ChannelConnection {
  const ChannelConnection({
    required this.id,
    required this.provider,
    required this.displayName,
    required this.status,
    required this.isActive,
    this.providerDisplay = '',
    this.externalAccountId = '',
    this.avatarUrl = '',
    this.statusDetail = '',
    this.conversationCount = 0,
    this.isMuted = false,
    this.mutedAt,
    this.mutedByName = '',
    this.hasCredentials = false,
    this.isOperational = false,
    this.tokenExpiresAt,
    this.tokenDaysRemaining,
    this.connectedAt,
    this.lastSyncAt,
    this.lastMessageAt,
    this.tiktokReadiness,
  });

  final int id;
  final String provider;
  final String providerDisplay;
  final String displayName;

  /// The provider's own identifier for this account — a WhatsApp phone
  /// number id, a Page id, and so on. Never a credential: the backend never
  /// includes a token or secret in this payload.
  final String externalAccountId;
  final String avatarUrl;
  final String status;
  final bool isActive;
  final String statusDetail;
  final int conversationCount;

  /// Muted channels keep ingesting and analysing messages — they simply stop
  /// appearing in the inbox, stop counting toward badges and stop being
  /// routed. Distinct from disconnecting, which stops ingestion entirely.
  final bool isMuted;
  final DateTime? mutedAt;

  /// Empty when the channel isn't muted, or Scenario acted rather than an
  /// employee.
  final String mutedByName;

  /// Whether a credential is currently stored. False after a disconnect, or
  /// before one is ever attached.
  final bool hasCredentials;

  /// Whether this platform can actually exchange messages yet — distinct
  /// from [isConnected], which only reflects Scenario's own record of the
  /// connection.
  final bool isOperational;

  /// Metadata about the stored credential's expiry, refreshed by an hourly
  /// server-side sweep from Meta's own `debug_token`. Never the token itself.
  final DateTime? tokenExpiresAt;
  final int? tokenDaysRemaining;

  final DateTime? connectedAt;
  final DateTime? lastSyncAt;
  final DateTime? lastMessageAt;

  /// What the check straight after connecting a TikTok account found. Null
  /// for other providers.
  final TikTokReadiness? tiktokReadiness;

  factory ChannelConnection.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('channel_id') || json.containsKey('customer')) {
      throw const FormatException(
        'Expected Channel JSON but received Conversation JSON',
      );
    }
    return ChannelConnection(
      id: JsonSafe.asInt(json['id'], fallback: -1),
      provider: JsonSafe.asString(json['provider']),
      providerDisplay: JsonSafe.asString(json['provider_display']),
      displayName: JsonSafe.asString(json['display_name']),
      externalAccountId: JsonSafe.asString(json['external_account_id']),
      avatarUrl: JsonSafe.asString(json['avatar_url']),
      status: JsonSafe.asString(
        json['status'],
        fallback: json['is_active'] == false ? 'DISCONNECTED' : 'CONNECTED',
      ),
      isActive: JsonSafe.asBool(json['is_active'], fallback: true),
      statusDetail: JsonSafe.asString(json['status_detail']),
      conversationCount: JsonSafe.asInt(json['conversation_count']),
      isMuted: JsonSafe.asBool(json['is_muted']),
      mutedAt: DateTime.tryParse(JsonSafe.asString(json['muted_at'])),
      mutedByName: JsonSafe.asString(json['muted_by_name']),
      hasCredentials: JsonSafe.asBool(json['has_credentials']),
      isOperational: JsonSafe.asBool(json['is_operational']),
      tokenExpiresAt: DateTime.tryParse(
        JsonSafe.asString(json['token_expires_at']),
      ),
      tokenDaysRemaining: JsonSafe.asIntOrNull(json['token_days_remaining']),
      connectedAt: DateTime.tryParse(JsonSafe.asString(json['connected_at'])),
      lastSyncAt: DateTime.tryParse(JsonSafe.asString(json['last_sync_at'])),
      lastMessageAt: DateTime.tryParse(
        JsonSafe.asString(json['last_message_at']),
      ),
      tiktokReadiness: TikTokReadiness.fromJson(json['tiktok_readiness']),
    );
  }

  bool get isConnected => status == 'CONNECTED';
}

/// Whether a connected TikTok account can use Business Messaging, as the
/// server's post-connect check found. TikTok authorizes accounts it will not
/// serve, so an authorization alone is never READY.
class TikTokReadiness {
  const TikTokReadiness({
    required this.state,
    this.reason = '',
    this.providerCode,
    this.requestId = '',
    this.logId = '',
    this.missingScopes = const [],
  });

  /// `READY` | `BLOCKED` | `UNKNOWN`.
  final String state;
  final String reason;
  final int? providerCode;
  final String requestId;
  final String logId;
  final List<String> missingScopes;

  static TikTokReadiness? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    return TikTokReadiness(
      state: JsonSafe.asString(json['state'], fallback: 'UNKNOWN'),
      reason: JsonSafe.asString(json['reason']),
      providerCode: JsonSafe.asIntOrNull(json['provider_code']),
      requestId: JsonSafe.asString(json['request_id']),
      logId: JsonSafe.asString(json['log_id']),
      missingScopes: json['missing_scopes'] is List
          ? [for (final s in json['missing_scopes'] as List) '$s']
          : const [],
    );
  }

  bool get isReady => state == 'READY';

  /// TikTok's own reference for support, never its wording.
  String get reference => [
    if (providerCode != null) 'code $providerCode',
    if (requestId.isNotEmpty) 'request $requestId',
    if (logId.isNotEmpty) 'log $logId',
  ].join(' · ');
}

/// The result of `POST /channels/{id}/test/` — always a 200, `ok: false`
/// included. Never treat a false [ok] as a client error; it's the adapter
/// honestly reporting it could not verify the connection.
class ChannelTestResult {
  const ChannelTestResult({required this.ok, required this.detail});

  final bool ok;
  final String detail;

  factory ChannelTestResult.fromJson(Map<String, dynamic> json) =>
      ChannelTestResult(
        ok: JsonSafe.asBool(json['ok']),
        detail: JsonSafe.asString(json['detail']),
      );
}

/// The result of a provider disconnect (`POST
/// /integrations/{provider}/{id}/disconnect/`). The connection row survives,
/// deactivated — this is not a delete.
class ChannelConnectionState {
  const ChannelConnectionState({required this.status, required this.detail});

  final String status;
  final String detail;

  factory ChannelConnectionState.fromJson(Map<String, dynamic> json) =>
      ChannelConnectionState(
        status: JsonSafe.asString(json['status']),
        detail: JsonSafe.asString(json['detail']),
      );
}

/// The result of `POST /integrations/whatsapp/{id}/check-status/` — a fresh
/// read of the channel after asking Meta whether the number can send and
/// receive yet.
class WhatsAppChannelStatus {
  const WhatsAppChannelStatus({
    required this.id,
    required this.displayName,
    required this.status,
    required this.detail,
  });

  final int id;
  final String displayName;
  final String status;
  final String detail;

  factory WhatsAppChannelStatus.fromJson(Map<String, dynamic> json) =>
      WhatsAppChannelStatus(
        id: JsonSafe.asInt(json['id'], fallback: -1),
        displayName: JsonSafe.asString(json['display_name']),
        status: JsonSafe.asString(json['status']),
        detail: JsonSafe.asString(json['detail']),
      );
}

/// The result of a `.../authorize/` or `.../connect/` (Meta) or `.../mobile/
/// start/` (WhatsApp Embedded Signup) call — a URL to open in a browser to
/// continue the provider's own OAuth flow. Completion happens server-side
/// against `/integrations/{provider}/callback/`; the app never sees a token.
class ChannelAuthorizationUrl {
  const ChannelAuthorizationUrl({required this.url});

  final String url;

  factory ChannelAuthorizationUrl.fromJson(Map<String, dynamic> json) =>
      ChannelAuthorizationUrl(
        url: JsonSafe.asString(json['authorization_url']),
      );
}

/// A channel that was just attached by a manual token connect — `POST
/// /integrations/whatsapp/connect/` or `POST /integrations/instagram/connect/`.
/// Matches Swagger's `ConnectedChannel` schema exactly.
class ConnectedChannel {
  const ConnectedChannel({
    required this.id,
    required this.displayName,
    required this.status,
    required this.detail,
  });

  final int id;
  final String displayName;
  final String status;
  final String detail;

  factory ConnectedChannel.fromJson(Map<String, dynamic> json) =>
      ConnectedChannel(
        id: JsonSafe.asInt(json['id'], fallback: -1),
        displayName: JsonSafe.asString(json['display_name']),
        status: JsonSafe.asString(json['status']),
        detail: JsonSafe.asString(json['detail']),
      );
}

// --------------------------------------------------------------------------- //
// Dashboard
// --------------------------------------------------------------------------- //
class ConversationMetrics {
  const ConversationMetrics({
    required this.open,
    required this.newCount,
    required this.unassigned,
    required this.waiting,
    required this.resolvedToday,
    required this.unread,
    required this.mineOpen,
  });

  final int open;
  final int newCount;
  final int unassigned;
  final int waiting;
  final int resolvedToday;
  final int unread;
  final int mineOpen;

  factory ConversationMetrics.fromJson(Map<String, dynamic> json) {
    int at(String key) => JsonSafe.asInt(json[key]);
    return ConversationMetrics(
      open: at('open'),
      newCount: at('new'),
      unassigned: at('unassigned'),
      waiting: at('waiting'),
      resolvedToday: json['resolved'] != null
          ? at('resolved')
          : at('resolved_today'),
      unread: at('unread'),
      mineOpen: at('mine_open'),
    );
  }
}

class IntelligenceMetrics {
  const IntelligenceMetrics({
    required this.qualifiedLeads,
    required this.hotLeads,
    required this.purchaseClaims,
    required this.agentConfirmedPurchases,
    required this.confirmedToday,
    required this.pendingReview,
    required this.averageLeadScore,
  });

  final int qualifiedLeads;
  final int hotLeads;

  /// Unverified customer statements. Never labelled as revenue anywhere in the
  /// UI — Scenario has no payment data and cannot confirm them.
  final int purchaseClaims;
  final int agentConfirmedPurchases;
  final int confirmedToday;
  final int pendingReview;
  final double averageLeadScore;

  factory IntelligenceMetrics.fromJson(Map<String, dynamic> json) {
    int at(String key) => JsonSafe.asInt(json[key]);
    return IntelligenceMetrics(
      qualifiedLeads: at('qualified_leads'),
      hotLeads: at('hot_leads'),
      purchaseClaims: at('purchase_claims'),
      agentConfirmedPurchases: at('agent_confirmed_purchases'),
      confirmedToday: at('confirmed_today'),
      pendingReview: at('pending_review'),
      averageLeadScore: JsonSafe.asDouble(json['average_lead_score']),
    );
  }
}

class WorkloadEntry {
  const WorkloadEntry({
    required this.id,
    required this.fullName,
    required this.initials,
    required this.availability,
    required this.openConversations,
    required this.unreadConversations,
    this.avatarUrl = '',
    this.received,
    this.replied,
    this.saleCompleted,
    this.stillAssigned,
    this.reassignedElsewhere,
    this.currentlyUnassigned,
    this.unrepliedStillNeedsReply,
    this.unrepliedReassignedElsewhere,
    this.unrepliedCurrentlyUnassigned,
    this.unrepliedExpired,
    this.unrepliedHandled,
    this.unrepliedHandledAcknowledged,
    this.unrepliedHandledReplied,
    this.unrepliedHandledClosed,
    this.cohortNeedsReplyNow,
  });

  final int id;
  final String fullName;
  final String initials;
  final String availability;

  /// Open conversations in the dashboard period's cohort — not "right now".
  final int openConversations;

  /// Conversations with unread messages, in that same cohort.
  final int unreadConversations;
  final String avatarUrl;

  /// The funnel, all over one cohort — the conversations handed to this
  /// employee during the dashboard's period (`preset` or `from`/`to`, the
  /// same as every other figure) — so `replied` and `saleCompleted` can
  /// never exceed `received`. Null from a server that does not send them:
  /// shown as a dash, never as 0.
  ///
  /// Distinct conversations handed over during the window, from the
  /// ownership-receipt trail.
  final int? received;

  /// Of those, the ones this employee answered themselves (an AI reply, a
  /// colleague's, a WhatsApp Business App echo or a deleted message does not
  /// count).
  final int? replied;

  /// Of those, the ones that ended in a CONFIRMED purchase, credited to
  /// whoever held the conversation when the sale was recorded.
  final int? saleCompleted;

  // The web's hover breakdowns of Received and Replied, sent on the same
  // row. Shown exactly as sent — nothing here is derived from the others.
  // Null from a server that does not send them.

  /// Where [received] is now: these three partition it.
  final int? stillAssigned;
  final int? reassignedElsewhere;
  final int? currentlyUnassigned;

  /// The received conversations this employee did not reply to themselves,
  /// by where they ended up; with [replied] these sum to [received].
  final int? unrepliedStillNeedsReply;
  final int? unrepliedReassignedElsewhere;
  final int? unrepliedCurrentlyUnassigned;
  final int? unrepliedExpired;
  final int? unrepliedHandled;

  /// How the [unrepliedHandled] ones were handled; these sum to it.
  final int? unrepliedHandledAcknowledged;
  final int? unrepliedHandledReplied;
  final int? unrepliedHandledClosed;

  /// A live signal: the cohort's conversations needing a reply right now.
  /// It can overlap [replied] (the customer wrote again), so it is not part
  /// of any sum.
  final int? cohortNeedsReplyNow;

  /// Whether the server sent everything the web's Received breakdown shows.
  bool get hasReceivedBreakdown =>
      received != null &&
      stillAssigned != null &&
      reassignedElsewhere != null &&
      currentlyUnassigned != null;

  /// Whether the server sent everything the web's Replied breakdown shows.
  bool get hasRepliedBreakdown =>
      received != null &&
      replied != null &&
      unrepliedStillNeedsReply != null &&
      unrepliedReassignedElsewhere != null &&
      unrepliedCurrentlyUnassigned != null &&
      unrepliedExpired != null &&
      unrepliedHandled != null &&
      unrepliedHandledAcknowledged != null &&
      unrepliedHandledReplied != null &&
      unrepliedHandledClosed != null &&
      cohortNeedsReplyNow != null;

  factory WorkloadEntry.fromJson(Map<String, dynamic> json) => WorkloadEntry(
    id: JsonSafe.asInt(json['id'], fallback: -1),
    fullName: JsonSafe.asString(json['full_name']),
    initials: JsonSafe.asString(json['initials']),
    availability: JsonSafe.asString(json['availability'], fallback: 'OFFLINE'),
    openConversations: JsonSafe.asInt(json['open_conversations']),
    unreadConversations: JsonSafe.asInt(json['unread_conversations']),
    avatarUrl: JsonSafe.asString(json['avatar_url']),
    received: JsonSafe.asIntOrNull(json['received']),
    replied: JsonSafe.asIntOrNull(json['replied']),
    saleCompleted: JsonSafe.asIntOrNull(json['sale_completed']),
    stillAssigned: JsonSafe.asIntOrNull(json['still_assigned']),
    reassignedElsewhere: JsonSafe.asIntOrNull(json['reassigned_elsewhere']),
    currentlyUnassigned: JsonSafe.asIntOrNull(json['currently_unassigned']),
    unrepliedStillNeedsReply: JsonSafe.asIntOrNull(
      json['unreplied_still_needs_reply'],
    ),
    unrepliedReassignedElsewhere: JsonSafe.asIntOrNull(
      json['unreplied_reassigned_elsewhere'],
    ),
    unrepliedCurrentlyUnassigned: JsonSafe.asIntOrNull(
      json['unreplied_currently_unassigned'],
    ),
    unrepliedExpired: JsonSafe.asIntOrNull(json['unreplied_expired']),
    unrepliedHandled: JsonSafe.asIntOrNull(json['unreplied_handled']),
    unrepliedHandledAcknowledged: JsonSafe.asIntOrNull(
      json['unreplied_handled_acknowledged'],
    ),
    unrepliedHandledReplied: JsonSafe.asIntOrNull(
      json['unreplied_handled_replied'],
    ),
    unrepliedHandledClosed: JsonSafe.asIntOrNull(
      json['unreplied_handled_closed'],
    ),
    cohortNeedsReplyNow: JsonSafe.asIntOrNull(json['cohort_needs_reply_now']),
  );
}

class TeamMetrics {
  const TeamMetrics({required this.onlineAgents, required this.workload});

  final int onlineAgents;

  /// Every qualifying employee (the server caps it at 100), in the server's
  /// order — most received first. Kept as received; nothing is trimmed here.
  final List<WorkloadEntry> workload;

  factory TeamMetrics.fromJson(Map<String, dynamic> json) => TeamMetrics(
    onlineAgents: JsonSafe.asInt(json['online_agents']),
    workload: JsonSafe.parseList(json['workload'], WorkloadEntry.fromJson),
  );
}

class DashboardPeriod {
  const DashboardPeriod({
    required this.preset,
    required this.startAt,
    required this.endAt,
    required this.timezone,
    required this.from,
    required this.to,
  });

  final String preset;
  final String startAt;
  final String endAt;
  final String timezone;
  final String from;
  final String to;

  factory DashboardPeriod.fromJson(Map<String, dynamic> json) =>
      DashboardPeriod(
        preset: JsonSafe.asString(json['preset']),
        startAt: JsonSafe.asString(json['start_at']),
        endAt: JsonSafe.asString(json['end_at']),
        timezone: JsonSafe.asString(json['timezone']),
        from: JsonSafe.asString(json['from']),
        to: JsonSafe.asString(json['to']),
      );
}

class DashboardSummary {
  const DashboardSummary({
    required this.conversations,
    required this.intelligence,
    this.period,
    this.team,
    this.recentConversations = const [],
  });

  final ConversationMetrics conversations;
  final IntelligenceMetrics intelligence;
  final DashboardPeriod? period;

  /// Organization-wide staffing. **Null** when the caller lacks
  /// `analytics.view` — the backend omits the block rather than zeroing it, so
  /// the panel disappears instead of claiming nobody is online.
  final TeamMetrics? team;

  /// Recent activity conversations from `GET /api/dashboard/`.
  final List<Conversation> recentConversations;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) =>
      DashboardSummary(
        conversations: ConversationMetrics.fromJson(
          JsonSafe.asMap(json['conversations']),
        ),
        intelligence: IntelligenceMetrics.fromJson(
          JsonSafe.asMap(json['intelligence']),
        ),
        period: json['period'] is Map
            ? DashboardPeriod.fromJson(JsonSafe.asMap(json['period']))
            : null,
        team: json['team'] is Map
            ? TeamMetrics.fromJson(JsonSafe.asMap(json['team']))
            : null,
        recentConversations: JsonSafe.parseList(
          json['recent_conversations'],
          Conversation.fromJson,
        ),
      );
}

class ChannelVolume {
  const ChannelVolume({
    required this.provider,
    required this.total,
    required this.open,
    required this.unread,
  });

  final String provider;
  final int total;
  final int open;
  final int unread;

  factory ChannelVolume.fromJson(Map<String, dynamic> json) => ChannelVolume(
    provider: JsonSafe.asString(json['provider'], fallback: 'MOCK'),
    total: JsonSafe.asInt(json['total']),
    open: JsonSafe.asInt(json['open']),
    unread: JsonSafe.asInt(json['unread']),
  );
}

/// An individual working interval within an employee's schedule.
///
/// Matches `WorkingHoursWindow` in the OpenAPI schema.
/// `weekday` is 0-indexed where 0 = Monday, 6 = Sunday.
class WorkingHoursWindow {
  const WorkingHoursWindow({
    required this.weekday,
    required this.startTime,
    required this.endTime,
    this.crossesMidnight = false,
  });

  final int weekday;
  final String startTime;
  final String endTime;
  final bool crossesMidnight;

  factory WorkingHoursWindow.fromJson(Map<String, dynamic> json) =>
      WorkingHoursWindow(
        weekday: JsonSafe.asInt(json['weekday']),
        startTime: JsonSafe.asString(json['start_time']),
        endTime: JsonSafe.asString(json['end_time']),
        crossesMidnight: JsonSafe.asBool(json['crosses_midnight']),
      );

  Map<String, dynamic> toJson() => {
    'weekday': weekday,
    'start_time': startTime,
    'end_time': endTime,
    'crosses_midnight': crossesMidnight,
  };

  int get startMinutes {
    final parts = startTime.split(':');
    if (parts.length < 2) return 0;
    return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
  }

  int get endMinutes {
    final parts = endTime.split(':');
    if (parts.length < 2) return 0;
    return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
  }

  /// Whether this window overlaps with [other] on the same weekday.
  bool overlapsWith(WorkingHoursWindow other) {
    if (weekday != other.weekday) return false;
    return startMinutes < other.endMinutes && endMinutes > other.startMinutes;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkingHoursWindow &&
          runtimeType == other.runtimeType &&
          weekday == other.weekday &&
          startTime == other.startTime &&
          endTime == other.endTime &&
          crossesMidnight == other.crossesMidnight;

  @override
  int get hashCode => Object.hash(weekday, startTime, endTime, crossesMidnight);
}

/// Brief representation of the schedule an employee follows.
///
/// Matches `WorkScheduleBrief` in the OpenAPI schema.
class WorkScheduleBrief {
  const WorkScheduleBrief({
    required this.id,
    required this.name,
    required this.isPersonal,
    required this.timezone,
  });

  final int id;
  final String name;
  final bool isPersonal;
  final String timezone;

  factory WorkScheduleBrief.fromJson(Map<String, dynamic> json) =>
      WorkScheduleBrief(
        id: JsonSafe.asInt(json['id']),
        name: JsonSafe.asString(json['name']),
        isPersonal: JsonSafe.asBool(json['is_personal']),
        timezone: JsonSafe.asString(json['timezone']),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'is_personal': isPersonal,
    'timezone': timezone,
  };
}

/// A directory employee row. Richer than [EmployeeBrief], which only carries
/// what an assignment chip needs.
class DirectoryEmployee {
  const DirectoryEmployee({
    required this.id,
    required this.fullName,
    required this.initials,
    required this.email,
    required this.role,
    required this.roleDisplay,
    required this.availability,
    required this.isActive,
    required this.teamNames,
    this.teamIds = const [],
    this.avatarUrl = '',
    this.title = '',
    this.phone = '',
    this.maxOpenChats,
    this.effectiveCapacity,
    this.workingHours = const [],
    this.workSchedule,
    this.routingBlocker = '',
    this.isRoutingReady = true,
    this.routingChannelScope = 'ALL',
    this.routingProviders = const [],
  });

  final int id;
  final String fullName;
  final String initials;
  final String email;
  final String role;
  final String roleDisplay;
  final String availability;
  final bool isActive;
  final List<String> teamNames;

  /// Same order as [teamNames] — used to prefill Edit Employee's team
  /// picker, which needs ids the read model didn't otherwise carry.
  final List<int> teamIds;
  final String avatarUrl;
  final String title;
  final String phone;

  /// Null when the backend omits it rather than 0, which is a real (if
  /// unusual) capacity value.
  final int? maxOpenChats;

  /// Capacity actually applied by routing: override, else org default.
  final int? effectiveCapacity;

  /// Active working intervals by weekday (0 = Monday .. 6 = Sunday).
  final List<WorkingHoursWindow> workingHours;

  /// Schedule metadata including timezone if configured.
  final WorkScheduleBrief? workSchedule;

  final String routingBlocker;
  final bool isRoutingReady;

  /// `ALL` or `SELECTED`. A hard limit on which channels' conversations this
  /// employee can be assigned/routed to — narrower than [teamNames], and
  /// unrelated to visibility (narrowing it never removes conversations
  /// already owned).
  final String routingChannelScope;

  /// The providers this employee handles when [routingChannelScope] is
  /// `SELECTED` — `FACEBOOK` | `INSTAGRAM` | `WHATSAPP` | `TIKTOK`. Empty
  /// when the scope is `ALL`.
  final List<String> routingProviders;

  factory DirectoryEmployee.fromJson(
    Map<String, dynamic> json,
  ) => DirectoryEmployee(
    id: JsonSafe.asInt(json['id'], fallback: -1),
    fullName: JsonSafe.asString(json['full_name']),
    initials: JsonSafe.asString(json['initials']),
    email: JsonSafe.asString(json['email']),
    role: JsonSafe.asString(json['role'], fallback: 'AGENT'),
    roleDisplay: JsonSafe.asString(json['role_display']),
    availability: JsonSafe.asString(json['availability'], fallback: 'OFFLINE'),
    isActive: JsonSafe.asBool(json['is_active'], fallback: true),
    teamNames: JsonSafe.asObjectList(json['teams'])
        .map((t) => t is Map ? JsonSafe.asString(t['name']) : '')
        .where((n) => n.isNotEmpty)
        .toList(),
    teamIds: JsonSafe.asObjectList(json['teams'])
        .map((t) => t is Map ? JsonSafe.asIntOrNull(t['id']) : null)
        .whereType<int>()
        .toList(),
    avatarUrl: JsonSafe.asString(json['avatar_url']),
    title: JsonSafe.asString(json['title']),
    phone: JsonSafe.asString(json['phone']),
    maxOpenChats: JsonSafe.asIntOrNull(json['max_open_chats']),
    effectiveCapacity: JsonSafe.asIntOrNull(json['effective_capacity']),
    workingHours: JsonSafe.asObjectList(json['working_hours'])
        .map((item) {
          if (item is Map<String, dynamic>) {
            return WorkingHoursWindow.fromJson(item);
          } else if (item is Map) {
            return WorkingHoursWindow.fromJson(JsonSafe.asMap(item));
          }
          return null;
        })
        .whereType<WorkingHoursWindow>()
        .toList(),
    workSchedule: json['work_schedule'] is Map<String, dynamic>
        ? WorkScheduleBrief.fromJson(
            json['work_schedule'] as Map<String, dynamic>,
          )
        : (json['work_schedule'] is Map
              ? WorkScheduleBrief.fromJson(
                  JsonSafe.asMap(json['work_schedule']),
                )
              : null),
    routingBlocker: JsonSafe.asString(json['routing_blocker']),
    isRoutingReady: JsonSafe.asBool(json['is_routing_ready'], fallback: true),
    routingChannelScope: JsonSafe.asString(
      json['routing_channel_scope'],
      fallback: 'ALL',
    ),
    routingProviders: JsonSafe.asStringList(json['routing_providers']),
  );
}

/// `POST /teams/{id}/membership-impact/` — what saving a roster would do to
/// the work the team already owns. Read-only; the server changes nothing.
///
/// [teamFirst] is false for an organization outside the team-first rollout,
/// and every count is then zero: removing somebody from a team does not move
/// that organization's conversations.
class TeamMembershipImpact {
  const TeamMembershipImpact({
    required this.teamFirst,
    required this.teamName,
    this.affectedConversations = 0,
    this.redistributable = 0,
    this.stranded = 0,
    this.teamActiveConversations = 0,
    this.leavesTeamWithoutEligibleEmployee = false,
  });

  final bool teamFirst;
  final String teamName;

  /// Active conversations the team owns that are held by the people being
  /// removed.
  final int affectedConversations;

  /// Of those, how many can be redistributed inside the team now.
  final int redistributable;

  /// Of those, how many stay unassigned in the team — nobody eligible is
  /// left to take them.
  final int stranded;
  final int teamActiveConversations;
  final bool leavesTeamWithoutEligibleEmployee;

  /// Whether the save needs the administrator's confirmation — the web's
  /// own test.
  bool get needsConfirmation =>
      teamFirst &&
      (affectedConversations > 0 || leavesTeamWithoutEligibleEmployee);

  factory TeamMembershipImpact.fromJson(Map<String, dynamic> json) =>
      TeamMembershipImpact(
        teamFirst: JsonSafe.asBool(json['team_first']),
        teamName: JsonSafe.asString(json['team_name']),
        affectedConversations: JsonSafe.asInt(json['affected_conversations']),
        redistributable: JsonSafe.asInt(json['redistributable']),
        stranded: JsonSafe.asInt(json['stranded']),
        teamActiveConversations: JsonSafe.asInt(
          json['team_active_conversations'],
        ),
        leavesTeamWithoutEligibleEmployee: JsonSafe.asBool(
          json['leaves_team_without_eligible_employee'],
        ),
      );
}

/// The team an incoming account routes to (`EntryTeamRef`), and what kind of
/// team it is — the system default ("Global") is labelled from
/// [isSystemDefault], never from its name.
class EntryTeamRef {
  const EntryTeamRef({
    required this.id,
    required this.name,
    this.isActive = true,
    this.isSystemDefault = false,
  });

  final int id;
  final String name;
  final bool isActive;
  final bool isSystemDefault;

  static EntryTeamRef? fromJson(Object? json) {
    if (json is! Map) return null;
    final map = JsonSafe.asMap(json);
    final id = JsonSafe.asIntOrNull(map['id']);
    if (id == null) return null;
    return EntryTeamRef(
      id: id,
      name: JsonSafe.asString(map['name']),
      isActive: map['is_active'] == null
          ? true
          : JsonSafe.asBool(map['is_active']),
      isSystemDefault: JsonSafe.asBool(map['is_system_default']),
    );
  }
}

/// Where an account's entry team comes from — the three states the server
/// distinguishes, read exactly as the web reads them.
enum EntryTeamSource {
  /// `configured` and `explicit`: a rule names this account.
  explicit,

  /// `configured`, not `explicit`: a provider rule covers the whole channel
  /// and this account inherits it.
  inherited,

  /// Not `configured` (`fallback`): nothing maps the account, so the system
  /// default team owns its conversations at runtime. A gap to fill, not a
  /// setting — and never filled in by the app.
  notConfigured,
}

/// One row of `GET /routing/entry-teams/` (`ConnectionRouting`): an account
/// and the teams a message arriving on it can be routed to ([teams]) — an
/// account may feed several; each conversation still belongs to exactly one,
/// the least-loaded staffed team in the set. Every value is the server's —
/// the same rows its router reads.
class ConnectionRouting {
  const ConnectionRouting({
    required this.channelConnectionId,
    required this.provider,
    required this.displayName,
    this.status = '',
    this.isLive = false,
    this.team,
    this.scope = '',
    this.explicit = false,
    this.fallback = false,
    this.configured = false,
    this.reason = '',
    this.routableEmployeeCount = 0,
    this.ruleIds = const [],
    this.teams = const [],
    this.routableByTeam = const {},
  });

  final int channelConnectionId;
  final String provider;
  final String displayName;
  final String status;
  final bool isLive;

  /// The team new conversations on this account enter — null when the
  /// server names none.
  final EntryTeamRef? team;
  final String scope;
  final bool explicit;
  final bool fallback;
  final bool configured;

  /// Why nothing matched, when [fallback].
  final String reason;

  /// How many people in [team] can be given work. Zero means nobody.
  final int routableEmployeeCount;
  final List<int> ruleIds;

  /// Every team that receives this account's new conversations (`teams`):
  /// the ones set here when [explicit], the channel rule's when inherited,
  /// the system team standing in when not configured.
  final List<EntryTeamRef> teams;

  /// How many people can be given work, per team id (`routable_by_team`).
  /// Only what the server sent: a team missing here is not known to be zero.
  final Map<int, int> routableByTeam;

  EntryTeamSource get source => !configured
      ? EntryTeamSource.notConfigured
      : explicit
      ? EntryTeamSource.explicit
      : EntryTeamSource.inherited;

  /// The receiving teams that can be named in `team_ids` — [teams] less the
  /// system team, which the server stands in with but refuses to be named.
  /// What a selection starts from, as on the web.
  Set<int> get selectableTeamIds => {
    for (final t in teams)
      if (!t.isSystemDefault) t.id,
  };

  factory ConnectionRouting.fromJson(Map<String, dynamic> json) =>
      ConnectionRouting(
        channelConnectionId: JsonSafe.asInt(
          json['channel_connection_id'],
          fallback: -1,
        ),
        provider: JsonSafe.asString(json['provider']),
        displayName: JsonSafe.asString(json['display_name']),
        status: JsonSafe.asString(json['status']),
        isLive: JsonSafe.asBool(json['is_live']),
        team: EntryTeamRef.fromJson(json['team']),
        scope: JsonSafe.asString(json['scope']),
        explicit: JsonSafe.asBool(json['explicit']),
        fallback: JsonSafe.asBool(json['fallback']),
        configured: JsonSafe.asBool(json['configured']),
        reason: JsonSafe.asString(json['reason']),
        routableEmployeeCount: JsonSafe.asInt(json['routable_employee_count']),
        ruleIds: [
          for (final id in JsonSafe.asObjectList(json['rule_ids']))
            ?JsonSafe.asIntOrNull(id),
        ],
        // A response from before accounts could feed several teams carries
        // only `team`: that one team is then the whole set.
        teams: json.containsKey('teams')
            ? [
                for (final item in JsonSafe.asObjectList(json['teams']))
                  ?EntryTeamRef.fromJson(item),
              ]
            : [?EntryTeamRef.fromJson(json['team'])],
        routableByTeam: {
          for (final entry in JsonSafe.asMap(json['routable_by_team']).entries)
            // Left out when the key is not a team id or the count no number.
            ?int.tryParse(entry.key): ?JsonSafe.asIntOrNull(entry.value),
        },
      );
}
