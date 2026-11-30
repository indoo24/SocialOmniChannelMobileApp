/// A customer's profile, reached from the Customers directory.
///
/// Distinct from `customer_details_screen.dart`, which is keyed by
/// *conversation* and answers "who am I talking to right now?" while an agent
/// is mid-thread. This one is keyed by customer and answers "what is this
/// person's whole history with us?" — contact info, custom fields, every
/// channel they have reached out from, every fact recorded about them, their
/// confirmed purchases and orders, and conversations, which the backend
/// filters to the caller's own visibility scope. Reuses the same widgets the
/// conversation-side record sheet uses for facts and orders
/// (`order_details.dart`'s `RecordedFactTile`/`OrderSummaryCard`) rather than
/// a second implementation of the same cards.
///
/// Laid out as a profile: the person first (picture, name, number, stage and
/// the quick actions — call, copy the number, edit), then one card per kind
/// of information. A detail the backend has no value for is left out rather
/// than shown as a dash; a section with nothing in it says so once.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/models/customer_detail.dart';
import '../../core/models/employee.dart';
import '../../core/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatting.dart';
import '../../core/utils/phone_dialer.dart';
import '../../core/utils/text_direction.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/export_csv_action.dart';
import '../../core/widgets/states.dart';
import '../../l10n/l10n_extensions.dart';
import '../authentication/auth_controller.dart';
import '../conversations/inbox_screen.dart' show ConversationRow;
import '../customer_fields/custom_fields_section.dart';
import '../messages/conversation_header.dart' show ConversationChannelChip;
import '../orders/order_details.dart';
import 'directory_providers.dart';
import 'edit_customer_sheet.dart';
import 'save_to_contacts.dart';

class CustomerProfileScreen extends ConsumerWidget {
  const CustomerProfileScreen({required this.customerId, super.key});

  final int customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(customerDetailProvider(customerId));
    final conversations = ref.watch(customerConversationsProvider(customerId));
    final employee = ref.watch(currentEmployeeProvider);
    final canEdit = ref.watch(canProvider(Perm.customerManage));
    final canExport = ref.watch(canProvider(Perm.crmExport));
    final customer = detailAsync.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(customer?.displayName ?? context.l10n.customerTitle),
        actions: [
          // Offered even without a number, so tapping it can say why there
          // is nothing to save.
          if (customer != null)
            SaveToContactsButton(
              name: customer.displayName,
              phone: customer.displayPhone,
            ),
          if (canEdit && customer != null)
            IconButton(
              tooltip: context.l10n.editCustomerTitle,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  showEditCustomerSheet(context, customer: customer),
            ),
        ],
      ),
      body: ListView(
        key: const ValueKey('customerProfile'),
        padding: const EdgeInsets.fromLTRB(
          Space.lg,
          Space.md,
          Space.lg,
          Space.xxl,
        ),
        children: [
          detailAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: Space.xxl),
              child: LoadingState(),
            ),
            error: (error, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.lg),
              child: ErrorStateView(
                error: error,
                onRetry: () =>
                    ref.invalidate(customerDetailProvider(customerId)),
              ),
            ),
            data: (customer) =>
                _ProfileHeader(customer: customer, canEdit: canEdit),
          ),
          if (customer != null) ...[
            const SizedBox(height: Space.lg),
            _BasicInfoCard(customer: customer),
          ],
          // Hidden entirely when the organization defines no custom fields.
          CustomFieldsSection(customerId: customerId),

          if (customer != null) ...[
            const SizedBox(height: Space.md),
            _ChannelsCard(identities: customer.identities),
            const SizedBox(height: Space.md),
            _InsightsCard(customerId: customerId),
            const SizedBox(height: Space.md),
            _PurchasesCard(
              customerId: customerId,
              confirmedPurchaseCount: customer.confirmedPurchaseCount,
              canExport: canExport,
            ),
          ],

          const SizedBox(height: Space.lg),
          _SectionHeading(
            icon: Icons.forum_outlined,
            title: context.l10n.customerSectionConversations,
            count: conversations.value?.length,
          ),
          const SizedBox(height: Space.xs),
          conversations.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(Space.xl),
              child: LoadingState(),
            ),
            error: (error, _) => ErrorStateView(
              error: error,
              onRetry: () =>
                  ref.invalidate(customerConversationsProvider(customerId)),
            ),
            data: (rows) {
              if (rows.isEmpty) {
                return _Quiet(context.l10n.noVisibleConversations);
              }
              return _Surface(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (index, conversation) in rows.indexed) ...[
                      if (index > 0) const Divider(height: 1),
                      ConversationRow(
                        conversation: conversation,
                        currentEmployeeId: employee?.id,
                        onTap: () =>
                            context.push(Routes.conversation(conversation.id)),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

/// The person: a large picture, the name, the number, the lifecycle stage
/// when it is known, then the quick actions.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.customer, required this.canEdit});

  final CustomerDetail customer;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final phone = customer.displayPhone.trim();
    final lifecycle = ConversationBadges.lifecycle(
      context,
      customer.lifecycleStage,
    );

    return Column(
      key: const ValueKey('customerProfileHeader'),
      children: [
        InitialsAvatar(
          // `.characters.first` rather than `[0]`: a display name can start
          // with an emoji or other multi-code-unit character, and raw UTF-16
          // indexing would split it mid surrogate pair — a string
          // `TextPainter` then throws "not well-formed UTF-16" trying to
          // render.
          initials: customer.displayName.isEmpty
              ? '?'
              : customer.displayName.characters.first.toUpperCase(),
          imageUrl: customer.avatarUrl,
          size: 76,
        ),
        const SizedBox(height: Space.md),
        Text(
          customer.displayName,
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
        if (phone.isNotEmpty) ...[
          const SizedBox(height: Space.xs),
          Text(
            phone,
            key: const ValueKey('customerProfilePhone'),
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.mutedForeground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
        if (lifecycle != null) ...[
          const SizedBox(height: Space.sm),
          StatusBadge(label: lifecycle.$1, tone: lifecycle.$2),
        ],
        const SizedBox(height: Space.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Offered even without a number, so tapping it can say why
            // nothing happens — as the Call button everywhere else does.
            _QuickAction(
              key: const ValueKey('customerQuickCall'),
              icon: Icons.call_outlined,
              label: l10n.callAction,
              primary: true,
              onTap: () => _call(context, phone),
            ),
            _QuickAction(
              key: const ValueKey('customerQuickCopy'),
              icon: Icons.copy_rounded,
              label: l10n.customerQuickCopy,
              onTap: phone.isEmpty ? null : () => _copy(context, phone),
            ),
            if (canEdit)
              _QuickAction(
                key: const ValueKey('customerQuickEdit'),
                icon: Icons.edit_note_rounded,
                label: l10n.customerQuickEdit,
                onTap: () => showEditCustomerSheet(context, customer: customer),
              ),
          ],
        ),
      ],
    );
  }

  /// The dialer with the number filled in — the same rule and messages as
  /// `CallCustomerButton`.
  static Future<void> _call(BuildContext context, String phone) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final outcome = await dialNumber(phone);
    final message = switch (outcome) {
      DialOutcome.opened => null,
      DialOutcome.noNumber => l10n.callNoPhone,
      DialOutcome.invalidNumber => l10n.callInvalidPhone,
      DialOutcome.unavailable => l10n.callUnavailable,
    };
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  static Future<void> _copy(BuildContext context, String phone) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = context.l10n.contactNumberCopied;
    await Clipboard.setData(ClipboardData(text: phone));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(copied)));
  }
}

/// A round action with its name under it. Disabled — greyed, not hidden —
/// when there is nothing for it to do (no number to copy).
class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final enabled = onTap != null;
    final ink = !enabled
        ? colors.mutedForeground.withValues(alpha: 0.5)
        : primary
        ? colors.primary
        : colors.foreground;
    final fill = primary && enabled
        ? colors.primary.withValues(alpha: 0.1)
        : colors.muted;

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: 84,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.lg),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.xs),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
                  child: Icon(icon, size: 22, color: ink),
                ),
                const SizedBox(height: Space.xs + 2),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: enabled ? colors.foreground : ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sections
// ---------------------------------------------------------------------------

/// A section's card: a quiet surface with a thin border.
class _Surface extends StatelessWidget {
  const _Surface({
    required this.child,
    this.padding = const EdgeInsets.all(Space.md),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: colors.border),
      ),
      padding: padding,
      child: child,
    );
  }
}

/// A section's title, with an icon and — when given — a count.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.icon,
    required this.title,
    this.count,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final int? count;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: colors.primary),
        const SizedBox(width: Space.sm),
        Flexible(
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (count != null && count! > 0) ...[
          const SizedBox(width: Space.xs + 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
            decoration: BoxDecoration(
              color: colors.muted,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Text(
              '$count',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.mutedForeground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
        const Spacer(),
        ?trailing,
      ],
    );
  }
}

/// A card with a heading over its content.
class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return _Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeading(icon: icon, title: title, trailing: trailing),
          if (subtitle != null) ...[
            const SizedBox(height: Space.xxs),
            Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.mutedForeground,
              ),
            ),
          ],
          const SizedBox(height: Space.md),
          child,
        ],
      ),
    );
  }
}

/// A section's "nothing here yet", said once and quietly.
class _Quiet extends StatelessWidget {
  const _Quiet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.xs),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: AppColors.of(context).mutedForeground,
      ),
    ),
  );
}

/// How to reach the customer and when they were seen — only what the
/// backend has a value for — then any free-form recorded details.
class _BasicInfoCard extends StatelessWidget {
  const _BasicInfoCard({required this.customer});

  final CustomerDetail customer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final location = [
      customer.city.trim(),
      customer.country.trim(),
    ].where((v) => v.isNotEmpty).join(', ');
    final contactRows = <Widget>[
      if (customer.email.trim().isNotEmpty)
        _InfoRow(
          icon: Icons.mail_outline_rounded,
          label: l10n.emailFieldLabel,
          value: customer.email.trim(),
          ltr: true,
        ),
      if (customer.displayPhone.trim().isNotEmpty)
        _InfoRow(
          icon: Icons.phone_outlined,
          label: l10n.phoneFieldLabel,
          value: customer.displayPhone.trim(),
          ltr: true,
        ),
      if (location.isNotEmpty)
        _InfoRow(
          icon: Icons.place_outlined,
          label: l10n.locationFieldLabel,
          value: location,
        ),
      if (customer.preferredLanguage.trim().isNotEmpty)
        _InfoRow(
          icon: Icons.translate_rounded,
          label: l10n.languageLabel,
          value: customer.preferredLanguage.trim().toUpperCase(),
        ),
    ];
    final activityRows = <Widget>[
      if (customer.firstSeenAt != null)
        _InfoRow(
          icon: Icons.history_rounded,
          label: l10n.firstSeenFieldLabel,
          value: formatDateTime(context, customer.firstSeenAt),
        ),
      if (customer.lastSeenAt != null)
        _InfoRow(
          icon: Icons.schedule_rounded,
          label: l10n.lastSeenFieldLabel,
          value: formatDateTime(context, customer.lastSeenAt),
        ),
    ];
    // Free-form details only: a typed custom field value is shown by its
    // field in CustomFieldsSection, so it never appears twice, and a
    // recorded fact appears once more, in Customer insights below.
    final details = customer.facts.where((f) => !f.isTypedField).toList();

    return _SectionCard(
      key: const ValueKey('customerBasicInfo'),
      icon: Icons.badge_outlined,
      title: l10n.customerSectionBasic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (contactRows.isEmpty)
            _Quiet(l10n.customerNoContactDetails)
          else
            ...contactRows,
          if (activityRows.isNotEmpty) ...[
            const Divider(height: Space.lg),
            ...activityRows,
          ],
          if (customer.notes.trim().isNotEmpty) ...[
            const Divider(height: Space.lg),
            _InfoRow(
              icon: Icons.sticky_note_2_outlined,
              label: l10n.customerNotesFieldLabel,
              value: customer.notes.trim(),
            ),
          ],
          if (details.isNotEmpty) ...[
            const Divider(height: Space.lg),
            _Subheading(l10n.recordedDetailsSectionTitle),
            for (final fact in details)
              _InfoRow(
                icon: Icons.label_outline_rounded,
                label: humanizeEnum(fact.key),
                value: fact.value,
              ),
          ],
        ],
      ),
    );
  }
}

class _Subheading extends StatelessWidget {
  const _Subheading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.sm),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: AppColors.of(context).mutedForeground,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// One detail: a quiet label above the value that matters, beside an icon.
/// The value wraps as far as it needs to.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.ltr = false,
  });

  final IconData icon;
  final String label;
  final String value;

  /// For phone numbers and e-mail addresses: always left-to-right, so in
  /// Arabic a leading `+` stays in front of the number.
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xs + 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 18, color: colors.mutedForeground),
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.mutedForeground,
                  ),
                ),
                const SizedBox(height: 1),
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    value,
                    textDirection: ltr ? TextDirection.ltr : null,
                    textAlign: ltr ? ambientStartAlign(context) : null,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Every channel account this customer has been reached on: the platform and
/// the account/phone/page identifier where the platform gave one.
class _ChannelsCard extends StatelessWidget {
  const _ChannelsCard({required this.identities});

  final List<CustomerIdentity> identities;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return _SectionCard(
      icon: Icons.hub_outlined,
      title: context.l10n.customerSectionChannels,
      child: identities.isEmpty
          ? _Quiet(context.l10n.noChannelsMessage)
          : Column(
              children: [
                for (final (index, identity) in identities.indexed) ...[
                  if (index > 0) const SizedBox(height: Space.sm),
                  Builder(
                    builder: (context) {
                      final (icon, color, label) =
                          ConversationChannelChip.providerInfo(
                            context,
                            identity.provider,
                            isDark,
                          );
                      final account = identity.accountLabel.trim();
                      return Row(
                        key: Key('customer-channel-${identity.id}'),
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: color.withValues(
                                alpha: isDark ? 0.18 : 0.1,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, size: 18, color: color),
                          ),
                          const SizedBox(width: Space.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  label,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (account.isNotEmpty)
                                  SizedBox(
                                    width: double.infinity,
                                    child: Text(
                                      account,
                                      textDirection: TextDirection.ltr,
                                      textAlign: ambientStartAlign(context),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: colors.mutedForeground,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ],
            ),
    );
  }
}

/// Facts extracted or recorded for this customer — confirmed ones only; a
/// still-pending analyzer suggestion belongs in the conversation record
/// sheet's review tray, not a read profile.
class _InsightsCard extends ConsumerWidget {
  const _InsightsCard({required this.customerId});

  final int customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final factsAsync = ref.watch(customerFactsProvider(customerId));
    final recordedFacts = (factsAsync.value ?? const [])
        .where((f) => !f.needsReview && !f.isTypedField)
        .toList();

    return _SectionCard(
      icon: Icons.lightbulb_outline_rounded,
      title: context.l10n.customerSectionInsights,
      subtitle: context.l10n.knownFactsSectionSubtitle,
      child: factsAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(Space.lg),
          child: LoadingState(),
        ),
        error: (error, _) => ErrorStateView(
          error: error,
          onRetry: () => ref.invalidate(customerFactsProvider(customerId)),
        ),
        data: (_) => recordedFacts.isEmpty
            ? _Quiet(context.l10n.noKnownFactsMessage)
            : Column(
                children: [
                  for (final fact in recordedFacts) RecordedFactTile(fact: fact),
                ],
              ),
      ),
    );
  }
}

/// Confirmed purchases and the customer's orders, with the same amount /
/// products / quantity / confirmation-status / confirmed-by presentation the
/// conversation record sheet uses, plus each order's placed-at timestamp.
class _PurchasesCard extends ConsumerWidget {
  const _PurchasesCard({
    required this.customerId,
    required this.confirmedPurchaseCount,
    required this.canExport,
  });

  final int customerId;
  final int confirmedPurchaseCount;
  final bool canExport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final ordersAsync = ref.watch(customerOrdersProvider(customerId));
    // Orders here are every recorded/confirmed row for this customer, not
    // suggestions still waiting on a human — those live in the conversation
    // record sheet's review tray.
    final orders = (ordersAsync.value ?? const [])
        .where((o) => !o.isSuggestion)
        .toList();

    return _SectionCard(
      icon: Icons.shopping_bag_outlined,
      title: context.l10n.customerSectionPurchases,
      trailing: canExport
          ? ExportCsvAction(
              fileNamePrefix: 'customer-$customerId-orders',
              fetch: () => ref
                  .read(directoryRepositoryProvider)
                  .exportOrdersCsv(customerId: customerId),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            key: const ValueKey('customerConfirmedPurchases'),
            padding: const EdgeInsets.all(Space.md),
            decoration: BoxDecoration(
              color: colors.successSurface,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.confirmedPurchasesFieldLabel,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.l10n.confirmedPurchasesSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Space.md),
                Text(
                  '$confirmedPurchaseCount',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Color.lerp(colors.success, colors.foreground, 0.3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          _Subheading(context.l10n.ordersTitle),
          ordersAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(Space.lg),
              child: LoadingState(),
            ),
            error: (error, _) => ErrorStateView(
              error: error,
              onRetry: () => ref.invalidate(customerOrdersProvider(customerId)),
            ),
            data: (_) => orders.isEmpty
                ? _Quiet(context.l10n.noOrdersForCustomerMessage)
                : Column(
                    children: [
                      for (final order in orders)
                        OrderSummaryCard(order: order, showPlacedAt: true),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
