import 'package:flutter/material.dart';
import '../controllers/document_controller.dart';
import '../models/document.dart';
import 'document_upload_widget.dart';
import 'document_list_widget.dart';
import 'document_actions_widget.dart';
import 'storage_usage_widget.dart';

/// Reusable document section widget for entity detail screens
/// Displays documents associated with an apartment, room, or guest
class EntityDocumentSection extends StatefulWidget {
  const EntityDocumentSection({
    super.key,
    required this.controller,
    this.apartmentId,
    this.roomId,
    this.guestId,
    this.entityName,
  });

  final DocumentController controller;
  final String? apartmentId;
  final String? roomId;
  final String? guestId;
  final String? entityName;

  @override
  State<EntityDocumentSection> createState() => _EntityDocumentSectionState();
}

class _EntityDocumentSectionState extends State<EntityDocumentSection> {
  bool _showUploadWidget = false;

  @override
  void initState() {
    super.initState();
    // Filter documents for this entity
    widget.controller.filterByEntity(
      apartmentId: widget.apartmentId,
      roomId: widget.roomId,
      guestId: widget.guestId,
    );
  }

  void _toggleUploadWidget() {
    setState(() {
      _showUploadWidget = !_showUploadWidget;
    });
  }

  void _handleDocumentTap(Document document) {
    // Show document actions dialog
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DocumentActionsWidget(
        controller: widget.controller,
        document: document,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Icon(
                Icons.folder_outlined,
                color: theme.colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Documents',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              // Add document button
              FilledButton.icon(
                onPressed: _toggleUploadWidget,
                icon: Icon(_showUploadWidget ? Icons.close : Icons.add),
                label: Text(_showUploadWidget ? 'Cancel' : 'Add'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
            ],
          ),
        ),

        // Storage usage widget
        StorageUsageWidget(
          controller: widget.controller,
        ),

        // Upload widget (collapsible)
        if (_showUploadWidget) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: DocumentUploadWidget(
              controller: widget.controller,
              apartmentId: widget.apartmentId,
              roomId: widget.roomId,
              guestId: widget.guestId,
              onUploadComplete: () {
                // Hide upload widget after successful upload
                setState(() {
                  _showUploadWidget = false;
                });
              },
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Document list
        Expanded(
          child: DocumentListWidget(
            controller: widget.controller,
            onDocumentTap: _handleDocumentTap,
            emptyMessage: widget.entityName != null
                ? 'No documents for ${widget.entityName} yet'
                : 'No documents available',
          ),
        ),
      ],
    );
  }
}

