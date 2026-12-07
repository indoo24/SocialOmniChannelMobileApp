/// "Mobile devices" — the web's mobile-devices card, for a phone.
///
/// In Profile it lists the signed-in employee's own devices; in an
/// employee's settings, that employee's. Each shows its name, its status
/// (authorized, revoked, this device), platform, app version and last
/// activity, and an authorized one can be signed out: `DELETE
/// /devices/{id}/`, after a confirmation. The count against the limit is the
/// server's (`authorized_count` of `mobile_device_limit`) — never assumed.
///
/// Who may do what is the server's rule, mirrored: anyone may see and sign
/// out their own devices; another employee's need `employee.manage`, and the
/// section is not shown at all to anyone else (the web only offers it inside
/// the administrator-only employee editor). Changing the limit itself is not
/// offered here.
///
/// The outcome of a sign-out is said inside the section rather than in a
/// snackbar: the employee editor is a bottom sheet, and a snackbar would sit
/// behind it.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/models/employee.dart';
import '../../core/models/mobile_device.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/formatting.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/states.dart';
import '../../l10n/l10n_extensions.dart';
import '../authentication/auth_controller.dart';
import 'mobile_devices_controller.dart';

class MobileDevicesSection extends ConsumerStatefulWidget {
  /// The signed-in employee's own devices.
  const MobileDevicesSection.mine({super.key}) : employeeId = null;

  /// Employee [employeeId]'s devices, for an `employee.manage` holder.
  const MobileDevicesSection.employee(int this.employeeId, {super.key});

  /// Whose devices: null — the signed-in employee's.
  final int? employeeId;

  bool get own => employeeId == null;

  @override
  ConsumerState<MobileDevicesSection> createState() =>
      _MobileDevicesSectionState();
}

/// What the last sign-out came to, said under the heading.
sealed class _Outcome {
  const _Outcome();
}

class _Revoked extends _Outcome {
  const _Revoked(this.sessionsEnded);
  final int sessionsEnded;
}

class _Failed extends _Outcome {
  const _Failed(this.device, this.detail);
  final MobileDevice device;

  /// The server's explanation, when it gave one worth showing.
  final String? detail;
}

class _MobileDevicesSectionState extends ConsumerState<MobileDevicesSection> {
  /// The device being signed out; every other sign-out waits for it.
  int? _busyId;
  _Outcome? _outcome;

  Future<void> _revoke(MobileDevice device) async {
    if (_busyId != null) return;
    final l10n = context.l10n;
    final name = device.name.isEmpty ? l10n.mobileDeviceUnnamed : device.name;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.mobileDeviceRevokeConfirmTitle),
        content: Text(
          device.isCurrentDevice
              ? l10n.mobileDeviceRevokeCurrentConfirmBody
              : l10n.mobileDeviceRevokeConfirmBody(name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('mobileDeviceRevokeConfirm'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.mobileDeviceRevokeAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || _busyId != null) return;

    setState(() {
      _busyId = device.id;
      _outcome = null;
    });
    final controller = ref.read(
      mobileDevicesProvider(widget.employeeId).notifier,
    );
    try {
      final ended = await controller.revoke(device);
      if (mounted) setState(() => _outcome = _Revoked(ended));
    } on SessionExpiredException {
      // The app is already on its way to the sign-in screen.
    } on ApiException catch (error) {
      if (!mounted) return;
      // A refusal (403) or a device that is gone (404) is explained by the
      // server; anything else is said in the app's own words.
      final explained =
          (error.statusCode == 403 || error.statusCode == 404) &&
          error.message.trim().isNotEmpty;
      setState(
        () => _outcome = _Failed(device, explained ? error.message : null),
      );
      if (error.statusCode == 404) unawaited(controller.refreshQuietly());
    } on Object {
      if (mounted) setState(() => _outcome = _Failed(device, null));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Another employee's devices are `employee.manage` — checked here too,
    // so the list is not even requested for anyone else.
    if (!widget.own &&
        !(ref.watch(isAdminProvider) &&
            ref.watch(canProvider(Perm.employeeManage)))) {
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final async = ref.watch(mobileDevicesProvider(widget.employeeId));
    final list = async.value;

    return Column(
      key: const ValueKey('mobileDevicesSection'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Space.sm,
          runSpacing: Space.xs,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.smartphone_outlined,
                  size: Sizes.iconSm + 2,
                  color: colors.mutedForeground,
                ),
                const SizedBox(width: Space.sm),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.mobileDevicesTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (list != null)
              Text(
                [
                  l10n.mobileDevicesUsage(list.authorizedCount, list.limit),
                  if (!list.enforced) l10n.mobileDevicesNotEnforced,
                ].join(' · '),
                key: const ValueKey('mobileDevicesUsage'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.mutedForeground,
                ),
              ),
          ],
        ),
        const SizedBox(height: Space.md),
        if (_outcome case final outcome?) ...[
          _OutcomeBanner(
            outcome: outcome,
            onRetry: switch (outcome) {
              _Failed(:final device) when _busyId == null => () => _revoke(
                device,
              ),
              _ => null,
            },
          ),
          const SizedBox(height: Space.md),
        ],
        switch (async) {
          AsyncValue(value: final list?) =>
            list.devices.isEmpty
                ? const _EmptyDevices()
                : _DeviceList(
                    devices: list.devices,
                    busyId: _busyId,
                    onRevoke: _revoke,
                  ),
          AsyncValue(:final error?) => _LoadError(
            error: error,
            onRetry: () =>
                ref.invalidate(mobileDevicesProvider(widget.employeeId)),
          ),
          _ => Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.lg),
            child: Center(
              child: SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  semanticsLabel: l10n.mobileDevicesLoading,
                ),
              ),
            ),
          ),
        },
        if (widget.own) ...[
          const SizedBox(height: Space.sm),
          Text(
            l10n.mobileDevicesOwnHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.mutedForeground,
            ),
          ),
        ],
      ],
    );
  }
}

class _DeviceList extends StatelessWidget {
  const _DeviceList({
    required this.devices,
    required this.busyId,
    required this.onRevoke,
  });

  final List<MobileDevice> devices;
  final int? busyId;
  final ValueChanged<MobileDevice> onRevoke;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      child: Column(
        children: [
          for (final (index, device) in devices.indexed) ...[
            if (index > 0) const Divider(height: 1),
            _DeviceTile(
              device: device,
              busy: busyId == device.id,
              onRevoke: busyId == null ? () => onRevoke(device) : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({
    required this.device,
    required this.busy,
    required this.onRevoke,
  });

  final MobileDevice device;
  final bool busy;

  /// Null while another sign-out is running.
  final VoidCallback? onRevoke;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final name = device.name.isEmpty ? l10n.mobileDeviceUnnamed : device.name;
    final lastActive = device.lastActiveAt;
    final details = [
      if (device.platform.isNotEmpty) device.platform,
      if (device.appVersion.isNotEmpty) 'v${device.appVersion}',
      lastActive == null
          ? l10n.mobileDeviceNeverActive
          : l10n.mobileDeviceLastActive(formatDateTime(context, lastActive)),
    ].join(' · ');

    return Padding(
      key: ValueKey('mobileDevice-${device.id}'),
      padding: const EdgeInsets.all(Space.md),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (device.authorized)
                        StatusBadge(
                          label: l10n.mobileDeviceAuthorized,
                          tone: BadgeTone.success,
                          dense: true,
                        )
                      else
                        StatusBadge(
                          label: device.revokedAt != null
                              ? l10n.mobileDeviceRevokedBadge
                              : l10n.mobileDeviceNotAuthorized,
                          dense: true,
                        ),
                      if (device.isCurrentDevice)
                        StatusBadge(
                          key: const ValueKey('mobileDeviceThisDevice'),
                          label: l10n.mobileDeviceThisDevice,
                          tone: BadgeTone.info,
                          icon: Icons.smartphone,
                          dense: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: Space.xxs),
                  Text(
                    details,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            // Only an authorized device has anything to sign out of.
            if (device.authorized) ...[
              const SizedBox(width: Space.sm),
              ConstrainedBox(
                // The name and details always keep most of the row.
                constraints: BoxConstraints(maxWidth: box.maxWidth * 0.45),
                child: Tooltip(
                  message: l10n.mobileDeviceRevokeTooltip(name),
                  child: TextButton.icon(
                    key: ValueKey('mobileDeviceRevoke-${device.id}'),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.onSurface,
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: busy ? null : onRevoke,
                    icon: busy
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.logout_rounded, size: 18),
                    label: Text(
                      l10n.mobileDeviceRevokeAction,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OutcomeBanner extends StatelessWidget {
  const _OutcomeBanner({required this.outcome, this.onRetry});

  final _Outcome outcome;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Semantics(
      liveRegion: true,
      child: switch (outcome) {
        _Revoked(:final sessionsEnded) => Container(
          key: const ValueKey('mobileDeviceRevokedBanner'),
          padding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.sm,
          ),
          decoration: BoxDecoration(
            color: colors.successSurface,
            borderRadius: BorderRadius.circular(Radii.md),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check_circle_outline, size: 16, color: colors.success),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(
                  '${l10n.mobileDeviceRevoked}. '
                  '${l10n.mobileDeviceSessionsEnded(sessionsEnded)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.success,
                  ),
                ),
              ),
            ],
          ),
        ),
        _Failed(:final detail) => Column(
          key: const ValueKey('mobileDeviceRevokeFailedBanner'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InlineError(
              message: [l10n.mobileDeviceRevokeFailed, ?detail].join('\n'),
            ),
            if (onRetry != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: onRetry,
                  child: Text(l10n.retryButton),
                ),
              ),
          ],
        ),
      },
    );
  }
}

class _EmptyDevices extends StatelessWidget {
  const _EmptyDevices();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Container(
      key: const ValueKey('mobileDevicesEmpty'),
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      child: Column(
        children: [
          Icon(
            Icons.smartphone_outlined,
            size: 28,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: Space.sm),
          Text(
            l10n.mobileDevicesEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: Space.xs),
          Text(
            l10n.mobileDevicesEmptyBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final api = error is ApiException ? error as ApiException : null;
    // A refusal will be refused again; anything else may pass next time.
    final canRetry =
        api == null || api.statusCode == 0 || api.statusCode >= 500;
    final detail = api?.message.trim() ?? '';
    return Column(
      key: const ValueKey('mobileDevicesError'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InlineError(
          message: [
            l10n.mobileDevicesLoadFailed,
            if (detail.isNotEmpty) detail,
          ].join('\n'),
        ),
        if (canRetry)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l10n.retryButton),
            ),
          ),
      ],
    );
  }
}
