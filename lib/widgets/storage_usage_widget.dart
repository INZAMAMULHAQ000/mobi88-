import 'package:flutter/material.dart';
import '../controllers/document_controller.dart';
import '../supabase_config.dart';

/// Widget to display storage usage information
/// Shows current storage usage and warns when approaching limits
class StorageUsageWidget extends StatelessWidget {
  const StorageUsageWidget({
    super.key,
    required this.controller,
    this.limitBytes = 100 * 1024 * 1024, // Default 100MB limit
    this.showWarningThreshold = 0.8, // Show warning at 80%
  });

  final DocumentController controller;
  final int limitBytes;
  final double showWarningThreshold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userId = SupabaseConfig.client?.auth.currentUser?.id;

    if (userId == null) {
      return const SizedBox.shrink();
    }

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final formattedStorage = controller.getFormattedStorageForUser(userId);
        final percentage = controller.getStorageUsagePercentage(userId, limitBytes: limitBytes);
        final isApproachingLimit = percentage >= showWarningThreshold;

        // Format limit
        final limitMB = (limitBytes / (1024 * 1024)).toStringAsFixed(0);

        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Icon(
                      Icons.storage_outlined,
                      color: isApproachingLimit
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Storage Usage',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Storage amount
                Text(
                  '$formattedStorage of $limitMB MB used',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),

                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percentage,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isApproachingLimit
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                    ),
                  ),
                ),

                // Warning message
                if (isApproachingLimit) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: theme.colorScheme.error,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'You are approaching your storage limit. Consider deleting unused documents.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
