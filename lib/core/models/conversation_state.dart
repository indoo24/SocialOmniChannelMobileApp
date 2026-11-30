/// An organization's own conversation states ("Waiting for payment",
/// "Quote sent") — `GET|POST /conversation-states/`.
///
/// Each one sits over a built-in status (`base_status`), which is what the
/// rest of the system keeps reading: SLAs, inbox counts, routing. Choosing
/// one for a conversation (`POST /conversations/{id}/status/` with
/// `custom_state_id`) sets that built-in status and shows the state's own
/// word and colour. `base_status` is fixed once the state exists.
library;

import '../utils/json_safe.dart';

/// The built-in statuses a new state can stand for — the web's own list:
/// the ones a conversation is worked in, not the ones that finish it.
const customStateBaseStatuses = [
  'NEW',
  'OPEN',
  'WAITING_CUSTOMER',
  'WAITING_INTERNAL',
];

/// The colours a state can take — the web's palette, as the `#rrggbb`
/// strings the server stores. The first is the default.
const customStateColors = [
  '#2563eb',
  '#7c3aed',
  '#0891b2',
  '#059669',
  '#ca8a04',
  '#ea580c',
  '#dc2626',
  '#64748b',
];

/// A state, as the list and a conversation's `custom_state` carry it. The
/// conversation's copy (`ConversationCustomStateBrief`) has no [slug],
/// [displayOrder] or [conversationCount]; they are then empty.
class ConversationCustomState {
  const ConversationCustomState({
    required this.id,
    required this.label,
    this.color = '',
    this.baseStatus = '',
    this.slug = '',
    this.isActive = true,
    this.displayOrder = 0,
    this.conversationCount = 0,
  });

  final int id;
  final String label;
  final String color;

  /// The built-in status this state stands for.
  final String baseStatus;
  final String slug;

  /// False once archived: conversations already in it keep it, but it is
  /// offered for nothing new.
  final bool isActive;
  final int displayOrder;

  /// How many conversations are in it now.
  final int conversationCount;

  factory ConversationCustomState.fromJson(Map<String, dynamic> json) =>
      ConversationCustomState(
        id: JsonSafe.asInt(json['id'], fallback: -1),
        label: JsonSafe.asString(json['label']),
        color: JsonSafe.asString(json['color']),
        baseStatus: JsonSafe.asString(json['base_status']),
        slug: JsonSafe.asString(json['slug']),
        isActive: json['is_active'] == null
            ? true
            : JsonSafe.asBool(json['is_active']),
        displayOrder: JsonSafe.asInt(json['display_order']),
        conversationCount: JsonSafe.asInt(json['conversation_count']),
      );

  /// Null for anything that is not a state — a conversation in a plain
  /// built-in status.
  static ConversationCustomState? fromJsonOrNull(Object? json) {
    if (json is! Map) return null;
    final map = JsonSafe.asMap(json);
    if (JsonSafe.asIntOrNull(map['id']) == null) return null;
    return ConversationCustomState.fromJson(map);
  }
}
