import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/notifications/notification_preferences.dart';
import '../../../../core/notifications/notification_service.dart';

/// Notification settings screen
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
      ),
      body: ListView(
        children: [
          // System notification status
          _SystemNotificationStatus(),
          const Divider(),

          // General settings
          _SectionHeader(title: 'General'),
          _PushNotificationsToggle(),
          _SoundToggle(),
          _VibrationToggle(),

          const Divider(),

          // Notification types
          _SectionHeader(title: 'Notification Types'),
          _PromotionalToggle(),
          _TransactionalInfo(),

          const Divider(),

          // Quiet hours
          _SectionHeader(title: 'Quiet Hours'),
          _QuietHoursToggle(),
          _QuietHoursTimeSelector(),

          const SizedBox(height: 24),

          // Test notification button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: () => _sendTestNotification(context, ref),
              icon: const Icon(Icons.send),
              label: const Text('Send Test Notification'),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _sendTestNotification(BuildContext context, WidgetRef ref) async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Test notification sent!'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}

class _SystemNotificationStatus extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final notificationsEnabled = ref.watch(notificationsEnabledProvider);

    return notificationsEnabled.when(
      data: (enabled) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: enabled
                ? theme.colorScheme.primaryContainer.withValues(alpha: 0.3)
                : theme.colorScheme.errorContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(
                enabled ? Icons.notifications_active : Icons.notifications_off,
                color: enabled
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      enabled
                          ? 'Notifications are enabled'
                          : 'Notifications are disabled',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (!enabled) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Enable notifications in system settings',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!enabled)
                TextButton(
                  onPressed: () {
                    // Open app settings
                  },
                  child: const Text('Settings'),
                ),
            ],
          ),
        );
      },
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _PushNotificationsToggle extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pushEnabled = ref.watch(pushNotificationsEnabledProvider);

    return pushEnabled.when(
      data: (enabled) => SwitchListTile(
        secondary: const Icon(Icons.notifications_outlined),
        title: const Text('Push Notifications'),
        subtitle: const Text('Receive push notifications'),
        value: enabled,
        onChanged: (value) {
          ref.read(pushNotificationsEnabledProvider.notifier).setEnabled(value);
        },
      ),
      loading: () => const ListTile(
        leading: Icon(Icons.notifications_outlined),
        title: Text('Push Notifications'),
        trailing: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _SoundToggle extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final soundEnabled = ref.watch(notificationSoundEnabledProvider);

    return soundEnabled.when(
      data: (enabled) => SwitchListTile(
        secondary: const Icon(Icons.volume_up_outlined),
        title: const Text('Sound'),
        subtitle: const Text('Play sound for notifications'),
        value: enabled,
        onChanged: (value) {
          ref.read(notificationSoundEnabledProvider.notifier).toggle();
        },
      ),
      loading: () => const ListTile(
        leading: Icon(Icons.volume_up_outlined),
        title: Text('Sound'),
        trailing: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _VibrationToggle extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Using a simple state for now since we don't have the provider
    return SwitchListTile(
      secondary: const Icon(Icons.vibration),
      title: const Text('Vibration'),
      subtitle: const Text('Vibrate for notifications'),
      value: true,
      onChanged: (value) {
        // Toggle vibration
      },
    );
  }
}

class _PromotionalToggle extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promotionalEnabled = ref.watch(promotionalNotificationsEnabledProvider);

    return promotionalEnabled.when(
      data: (enabled) => SwitchListTile(
        secondary: const Icon(Icons.local_offer_outlined),
        title: const Text('Promotional'),
        subtitle: const Text('Offers, deals, and recommendations'),
        value: enabled,
        onChanged: (value) {
          ref.read(promotionalNotificationsEnabledProvider.notifier).toggle();
        },
      ),
      loading: () => const ListTile(
        leading: Icon(Icons.local_offer_outlined),
        title: Text('Promotional'),
        trailing: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _TransactionalInfo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: const Icon(Icons.receipt_long_outlined),
      title: const Text('Transactional'),
      subtitle: const Text('Order updates, account alerts'),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'Always On',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSecondaryContainer,
          ),
        ),
      ),
    );
  }
}

class _QuietHoursToggle extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Using a simple state for now
    return SwitchListTile(
      secondary: const Icon(Icons.do_not_disturb_on_outlined),
      title: const Text('Quiet Hours'),
      subtitle: const Text('Mute notifications during set times'),
      value: false,
      onChanged: (value) {
        // Toggle quiet hours
      },
    );
  }
}

class _QuietHoursTimeSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _TimeCard(
              label: 'Start',
              time: '10:00 PM',
              onTap: () {
                // Show time picker
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Icon(
              Icons.arrow_forward,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Expanded(
            child: _TimeCard(
              label: 'End',
              time: '7:00 AM',
              onTap: () {
                // Show time picker
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeCard extends StatelessWidget {
  final String label;
  final String time;
  final VoidCallback onTap;

  const _TimeCard({
    required this.label,
    required this.time,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outline),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
