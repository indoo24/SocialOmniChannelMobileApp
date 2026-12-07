/// Settings — profile, security, and connected channels.
///
/// Tabs mirror the web client's, including the rule that decides which are
/// shown: Channels needs `channel.view` (ADMIN and SUPERVISOR), while Profile
/// is self-service and belongs to every role. A tab the role cannot use is not
/// rendered at all rather than rendered onto a 403 — the bug the web client
/// had, and not one worth porting.
///
/// Security (change password, session info) is not a tab of its own: it is a
/// section at the bottom of Profile. Both are self-service and shown to every
/// role, so splitting them bought a tab-bar slot's worth of navigation for no
/// difference in permissions — and on a phone the scrollable tab bar made the
/// last tab easy to miss entirely.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/router.dart';
import '../../core/api/api_exception.dart';
import '../../core/models/directory.dart';
import '../../core/models/employee.dart';
import '../../core/models/routing_policy.dart';
import '../../core/preferences/preferences_controller.dart';
import '../../core/providers.dart';
import '../../core/realtime/realtime_bridge.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatting.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/app_drawer.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/user_account_menu.dart';
import '../../l10n/l10n_extensions.dart';
import '../ai_knowledge/ai_knowledge_providers.dart';
import '../ai_knowledge/ai_knowledge_settings_tab.dart';
import '../authentication/auth_controller.dart';
import '../notifications/notification_bell_button.dart';
import '../conversations/inbox_controller.dart';
import '../devices/mobile_devices_section.dart';
import '../directory/directory_providers.dart';
import '../messages/conversation_controller.dart';
import 'channel_connect_sheets.dart';
import 'distribution_method_card.dart';
import 'more_settings_tab.dart';
import 'settings_skeleton.dart';
import 'workload_window_card.dart';
import 'appearance_settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({this.initialTab, this.initialSection, super.key});

  /// The tab to open on, by id (`channels`, `routing`, `profile`, `more`,
  /// `ai`) — from `/settings?tab=`. Unknown, or not offered to this role:
  /// the first tab.
  final String? initialTab;

  /// A section of [initialTab] to scroll to — from `/settings?section=`.
  /// Only [rotationSection] on the Routing tab is recognised.
  final String? initialSection;

  /// The Routing tab's id, for links that open it.
  static const routingTab = 'routing';

  /// The Routing tab's turn order card, for links that open it.
  static const rotationSection = 'rotation';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employee = ref.watch(currentEmployeeProvider);
    if (employee == null) {
      return const SettingsSkeleton();
    }

    final canSeeChannels = employee.can(Perm.channelView);
    final canManageRouting = employee.can(Perm.routingManage);
    final canSeeCustomerFields = employee.can(Perm.customerView);
    final canSeeSavedReplies = employee.can(Perm.conversationReply);
    final canExport = employee.can(Perm.crmExport);
    // Conversation states and team markers are `team.manage`.
    final canManageStates = employee.can(Perm.teamManage);
    final canSeeMoreSettings =
        canSeeCustomerFields ||
        canSeeSavedReplies ||
        canExport ||
        canManageStates;
    // `ai_knowledge.manage` and an organization inside the AI pilot — the
    // web's rule for its AI & Knowledge tab.
    final canSeeAiKnowledge = ref.watch(canManageAiKnowledgeProvider);

    // Order is Channels, Routing, Profile, More, AI. Profile sits ahead of
    // More because every role has it, so it lands at a stable position no
    // matter which of the permission-gated tabs above are present; More is
    // the catch-all. AI & Knowledge is its own tab rather than a section of
    // More (where the web nests it): it has five tabs of its own, and would
    // bury Export data under them on a phone.
    final tabs = <(String, String, Widget)>[
      if (canSeeChannels)
        ('channels', context.l10n.tabChannels, const _ChannelsTab()),
      if (canManageRouting)
        (
          routingTab,
          context.l10n.tabAssignment,
          _AssignmentTab(
            initialSection: initialTab == routingTab ? initialSection : null,
          ),
        ),
      ('profile', context.l10n.tabProfile, const ProfileTab()),
      if (canSeeMoreSettings)
        ('more', context.l10n.tabMoreSettings, const MoreSettingsTab()),
      if (canSeeAiKnowledge)
        ('ai', context.l10n.tabAiKnowledge, const AiKnowledgeSettingsTab()),
    ];
    final initialIndex = tabs.indexWhere((t) => t.$1 == initialTab);

    return DefaultTabController(
      // Keyed so a link to another tab of an open Settings screen opens it.
      key: ValueKey('settings-tabs-$initialTab-$initialSection'),
      initialIndex: initialIndex < 0 ? 0 : initialIndex,
      length: tabs.length,
      child: Scaffold(
        drawer: const AppDrawer(),
        appBar: AppBar(
          title: Text(context.l10n.settingsTitle),
          actions: [
            const NotificationBellButton(),
            const UserAccountMenuButton(),
            const SizedBox(width: Space.xs),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [for (final (_, label, _) in tabs) Tab(text: label)],
          ),
        ),
        body: TabBarView(children: [for (final (_, _, view) in tabs) view]),
      ),
    );
  }
}

// --------------------------------------------------------------------------- //
// Profile
// --------------------------------------------------------------------------- //
/// Identity and sign-out.
///
/// Setting your own availability used to live here, but it is one of the three
/// gates the routing engine uses to hand out work — an agent going on break
/// needs it to hand, not buried in a settings tab they rarely open. It now sits
/// in the account menu (`user_account_menu.dart`), reachable from anywhere.
class ProfileTab extends ConsumerStatefulWidget {
  const ProfileTab({super.key});

  @override
  ConsumerState<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<ProfileTab> {
  @override
  Widget build(BuildContext context) {
    final employee = ref.watch(currentEmployeeProvider);
    final theme = Theme.of(context);

    if (employee == null) return const LoadingState();

    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        Row(
          children: [
            InitialsAvatar(
              initials: employee.initials,
              imageUrl: employee.avatarUrl,
              size: 56,
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(employee.fullName, style: theme.textTheme.titleLarge),
                  Text(employee.email, style: theme.textTheme.bodySmall),
                  const SizedBox(height: Space.xs),
                  Row(
                    children: [
                      PresenceDot(availability: employee.availability),
                      const SizedBox(width: Space.xs),
                      Text(
                        employee.roleDisplay.isEmpty
                            ? employee.role
                            : employee.roleDisplay,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: Space.xl),
        _ProfileDetailsSection(employee: employee),

        const SizedBox(height: Space.xl),
        const _PreferencesSection(),

        // This employee's own phones and tablets, between their details and
        // Security as on the web's Profile tab.
        const Divider(height: Space.xxl),
        const MobileDevicesSection.mine(),

        // Security lives here rather than in a tab of its own; see the
        // library comment. It replaces the organization/role/sign-out block
        // that used to sit at the bottom: role is already in the header
        // above, and sign-out is in the account menu (top-right, on every
        // screen) rather than buried one tab deep. Organization name and
        // visibility scope are no longer surfaced here — neither is
        // actionable from this screen, and both come back with /auth/me/ if
        // they are ever wanted again.
        const Divider(height: Space.xxl),
        const _SecuritySection(),
      ],
    );
  }
}

class _ProfileDetailsSection extends ConsumerStatefulWidget {
  const _ProfileDetailsSection({required this.employee});

  final Employee employee;

  @override
  ConsumerState<_ProfileDetailsSection> createState() =>
      _ProfileDetailsSectionState();
}

class _ProfileDetailsSectionState
    extends ConsumerState<_ProfileDetailsSection> {
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _email;
  late final TextEditingController _title;
  late final TextEditingController _phone;

  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _firstName = TextEditingController(text: widget.employee.firstName);
    _lastName = TextEditingController(text: widget.employee.lastName);
    _email = TextEditingController(text: widget.employee.email);
    _title = TextEditingController(text: widget.employee.title);
    _phone = TextEditingController(text: widget.employee.phone);
  }

  @override
  void didUpdateWidget(_ProfileDetailsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.employee != widget.employee && !_saving) {
      _firstName.text = widget.employee.firstName;
      _lastName.text = widget.employee.lastName;
      _email.text = widget.employee.email;
      _title.text = widget.employee.title;
      _phone.text = widget.employee.phone;
    }
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _title.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    final firstName = _firstName.text.trim();
    final lastName = _lastName.text.trim();
    final title = _title.text.trim();
    final phone = _phone.text.trim();

    if (firstName.isEmpty) {
      setState(() => _error = context.l10n.profileFirstNameRequiredError);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await ref
          .read(authControllerProvider.notifier)
          .updateProfile(
            firstName: firstName,
            lastName: lastName,
            title: title,
            phone: phone,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.profileUpdatedSnackbar)),
        );
      }
    } on ApiException catch (err) {
      if (mounted) {
        setState(() => _error = err.message);
      }
    } catch (err) {
      if (mounted) {
        setState(() => _error = err.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.profileDetailsSectionTitle,
          style: theme.textTheme.labelSmall?.copyWith(
            letterSpacing: 0.6,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: Space.md),
        if (_error != null) ...[
          InlineError(message: _error!),
          const SizedBox(height: Space.md),
        ],
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _firstName,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: context.l10n.firstNameFieldLabel,
                ),
              ),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: TextField(
                controller: _lastName,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: context.l10n.lastNameFieldLabel,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Space.md),
        TextField(
          controller: _email,
          readOnly: true,
          enabled: false,
          decoration: InputDecoration(
            labelText: context.l10n.emailFieldLabel,
            suffixIcon: const Icon(Icons.lock_outline, size: 18),
          ),
        ),
        const SizedBox(height: Space.md),
        TextField(
          controller: _title,
          decoration: InputDecoration(
            labelText: context.l10n.jobTitleFieldLabel,
          ),
        ),
        const SizedBox(height: Space.md),
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(labelText: context.l10n.phoneFieldLabel),
        ),
        const SizedBox(height: Space.lg),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(context.l10n.saveProfileButton),
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------------------------------- //
// Preferences — theme and language
// --------------------------------------------------------------------------- //
/// Device-level display settings, not tied to the signed-in employee — same
/// section shape as Availability above (label + chips), just persisted
/// locally via [SecureStore] instead of sent to the server.
class _PreferencesSection extends ConsumerWidget {
  const _PreferencesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.preferencesSectionTitle,
          style: theme.textTheme.labelSmall?.copyWith(
            letterSpacing: 0.6,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: Space.md),

        // Colour theme and light/dark mode, both applied immediately.
        const AppearanceSettings(),

        const SizedBox(height: Space.lg),
        Text(context.l10n.languageLabel, style: theme.textTheme.bodySmall),
        const SizedBox(height: Space.sm),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            // Each language's own name, in its own script — not translated
            // by the active locale, the same convention every language
            // picker uses (e.g. "Deutsch" reads the same regardless of the
            // app's current language).
            ChoiceChip(
              label: const Text('English'),
              selected: locale.languageCode == 'en',
              onSelected: (_) =>
                  ref.read(localeProvider.notifier).update(const Locale('en')),
            ),
            ChoiceChip(
              label: const Text('العربية'),
              selected: locale.languageCode == 'ar',
              onSelected: (_) =>
                  ref.read(localeProvider.notifier).update(const Locale('ar')),
            ),
          ],
        ),

        const SizedBox(height: Space.lg),
        const _NotificationPreviewsSwitch(),
      ],
    );
  }
}

/// "Message previews in notifications". Off: a notification says only that
/// a new message arrived — no customer name, no text — on top of whatever the
/// device's own lock-screen privacy setting already hides. Read by the push
/// background isolate the next time it draws a notification.
class _NotificationPreviewsSwitch extends ConsumerWidget {
  const _NotificationPreviewsSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final enabled = ref.watch(notificationPreviewsProvider).value ?? true;

    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      value: enabled,
      onChanged: (value) =>
          ref.read(notificationPreviewsProvider.notifier).setEnabled(value),
      title: Text(
        context.l10n.notificationPreviewsLabel,
        style: theme.textTheme.bodyMedium,
      ),
      subtitle: Text(
        context.l10n.notificationPreviewsHint,
        style: theme.textTheme.bodySmall,
      ),
    );
  }
}

// --------------------------------------------------------------------------- //
// Security
// --------------------------------------------------------------------------- //
/// Change password + session info, rendered inline at the bottom of Profile.
///
/// A `Column`, not a `ListView`: Profile's own `ListView` is the scrollable,
/// and nesting a second one inside it gives an unbounded-height error. Same
/// shape as [_PreferencesSection], so the two read as sibling sections.
class _SecuritySection extends ConsumerStatefulWidget {
  const _SecuritySection();

  @override
  ConsumerState<_SecuritySection> createState() => _SecuritySectionState();
}

class _SecuritySectionState extends ConsumerState<_SecuritySection> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  bool _busy = false;
  String? _currentPasswordError;
  String? _newPasswordError;
  String? _generalError;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _currentPasswordError = null;
      _newPasswordError = null;
      _generalError = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .changePassword(
            currentPassword: _current.text,
            newPassword: _next.text,
          );
      if (!mounted) return;
      _current.clear();
      _next.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.passwordChangedMessage)),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      final newPassErr =
          error.fieldError('new_password') ?? error.fieldError('password');
      final currentPassErr = error.fieldError('current_password');
      final nonFieldErr =
          error.fieldError('non_field_errors') ?? error.fieldError('detail');

      setState(() {
        _newPasswordError = newPassErr;
        _currentPasswordError = currentPassErr;
        if (newPassErr == null && currentPassErr == null) {
          _generalError = nonFieldErr ?? error.message;
        } else {
          _generalError = nonFieldErr;
        }
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.securitySectionTitle,
          style: theme.textTheme.labelSmall?.copyWith(
            letterSpacing: 0.6,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: Space.md),
        Text(
          context.l10n.changePasswordTitle,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: Space.lg),
        TextField(
          controller: _current,
          obscureText: true,
          autofillHints: const [AutofillHints.password],
          decoration: InputDecoration(
            labelText: context.l10n.currentPasswordLabel,
          ),
        ),
        if (_currentPasswordError != null) ...[
          const SizedBox(height: Space.sm),
          InlineError(message: _currentPasswordError!),
        ],
        const SizedBox(height: Space.md),
        TextField(
          controller: _next,
          obscureText: true,
          autofillHints: const [AutofillHints.newPassword],
          decoration: InputDecoration(
            labelText: context.l10n.newPasswordLabel,
            helperText: context.l10n.newPasswordHint,
          ),
        ),
        if (_newPasswordError != null) ...[
          const SizedBox(height: Space.sm),
          InlineError(message: _newPasswordError!),
        ],
        if (_generalError != null) ...[
          const SizedBox(height: Space.md),
          InlineError(message: _generalError!),
        ],
        const SizedBox(height: Space.lg),
        // Stretched explicitly: the old ListView made this full-width for
        // free, a Column would shrink-wrap it and change the button's look.
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(context.l10n.updatePasswordButton),
          ),
        ),

        const Divider(height: Space.xxl),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.shield_outlined,
              size: 18,
              color: ScenarioColors.success,
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.sessionInfoTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: Space.xs),
                  Text(
                    context.l10n.sessionInfoBody,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// --------------------------------------------------------------------------- //
// Channels
// --------------------------------------------------------------------------- //
/// Connected platforms: status, activity, and the actions the backend
/// actually exposes per provider.
///
/// Onboarding a *new* channel from scratch (the Meta app-review-gated OAuth
/// dialogs) still starts here rather than a native form — every connect
/// action below hands off to a browser and completes server-side against
/// `/integrations/{provider}/callback/`, the same way the web client's popup
/// does. What changed from the previous read-only version is that connecting
/// *another* account for a provider already on this list, disconnecting one,
/// and (for WhatsApp) re-checking readiness are all real, path-only backend
/// calls with no OAuth redirect of their own — so those now happen in-app.
class _ChannelsTab extends ConsumerStatefulWidget {
  const _ChannelsTab();

  @override
  ConsumerState<_ChannelsTab> createState() => _ChannelsTabState();
}

class _ChannelsTabState extends ConsumerState<_ChannelsTab> {
  final Set<String> _collapsedProviders = {};

  void _toggleExpanded(String provider) {
    setState(() {
      if (_collapsedProviders.contains(provider)) {
        _collapsedProviders.remove(provider);
      } else {
        _collapsedProviders.add(provider);
      }
    });
  }

  static const _supportedCatalogProviders = [
    'WHATSAPP',
    'FACEBOOK',
    'INSTAGRAM',
    'TIKTOK',
  ];

  @override
  Widget build(BuildContext context) {
    final channels = ref.watch(channelsProvider);
    final hidden = ref.watch(hiddenChannelsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(channelsProvider);
        await ref.read(channelsProvider.future);
      },
      child: channels.when(
        loading: () => const ChannelsSkeleton(),
        error: (error, _) => ErrorStateView(
          error: error,
          onRetry: () => ref.invalidate(channelsProvider),
        ),
        data: (rows) {
          final visible = [
            for (final c in rows)
              if (!hidden.contains(c.id)) c,
          ];
          final hiddenRows = [
            for (final c in rows)
              if (hidden.contains(c.id)) c,
          ];

          // Group visible channels by provider/platform
          final Map<String, List<ChannelConnection>> platformGroups = {};
          for (final channel in visible) {
            final key = channel.provider.toUpperCase();
            platformGroups.putIfAbsent(key, () => []).add(channel);
          }

          final allProviders = <String>[
            ..._supportedCatalogProviders,
            for (final p in platformGroups.keys)
              if (!_supportedCatalogProviders.contains(p)) p,
          ];

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(Space.lg),
            children: [
              for (final provider in allProviders) ...[
                if (platformGroups[provider]?.isNotEmpty == true) ...[
                  _PlatformGroupCard(
                    key: ValueKey('platform_group_$provider'),
                    provider: provider,
                    channels: platformGroups[provider]!,
                    isExpanded: !_collapsedProviders.contains(provider),
                    onToggleExpanded: () => _toggleExpanded(provider),
                  ),
                  const SizedBox(height: Space.lg),
                ] else if (!rows.any(
                  (c) => c.provider.toUpperCase() == provider,
                )) ...[
                  _ChannelOnboardingCard(
                    key: ValueKey('channel_onboarding_$provider'),
                    provider: provider,
                  ),
                  const SizedBox(height: Space.lg),
                ],
              ],
              if (hiddenRows.isNotEmpty)
                _HiddenChannelsSection(channels: hiddenRows),
            ],
          );
        },
      ),
    );
  }
}

class _HiddenChannelsSection extends ConsumerWidget {
  const _HiddenChannelsSection({required this.channels});

  final List<ChannelConnection> channels;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        title: Text(
          context.l10n.hiddenChannelsSectionTitle(channels.length),
          style: theme.textTheme.labelSmall?.copyWith(
            letterSpacing: 0.6,
            fontWeight: FontWeight.w700,
          ),
        ),
        children: [
          for (final channel in channels) ...[
            _ChannelCard(channel: channel),
            const SizedBox(height: Space.md),
          ],
        ],
      ),
    );
  }
}

/// Parent card grouping all channels/accounts belonging to a single platform.
class _PlatformGroupCard extends ConsumerStatefulWidget {
  const _PlatformGroupCard({
    required this.provider,
    required this.channels,
    required this.isExpanded,
    required this.onToggleExpanded,
    super.key,
  });

  final String provider;
  final List<ChannelConnection> channels;
  final bool isExpanded;
  final VoidCallback onToggleExpanded;

  @override
  ConsumerState<_PlatformGroupCard> createState() => _PlatformGroupCardState();
}

class _PlatformGroupCardState extends ConsumerState<_PlatformGroupCard> {
  bool _busy = false;
  bool _otherWaysExpanded = false;

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Future<void> _connectAnother(
    Future<ChannelAuthorizationUrl> Function() fetchUrl,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await fetchUrl();
      final uri = Uri.tryParse(result.url);
      if (uri == null || !uri.hasScheme) {
        if (!mounted) return;
        _showMessage(context.l10n.couldNotOpenBrowserError, isError: true);
        return;
      }
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) {
        if (!mounted) return;
        _showMessage(context.l10n.couldNotOpenBrowserError, isError: true);
        return;
      }
      ref.invalidate(channelsProvider);
    } on ApiException catch (error) {
      _showMessage(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _platformTitle(BuildContext context, String provider) {
    final firstDisplay = widget.channels.firstOrNull?.providerDisplay;
    return switch (provider.toUpperCase()) {
      'WHATSAPP' => 'WhatsApp Business',
      'FACEBOOK' => 'Facebook Messenger',
      'INSTAGRAM' => 'Instagram Direct',
      'TIKTOK' => 'TikTok',
      _ =>
        firstDisplay?.isNotEmpty == true
            ? firstDisplay!
            : ConversationBadges.providerLabel(context, provider),
    };
  }

  String _platformDescription(BuildContext context, String provider) {
    return switch (provider.toUpperCase()) {
      'WHATSAPP' => context.l10n.channelDescWhatsApp,
      'FACEBOOK' => context.l10n.channelDescFacebook,
      'INSTAGRAM' => context.l10n.channelDescInstagram,
      'TIKTOK' => context.l10n.channelDescTiktok,
      _ =>
        widget.channels.firstOrNull?.providerDisplay ??
            ConversationBadges.providerLabel(context, provider),
    };
  }

  (String, BadgeTone) _overallStatus(BuildContext context) {
    final list = widget.channels;
    if (list.any((c) => c.status == 'CONNECTED')) {
      return (context.l10n.channelStatusConnected, BadgeTone.success);
    }
    if (list.any((c) => c.status == 'DEGRADED')) {
      return (context.l10n.channelStatusDegraded, BadgeTone.warning);
    }
    if (list.any((c) => c.status == 'ERROR')) {
      return (context.l10n.channelStatusError, BadgeTone.danger);
    }
    if (list.any((c) => c.status == 'PENDING')) {
      return (context.l10n.channelStatusPending, BadgeTone.neutral);
    }
    return (context.l10n.channelStatusDisconnected, BadgeTone.neutral);
  }

  Widget? _buildPlatformAction(BuildContext context, bool canManage) {
    if (!canManage) return null;
    final provider = widget.provider.toUpperCase();
    final repo = ref.read(directoryRepositoryProvider);

    return switch (provider) {
      'WHATSAPP' => OutlinedButton.icon(
        onPressed: _busy
            ? null
            : () async {
                final mode = await showWhatsAppModeSelectionSheet(context);
                if (mode == null || !context.mounted) return;
                _connectAnother(
                  () => repo.startWhatsAppEmbeddedSignupMobile(mode: mode),
                );
              },
        icon: const Icon(Icons.link, size: 16),
        label: Text(context.l10n.connectAnotherNumberAction),
      ),
      'INSTAGRAM' => FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF5B51D8),
          foregroundColor: Colors.white,
        ),
        onPressed: _busy
            ? null
            : () => _connectAnother(repo.authorizeInstagram),
        icon: const Icon(Icons.camera_alt, size: 16),
        label: Text(context.l10n.connectAnotherAccountAction),
      ),
      'FACEBOOK' => OutlinedButton.icon(
        onPressed: _busy ? null : () => _connectAnother(repo.connectMeta),
        icon: const Icon(Icons.refresh, size: 16),
        label: Text(context.l10n.reconnectChannelAction),
      ),
      // Only for an employee the server has given TikTok — otherwise a
      // connected row would be a way around "Coming soon".
      'TIKTOK'
          when !(ref
                  .read(currentEmployeeProvider)
                  ?.isChannelComingSoon('TIKTOK') ??
              true) =>
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _connectAnother(repo.authorizeTikTok),
          icon: const Icon(Icons.music_note, size: 16),
          label: Text(context.l10n.connectAnotherAccountAction),
        ),
      _ => null,
    };
  }

  /// Secondary, collapsed-by-default connect entry points — the non-OAuth
  /// alternatives to [_buildPlatformAction]'s primary button. Only providers
  /// with a real backend path here get a row: WhatsApp's manual `connect/`
  /// endpoint, and Instagram's token-based `connect/` (a distinct product
  /// from the Page-based OAuth the primary button already offers) plus a
  /// second entry point onto that same OAuth flow, labelled "Reconnect" —
  /// matching the web hierarchy, which offers both even though they resolve
  /// to the same dialog. Facebook/Messenger and TikTok have no secondary
  /// backend path Swagger documents, so they get no section at all rather
  /// than a placeholder.
  List<_OtherWayToConnect> _otherWaysToConnect(BuildContext context) {
    final repo = ref.read(directoryRepositoryProvider);
    return switch (widget.provider.toUpperCase()) {
      'WHATSAPP' => [
        _OtherWayToConnect(
          icon: Icons.dialpad,
          label: context.l10n.addAnotherNumberAction,
          hint: context.l10n.addAnotherNumberHint,
          onTap: () => showWhatsAppConnectSheet(context),
        ),
      ],
      'INSTAGRAM' => [
        _OtherWayToConnect(
          icon: Icons.refresh,
          label: context.l10n.reconnectChannelAction,
          onTap: () => _connectAnother(repo.authorizeInstagram),
        ),
        _OtherWayToConnect(
          icon: Icons.vpn_key_outlined,
          label: context.l10n.useInstagramTokenAction,
          onTap: () => showInstagramTokenConnectSheet(context),
        ),
      ],
      _ => const [],
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final canManage = ref.watch(canProvider(Perm.channelManage));
    final (statusLabel, statusTone) = _overallStatus(context);
    final platformColor = ConversationBadges.providerColor(widget.provider);
    final platformAction = _buildPlatformAction(context, canManage);
    final title = _platformTitle(context, widget.provider);
    final description = _platformDescription(context, widget.provider);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final semanticLabel = widget.isExpanded
        ? (isAr ? 'طي $title' : 'Collapse $title')
        : (isAr ? 'توسيع $title' : 'Expand $title');

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.25)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isDark ? 0.3 : 0.6,
          ),
        ),
      ),
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_busy) ...[
            const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: Space.sm),
          ],
          // Platform Header — completely tappable
          InkWell(
            onTap: widget.onToggleExpanded,
            borderRadius: BorderRadius.circular(Radii.sm),
            child: Semantics(
              label: semanticLabel,
              button: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: platformColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(Radii.sm),
                      ),
                      child: Icon(
                        ConversationBadges.providerIcon(widget.provider),
                        size: 20,
                        color: platformColor,
                      ),
                    ),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Space.xs),
                    StatusBadge(
                      label: statusLabel,
                      tone: statusTone,
                      dense: true,
                    ),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: widget.isExpanded ? 0.0 : 0.5,
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      child: Icon(
                        Icons.keyboard_arrow_up,
                        size: 20,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Collapsible Channels List
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: widget.isExpanded
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: Space.md),
                      for (var i = 0; i < widget.channels.length; i++) ...[
                        if (i > 0) const SizedBox(height: Space.sm),
                        _ChannelCard(channel: widget.channels[i]),
                      ],
                    ],
                  )
                : const SizedBox.shrink(),
          ),

          // Platform-level Actions (e.g. Connect another number / account)
          // Always accessible even when the platform is collapsed!
          if (platformAction != null) ...[
            const SizedBox(height: Space.md),
            if (widget.provider.toUpperCase() == 'TIKTOK') ...[
              const _TikTokRegionNotice(),
              const SizedBox(height: Space.sm),
            ],
            platformAction,
          ],

          // Other ways to connect — secondary, non-OAuth entry points.
          // channel.manage-gated like every other write action here; a
          // viewer-only role sees neither the primary connect button above
          // nor this section.
          if (canManage) ...[
            () {
              final otherWays = _otherWaysToConnect(context);
              if (otherWays.isEmpty) return const SizedBox.shrink();
              return _OtherWaysToConnectSection(
                items: otherWays,
                isExpanded: _otherWaysExpanded,
                onToggleExpanded: () =>
                    setState(() => _otherWaysExpanded = !_otherWaysExpanded),
              );
            }(),
          ],
        ],
      ),
    );
  }
}

/// One row inside "Other ways to connect": an icon, its label, an optional
/// explanatory subtitle (e.g. WhatsApp's "via phone number ID and access
/// token"), and the action it opens.
class _OtherWayToConnect {
  const _OtherWayToConnect({
    required this.icon,
    required this.label,
    required this.onTap,
    this.hint,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback onTap;
}

/// Collapsible secondary-connect section — the mobile shape of the web's
/// "Other ways to connect" disclosure. Collapsed by default: these are
/// fallback paths for when the primary OAuth button above isn't the right
/// tool (a manually provisioned number, a legacy token), not something most
/// admins need to see on every visit.
class _OtherWaysToConnectSection extends StatelessWidget {
  const _OtherWaysToConnectSection({
    required this.items,
    required this.isExpanded,
    required this.onToggleExpanded,
  });

  final List<_OtherWayToConnect> items;
  final bool isExpanded;
  final VoidCallback onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggleExpanded,
            borderRadius: BorderRadius.circular(Radii.sm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.otherWaysToConnectSection,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final item in items)
                        InkWell(
                          onTap: item.onTap,
                          borderRadius: BorderRadius.circular(Radii.sm),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: Space.xs,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  item.icon,
                                  size: 16,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: Space.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.label,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: theme.colorScheme.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      if (item.hint != null) ...[
                                        const SizedBox(height: 1),
                                        Text(
                                          item.hint!,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// Onboarding card displayed when a supported channel is not yet connected,
/// matching the Web UI design and actions.
class _ChannelOnboardingCard extends ConsumerStatefulWidget {
  const _ChannelOnboardingCard({required this.provider, super.key});

  final String provider;

  @override
  ConsumerState<_ChannelOnboardingCard> createState() =>
      _ChannelOnboardingCardState();
}

class _ChannelOnboardingCardState
    extends ConsumerState<_ChannelOnboardingCard> {
  bool _busy = false;
  bool _otherWaysExpanded = false;

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Future<void> _connect(
    Future<ChannelAuthorizationUrl> Function() fetchUrl,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await fetchUrl();
      final uri = Uri.tryParse(result.url);
      if (uri == null || !uri.hasScheme) {
        if (!mounted) return;
        _showMessage(context.l10n.couldNotOpenBrowserError, isError: true);
        return;
      }
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) {
        if (!mounted) return;
        _showMessage(context.l10n.couldNotOpenBrowserError, isError: true);
        return;
      }
      ref.invalidate(channelsProvider);
    } on ApiException catch (error) {
      _showMessage(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _platformTitle(BuildContext context, String provider) {
    return switch (provider.toUpperCase()) {
      'WHATSAPP' => 'WhatsApp Business',
      'FACEBOOK' => 'Facebook Messenger',
      'INSTAGRAM' => 'Instagram Direct',
      'TIKTOK' => 'TikTok',
      _ => ConversationBadges.providerLabel(context, provider),
    };
  }

  String _platformDescription(BuildContext context, String provider) {
    return switch (provider.toUpperCase()) {
      'WHATSAPP' => context.l10n.channelDescWhatsApp,
      'FACEBOOK' => context.l10n.channelDescFacebook,
      'INSTAGRAM' => context.l10n.channelDescInstagram,
      'TIKTOK' => context.l10n.channelDescTiktok,
      _ => ConversationBadges.providerLabel(context, provider),
    };
  }

  Widget? _buildPrimaryAction(BuildContext context, bool canManage) {
    if (!canManage) return null;
    final provider = widget.provider.toUpperCase();
    final repo = ref.read(directoryRepositoryProvider);

    return switch (provider) {
      'WHATSAPP' => FilledButton.icon(
        onPressed: _busy
            ? null
            : () async {
                final mode = await showWhatsAppModeSelectionSheet(context);
                if (mode == null || !context.mounted) return;
                _connect(
                  () => repo.startWhatsAppEmbeddedSignupMobile(mode: mode),
                );
              },
        icon: const Icon(Icons.link, size: 16),
        label: Text(context.l10n.connectWhatsAppAction),
      ),
      'FACEBOOK' => FilledButton.icon(
        onPressed: _busy ? null : () => _connect(repo.connectMeta),
        icon: const Icon(Icons.link, size: 16),
        label: Text(context.l10n.connectAction),
      ),
      'INSTAGRAM' => FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF5B51D8),
          foregroundColor: Colors.white,
        ),
        onPressed: _busy ? null : () => _connect(repo.authorizeInstagram),
        icon: const Icon(Icons.camera_alt, size: 16),
        label: Text(context.l10n.connectInstagramAction),
      ),
      // Offered only when the server has made TikTok available to this
      // employee; everyone else sees the Coming soon card instead.
      'TIKTOK'
          when !(ref
                  .read(currentEmployeeProvider)
                  ?.isChannelComingSoon('TIKTOK') ??
              true) =>
        FilledButton.icon(
          onPressed: _busy ? null : () => _connect(repo.authorizeTikTok),
          icon: const Icon(Icons.music_note, size: 16),
          label: Text(context.l10n.connectTikTokAction),
        ),
      _ => null,
    };
  }

  List<_OtherWayToConnect> _otherWaysToConnect(BuildContext context) {
    final repo = ref.read(directoryRepositoryProvider);
    return switch (widget.provider.toUpperCase()) {
      'WHATSAPP' => [
        _OtherWayToConnect(
          icon: Icons.link,
          label: context.l10n.enterDetailsManuallyAction,
          hint: context.l10n.viaManualTokenHint,
          onTap: () => showWhatsAppConnectSheet(context),
        ),
      ],
      'INSTAGRAM' => [
        _OtherWayToConnect(
          icon: Icons.link,
          label: context.l10n.connectAction,
          hint: context.l10n.legacyViaPageHint,
          onTap: () => _connect(repo.connectMeta),
        ),
        _OtherWayToConnect(
          icon: Icons.vpn_key_outlined,
          label: context.l10n.useInstagramTokenAction,
          onTap: () => showInstagramTokenConnectSheet(context),
        ),
      ],
      _ => const [],
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final canManage = ref.watch(canProvider(Perm.channelManage));
    final platformColor = ConversationBadges.providerColor(widget.provider);
    final title = _platformTitle(context, widget.provider);
    final description = _platformDescription(context, widget.provider);
    // The server's per-employee answer, not a hardcoded provider.
    final isComingSoon =
        ref
            .watch(currentEmployeeProvider)
            ?.isChannelComingSoon(widget.provider) ??
        widget.provider.toUpperCase() == 'TIKTOK';
    final primaryAction = _buildPrimaryAction(context, canManage);
    final otherWays = _otherWaysToConnect(context);

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.25)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isDark ? 0.3 : 0.6,
          ),
        ),
      ),
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_busy) ...[
            const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: Space.sm),
          ],
          // Platform Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: platformColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(Radii.sm),
                ),
                child: Icon(
                  ConversationBadges.providerIcon(widget.provider),
                  size: 20,
                  color: platformColor,
                ),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.xs),
              StatusBadge(
                label: isComingSoon
                    ? context.l10n.channelStatusComingSoon
                    : context.l10n.channelStatusNotConnected,
                tone: BadgeTone.neutral,
                icon: isComingSoon ? null : Icons.link_off,
                dense: true,
              ),
            ],
          ),

          if (isComingSoon) ...[
            const SizedBox(height: Space.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.sm,
              ),
              decoration: BoxDecoration(
                color: isDark
                    ? theme.colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.2,
                      )
                    : theme.colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.4,
                      ),
                borderRadius: BorderRadius.circular(Radii.sm),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: isDark ? 0.3 : 0.6,
                  ),
                ),
              ),
              child: Text(
                context.l10n.tiktokComingSoon,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ] else ...[
            if (canManage) ...[
              if (primaryAction != null) ...[
                const SizedBox(height: Space.md),
                if (widget.provider.toUpperCase() == 'TIKTOK') ...[
                  const _TikTokRegionNotice(),
                  const SizedBox(height: Space.sm),
                ],
                primaryAction,
              ],
              if (otherWays.isNotEmpty) ...[
                _OtherWaysToConnectSection(
                  items: otherWays,
                  isExpanded: _otherWaysExpanded,
                  onToggleExpanded: () =>
                      setState(() => _otherWaysExpanded = !_otherWaysExpanded),
                ),
              ],
            ] else ...[
              const SizedBox(height: Space.md),
              Text(
                context.l10n.adminOnlyConnectChannels,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Compact nested channel card with directly visible action buttons.
class _ChannelCard extends ConsumerStatefulWidget {
  const _ChannelCard({required this.channel});

  final ChannelConnection channel;

  @override
  ConsumerState<_ChannelCard> createState() => _ChannelCardState();
}

class _ChannelCardState extends ConsumerState<_ChannelCard> {
  bool _busy = false;

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  /// Runs [action]; true once it succeeded. A failure is shown here, and
  /// whatever follows a success (refreshing the inbox, saying it was done)
  /// must not run after one.
  Future<bool> _run(Future<void> Function() action) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(channelsProvider);
      return true;
    } on ApiException catch (error) {
      _showMessage(error.message, isError: true);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleMute() => _run(() async {
    final repository = ref.read(directoryRepositoryProvider);
    if (widget.channel.isMuted) {
      await repository.unmuteChannel(widget.channel.id);
    } else {
      await repository.muteChannel(widget.channel.id);
    }
  });

  Future<void> _test() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(directoryRepositoryProvider)
          .testChannel(widget.channel.id);
      ref.invalidate(channelsProvider);
      _showMessage(result.detail);
    } on ApiException catch (error) {
      _showMessage(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkStatus() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(directoryRepositoryProvider)
          .checkWhatsAppStatus(widget.channel.id);
      ref.invalidate(channelsProvider);
      _showMessage(result.detail);
    } on ApiException catch (error) {
      _showMessage(error.message, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disconnect() async {
    final channel = widget.channel;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          dialogContext.l10n.disconnectChannelDialogTitle(
            channel.displayName.isEmpty
                ? ConversationBadges.providerLabel(
                    dialogContext,
                    channel.provider,
                  )
                : channel.displayName,
          ),
        ),
        content: Text(dialogContext.l10n.disconnectChannelDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.disconnectChannelAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final disconnected = await _run(() async {
      final repository = ref.read(directoryRepositoryProvider);
      switch (channel.provider) {
        case 'WHATSAPP':
          await repository.disconnectWhatsApp(channel.id);
        case 'INSTAGRAM':
          await repository.disconnectInstagram(channel.id);
        case 'FACEBOOK':
          await repository.disconnectMeta(channel.id);
        case 'TIKTOK':
          await repository.disconnectTikTok(channel.id);
      }
    });
    if (!disconnected) return;

    // A disconnect is a direct REST mutation from this screen, not a
    // realtime event — nothing else in the app would otherwise notice it.
    // The server keeps the account's conversations and still lists them by
    // default; the inbox leaves them out by asking only for eligible
    // accounts (`eligibleInboxAccounts`), read from the account list this
    // reload fetches afresh.
    // Same reconciliation `realtime_bridge.dart` runs for every other
    // server-side change that can alter the list: refetch the inbox (REST
    // stays the single source of truth — no local filtering by provider)
    // and let the open conversation, if any, discover on its own refresh
    // whether it is still reachable.
    // A channel changed, which can add or remove rows anywhere in the
    // list — not only at the top — so reload the list from the top rather
    // than only refreshing its head.
    ref.read(inboxControllerProvider.notifier).refreshQuietly(reset: true);
    ref.refreshInboxCounts();
    final active = ref.read(activeConversationProvider);
    if (active != null) {
      ref
          .read(conversationControllerProvider(active).notifier)
          .refreshFromServer();
    }

    if (mounted) {
      _showMessage(
        context.l10n.channelDisconnectedSnackbar(
          channel.displayName.isEmpty
              ? ConversationBadges.providerLabel(context, channel.provider)
              : channel.displayName,
        ),
      );
    }
  }

  Future<void> _delete() async {
    final channel = widget.channel;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          dialogContext.l10n.deleteChannelDialogTitle(
            channel.displayName.isEmpty
                ? ConversationBadges.providerLabel(
                    dialogContext,
                    channel.provider,
                  )
                : channel.displayName,
          ),
        ),
        content: Text(dialogContext.l10n.deleteChannelDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.l10n.deleteChannelAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final deleted = await _run(() async {
      final repository = ref.read(directoryRepositoryProvider);
      await repository.deleteChannel(channel.id);
    });
    if (!deleted) return;

    // A channel changed, which can add or remove rows anywhere in the
    // list — not only at the top — so reload the list from the top rather
    // than only refreshing its head.
    ref.read(inboxControllerProvider.notifier).refreshQuietly(reset: true);
    ref.refreshInboxCounts();
    final active = ref.read(activeConversationProvider);
    if (active != null) {
      ref
          .read(conversationControllerProvider(active).notifier)
          .refreshFromServer();
    }

    if (mounted) {
      _showMessage(
        context.l10n.channelDeletedSnackbar(
          channel.displayName.isEmpty
              ? ConversationBadges.providerLabel(context, channel.provider)
              : channel.displayName,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final channel = widget.channel;
    final canManage = ref.watch(canProvider(Perm.channelManage));
    final isHidden = ref.watch(
      hiddenChannelsProvider.select((h) => h.contains(channel.id)),
    );
    final (label, tone) = switch (channel.status) {
      'CONNECTED' => (context.l10n.channelStatusConnected, BadgeTone.success),
      'DEGRADED' => (context.l10n.channelStatusDegraded, BadgeTone.warning),
      'ERROR' => (context.l10n.channelStatusError, BadgeTone.danger),
      'DISCONNECTED' => (
        context.l10n.channelStatusDisconnected,
        BadgeTone.neutral,
      ),
      _ => (context.l10n.channelStatusPending, BadgeTone.neutral),
    };

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.15)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isDark ? 0.25 : 0.5,
          ),
        ),
      ),
      padding: const EdgeInsets.all(Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_busy) ...[
            const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: Space.xs),
          ],
          // Top row: Display name & ID + Status badges
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      channel.displayName.isEmpty ? '—' : channel.displayName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (channel.externalAccountId.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        context.l10n.channelIdentifierLabel(
                          channel.externalAccountId,
                        ),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: Space.xs),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (channel.isMuted) ...[
                    StatusBadge(
                      label: context.l10n.channelMutedLabel,
                      dense: true,
                    ),
                    const SizedBox(width: Space.xs),
                  ],
                  StatusBadge(label: label, tone: tone, dense: true),
                ],
              ),
            ],
          ),

          // Metadata wrap: Connected date, Last activity, Conversation count, Token expiry
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.md,
            runSpacing: 4,
            children: [
              if (channel.connectedAt != null)
                Text(
                  context.l10n.channelConnectedLabel(
                    formatRelativeTime(context, channel.connectedAt),
                  ),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              Text(
                channel.lastMessageAt != null
                    ? context.l10n.channelLastActivityLabel(
                        formatRelativeTime(context, channel.lastMessageAt),
                      )
                    : context.l10n.channelNoActivityLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                context.l10n.channelConversationCount(
                  channel.conversationCount,
                ),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (channel.tokenDaysRemaining != null)
                Text(
                  'Access token: expires in ${channel.tokenDaysRemaining} days',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),

          if (channel.tiktokReadiness != null &&
              !channel.tiktokReadiness!.isReady) ...[
            const SizedBox(height: Space.xs),
            _TikTokReadinessNote(readiness: channel.tiktokReadiness!),
          ] else if (channel.statusDetail.isNotEmpty) ...[
            const SizedBox(height: Space.xs),
            Text(
              channel.statusDetail,
              style: theme.textTheme.bodySmall?.copyWith(
                color: channel.status == 'ERROR'
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (channel.isMuted && channel.mutedByName.isNotEmpty) ...[
            const SizedBox(height: Space.xs),
            Text(
              context.l10n.channelMutedByLabel(channel.mutedByName),
              style: theme.textTheme.labelSmall?.copyWith(
                color: ScenarioColors.warning,
              ),
            ),
          ],

          // Direct Actions in responsive 2-column grid
          const SizedBox(height: Space.md),
          _buildActionsGrid(
            context: context,
            theme: theme,
            canManage: canManage,
            isHidden: isHidden,
          ),
        ],
      ),
    );
  }

  Widget _buildActionsGrid({
    required BuildContext context,
    required ThemeData theme,
    required bool canManage,
    required bool isHidden,
  }) {
    final channel = widget.channel;
    final List<Widget> buttons = [];

    if (canManage) {
      if (channel.provider == 'WHATSAPP') {
        buttons.add(
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            ),
            onPressed: _busy
                ? null
                : () => showWhatsAppConnectSheet(context, existing: channel),
            icon: const Icon(Icons.vpn_key_outlined, size: 14),
            label: Text(
              context.l10n.updateTokenAction,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
        buttons.add(
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              minimumSize: Size.zero,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            ),
            onPressed: _busy ? null : _checkStatus,
            icon: const Icon(Icons.sync, size: 14),
            label: Text(
              context.l10n.checkStatusChannelAction,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      }
      buttons.add(
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            visualDensity: VisualDensity.compact,
            minimumSize: Size.zero,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          ),
          onPressed: _busy ? null : _test,
          icon: const Icon(Icons.network_check, size: 14),
          label: Text(
            context.l10n.testChannelAction,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
      buttons.add(
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            visualDensity: VisualDensity.compact,
            minimumSize: Size.zero,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          ),
          onPressed: _busy ? null : _toggleMute,
          icon: Icon(
            channel.isMuted
                ? Icons.notifications_active_outlined
                : Icons.notifications_off_outlined,
            size: 14,
          ),
          label: Text(
            channel.isMuted
                ? context.l10n.unmuteChannelAction
                : context.l10n.muteChannelAction,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    // Hide/Show: presentation-only, available to anyone with channel.view
    buttons.add(
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          visualDensity: VisualDensity.compact,
          minimumSize: Size.zero,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        ),
        onPressed: _busy
            ? null
            : () =>
                  ref.read(hiddenChannelsProvider.notifier).toggle(channel.id),
        icon: Icon(
          isHidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: 14,
        ),
        label: Text(
          isHidden
              ? context.l10n.showChannelAction
              : context.l10n.hideChannelAction,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );

    if (canManage) {
      if (channel.status == 'DISCONNECTED') {
        buttons.add(
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              minimumSize: Size.zero,
              foregroundColor: theme.colorScheme.error,
              side: BorderSide(
                color: theme.colorScheme.error.withValues(alpha: 0.5),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            ),
            onPressed: _busy ? null : _delete,
            icon: const Icon(Icons.delete_outline, size: 14),
            label: Text(
              context.l10n.deleteChannelAction,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      } else {
        buttons.add(
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              minimumSize: Size.zero,
              foregroundColor: theme.colorScheme.error,
              side: BorderSide(
                color: theme.colorScheme.error.withValues(alpha: 0.5),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            ),
            onPressed: _busy ? null : _disconnect,
            icon: const Icon(Icons.link_off, size: 14),
            label: Text(
              context.l10n.disconnectChannelAction,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      }
    }

    // 2-column rows: pairs of 2 take 50% each; an odd final button spans full width
    final List<Widget> rows = [];
    for (var i = 0; i < buttons.length; i += 2) {
      if (i + 1 < buttons.length) {
        rows.add(
          Row(
            children: [
              Expanded(child: buttons[i]),
              const SizedBox(width: Space.xs),
              Expanded(child: buttons[i + 1]),
            ],
          ),
        );
      } else {
        rows.add(Row(children: [Expanded(child: buttons[i])]));
      }
    }

    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: Space.xs),
          rows[i],
        ],
      ],
    );
  }
}

// --------------------------------------------------------------------------- //
// Assignment — automatic routing, capacity and timezone
// --------------------------------------------------------------------------- //
const _standardIanaTimezones = [
  'Africa/Cairo',
  'Africa/Casablanca',
  'Africa/Johannesburg',
  'Africa/Lagos',
  'Africa/Nairobi',
  'America/Argentina/Buenos_Aires',
  'America/Bogota',
  'America/Chicago',
  'America/Denver',
  'America/Los_Angeles',
  'America/Mexico_City',
  'America/New_York',
  'America/Phoenix',
  'America/Sao_Paulo',
  'America/Toronto',
  'America/Vancouver',
  'Asia/Amman',
  'Asia/Baghdad',
  'Asia/Bahrain',
  'Asia/Beirut',
  'Asia/Damascus',
  'Asia/Dhaka',
  'Asia/Dubai',
  'Asia/Hong_Kong',
  'Asia/Jakarta',
  'Asia/Jerusalem',
  'Asia/Karachi',
  'Asia/Kolkata',
  'Asia/Kuwait',
  'Asia/Muscat',
  'Asia/Qatar',
  'Asia/Riyadh',
  'Asia/Seoul',
  'Asia/Shanghai',
  'Asia/Singapore',
  'Asia/Tokyo',
  'Australia/Melbourne',
  'Australia/Sydney',
  'Europe/Amsterdam',
  'Europe/Berlin',
  'Europe/Istanbul',
  'Europe/London',
  'Europe/Madrid',
  'Europe/Paris',
  'Europe/Rome',
  'Pacific/Auckland',
  'Pacific/Honolulu',
  'UTC',
];

class _AssignmentTab extends ConsumerStatefulWidget {
  const _AssignmentTab({this.initialSection});

  final String? initialSection;

  @override
  ConsumerState<_AssignmentTab> createState() => _AssignmentTabState();
}

class _AssignmentTabState extends ConsumerState<_AssignmentTab> {
  @override
  void initState() {
    super.initState();
    // The policy is organization-wide and can be changed on the web: a
    // policy already on hand is reloaded on every visit (and stays shown
    // meanwhile), so the tab never keeps presenting a superseded one.
    if (ref.exists(routingPolicyProvider) &&
        ref.read(canProvider(Perm.routingManage))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.invalidate(routingPolicyProvider);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final canManage = ref.watch(canProvider(Perm.routingManage));
    if (!canManage) {
      return Center(
        child: EmptyState(
          title: context.l10n.routingPermissionDenied,
          icon: Icons.lock_outline,
        ),
      );
    }

    final policyAsync = ref.watch(routingPolicyProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(routingPolicyProvider);
        ref.invalidate(routingWorkloadProvider);
        await ref.read(routingPolicyProvider.future);
      },
      child: policyAsync.when(
        loading: () => const AssignmentSkeleton(),
        error: (error, _) => ErrorStateView(
          error: error,
          onRetry: () => ref.invalidate(routingPolicyProvider),
        ),
        data: (policy) => _AssignmentTabContent(
          policy: policy,
          initialSection: widget.initialSection,
        ),
      ),
    );
  }
}

class _AssignmentTabContent extends StatefulWidget {
  const _AssignmentTabContent({required this.policy, this.initialSection});

  final RoutingPolicy policy;
  final String? initialSection;

  @override
  State<_AssignmentTabContent> createState() => _AssignmentTabContentState();
}

class _AssignmentTabContentState extends State<_AssignmentTabContent> {
  final _scroll = ScrollController();
  final _rotationKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Opened from the Dashboard's turn order: bring the same order into view.
    // Only when round robin is the method — otherwise there is no order here.
    if (widget.initialSection == SettingsScreen.rotationSection &&
        widget.policy.isRoundRobin) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showRotation());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Scrolls the turn order card to the top. The list builds lazily, so on a
  /// short screen the card may not exist yet: step down until it does.
  Future<void> _showRotation() async {
    for (var step = 0; step < 20; step++) {
      if (!mounted) return;
      final target = _rotationKey.currentContext;
      if (target != null && target.mounted) {
        await Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 250),
        );
        return;
      }
      if (!_scroll.hasClients) return;
      final position = _scroll.position;
      if (position.pixels >= position.maxScrollExtent) return;
      _scroll.jumpTo(
        (position.pixels + position.viewportDimension).clamp(
          0.0,
          position.maxScrollExtent,
        ),
      );
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(Space.lg),
      children: [
        _AutoAssignmentCard(policy: widget.policy),
        const SizedBox(height: Space.lg),
        // How the next conversation is chosen, and below it what that method
        // works from: the period under recent workload, the turn order under
        // round robin. A server that does not report a method gets the
        // workload card alone, as before.
        if (widget.policy.distributionMode.isNotEmpty) ...[
          DistributionMethodCard(policy: widget.policy),
          const SizedBox(height: Space.lg),
        ],
        if (widget.policy.isRoundRobin)
          RotationOrderCard(key: _rotationKey, policy: widget.policy)
        else
          WorkloadWindowCard(policy: widget.policy),
        const SizedBox(height: Space.lg),
        _ChatCapacityCard(policy: widget.policy),
        const SizedBox(height: Space.lg),
        _ReassignmentSettingsCard(policy: widget.policy),
        const SizedBox(height: Space.lg),
        _TimezoneCard(policy: widget.policy),
        const SizedBox(height: Space.lg),
        _ChannelResponsibilitySection(policy: widget.policy),
      ],
    );
  }
}

class _AutoAssignmentCard extends ConsumerStatefulWidget {
  const _AutoAssignmentCard({required this.policy});

  final RoutingPolicy policy;

  @override
  ConsumerState<_AutoAssignmentCard> createState() =>
      _AutoAssignmentCardState();
}

class _AutoAssignmentCardState extends ConsumerState<_AutoAssignmentCard> {
  bool _busy = false;

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Future<void> _toggle(bool value) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(directoryRepositoryProvider)
          .updateRoutingPolicy(isEnabled: value);
      ref.invalidate(routingPolicyProvider);
      if (mounted) {
        _showMessage(context.l10n.assignmentPolicyUpdatedSnackbar);
      }
    } on ApiException catch (error) {
      _showMessage(error.message, isError: true);
    } catch (error) {
      _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEnabled = widget.policy.isEnabled;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.autoAssignmentTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: Space.sm),
                StatusBadge(
                  label: isEnabled
                      ? context.l10n.autoAssignmentStatusActive
                      : context.l10n.autoAssignmentStatusInactive,
                  tone: isEnabled ? BadgeTone.success : BadgeTone.neutral,
                  dense: true,
                ),
              ],
            ),
            const SizedBox(height: Space.sm),
            Text(
              context.l10n.autoAssignmentDescription,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: Space.md),
            if (_busy) ...[
              const LinearProgressIndicator(minHeight: 2),
              const SizedBox(height: Space.sm),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.autoAssignmentToggleLabel,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Switch.adaptive(
                  value: isEnabled,
                  onChanged: _busy ? null : _toggle,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Channel responsibility — read-only display of who is offered new
/// conversations from each channel, plus the fallback-behavior control.
///
/// Rule creation/editing lives entirely in the Team and Employee forms (see
/// `team_form_sheet.dart`'s `_TeamResponsibilitiesCard`); this section only
/// reads [routingResponsibilitiesProvider] and links out via "Edit in Teams".
class _ChannelResponsibilitySection extends ConsumerWidget {
  const _ChannelResponsibilitySection({required this.policy});

  final RoutingPolicy policy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rulesAsync = ref.watch(routingResponsibilitiesProvider);
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.channelResponsibilityTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: Space.sm),
            Text(
              context.l10n.channelResponsibilityDescription,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: Space.sm),
            Text(
              context.l10n.channelResponsibilityAccessNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Space.xs),
            Text(
              context.l10n.channelResponsibilityEditNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Space.md),
            rulesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: Space.lg),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.sm),
                child: InlineError(message: error.toString()),
              ),
              data: (rules) {
                if (rules.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space.sm),
                    child: Text(
                      context.l10n.channelResponsibilityEmpty,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (var i = 0; i < rules.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: Space.lg,
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      _ChannelResponsibilityRow(rule: rules[i]),
                    ],
                  ],
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.lg),
              child: Divider(
                height: 1,
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            _FallbackBehaviorControl(policy: policy),
          ],
        ),
      ),
    );
  }
}

class _ChannelResponsibilityRow extends StatelessWidget {
  const _ChannelResponsibilityRow({required this.rule});

  final RoutingResponsibility rule;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ownerLabel = rule.teamId != null
        ? context.l10n.channelResponsibilityTeamPrefix(rule.teamName)
        : rule.employeeName;
    final channelLabel = rule.isChannelSpecific
        ? context.l10n.channelResponsibilityAccountRule(
            ConversationBadges.providerLabel(context, rule.provider),
            rule.channelConnectionName,
          )
        : context.l10n.channelResponsibilityAllAccounts(
            ConversationBadges.providerLabel(context, rule.provider),
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          ConversationBadges.providerIcon(rule.provider),
          size: 20,
          color: ConversationBadges.providerColor(rule.provider),
        ),
        const SizedBox(width: Space.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$ownerLabel → $channelLabel',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (!rule.isActive) ...[
                const SizedBox(height: Space.xs),
                StatusBadge(
                  label: context.l10n.channelResponsibilityRetired,
                  tone: BadgeTone.neutral,
                  dense: true,
                ),
              ],
            ],
          ),
        ),
        if (rule.teamId != null) ...[
          const SizedBox(width: Space.sm),
          TextButton(
            onPressed: () => context.push(Routes.teams),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: Space.sm),
              visualDensity: VisualDensity.compact,
            ),
            child: Text(
              context.l10n.channelResponsibilityEditInTeams,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// "When nobody responsible is available" — reuses [RoutingPolicy.strictResponsibility]
/// relabeled: `true` keeps an unowned conversation unassigned, `false` offers
/// it to the rest of the organization. Same field, same
/// `updateRoutingPolicy(strictResponsibility:)` call the old standalone card
/// used; only the presentation changed.
class _FallbackBehaviorControl extends ConsumerStatefulWidget {
  const _FallbackBehaviorControl({required this.policy});

  final RoutingPolicy policy;

  @override
  ConsumerState<_FallbackBehaviorControl> createState() =>
      _FallbackBehaviorControlState();
}

class _FallbackBehaviorControlState
    extends ConsumerState<_FallbackBehaviorControl> {
  bool _busy = false;

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Future<void> _setStrict(bool value) async {
    if (_busy || value == widget.policy.strictResponsibility) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(directoryRepositoryProvider)
          .updateRoutingPolicy(strictResponsibility: value);
      ref.invalidate(routingPolicyProvider);
      if (mounted) {
        _showMessage(context.l10n.channelResponsibilityFallbackSaved);
      }
    } on ApiException catch (error) {
      _showMessage(error.message, isError: true);
    } catch (error) {
      _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strict = widget.policy.strictResponsibility;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.channelResponsibilityFallbackTitle,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: Space.sm),
        Text(
          context.l10n.channelResponsibilityFallbackDescription,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: Space.md),
        if (_busy) ...[
          const LinearProgressIndicator(minHeight: 2),
          const SizedBox(height: Space.sm),
        ],
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            FilledButton(
              key: const ValueKey('offer_to_everyone_button'),
              onPressed: _busy ? null : () => _setStrict(false),
              style: !strict
                  ? FilledButton.styleFrom(minimumSize: const Size(0, 36))
                  : FilledButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      foregroundColor: theme.colorScheme.onSurfaceVariant,
                    ),
              child: Text(context.l10n.channelResponsibilityOfferToEveryone),
            ),
            FilledButton(
              key: const ValueKey('leave_unassigned_button'),
              onPressed: _busy ? null : () => _setStrict(true),
              style: strict
                  ? FilledButton.styleFrom(minimumSize: const Size(0, 36))
                  : FilledButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      foregroundColor: theme.colorScheme.onSurfaceVariant,
                    ),
              child: Text(context.l10n.channelResponsibilityLeaveUnassigned),
            ),
          ],
        ),
      ],
    );
  }
}

class _ChatCapacityCard extends ConsumerStatefulWidget {
  const _ChatCapacityCard({required this.policy});

  final RoutingPolicy policy;

  @override
  ConsumerState<_ChatCapacityCard> createState() => _ChatCapacityCardState();
}

class _ChatCapacityCardState extends ConsumerState<_ChatCapacityCard> {
  late final TextEditingController _controller;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.policy.maxOpenChatsPerAgent.toString(),
    );
  }

  @override
  void didUpdateWidget(_ChatCapacityCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.policy.maxOpenChatsPerAgent !=
            widget.policy.maxOpenChatsPerAgent &&
        !_busy) {
      _controller.text = widget.policy.maxOpenChatsPerAgent.toString();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Future<void> _save() async {
    if (_busy) return;
    final text = _controller.text.trim();
    final count = int.tryParse(text);
    if (count == null || count <= 0) {
      setState(() => _error = context.l10n.maxOpenChatsInvalidError);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await ref
          .read(directoryRepositoryProvider)
          .updateRoutingPolicy(maxOpenChatsPerAgent: count);
      ref.invalidate(routingPolicyProvider);
      if (mounted) {
        _showMessage(context.l10n.assignmentPolicyUpdatedSnackbar);
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
      _showMessage(error.message, isError: true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
      _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.defaultChatCapacityTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: Space.sm),
            Text(
              context.l10n.defaultChatCapacityDescription,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: Space.md),
            if (_error != null) ...[
              InlineError(message: _error!),
              const SizedBox(height: Space.md),
            ],
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: context.l10n.maxOpenChatsFieldLabel,
              ),
            ),
            const SizedBox(height: Space.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _busy ? null : _save,
                child: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(context.l10n.saveCapacityAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReassignmentSettingsCard extends ConsumerStatefulWidget {
  const _ReassignmentSettingsCard({required this.policy});

  final RoutingPolicy policy;

  @override
  ConsumerState<_ReassignmentSettingsCard> createState() =>
      _ReassignmentSettingsCardState();
}

class _ReassignmentSettingsCardState
    extends ConsumerState<_ReassignmentSettingsCard> {
  late final TextEditingController _reassignController;
  late final TextEditingController _maxHopsController;

  bool _reassignBusy = false;
  bool _stickyBusy = false;
  bool _maxHopsBusy = false;

  String? _reassignError;
  String? _maxHopsError;

  @override
  void initState() {
    super.initState();
    _reassignController = TextEditingController(
      text: (widget.policy.firstResponseSlaSeconds ~/ 60).toString(),
    );
    _maxHopsController = TextEditingController(
      text: widget.policy.escalationMaxHops.toString(),
    );
    _reassignController.addListener(_onReassignChanged);
    _maxHopsController.addListener(_onMaxHopsChanged);
  }

  void _onReassignChanged() {
    setState(() {});
  }

  void _onMaxHopsChanged() {
    setState(() {});
  }

  @override
  void didUpdateWidget(_ReassignmentSettingsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_reassignBusy &&
        oldWidget.policy.firstResponseSlaSeconds !=
            widget.policy.firstResponseSlaSeconds) {
      _reassignController.text = (widget.policy.firstResponseSlaSeconds ~/ 60)
          .toString();
    }
    if (!_maxHopsBusy &&
        oldWidget.policy.escalationMaxHops != widget.policy.escalationMaxHops) {
      _maxHopsController.text = widget.policy.escalationMaxHops.toString();
    }
  }

  @override
  void dispose() {
    _reassignController.removeListener(_onReassignChanged);
    _maxHopsController.removeListener(_onMaxHopsChanged);
    _reassignController.dispose();
    _maxHopsController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Future<void> _saveReassign() async {
    if (_reassignBusy) return;
    final text = _reassignController.text.trim();
    final minutes = int.tryParse(text);
    if (minutes == null || minutes < 1 || minutes > 1440) {
      setState(() => _reassignError = context.l10n.reassignInvalidRangeError);
      return;
    }

    setState(() {
      _reassignBusy = true;
      _reassignError = null;
    });

    try {
      await ref
          .read(directoryRepositoryProvider)
          .updateRoutingPolicy(firstResponseSlaSeconds: minutes * 60);
      ref.invalidate(routingPolicyProvider);
      if (mounted) {
        _showMessage(context.l10n.reassignSaved);
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _reassignError = error.message);
      _showMessage(error.message, isError: true);
    } catch (error) {
      if (mounted) setState(() => _reassignError = error.toString());
      _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _reassignBusy = false);
    }
  }

  Future<void> _setSticky(bool value) async {
    if (_stickyBusy || value == widget.policy.stickyConversationOwnership) {
      return;
    }

    setState(() => _stickyBusy = true);

    try {
      await ref
          .read(directoryRepositoryProvider)
          .updateRoutingPolicy(stickyConversationOwnership: value);
      ref.invalidate(routingPolicyProvider);
      if (mounted) {
        _showMessage(context.l10n.stickyOwnershipSaved);
      }
    } on ApiException catch (error) {
      _showMessage(error.message, isError: true);
    } catch (error) {
      _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _stickyBusy = false);
    }
  }

  Future<void> _saveMaxHops() async {
    if (_maxHopsBusy) return;
    final text = _maxHopsController.text.trim();
    final hops = int.tryParse(text);
    if (hops == null || hops < 1 || hops > 20) {
      setState(() => _maxHopsError = context.l10n.maxHopsInvalidRangeError);
      return;
    }

    setState(() {
      _maxHopsBusy = true;
      _maxHopsError = null;
    });

    try {
      await ref
          .read(directoryRepositoryProvider)
          .updateRoutingPolicy(escalationMaxHops: hops);
      ref.invalidate(routingPolicyProvider);
      if (mounted) {
        _showMessage(context.l10n.maxHopsSaved);
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _maxHopsError = error.message);
      _showMessage(error.message, isError: true);
    } catch (error) {
      if (mounted) setState(() => _maxHopsError = error.toString());
      _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _maxHopsBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEnabled = widget.policy.isEnabled;
    final isSticky = widget.policy.stickyConversationOwnership;

    final reassignMinutes = int.tryParse(_reassignController.text.trim());
    final isReassignChanged =
        reassignMinutes == null ||
        reassignMinutes * 60 != widget.policy.firstResponseSlaSeconds;

    final maxHops = int.tryParse(_maxHopsController.text.trim());
    final isMaxHopsChanged =
        maxHops == null || maxHops != widget.policy.escalationMaxHops;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Reassign unanswered conversation after
            Text(
              context.l10n.reassignAfterTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: Space.sm),
            Text(
              context.l10n.reassignAfterHint,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: Space.xs),
            Text(
              context.l10n.reassignAfterRestart,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Space.md),
            if (_reassignError != null) ...[
              InlineError(message: _reassignError!),
              const SizedBox(height: Space.sm),
            ],
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                SizedBox(
                  width: 80,
                  child: TextField(
                    key: const ValueKey('reassign_input'),
                    controller: _reassignController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    enabled: isEnabled && !_reassignBusy,
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: Space.sm,
                        vertical: Space.sm,
                      ),
                    ),
                    onChanged: (_) {
                      if (_reassignError != null) {
                        setState(() => _reassignError = null);
                      }
                    },
                  ),
                ),
                Text(
                  context.l10n.reassignAfterUnit,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isEnabled
                        ? theme.colorScheme.onSurface
                        : theme.disabledColor,
                  ),
                ),
                FilledButton(
                  key: const ValueKey('reassign_save_button'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 36)),
                  onPressed: (isEnabled && !_reassignBusy && isReassignChanged)
                      ? _saveReassign
                      : null,
                  child: _reassignBusy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(context.l10n.saveAction),
                ),
              ],
            ),
            const SizedBox(height: Space.xs),
            Text(
              context.l10n.reassignAfterRange,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),

            // Divider
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.lg),
              child: Divider(
                height: 1,
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),

            // 2. Keep conversations with the same employee
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    context.l10n.stickyOwnershipTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: Space.sm),
                StatusBadge(
                  label: isSticky
                      ? context.l10n.stickyOwnershipOn
                      : context.l10n.stickyOwnershipOff,
                  tone: isSticky ? BadgeTone.success : BadgeTone.neutral,
                  dense: true,
                ),
              ],
            ),
            const SizedBox(height: Space.sm),
            Text(
              context.l10n.stickyOwnershipHint,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: Space.md),
            if (_stickyBusy) ...[
              const LinearProgressIndicator(minHeight: 2),
              const SizedBox(height: Space.sm),
            ],
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                FilledButton(
                  key: const ValueKey('sticky_on_button'),
                  onPressed: (isEnabled && !_stickyBusy)
                      ? () => _setSticky(true)
                      : null,
                  style: isSticky
                      ? FilledButton.styleFrom(minimumSize: const Size(0, 36))
                      : FilledButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                          foregroundColor: theme.colorScheme.onSurfaceVariant,
                        ),
                  child: Text(context.l10n.stickyOwnershipOn),
                ),
                FilledButton(
                  key: const ValueKey('sticky_off_button'),
                  onPressed: (isEnabled && !_stickyBusy)
                      ? () => _setSticky(false)
                      : null,
                  style: !isSticky
                      ? FilledButton.styleFrom(minimumSize: const Size(0, 36))
                      : FilledButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                          foregroundColor: theme.colorScheme.onSurfaceVariant,
                        ),
                  child: Text(context.l10n.stickyOwnershipOff),
                ),
              ],
            ),

            // Divider
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.lg),
              child: Divider(
                height: 1,
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),

            // 3. Maximum unanswered reassignments
            Text(context.l10n.maxHopsTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: Space.sm),
            SizedBox(
              width: 90,
              child: TextField(
                key: const ValueKey('max_hops_input'),
                controller: _maxHopsController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
                enabled: isEnabled && !_maxHopsBusy,
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: Space.sm,
                    vertical: Space.sm,
                  ),
                ),
                onChanged: (_) {
                  if (_maxHopsError != null) {
                    setState(() => _maxHopsError = null);
                  }
                },
              ),
            ),
            const SizedBox(height: Space.sm),
            Text(context.l10n.maxHopsHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: Space.xs),
            Text(
              context.l10n.maxHopsRange,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (_maxHopsError != null) ...[
              const SizedBox(height: Space.sm),
              InlineError(message: _maxHopsError!),
            ],
            const SizedBox(height: Space.md),
            FilledButton(
              key: const ValueKey('max_hops_save_button'),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 36)),
              onPressed: (isEnabled && !_maxHopsBusy && isMaxHopsChanged)
                  ? _saveMaxHops
                  : null,
              child: _maxHopsBusy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(context.l10n.saveAction),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimezoneCard extends ConsumerStatefulWidget {
  const _TimezoneCard({required this.policy});

  final RoutingPolicy policy;

  @override
  ConsumerState<_TimezoneCard> createState() => _TimezoneCardState();
}

class _TimezoneCardState extends ConsumerState<_TimezoneCard> {
  late String _selectedTimezone;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedTimezone = widget.policy.timezone;
  }

  @override
  void didUpdateWidget(_TimezoneCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.policy.timezone != widget.policy.timezone && !_busy) {
      _selectedTimezone = widget.policy.timezone;
    }
  }

  List<String> get _timezones {
    final set = Set<String>.from(_standardIanaTimezones);
    if (widget.policy.timezone.isNotEmpty) {
      set.add(widget.policy.timezone);
    }
    final list = set.toList()..sort();
    return list;
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await ref
          .read(directoryRepositoryProvider)
          .updateRoutingPolicy(timezone: _selectedTimezone);
      ref.invalidate(routingPolicyProvider);
      if (mounted) {
        _showMessage(context.l10n.assignmentPolicyUpdatedSnackbar);
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
      _showMessage(error.message, isError: true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
      _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = _timezones;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.timezoneTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: Space.sm),
            Text(
              context.l10n.timezoneDescription,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: Space.md),
            if (_error != null) ...[
              InlineError(message: _error!),
              const SizedBox(height: Space.md),
            ],
            DropdownButtonFormField<String>(
              initialValue: items.contains(_selectedTimezone)
                  ? _selectedTimezone
                  : (items.isNotEmpty ? items.first : null),
              isExpanded: true,
              decoration: InputDecoration(
                labelText: context.l10n.timezoneFieldLabel,
              ),
              items: [
                for (final tz in items)
                  DropdownMenuItem(
                    value: tz,
                    child: Text(tz, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: _busy
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => _selectedTimezone = value);
                      }
                    },
            ),
            const SizedBox(height: Space.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _busy ? null : _save,
                child: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(context.l10n.saveTimezoneAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Before connecting TikTok: which accounts TikTok serves. TikTok authorizes
/// accounts it will not serve, so this is the owner's one chance to learn it
/// without a dead connection to show for it. Wording from TikTok's own FAQ.
class _TikTokRegionNotice extends StatelessWidget {
  const _TikTokRegionNotice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      context.l10n.tiktokRegionNotice,
      key: const Key('tiktokRegionNotice'),
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// A TikTok connection that is not confirmed ready: what is wrong, what to
/// do, and TikTok's reference for support. Never TikTok's raw text.
class _TikTokReadinessNote extends StatelessWidget {
  const _TikTokReadinessNote({required this.readiness});

  final TikTokReadiness readiness;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final blocked = readiness.state == 'BLOCKED';
    final text = readiness.reason == 'not_checked'
        ? l10n.tiktokReadinessNotChecked
        : !blocked
        ? l10n.tiktokReadinessUnknown
        : switch (readiness.reason) {
            'missing_scopes' => l10n.tiktokReadinessMissingScopes,
            'tiktok_not_eligible' => l10n.tiktokReadinessNotEligible,
            'tiktok_permission_denied' => l10n.tiktokReadinessPermissionDenied,
            'tiktok_token_invalid' => l10n.tiktokReadinessTokenInvalid,
            _ => l10n.tiktokReadinessUnknown,
          };
    final color = blocked
        ? theme.colorScheme.error
        : theme.colorScheme.onSurfaceVariant;
    final reference = readiness.reference;

    return Column(
      key: const Key('tiktokReadinessNote'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: theme.textTheme.bodySmall?.copyWith(color: color)),
        if (readiness.missingScopes.isNotEmpty)
          Text(
            readiness.missingScopes.join(', '),
            style: theme.textTheme.labelSmall?.copyWith(color: color),
          ),
        if (reference.isNotEmpty)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              l10n.tiktokReadinessReference(reference),
              style: theme.textTheme.labelSmall?.copyWith(color: color),
            ),
          ),
      ],
    );
  }
}
