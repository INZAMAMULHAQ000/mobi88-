import 'package:flutter/material.dart';
import '../controllers/document_controller.dart';
import '../repositories/data_repository.dart';
import '../models/apartment.dart';
import '../models/room.dart';
import '../models/guest.dart';

/// Tree navigation widget for the Document Manager screen
/// 
/// Displays expandable branches for Apartments, Rooms, and Guests with entity folders
/// showing entity names and document counts.
/// 
/// **Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 12.4**
class TreeNavigationWidget extends StatefulWidget {
  const TreeNavigationWidget({
    super.key,
    required this.controller,
    this.onEntitySelected,
  });

  final DocumentController controller;
  final VoidCallback? onEntitySelected;

  @override
  State<TreeNavigationWidget> createState() => _TreeNavigationWidgetState();
}

class _TreeNavigationWidgetState extends State<TreeNavigationWidget> {
  final DataRepository _dataRepository = DataRepository();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: Colors.grey.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Navigation',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // Tree branches
          Expanded(
            child: AnimatedBuilder(
              animation: widget.controller,
              builder: (context, _) {
                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  children: [
                    // Apartments branch
                    _BranchTile(
                      title: 'Apartments',
                      icon: Icons.apartment,
                      count: widget.controller.apartmentFolders.length,
                      isExpanded: widget.controller.expandedBranches['apartments'] ?? false,
                      onTap: () => widget.controller.toggleBranch('apartments'),
                    ),
                    if (widget.controller.expandedBranches['apartments'] ?? false)
                      _buildApartmentFolders(),
                    
                    // Rooms branch
                    _BranchTile(
                      title: 'Rooms',
                      icon: Icons.meeting_room,
                      count: widget.controller.roomFolders.length,
                      isExpanded: widget.controller.expandedBranches['rooms'] ?? false,
                      onTap: () => widget.controller.toggleBranch('rooms'),
                    ),
                    if (widget.controller.expandedBranches['rooms'] ?? false)
                      _buildRoomFolders(),
                    
                    // Guests branch
                    _BranchTile(
                      title: 'Guests',
                      icon: Icons.people,
                      count: widget.controller.guestFolders.length,
                      isExpanded: widget.controller.expandedBranches['guests'] ?? false,
                      onTap: () => widget.controller.toggleBranch('guests'),
                    ),
                    if (widget.controller.expandedBranches['guests'] ?? false)
                      _buildGuestFolders(),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build apartment folders within the expanded Apartments branch
  Widget _buildApartmentFolders() {
    return StreamBuilder<List<Apartment>>(
      stream: _dataRepository.apartmentsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final apartments = snapshot.data!;
        final apartmentFolders = widget.controller.apartmentFolders;

        if (apartments.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'No apartments',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          );
        }

        return Column(
          children: apartments.map((apartment) {
            final documentCount = apartmentFolders[apartment.id] ?? 0;
            final isSelected = widget.controller.selectedEntityType == 'apartment' &&
                widget.controller.selectedEntityId == apartment.id;

            return _EntityFolderTile(
              name: apartment.name,
              documentCount: documentCount,
              isSelected: isSelected,
              onTap: () {
                widget.controller.selectEntityFolder('apartment', apartment.id);
                widget.onEntitySelected?.call();
              },
            );
          }).toList(),
        );
      },
    );
  }

  /// Build room folders within the expanded Rooms branch
  Widget _buildRoomFolders() {
    return StreamBuilder<List<Room>>(
      stream: _dataRepository.roomsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final rooms = snapshot.data!;
        final roomFolders = widget.controller.roomFolders;

        if (rooms.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'No rooms',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          );
        }

        return Column(
          children: rooms.map((room) {
            final documentCount = roomFolders[room.id] ?? 0;
            final isSelected = widget.controller.selectedEntityType == 'room' &&
                widget.controller.selectedEntityId == room.id;

            return _EntityFolderTile(
              name: room.name,
              documentCount: documentCount,
              isSelected: isSelected,
              onTap: () {
                widget.controller.selectEntityFolder('room', room.id);
                widget.onEntitySelected?.call();
              },
            );
          }).toList(),
        );
      },
    );
  }

  /// Build guest folders within the expanded Guests branch
  Widget _buildGuestFolders() {
    return StreamBuilder<List<Guest>>(
      stream: _dataRepository.guestsStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final guests = snapshot.data!;
        final guestFolders = widget.controller.guestFolders;

        if (guests.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'No guests',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          );
        }

        return Column(
          children: guests.map((guest) {
            final documentCount = guestFolders[guest.id] ?? 0;
            final isSelected = widget.controller.selectedEntityType == 'guest' &&
                widget.controller.selectedEntityId == guest.id;

            return _EntityFolderTile(
              name: guest.fullName,
              documentCount: documentCount,
              isSelected: isSelected,
              onTap: () {
                widget.controller.selectEntityFolder('guest', guest.id);
                widget.onEntitySelected?.call();
              },
            );
          }).toList(),
        );
      },
    );
  }
}

/// Branch tile for top-level entity types (Apartments, Rooms, Guests)
/// **Requirements: 11.1, 11.2, 11.3**
class _BranchTile extends StatelessWidget {
  const _BranchTile({
    required this.title,
    required this.icon,
    required this.count,
    required this.isExpanded,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final int count;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(title),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              isExpanded ? Icons.expand_less : Icons.expand_more,
              color: Colors.grey.shade600,
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

/// Entity folder tile showing entity name and document count
/// **Requirements: 11.4, 11.5, 12.4**
class _EntityFolderTile extends StatelessWidget {
  const _EntityFolderTile({
    required this.name,
    required this.documentCount,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final int documentCount;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(left: 16, right: 8, bottom: 4),
      decoration: BoxDecoration(
        color: isSelected
            ? theme.colorScheme.primary.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: isSelected
            ? Border.all(
                color: theme.colorScheme.primary,
                width: 2,
              )
            : null,
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          Icons.folder,
          size: 20,
          color: isSelected
              ? theme.colorScheme.primary
              : Colors.grey.shade600,
        ),
        title: Text(
          name,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? theme.colorScheme.primary : null,
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primary.withValues(alpha: 0.2)
                : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$documentCount',
            style: theme.textTheme.labelSmall?.copyWith(
              color: isSelected
                  ? theme.colorScheme.primary
                  : Colors.grey.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
