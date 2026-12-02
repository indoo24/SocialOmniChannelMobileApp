/// Customers — everyone who has contacted this organization.
///
/// The web client opens a drawer beside the table; a phone pushes a detail
/// screen instead. Same rows, same search, same lifecycle vocabulary.
///
/// The search bar sits under the title, always there, and above the
/// custom-field filter. It searches when the keyboard's search key is
/// pressed (`GET /customers/?search=`), as the app-bar field it replaces did
/// — on a phone every keystroke would be a request over mobile data — and
/// clearing it shows everyone again. It never takes the keyboard by itself.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/models/directory.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatting.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/section_scaffold.dart';
import '../../core/widgets/shimmer.dart';
import '../../core/widgets/states.dart';
import '../../l10n/l10n_extensions.dart';
import '../messages/conversation_header.dart' show ConversationChannelChip;
import 'customer_field_filter_sheet.dart';
import 'customer_field_filter_state.dart';
import 'directory_providers.dart';

class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(customerDirectoryProvider);
    final fieldFilter = ref.watch(customerFieldFilterProvider);

    return SectionScaffold(
      title: context.l10n.navCustomers,
      onRefresh: () async {
        ref.invalidate(customerDirectoryProvider);
        await ref.read(customerDirectoryProvider.future);
      },
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 0),
            child: CustomerSearchBar(),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(
              Space.lg,
              Space.sm,
              Space.lg,
              Space.sm,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: CustomerFieldFilterButton(),
            ),
          ),
          Expanded(
            child: customers.when(
              loading: () => AppShimmer(
                child: ListView.separated(
                  itemCount: 8,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, _) => const ConversationSkeleton(),
                ),
              ),
              error: (error, _) => ErrorStateView(
                error: error,
                onRetry: () => ref.invalidate(customerDirectoryProvider),
              ),
              data: (rows) {
                if (rows.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.sizeOf(context).height * 0.5,
                        child: EmptyState(
                          icon: Icons.people_outline,
                          title: context.l10n.noCustomersTitle,
                          message: fieldFilter != null && fieldFilter.hasValue
                              ? context.l10n.customerFieldFilterNoResults
                              : context.l10n.noCustomersMessage,
                        ),
                      ),
                    ],
                  );
                }

                return ListView.separated(
                  key: const ValueKey('customersList'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: Space.xl),
                  itemCount: rows.length,
                  separatorBuilder: (_, _) => const Divider(
                    height: 1,
                    indent: Space.lg + CustomerRow.avatarSize + Space.md,
                    endIndent: Space.lg,
                  ),
                  itemBuilder: (context, index) =>
                      CustomerRow(customer: rows[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The Customers search: a rounded field with the search glyph inside and a
/// clear button once something is typed. Searches on the keyboard's search
/// key; emptying it (by hand or with the clear button) shows everyone again.
class CustomerSearchBar extends ConsumerStatefulWidget {
  const CustomerSearchBar({super.key});

  @override
  ConsumerState<CustomerSearchBar> createState() => _CustomerSearchBarState();
}

class _CustomerSearchBarState extends ConsumerState<CustomerSearchBar> {
  /// Starts from the search already in effect, so coming back to the screen
  /// shows what the list is filtered by.
  late final _controller = TextEditingController(
    text: ref.read(customerSearchProvider),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String value) =>
      ref.read(customerSearchProvider.notifier).update(value.trim());

  void _clear() {
    _controller.clear();
    setState(() {});
    if (ref.read(customerSearchProvider).isNotEmpty) {
      ref.read(customerSearchProvider.notifier).clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final radius = BorderRadius.circular(Radii.lg + 4);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color, width: width),
        );

    return TextField(
      key: const ValueKey('customerSearchField'),
      controller: _controller,
      // Never opens the keyboard on its own.
      autofocus: false,
      textInputAction: TextInputAction.search,
      onSubmitted: _search,
      onChanged: (value) {
        setState(() {});
        // Erased by hand: show everyone again rather than keep filtering by
        // what is no longer there.
        if (value.trim().isEmpty &&
            ref.read(customerSearchProvider).isNotEmpty) {
          ref.read(customerSearchProvider.notifier).clear();
        }
      },
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      style: theme.textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: l10n.customersSearchHint,
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: colors.mutedForeground,
        ),
        filled: true,
        fillColor: colors.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.md,
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          size: 20,
          color: colors.mutedForeground,
        ),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                key: const ValueKey('customerSearchClear'),
                tooltip: l10n.customersSearchClear,
                icon: const Icon(Icons.close_rounded, size: 20),
                color: colors.mutedForeground,
                onPressed: _clear,
              ),
        border: border(colors.border),
        enabledBorder: border(colors.border),
        focusedBorder: border(colors.primary, 1.5),
      ),
    );
  }
}

/// One customer: avatar, name with the last activity beside it, how to
/// reach them, then compact chips — the channels they came from, how many
/// conversations, and their lifecycle stage when it is known. The whole row
/// opens the profile.
class CustomerRow extends StatelessWidget {
  const CustomerRow({required this.customer, super.key});

  final Customer customer;

  static const avatarSize = 46.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final lifecycle = ConversationBadges.lifecycle(
      context,
      customer.lifecycleStage,
    );
    final (contactIcon, contact, ltr) = _contact(customer);
    // A customer named by their number or address: the line under the name
    // would only say it again.
    final showContact =
        contact.isNotEmpty && contact != customer.displayName.trim();
    final lastActive = formatRelativeTime(context, customer.lastSeenAt);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('customerRow_${customer.id}'),
        onTap: () => context.push(Routes.customerProfile(customer.id)),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.lg,
            vertical: Space.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(
                initials: _initials(customer.displayName),
                imageUrl: customer.avatarUrl,
                size: avatarSize,
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            customer.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                          ),
                        ),
                        if (lastActive.isNotEmpty) ...[
                          const SizedBox(width: Space.sm),
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              lastActive,
                              key: ValueKey('customerLastActive_${customer.id}'),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.mutedForeground,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (showContact) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            contactIcon,
                            size: 14,
                            color: colors.mutedForeground,
                          ),
                          const SizedBox(width: Space.xs),
                          Flexible(
                            child: Text(
                              // A left-to-right mark first, so a phone's
                              // leading `+` (or an address) stays in front in
                              // an Arabic row while still lining up with it.
                              ltr ? '‎$contact' : contact,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.mutedForeground,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: Space.sm),
                    Wrap(
                      spacing: Space.xs + 2,
                      runSpacing: Space.xs + 2,
                      children: [
                        for (final provider in customer.providers)
                          _ChannelPill(provider: provider),
                        _Pill(
                          icon: Icons.forum_outlined,
                          label: context.l10n.chatCountBadge(
                            customer.conversationCount,
                          ),
                          color: colors.mutedForeground,
                          background: colors.muted,
                        ),
                        if (lifecycle != null)
                          StatusBadge(
                            label: lifecycle.$1,
                            tone: lifecycle.$2,
                            dense: true,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// How to reach the customer, best first: their phone, else their e-mail
  /// address, else their city. Nothing when there is none of them.
  static (IconData, String, bool) _contact(Customer customer) {
    final phone = customer.displayPhone.trim();
    if (phone.isNotEmpty) return (Icons.phone_outlined, phone, true);
    final email = customer.email.trim();
    if (email.isNotEmpty) return (Icons.mail_outline_rounded, email, true);
    final city = customer.city.trim();
    if (city.isNotEmpty) return (Icons.place_outlined, city, false);
    return (Icons.phone_outlined, '', false);
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    // `.characters.first` rather than `p[0]`: a display name can start with
    // an emoji or other multi-code-unit character, and raw UTF-16 indexing
    // would split it mid surrogate pair — a string `TextPainter` then throws
    // "not well-formed UTF-16" trying to render.
    return parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
  }
}

/// A channel the customer came from, in its own colours.
class _ChannelPill extends StatelessWidget {
  const _ChannelPill({required this.provider});

  final String provider;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (icon, color, label) = ConversationChannelChip.providerInfo(
      context,
      provider,
      isDark,
    );
    return _Pill(
      icon: icon,
      label: label,
      color: color,
      background: color.withValues(alpha: isDark ? 0.16 : 0.1),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
