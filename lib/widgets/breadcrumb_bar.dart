import 'package:flutter/material.dart';
import '../controllers/document_controller.dart';
import '../repositories/data_repository.dart';

/// Breadcrumb bar widget that displays the current navigation context
/// 
/// Shows "All Documents" when no entity is selected, or displays the entity
/// type and name when an entity is selected. Tappable to open navigation drawer.
/// 
/// **Requirements: 2.1, 2.2, 2.3, 2.4, 2.5**
class BreadcrumbBar extends StatelessWidget {
  const BreadcrumbBar({
    required this.controller,
    required this.onTap,
    super.key,
  });

  final DocumentController controller;
  final VoidCallback onTap;

  /// Get the appropriate icon for the entity type
  IconData _getEntityIcon(String? entityType) {
    switch (entityType) {
      case 'apartment':
        return Icons.apartment; // Building icon
      case 'room':
        return Icons.meeting_room; // Door icon
      case 'guest':
        return Icons.person; // Person icon
      default:
        return Icons.folder; // Default folder icon
    }
  }

  /// Get the display text for the breadcrumb
  String _getBreadcrumbText() {
    final entityType = controller.selectedEntityType;
    final entityId = controller.selectedEntityId;

    // If no entity is selected, show "All Documents"
    if (entityType == null || entityId == null) {
      return 'All Documents';
    }

    // Get the entity name from the data repository
    final dataRepository = DataRepository();
    String entityName = 'Unknown';

    switch (entityType) {
      case 'apartment':
        final apartment = dataRepository.getApartmentById(entityId);
        entityName = apartment?.name ?? 'Unknown Apartment';
        break;
      case 'room':
        final room = dataRepository.getRoomById(entityId);
        entityName = room?.name ?? 'Unknown Room';
        break;
      case 'guest':
        // Get guest by ID from the data repository
        // Since there's no getGuestById method, we'll search through the guests list
        final guests = dataRepository.guests;
        final guest = guests.cast<dynamic>().firstWhere(
          (g) => g.id == entityId,
          orElse: () => null,
        );
        entityName = guest?.fullName ?? 'Unknown Guest';
        break;
    }

    // Format as "Type: Name"
    final typeLabel = entityType[0].toUpperCase() + entityType.substring(1);
    return '$typeLabel: $entityName';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entityType = controller.selectedEntityType;
    final breadcrumbText = _getBreadcrumbText();

    return Material(
      color: Colors.grey.shade50,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: 48, // Minimum 48x48 touch target for accessibility
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.grey.shade200,
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              // Entity icon
              Icon(
                _getEntityIcon(entityType),
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 12),
              // Breadcrumb text
              Expanded(
                child: Text(
                  breadcrumbText,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              const SizedBox(width: 8),
              // Dropdown icon to indicate interactivity
              Icon(
                Icons.arrow_drop_down,
                size: 24,
                color: Colors.black54,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
