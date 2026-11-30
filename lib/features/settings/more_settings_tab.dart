/// The "More settings" tab in SettingsScreen — its own sections behind a
/// row of sub-tabs, the way the AI section is laid out: Customer fields,
/// Saved replies, Conversation states, Team markers and Export data, each
/// offered only to whoever may use it, each opened on its own.
///
/// Who sees what:
///  * Customer fields — `customer.view` (managing them, `customer_field.manage`).
///  * Saved replies — `conversation.reply`.
///  * Conversation states — `team.manage`, the web's rule for its page.
///  * Team markers — `team.manage`, while the organization uses conversation
///    markers (`conversation_markers_enabled`), as on the web.
///  * Export data — `crm.export`.
///
/// Its tab bar moves between sections by tapping only: this whole tab is a
/// page of Settings' swipeable tabs, and a second swipe target inside it
/// would make the outer one unreachable from here. A section is built the
/// first time it opens and then kept, so switching back does not lose what
/// it loaded or what was typed into it.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/employee.dart';
import '../../core/providers.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/csv_export.dart';
import '../../l10n/l10n_extensions.dart';
import '../authentication/auth_controller.dart';
import '../customer_fields/customer_fields_settings_screen.dart';
import '../saved_replies/saved_replies_settings_screen.dart';
import 'conversation_states_settings.dart';
import 'team_markers_settings.dart';

/// One section of the More tab.
enum MoreSection {
  customerFields,
  savedReplies,
  conversationStates,
  teamMarkers,
  exportData,
}

/// The sections [employee] may use, in the order they are shown.
List<MoreSection> moreSectionsFor(Employee? employee) {
  if (employee == null) return const [];
  return [
    if (employee.can(Perm.customerView)) MoreSection.customerFields,
    if (employee.can(Perm.conversationReply)) MoreSection.savedReplies,
    if (employee.can(Perm.teamManage)) MoreSection.conversationStates,
    if (employee.can(Perm.teamManage) && employee.conversationMarkersEnabled)
      MoreSection.teamMarkers,
    if (employee.can(Perm.crmExport)) MoreSection.exportData,
  ];
}

class MoreSettingsTab extends ConsumerWidget {
  const MoreSettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = moreSectionsFor(ref.watch(currentEmployeeProvider));
    if (sections.isEmpty) return const SizedBox.shrink();
    // Keyed by what is offered, so a change of permissions starts the tab
    // bar again rather than pointing at a section that is gone.
    return _MoreSections(
      key: ValueKey(sections.map((s) => s.name).join(',')),
      sections: sections,
    );
  }
}

class _MoreSections extends StatefulWidget {
  const _MoreSections({required this.sections, super.key});

  final List<MoreSection> sections;

  @override
  State<_MoreSections> createState() => _MoreSectionsState();
}

class _MoreSectionsState extends State<_MoreSections>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final TabController _tabs = TabController(
    length: widget.sections.length,
    vsync: this,
  )..addListener(_onTab);

  /// Sections built so far; each is built the first time it opens, then kept.
  late final _visited = <MoreSection>{widget.sections.first};

  /// Swiping to another Settings tab should not lose any of that either.
  @override
  bool get wantKeepAlive => true;

  void _onTab() {
    _visited.add(widget.sections[_tabs.index]);
    setState(() {});
  }

  @override
  void dispose() {
    _tabs
      ..removeListener(_onTab)
      ..dispose();
    super.dispose();
  }

  static String _id(MoreSection section) => switch (section) {
    MoreSection.customerFields => 'customer-fields',
    MoreSection.savedReplies => 'saved-replies',
    MoreSection.conversationStates => 'conversation-states',
    MoreSection.teamMarkers => 'team-markers',
    MoreSection.exportData => 'export-data',
  };

  String _label(BuildContext context, MoreSection section) {
    final l10n = context.l10n;
    return switch (section) {
      MoreSection.customerFields => l10n.customerFieldsTabTitle,
      MoreSection.savedReplies => l10n.savedRepliesTitle,
      MoreSection.conversationStates => l10n.customStateManageTitle,
      MoreSection.teamMarkers => l10n.moreTabTeamMarkers,
      MoreSection.exportData => l10n.exportDataSectionTitle,
    };
  }

  Widget _build(MoreSection section) => KeyedSubtree(
    key: Key('more-section-${_id(section)}'),
    child: switch (section) {
      MoreSection.customerFields => const CustomerFieldsSettingsTab(),
      MoreSection.savedReplies => const SavedRepliesSettingsTab(),
      MoreSection.conversationStates => const ConversationStatesSettings(),
      MoreSection.teamMarkers => const TeamMarkersSettings(),
      MoreSection.exportData => ListView(
        padding: const EdgeInsets.all(Space.lg),
        children: const [_ExportDataSection()],
      ),
    },
  );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final sections = widget.sections;
    // One section: nothing to choose between.
    if (sections.length == 1) return _build(sections.single);

    final current = sections[_tabs.index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TabBar(
          key: const Key('more-section-tabs'),
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            for (final section in sections)
              Tab(
                key: Key('more-tab-${_id(section)}'),
                text: _label(context, section),
              ),
          ],
        ),
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              for (final section in sections)
                if (_visited.contains(section))
                  Offstage(
                    offstage: section != current,
                    child: TickerMode(
                      enabled: section == current,
                      child: _build(section),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExportDataSection extends ConsumerStatefulWidget {
  const _ExportDataSection();

  @override
  ConsumerState<_ExportDataSection> createState() => _ExportDataSectionState();
}

class _ExportDataSectionState extends ConsumerState<_ExportDataSection> {
  bool _exportingConversations = false;
  bool _exportingCustomers = false;

  Future<void> _exportConversations() async {
    if (_exportingConversations) return;
    setState(() => _exportingConversations = true);
    try {
      final employee = ref.read(currentEmployeeProvider);
      await exportCsvAndShare(
        context,
        fetch: () => ref
            .read(conversationRepositoryProvider)
            .exportCsv(currentEmployeeId: employee?.id),
        fileNamePrefix: 'conversations',
      );
    } finally {
      if (mounted) setState(() => _exportingConversations = false);
    }
  }

  Future<void> _exportCustomers() async {
    if (_exportingCustomers) return;
    setState(() => _exportingCustomers = true);
    try {
      await exportCsvAndShare(
        context,
        fetch: () => ref.read(directoryRepositoryProvider).exportCustomersCsv(),
        fileNamePrefix: 'customers',
      );
    } finally {
      if (mounted) setState(() => _exportingCustomers = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.l10n.exportDataSectionTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: Space.sm),
        Text(
          context.l10n.exportDataSectionDescription,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Space.lg),
        Card(
          key: const Key('export-conversations-card'),
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.exportConversationsCsvAction,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: Space.xs),
                Text(
                  context.l10n.exportConversationsSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Space.md),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: _buildConversationsButton(context),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.md),
        Card(
          key: const Key('export-customers-card'),
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.exportCustomersCsvAction,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: Space.xs),
                Text(
                  context.l10n.exportCustomersSubtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Space.md),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: _buildCustomersButton(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConversationsButton(BuildContext context) {
    return FilledButton.icon(
      key: const Key('export-conversations-csv-button'),
      onPressed: _exportingConversations ? null : _exportConversations,
      icon: _exportingConversations
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.download_rounded, size: 18),
      label: Text(context.l10n.exportActionLabel),
    );
  }

  Widget _buildCustomersButton(BuildContext context) {
    return FilledButton.icon(
      key: const Key('export-customers-csv-button'),
      onPressed: _exportingCustomers ? null : _exportCustomers,
      icon: _exportingCustomers
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.download_rounded, size: 18),
      label: Text(context.l10n.exportActionLabel),
    );
  }
}
