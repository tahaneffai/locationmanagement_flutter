import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/providers/auth_providers.dart';
import '../../../core/providers/app_providers.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final userAsync = ref.watch(currentUserProvider);
    final userId = ref.watch(currentUserIdProvider);

    final displayId = userAsync.valueOrNull?['id'] as String? ?? userId ?? '';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Account',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                userAsync.when(
                  data: (user) {
                    final email = user['email'] as String?;
                    final id = user['id'] as String?;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (email != null && email.isNotEmpty)
                          _InfoRow(label: 'Email', value: email),
                        if (id != null && id.isNotEmpty) ...[
                          if (email != null && email.isNotEmpty)
                            const SizedBox(height: 12),
                          _InfoRow(label: 'User ID', value: id),
                        ],
                        if ((email == null || email.isEmpty) &&
                            (id == null || id.isEmpty))
                          Text(
                            'Signed in',
                            style: theme.textTheme.bodyLarge,
                          ),
                      ],
                    );
                  },
                  loading: () => Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Loading...',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  error: (_, __) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (userId != null && userId.isNotEmpty) ...[
                        Text(
                          'Signed in',
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 8),
                        _InfoRow(label: 'User ID', value: userId),
                      ] else
                        Text(
                          'Could not load account info.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Card(
          child: Column(
            children: [
              if (displayId.isNotEmpty)
                ListTile(
                  leading: Icon(Icons.copy_rounded, size: 22, color: colorScheme.primary),
                  title: const Text('Copy user id'),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: displayId));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('User ID copied')),
                    );
                  },
                ),
              ListTile(
                leading: Icon(Icons.logout_rounded, size: 22, color: colorScheme.error),
                title: const Text('Logout'),
                onTap: () async {
                  await ref.read(tokenStorageProvider).clear();
                  ref.read(refreshNotifierProvider).value++;
                  if (context.mounted) context.go('/login?from=logout');
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}
