import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';

enum RoomStatus { ready, occupied, cleaning }

extension RoomStatusX on RoomStatus {
  String get label {
    switch (this) {
      case RoomStatus.ready:
        return 'Ready';
      case RoomStatus.occupied:
        return 'Occupied';
      case RoomStatus.cleaning:
        return 'Cleaning';
    }
  }

  Color get color {
    switch (this) {
      case RoomStatus.ready:
        return const Color(0xFF2D6A4F);
      case RoomStatus.occupied:
        return const Color(0xFF1D4ED8);
      case RoomStatus.cleaning:
        return const Color(0xFFD97706);
    }
  }
}

class Room {
  const Room({
    required this.id,
    required this.name,
    required this.floor,
    required this.capacity,
    required this.nightlyRate,
    required this.status,
    this.notes,
  });

  final String id;
  final String name;
  final String floor;
  final int capacity;
  final double nightlyRate;
  final RoomStatus status;
  final String? notes;

  Room copyWith({
    String? name,
    String? floor,
    int? capacity,
    double? nightlyRate,
    RoomStatus? status,
    String? notes,
  }) {
    return Room(
      id: id,
      name: name ?? this.name,
      floor: floor ?? this.floor,
      capacity: capacity ?? this.capacity,
      nightlyRate: nightlyRate ?? this.nightlyRate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }
}

abstract class RoomsRepository {
  const RoomsRepository();

  static final RoomsRepository instance =
      SupabaseRoomsRepository(SupabaseConfig.client);

  Future<List<Room>> fetchRooms();
  Future<void> createRoom(Room room);
  Future<void> updateRoom(Room room);
  Future<void> deleteRoom(String id);

  /// Subscribe to realtime changes
  Stream<List<Room>> subscribeToRooms();
}

class SupabaseRoomsRepository implements RoomsRepository {
  SupabaseRoomsRepository(this._client);

  final SupabaseClient _client;
  static const String _tableName = 'rooms';

  @override
  Future<List<Room>> fetchRooms() async {
    final response = await _client.from(_tableName).select().order('name');

    return (response as List)
        .map((json) => _fromJson(json))
        .whereType<Room>()
        .toList();
  }

  @override
  Future<void> createRoom(Room room) async {
    await _client.from(_tableName).insert(_toJson(room));
  }

  @override
  Future<void> updateRoom(Room room) async {
    await _client.from(_tableName).update(_toJson(room)).eq('id', room.id);
  }

  @override
  Future<void> deleteRoom(String id) async {
    await _client.from(_tableName).delete().eq('id', id);
  }

  @override
  Stream<List<Room>> subscribeToRooms() {
    return _client
        .from(_tableName)
        .stream(primaryKey: ['id'])
        .order('name')
        .map((data) =>
            data.map((json) => _fromJson(json)).whereType<Room>().toList());
  }

  Map<String, dynamic> _toJson(Room room) {
    return {
      'id': room.id,
      'name': room.name,
      'floor': room.floor,
      'capacity': room.capacity,
      'nightly_rate': room.nightlyRate,
      'status': room.status.name,
      'notes': room.notes,
    };
  }

  Room? _fromJson(Map<String, dynamic> json) {
    try {
      final statusName = json['status'] as String?;
      final status = RoomStatus.values.firstWhere(
        (value) => value.name == statusName,
        orElse: () => RoomStatus.ready,
      );

      return Room(
        id: json['id'] as String,
        name: (json['name'] as String?) ?? 'Unnamed room',
        floor: (json['floor'] as String?) ?? 'Unknown floor',
        capacity: (json['capacity'] as num?)?.toInt() ?? 1,
        nightlyRate: (json['nightly_rate'] as num?)?.toDouble() ?? 0,
        status: status,
        notes: json['notes'] as String?,
      );
    } catch (e) {
      debugPrint('Error parsing room: $e');
      return null;
    }
  }
}

class MyRoomsController extends ChangeNotifier {
  MyRoomsController({List<Room>? seed, RoomsRepository? repository})
      : _repository = repository ?? RoomsRepository.instance {
    _rooms = List.of(seed ?? const []);
    _init();
  }

  final RoomsRepository _repository;
  late final List<Room> _rooms;
  StreamSubscription<List<Room>>? _subscription;

  List<Room> get rooms => List.unmodifiable(_rooms);

  Future<void> _init() async {
    try {
      // Initial fetch
      final fetched = await _repository.fetchRooms();
      _rooms
        ..clear()
        ..addAll(fetched);
      notifyListeners();

      // Subscribe to realtime updates
      _subscription = _repository.subscribeToRooms().listen(
        (rooms) {
          _rooms
            ..clear()
            ..addAll(rooms);
          notifyListeners();
        },
        onError: (error) {
          debugPrint('Realtime subscription error: $error');
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to load rooms from repository: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> addRoom(Room room) async {
    await _repository.createRoom(room);
    // Realtime subscription will update the list automatically
  }

  Future<void> updateRoom(String id, Room updatedRoom) async {
    await _repository.updateRoom(updatedRoom);
    // Realtime subscription will update the list automatically
  }

  Future<void> removeRoom(String id) async {
    await _repository.deleteRoom(id);
    // Realtime subscription will update the list automatically
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

class MyRoomsScreen extends StatefulWidget {
  const MyRoomsScreen({super.key, required this.controller});

  final MyRoomsController controller;

  @override
  State<MyRoomsScreen> createState() => _MyRoomsScreenState();
}

class _MyRoomsScreenState extends State<MyRoomsScreen> {
  Future<void> _openCreateRoomSheet() async {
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
      ),
    );

    if (draft == null) {
      return;
    }

    final trimmedNotes = draft.notes.trim();
    final room = Room(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: draft.name.trim(),
      floor: draft.floor.trim(),
      capacity: draft.capacity,
      nightlyRate: draft.nightlyRate,
      status: draft.status,
      notes: trimmedNotes.isEmpty ? null : trimmedNotes,
    );

    widget.controller.addRoom(room);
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

    widget.controller.updateRoom(room.id, updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Room updated')),
    );
  }

  Future<void> _confirmDeleteRoom(Room room) async {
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
      widget.controller.removeRoom(room.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room deleted')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Rooms'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateRoomSheet,
        icon: const Icon(Icons.meeting_room_outlined),
        label: const Text('Add room'),
      ),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final rooms = widget.controller.rooms;

          if (rooms.isEmpty) {
            return const _EmptyRoomsPlaceholder();
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            itemBuilder: (context, index) {
              final room = rooms[index];
              return _RoomCard(
                room: room,
                onEdit: () => _openEditRoomSheet(room),
                onDelete: () => _confirmDeleteRoom(room),
              );
            },
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemCount: rooms.length,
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
  });

  final Room room;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                    color: room.status.color.withOpacity(0.15),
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
              mainAxisAlignment: MainAxisAlignment.end,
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
      ),
    );
  }
}

class _EmptyRoomsPlaceholder extends StatelessWidget {
  const _EmptyRoomsPlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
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
              'Tap the “Add room” button to register your first room.',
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
  });

  final List<RoomStatus> statusOptions;
  final _RoomDraft initialDraft;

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid capacity and rate.')),
      );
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
