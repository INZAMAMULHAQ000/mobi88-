import 'package:flutter/material.dart';
import 'models/room.dart';
import 'models/apartment.dart';
import 'controllers/room_controller.dart';
import 'controllers/guest_controller.dart';
import 'controllers/document_controller.dart';
import 'widgets/entity_document_section.dart';
import 'room_guests_screen.dart';

class MyRoomsScreen extends StatefulWidget {
  const MyRoomsScreen({
    super.key,
    required this.controller,
    this.apartmentId,
    this.apartment,
    this.guestController,
  });

  final RoomController controller;
  final String? apartmentId;
  final Apartment? apartment;
  final GuestController? guestController;

  @override
  State<MyRoomsScreen> createState() => _MyRoomsScreenState();
}

class _MyRoomsScreenState extends State<MyRoomsScreen> {
  Future<void> _openCreateRoomSheet() async {
    // Require apartment context for room creation
    final apartmentId = widget.apartmentId;
    if (apartmentId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select an apartment first to create a room'),
          ),
        );
      }
      return;
    }

    final draft = await showModalBottomSheet<_RoomDraft>(
      context: context,
      isScrollControlled: true,
      builder: (context) => RoomFormSheet(
        statusOptions: RoomStatus.values,
        initialDraft: const _RoomDraft(
          name: '',
          floor: '',
          capacity: 1,
          nightlyRate: 0,
          status: RoomStatus.ready,
          notes: '',
        ),
        apartmentId: apartmentId,
      ),
    );

    if (draft == null) {
      return;
    }

    final trimmedNotes = draft.notes.trim();
    final room = Room(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: draft.name.trim(),
      apartmentId: apartmentId, // Use provided apartment context
      floor: draft.floor.trim(),
      capacity: draft.capacity,
      nightlyRate: draft.nightlyRate,
      status: draft.status,
      notes: trimmedNotes.isEmpty ? null : trimmedNotes,
    );

    await widget.controller.createRoom(room);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room created')),
      );
    }
  }

  Future<void> _openEditRoomSheet(Room room) async {
    final draft = await showModalBottomSheet<_RoomDraft>(
      context: context,
      isScrollControlled: true,
      builder: (context) => RoomFormSheet(
        statusOptions: RoomStatus.values,
        initialDraft: _RoomDraft.fromRoom(room),
      ),
    );

    if (draft == null || !mounted) {
      return;
    }

    final trimmedNotes = draft.notes.trim();
    final updated = room.copyWith(
      name: draft.name.trim(),
      floor: draft.floor.trim(),
      capacity: draft.capacity,
      nightlyRate: draft.nightlyRate,
      status: draft.status,
      notes: trimmedNotes.isEmpty ? null : trimmedNotes,
    );

    await widget.controller.updateRoom(updated);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room updated')),
      );
    }
  }

  Future<void> _confirmDeleteRoom(Room room) async {
    // Check for dependent guests
    final dependentGuests = widget.controller.getGuestsForRoom(room.id);
    
    if (dependentGuests.isNotEmpty) {
      // Show warning dialog about dependent guests
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Cannot Delete Room'),
          content: Text(
            'This room has ${dependentGuests.length} guest(s) assigned to it. '
            'Please delete or reassign the guests before deleting this room.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }
    
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete room'),
        content: Text('Are you sure you want to delete "${room.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );

    if (shouldDelete == true && mounted) {
      try {
        await widget.controller.deleteRoom(room.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Room deleted')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting room: ${e.toString()}'),
              backgroundColor: Colors.red.shade600,
            ),
          );
        }
      }
    }
  }

  void _navigateToRoomGuests(Room room) {
    // Require guest controller and apartment context
    if (widget.guestController == null || widget.apartment == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Guest controller not available'),
          ),
        );
      }
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RoomGuestsScreen(
          controller: widget.guestController!,
          roomId: room.id,
          room: room,
          apartment: widget.apartment!,
        ),
      ),
    );
  }

  void _openRoomDetails(Room room) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => RoomDetailsSheet(
        room: room,
        apartment: widget.apartment,
        onEdit: () {
          Navigator.of(context).pop();
          _openEditRoomSheet(room);
        },
        onDelete: () {
          Navigator.of(context).pop();
          _confirmDeleteRoom(room);
        },
        onViewGuests: widget.guestController != null && widget.apartment != null
            ? () {
                Navigator.of(context).pop();
                _navigateToRoomGuests(room);
              }
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Determine if we're in filtered mode
    final isFiltered = widget.apartmentId != null;
    final apartmentName = widget.apartment?.name ?? 'Apartment';

    return Scaffold(
      appBar: AppBar(
        title: Text(isFiltered ? '$apartmentName - Rooms' : 'My Rooms'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: isFiltered
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
      ),
      floatingActionButton: isFiltered
          ? FloatingActionButton.extended(
              onPressed: _openCreateRoomSheet,
              icon: const Icon(Icons.meeting_room_outlined),
              label: const Text('Add room'),
            )
          : null,
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          // Filter rooms by apartment if apartmentId is provided
          final rooms = isFiltered
              ? widget.controller.getRoomsForApartment(widget.apartmentId!)
              : widget.controller.rooms;

          if (rooms.isEmpty) {
            return _EmptyRoomsPlaceholder(
              message: isFiltered
                  ? 'No rooms in this apartment yet.\nTap "Add room" to create the first room.'
                  : null,
            );
          }

          return RefreshIndicator(
            onRefresh: () => widget.controller.refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              itemBuilder: (context, index) {
                final room = rooms[index];
                return _RoomCard(
                  room: room,
                  onEdit: () => _openEditRoomSheet(room),
                  onDelete: () => _confirmDeleteRoom(room),
                  onTap: () => _openRoomDetails(room),
                  onViewGuests: isFiltered ? () => _navigateToRoomGuests(room) : null,
                );
              },
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemCount: rooms.length,
            ),
          );
        },
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({
    required this.room,
    required this.onEdit,
    required this.onDelete,
    required this.onTap,
    this.onViewGuests,
  });

  final Room room;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTap;
  final VoidCallback? onViewGuests;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    room.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: room.status.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    room.status.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: room.status.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.layers_outlined,
                    size: 18, color: Colors.black54),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Floor ${room.floor}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.people_outline,
                    size: 18, color: Colors.grey.shade700),
                const SizedBox(width: 6),
                Text('${room.capacity} guest${room.capacity > 1 ? 's' : ''}'),
                const SizedBox(width: 16),
                Icon(Icons.payments_outlined,
                    size: 18, color: Colors.grey.shade700),
                const SizedBox(width: 6),
                Text('₦${room.nightlyRate.toStringAsFixed(0)}/night'),
              ],
            ),
            if (room.notes?.isNotEmpty ?? false) ...[
              const SizedBox(height: 12),
              Text(
                room.notes!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.black87,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (onViewGuests != null)
                  TextButton.icon(
                    onPressed: onViewGuests,
                    icon: const Icon(Icons.people_outline),
                    label: const Text('View Guests'),
                  )
                else
                  const SizedBox.shrink(),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Edit room',
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Delete room',
                      onPressed: onDelete,
                      color: Colors.red.shade600,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _EmptyRoomsPlaceholder extends StatelessWidget {
  const _EmptyRoomsPlaceholder({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultMessage = 'Tap the "Add room" button to register your first room.';
    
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
                Icons.meeting_room_outlined,
                size: 48,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No rooms yet',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message ?? defaultMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RoomFormSheet extends StatefulWidget {
  const RoomFormSheet({
    super.key,
    required this.statusOptions,
    required this.initialDraft,
    this.apartmentId,
  });

  final List<RoomStatus> statusOptions;
  final _RoomDraft initialDraft;
  final String? apartmentId;

  @override
  State<RoomFormSheet> createState() => _RoomFormSheetState();
}

class _RoomFormSheetState extends State<RoomFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _floorController;
  late final TextEditingController _capacityController;
  late final TextEditingController _rateController;
  late final TextEditingController _notesController;
  late RoomStatus _status;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialDraft.name);
    _floorController = TextEditingController(text: widget.initialDraft.floor);
    _capacityController =
        TextEditingController(text: widget.initialDraft.capacity.toString());
    _rateController = TextEditingController(
      text: widget.initialDraft.nightlyRate == 0
          ? ''
          : widget.initialDraft.nightlyRate.toStringAsFixed(0),
    );
    _notesController = TextEditingController(text: widget.initialDraft.notes);
    _status = widget.initialDraft.status;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _floorController.dispose();
    _capacityController.dispose();
    _rateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final capacity = int.tryParse(_capacityController.text.trim());
    final rate = double.tryParse(_rateController.text.trim());

    if (capacity == null || rate == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter valid capacity and rate.')),
        );
      }
      return;
    }

    Navigator.of(context).pop(
      _RoomDraft(
        name: _nameController.text,
        floor: _floorController.text,
        capacity: capacity,
        nightlyRate: rate,
        status: _status,
        notes: _notesController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.initialDraft.name.isEmpty ? 'Add room' : 'Edit room',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (widget.apartmentId != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.apartment,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Creating room in apartment context',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Room name or number',
                  prefixIcon: Icon(Icons.meeting_room_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a room name or number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _floorController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Floor or wing',
                  prefixIcon: Icon(Icons.layers_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the floor or wing';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _capacityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Capacity',
                        prefixIcon: Icon(Icons.people_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter capacity';
                        }
                        final parsed = int.tryParse(value.trim());
                        if (parsed == null || parsed <= 0) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _rateController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Nightly rate (₦)',
                        prefixIcon: Icon(Icons.payments_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter rate';
                        }
                        final parsed = double.tryParse(value.trim());
                        if (parsed == null || parsed < 0) {
                          return 'Enter a valid amount';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<RoomStatus>(
                value: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                items: [
                  for (final status in widget.statusOptions)
                    DropdownMenuItem(
                      value: status,
                      child: Text(status.label),
                    ),
                ],
                onChanged: (status) {
                  if (status != null) {
                    setState(() => _status = status);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.edit_note_outlined),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      onPressed: _submit,
                      child: Text(
                        widget.initialDraft.name.isEmpty
                            ? 'Create'
                            : 'Save changes',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoomDraft {
  const _RoomDraft({
    required this.name,
    required this.floor,
    required this.capacity,
    required this.nightlyRate,
    required this.status,
    required this.notes,
  });

  final String name;
  final String floor;
  final int capacity;
  final double nightlyRate;
  final RoomStatus status;
  final String notes;

  factory _RoomDraft.fromRoom(Room room) {
    return _RoomDraft(
      name: room.name,
      floor: room.floor,
      capacity: room.capacity,
      nightlyRate: room.nightlyRate,
      status: room.status,
      notes: room.notes ?? '',
    );
  }
}


/// Room details sheet with document management
class RoomDetailsSheet extends StatefulWidget {
  const RoomDetailsSheet({
    super.key,
    required this.room,
    this.apartment,
    required this.onEdit,
    required this.onDelete,
    this.onViewGuests,
  });

  final Room room;
  final Apartment? apartment;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onViewGuests;

  @override
  State<RoomDetailsSheet> createState() => _RoomDetailsSheetState();
}

class _RoomDetailsSheetState extends State<RoomDetailsSheet> {
  late final DocumentController _documentController;

  @override
  void initState() {
    super.initState();
    _documentController = DocumentController();
  }

  @override
  void dispose() {
    _documentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey.shade200),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Title and actions
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.room.name,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.layers_outlined,
                                  size: 16, color: Colors.black54),
                              const SizedBox(width: 4),
                              Text(
                                'Floor ${widget.room.floor}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.black54,
                                ),
                              ),
                              if (widget.apartment != null) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.apartment_outlined,
                                    size: 16, color: Colors.black54),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    widget.apartment!.name,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: widget.room.status.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        widget.room.status.label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: widget.room.status.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Quick actions
                Row(
                  children: [
                    if (widget.onViewGuests != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: widget.onViewGuests,
                          icon: const Icon(Icons.people_outline),
                          label: const Text('View Guests'),
                        ),
                      ),
                    if (widget.onViewGuests != null) const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: widget.onEdit,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Document section
          Expanded(
            child: EntityDocumentSection(
              controller: _documentController,
              roomId: widget.room.id,
              entityName: widget.room.name,
            ),
          ),
        ],
      ),
    );
  }
}
