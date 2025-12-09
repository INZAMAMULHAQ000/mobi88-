import 'package:flutter/material.dart';
import '../controllers/document_controller.dart';
import '../models/document.dart';

/// Widget to display a list of documents with sorting, filtering, and pull-to-refresh
class DocumentListWidget extends StatelessWidget {
  const DocumentListWidget({
    super.key,
    required this.controller,
    this.onDocumentTap,
    this.emptyMessage = 'No documents available',
  });

  final DocumentController controller;
  final void Function(Document)? onDocumentTap;
  final String emptyMessage;

  /// Get icon for file type
  /// Returns appropriate icon for each supported file type
  IconData _getFileTypeIcon(DocumentFileType fileType) {
    switch (fileType) {
      case DocumentFileType.pdf:
        return Icons.picture_as_pdf;
      case DocumentFileType.jpg:
      case DocumentFileType.png:
        return Icons.image;
      case DocumentFileType.excel:
        return Icons.table_chart;
      case DocumentFileType.word:
        return Icons.description;
    }
  }

  /// Get color for file type icon
  Color _getFileTypeColor(DocumentFileType fileType) {
    switch (fileType) {
      case DocumentFileType.pdf:
        return Colors.red;
      case DocumentFileType.jpg:
      case DocumentFileType.png:
        return Colors.blue;
      case DocumentFileType.excel:
        return Colors.green;
      case DocumentFileType.word:
        return Colors.indigo;
    }
  }

  /// Format timestamp for display
  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        // Sort documents by upload timestamp (newest first)
        final sortedDocuments = List<Document>.from(controller.documents)
          ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));

        // Show loading indicator
        if (controller.isLoading && sortedDocuments.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // Show empty state
        if (sortedDocuments.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.folder_open,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    emptyMessage,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        // Show document list with pull-to-refresh
        return RefreshIndicator(
          onRefresh: () async {
            // Trigger a refresh by clearing and re-applying the filter
            final currentFilter = controller.currentFilter;
            controller.filterByEntity(
              apartmentId: currentFilter['apartmentId'],
              roomId: currentFilter['roomId'],
              guestId: currentFilter['guestId'],
            );
            // Wait a bit for the refresh to complete
            await Future.delayed(const Duration(milliseconds: 500));
          },
          child: ListView.builder(
            itemCount: sortedDocuments.length,
            itemBuilder: (context, index) {
              final document = sortedDocuments[index];
              return _DocumentListItem(
                document: document,
                icon: _getFileTypeIcon(document.fileType),
                iconColor: _getFileTypeColor(document.fileType),
                timestamp: _formatTimestamp(document.uploadedAt),
                onTap: onDocumentTap != null
                    ? () => onDocumentTap!(document)
                    : null,
              );
            },
          ),
        );
      },
    );
  }
}

/// Individual document list item
class _DocumentListItem extends StatelessWidget {
  const _DocumentListItem({
    required this.document,
    required this.icon,
    required this.iconColor,
    required this.timestamp,
    this.onTap,
  });

  final Document document;
  final IconData icon;
  final Color iconColor;
  final String timestamp;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // File type icon with tooltip
              Tooltip(
                message: document.fileType.label,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Document info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // File name
                    Text(
                      document.fileName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Owner and file type
                    Text(
                      'Owner: ${document.uploadedBy} • ${document.fileType.label}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),

                    // Timestamp and file size
                    Text(
                      '$timestamp • ${document.fileSizeFormatted}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),

              // Chevron icon
              if (onTap != null)
                Icon(
                  Icons.chevron_right,
                  color: Colors.grey.shade400,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
