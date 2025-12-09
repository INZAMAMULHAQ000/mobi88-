import 'package:flutter/material.dart';
import 'controllers/document_controller.dart';
import 'widgets/document_list_widget.dart';
import 'widgets/document_upload_widget.dart';
import 'widgets/tree_navigation_widget.dart';

/// Document Manager main screen with tree navigation and content area
/// 
/// This screen provides a standalone file-manager interface accessible from the home screen.
/// It displays a two-column layout with tree navigation on the left and document content on the right.
/// 
/// **Requirements: 10.1, 10.2, 10.3, 10.4, 10.5**
class DocumentManagerScreen extends StatefulWidget {
  const DocumentManagerScreen({super.key});

  @override
  State<DocumentManagerScreen> createState() => _DocumentManagerScreenState();
}

class _DocumentManagerScreenState extends State<DocumentManagerScreen> {
  late final DocumentController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DocumentController();
    // Load entity folders for tree navigation
    // Catch errors gracefully in case database is not available (e.g., in tests)
    _controller.loadEntityFolders().catchError((error) {
      // Silently handle errors during initialization
      // The UI will show empty state if no data is available
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final isWideScreen = size.width >= 800;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Document Manager'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back to home',
        ),
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          // Check if there are any documents in the system
          final hasDocuments = _controller.documents.isNotEmpty ||
              _controller.apartmentFolders.isNotEmpty ||
              _controller.roomFolders.isNotEmpty ||
              _controller.guestFolders.isNotEmpty;

          if (!hasDocuments && !_controller.isLoading) {
            return _EmptyStateView(theme: theme);
          }

          if (isWideScreen) {
            // Two-column layout for wide screens
            return Row(
              children: [
                // Tree navigation (left column)
                SizedBox(
                  width: 300,
                  child: TreeNavigationWidget(controller: _controller),
                ),
                // Vertical divider
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: Colors.grey.shade200,
                ),
                // Content area (right column)
                Expanded(
                  child: _ContentArea(controller: _controller),
                ),
              ],
            );
          } else {
            // Single column layout for narrow screens
            // For now, just show the content area
            // Tree navigation will be added in a future task
            return _ContentArea(controller: _controller);
          }
        },
      ),
    );
  }
}

/// Empty state view when no documents exist
/// **Requirements: 10.4**
class _EmptyStateView extends StatelessWidget {
  const _EmptyStateView({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.folder_open,
                size: 64,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No documents yet',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Upload your first document to get started.\nDocuments can be associated with apartments, rooms, or guests.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                // For now, show a message that upload will be available after selecting an entity
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Please navigate to an apartment, room, or guest detail screen to upload documents.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload Document'),
            ),
          ],
        ),
      ),
    );
  }
}



/// Content area showing documents
class _ContentArea extends StatelessWidget {
  const _ContentArea({required this.controller});

  final DocumentController controller;

  void _showUploadDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: DocumentUploadWidget(
              controller: controller,
              apartmentId: controller.selectedEntityType == 'apartment'
                  ? controller.selectedEntityId
                  : null,
              roomId: controller.selectedEntityType == 'room'
                  ? controller.selectedEntityId
                  : null,
              guestId: controller.selectedEntityType == 'guest'
                  ? controller.selectedEntityId
                  : null,
              onUploadComplete: () {
                // Reload entity folders to update document counts
                controller.loadEntityFolders().catchError((error) {
                  // Silently handle errors
                });
                // Close dialog after a short delay to show success message
                Future.delayed(const Duration(seconds: 2), () {
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                });
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasSelectedFolder = controller.selectedEntityId != null;
    final hasDocuments = controller.documents.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade200),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasSelectedFolder
                          ? 'Documents'
                          : 'All Documents',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (hasSelectedFolder)
                      Text(
                        'Showing documents for selected ${controller.selectedEntityType}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.black54,
                        ),
                      ),
                  ],
                ),
              ),
              // Upload button - enabled when entity folder is selected
              // **Requirements: 15.1, 15.2**
              if (hasSelectedFolder)
                FilledButton.icon(
                  onPressed: () => _showUploadDialog(context),
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Upload'),
                ),
            ],
          ),
        ),
        // Document list or empty state
        Expanded(
          child: hasSelectedFolder && !hasDocuments && !controller.isLoading
              ? _EntityFolderEmptyState(
                  entityType: controller.selectedEntityType ?? '',
                  onUpload: () => _showUploadDialog(context),
                )
              : DocumentListWidget(
                  controller: controller,
                  emptyMessage: hasSelectedFolder
                      ? 'No documents for this ${controller.selectedEntityType}'
                      : 'No documents available',
                ),
        ),
      ],
    );
  }
}

/// Empty state for entity folders with no documents
/// **Requirements: 12.3**
class _EntityFolderEmptyState extends StatelessWidget {
  const _EntityFolderEmptyState({
    required this.entityType,
    required this.onUpload,
  });

  final String entityType;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.folder_open,
                size: 72,
                color: theme.colorScheme.primary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),

            // Title
            Text(
              'No documents yet',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),

            // Description
            Text(
              'This $entityType doesn\'t have any documents.\nUpload your first document to get started.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: Colors.black54,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            // Upload button
            FilledButton.icon(
              onPressed: onUpload,
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload Document'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
