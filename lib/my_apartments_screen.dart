import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';

enum ApartmentStatus { available, occupied, maintenance }

extension ApartmentStatusX on ApartmentStatus {
  String get label {
    switch (this) {
      case ApartmentStatus.available:
        return 'Available';
      case ApartmentStatus.occupied:
        return 'Occupied';
      case ApartmentStatus.maintenance:
        return 'Maintenance';
    }
  }

  Color get color {
    switch (this) {
      case ApartmentStatus.available:
        return const Color(0xFF2D6A4F);
      case ApartmentStatus.occupied:
        return const Color(0xFF1D4ED8);
      case ApartmentStatus.maintenance:
        return const Color(0xFFD97706);
    }
  }
}

class Apartment {
  const Apartment({
    required this.id,
    required this.name,
    required this.address,
    required this.bedrooms,
    required this.monthlyRent,
    required this.status,
    this.notes,
  });

  final String id;
  final String name;
  final String address;
  final int bedrooms;
  final double monthlyRent;
  final ApartmentStatus status;
  final String? notes;

  Apartment copyWith({
    String? name,
    String? address,
    int? bedrooms,
    double? monthlyRent,
    ApartmentStatus? status,
    String? notes,
  }) {
    return Apartment(
      id: id,
      name: name ?? this.name,
      address: address ?? this.address,
      bedrooms: bedrooms ?? this.bedrooms,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }
}

abstract class ApartmentsRepository {
  const ApartmentsRepository();

  static final ApartmentsRepository instance =
      SupabaseApartmentsRepository(SupabaseConfig.client);

  Future<List<Apartment>> fetchApartments();
  Future<void> createApartment(Apartment apartment);
  Future<void> updateApartment(Apartment apartment);
  Future<void> deleteApartment(String id);

  /// Subscribe to realtime changes
  Stream<List<Apartment>> subscribeToApartments();
}

class SupabaseApartmentsRepository implements ApartmentsRepository {
  SupabaseApartmentsRepository(this._client);

  final SupabaseClient _client;
  static const String _tableName = 'apartments';

  @override
  Future<List<Apartment>> fetchApartments() async {
    final response = await _client.from(_tableName).select().order('name');

    return (response as List)
        .map((json) => _fromJson(json))
        .whereType<Apartment>()
        .toList();
  }

  @override
  Future<void> createApartment(Apartment apartment) async {
    await _client.from(_tableName).insert(_toJson(apartment));
  }

  @override
  Future<void> updateApartment(Apartment apartment) async {
    await _client
        .from(_tableName)
        .update(_toJson(apartment))
        .eq('id', apartment.id);
  }

  @override
  Future<void> deleteApartment(String id) async {
    await _client.from(_tableName).delete().eq('id', id);
  }

  @override
  Stream<List<Apartment>> subscribeToApartments() {
    return _client
        .from(_tableName)
        .stream(primaryKey: ['id'])
        .order('name')
        .map((data) => data
            .map((json) => _fromJson(json))
            .whereType<Apartment>()
            .toList());
  }

  Map<String, dynamic> _toJson(Apartment apartment) {
    return {
      'id': apartment.id,
      'name': apartment.name,
      'address': apartment.address,
      'bedrooms': apartment.bedrooms,
      'monthly_rent': apartment.monthlyRent,
      'status': apartment.status.name,
      'notes': apartment.notes,
    };
  }

  Apartment? _fromJson(Map<String, dynamic> json) {
    try {
      final statusName = json['status'] as String?;
      final status = ApartmentStatus.values.firstWhere(
        (value) => value.name == statusName,
        orElse: () => ApartmentStatus.available,
      );

      return Apartment(
        id: json['id'] as String,
        name: (json['name'] as String?) ?? 'Unnamed apartment',
        address: (json['address'] as String?) ?? 'Unknown address',
        bedrooms: (json['bedrooms'] as num?)?.toInt() ?? 0,
        monthlyRent: (json['monthly_rent'] as num?)?.toDouble() ?? 0,
        status: status,
        notes: json['notes'] as String?,
      );
    } catch (e) {
      debugPrint('Error parsing apartment: $e');
      return null;
    }
  }
}

class MyApartmentsController extends ChangeNotifier {
  MyApartmentsController(
      {List<Apartment>? seed, ApartmentsRepository? repository})
      : _repository = repository ?? ApartmentsRepository.instance {
    _apartments = List.of(seed ?? const []);
    _init();
  }

  final ApartmentsRepository _repository;
  late final List<Apartment> _apartments;
  StreamSubscription<List<Apartment>>? _subscription;

  List<Apartment> get apartments => List.unmodifiable(_apartments);

  Future<void> _init() async {
    try {
      // Initial fetch
      final fetched = await _repository.fetchApartments();
      _apartments
        ..clear()
        ..addAll(fetched);
      notifyListeners();

      // Subscribe to realtime updates
      _subscription = _repository.subscribeToApartments().listen(
        (apartments) {
          _apartments
            ..clear()
            ..addAll(apartments);
          notifyListeners();
        },
        onError: (error) {
          debugPrint('Realtime subscription error: $error');
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to load apartments from repository: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> addApartment(Apartment apartment) async {
    await _repository.createApartment(apartment);
    // Realtime subscription will update the list automatically
  }

  Future<void> updateApartment(String id, Apartment updatedApartment) async {
    await _repository.updateApartment(updatedApartment);
    // Realtime subscription will update the list automatically
  }

  Future<void> removeApartment(String id) async {
    await _repository.deleteApartment(id);
    // Realtime subscription will update the list automatically
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

class MyApartmentsScreen extends StatefulWidget {
  const MyApartmentsScreen({super.key, required this.controller});

  final MyApartmentsController controller;

  @override
  State<MyApartmentsScreen> createState() => _MyApartmentsScreenState();
}

class _MyApartmentsScreenState extends State<MyApartmentsScreen> {
  Future<void> _openCreateApartmentSheet() async {
    final draft = await showModalBottomSheet<_ApartmentDraft>(
      context: context,
      isScrollControlled: true,
      builder: (context) => ApartmentFormSheet(
        statusOptions: ApartmentStatus.values,
        initialDraft: const _ApartmentDraft(
          name: '',
          address: '',
          bedrooms: 1,
          monthlyRent: 0,
          status: ApartmentStatus.available,
          notes: '',
        ),
      ),
    );

    if (draft == null) {
      return;
    }

    final trimmedNotes = draft.notes.trim();
    final apartment = Apartment(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: draft.name.trim(),
      address: draft.address.trim(),
      bedrooms: draft.bedrooms,
      monthlyRent: draft.monthlyRent,
      status: draft.status,
      notes: trimmedNotes.isEmpty ? null : trimmedNotes,
    );

    await widget.controller.addApartment(apartment);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Apartment created')),
      );
    }
  }

  Future<void> _openEditApartmentSheet(Apartment apartment) async {
    final draft = await showModalBottomSheet<_ApartmentDraft>(
      context: context,
      isScrollControlled: true,
      builder: (context) => ApartmentFormSheet(
        statusOptions: ApartmentStatus.values,
        initialDraft: _ApartmentDraft.fromApartment(apartment),
      ),
    );

    if (draft == null || !mounted) {
      return;
    }

    final trimmedNotes = draft.notes.trim();
    final updated = apartment.copyWith(
      name: draft.name.trim(),
      address: draft.address.trim(),
      bedrooms: draft.bedrooms,
      monthlyRent: draft.monthlyRent,
      status: draft.status,
      notes: trimmedNotes.isEmpty ? null : trimmedNotes,
    );

    await widget.controller.updateApartment(apartment.id, updated);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Apartment updated')),
      );
    }
  }

  Future<void> _confirmDeleteApartment(Apartment apartment) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete apartment'),
        content: Text('Are you sure you want to delete "${apartment.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
            ),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );

    if (shouldDelete == true && mounted) {
      await widget.controller.removeApartment(apartment.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Apartment deleted')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Apartments'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateApartmentSheet,
        icon: const Icon(Icons.add_home_work_outlined),
        label: const Text('Add apartment'),
      ),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final apartments = widget.controller.apartments;

          if (apartments.isEmpty) {
            return const _EmptyApartmentsPlaceholder();
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            itemBuilder: (context, index) {
              final apartment = apartments[index];
              return _ApartmentCard(
                apartment: apartment,
                onEdit: () => _openEditApartmentSheet(apartment),
                onDelete: () => _confirmDeleteApartment(apartment),
              );
            },
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemCount: apartments.length,
          );
        },
      ),
    );
  }
}

class _ApartmentCard extends StatelessWidget {
  const _ApartmentCard({
    required this.apartment,
    required this.onEdit,
    required this.onDelete,
  });

  final Apartment apartment;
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
                    apartment.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: apartment.status.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    apartment.status.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: apartment.status.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.place_outlined,
                    size: 18, color: Colors.black54),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    apartment.address,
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
                Icon(Icons.bed_outlined, size: 18, color: Colors.grey.shade700),
                const SizedBox(width: 6),
                Text('${apartment.bedrooms} bedrooms'),
                const SizedBox(width: 16),
                Icon(Icons.payments_outlined,
                    size: 18, color: Colors.grey.shade700),
                const SizedBox(width: 6),
                Text('₦${apartment.monthlyRent.toStringAsFixed(0)}/mo'),
              ],
            ),
            if (apartment.notes?.isNotEmpty ?? false) ...[
              const SizedBox(height: 12),
              Text(
                apartment.notes!,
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
                  tooltip: 'Edit apartment',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete apartment',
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

class _EmptyApartmentsPlaceholder extends StatelessWidget {
  const _EmptyApartmentsPlaceholder();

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
                Icons.apartment,
                size: 48,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No apartments yet',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tap the “Add apartment” button to register your first property.',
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

class ApartmentFormSheet extends StatefulWidget {
  const ApartmentFormSheet({
    super.key,
    required this.statusOptions,
    required this.initialDraft,
  });

  final List<ApartmentStatus> statusOptions;
  final _ApartmentDraft initialDraft;

  @override
  State<ApartmentFormSheet> createState() => _ApartmentFormSheetState();
}

class _ApartmentFormSheetState extends State<ApartmentFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _bedroomsController;
  late final TextEditingController _rentController;
  late final TextEditingController _notesController;
  late ApartmentStatus _status;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialDraft.name);
    _addressController =
        TextEditingController(text: widget.initialDraft.address);
    _bedroomsController =
        TextEditingController(text: widget.initialDraft.bedrooms.toString());
    _rentController = TextEditingController(
      text: widget.initialDraft.monthlyRent == 0
          ? ''
          : widget.initialDraft.monthlyRent.toStringAsFixed(0),
    );
    _notesController = TextEditingController(text: widget.initialDraft.notes);
    _status = widget.initialDraft.status;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _bedroomsController.dispose();
    _rentController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final bedrooms = int.tryParse(_bedroomsController.text.trim());
    final rent = double.tryParse(_rentController.text.trim());

    if (bedrooms == null || rent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter valid bedrooms and rent values.')),
      );
      return;
    }

    Navigator.of(context).pop(
      _ApartmentDraft(
        name: _nameController.text,
        address: _addressController.text,
        bedrooms: bedrooms,
        monthlyRent: rent,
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
                widget.initialDraft.name.isEmpty
                    ? 'Add apartment'
                    : 'Edit apartment',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Property name',
                  prefixIcon: Icon(Icons.apartment_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a property name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Address or landmark',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter an address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _bedroomsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Bedrooms',
                        prefixIcon: Icon(Icons.bed_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter bedrooms';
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
                      controller: _rentController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Monthly rent (₦)',
                        prefixIcon: Icon(Icons.payments_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter rent';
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
              DropdownButtonFormField<ApartmentStatus>(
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

class _ApartmentDraft {
  const _ApartmentDraft({
    required this.name,
    required this.address,
    required this.bedrooms,
    required this.monthlyRent,
    required this.status,
    required this.notes,
  });

  final String name;
  final String address;
  final int bedrooms;
  final double monthlyRent;
  final ApartmentStatus status;
  final String notes;

  factory _ApartmentDraft.fromApartment(Apartment apartment) {
    return _ApartmentDraft(
      name: apartment.name,
      address: apartment.address,
      bedrooms: apartment.bedrooms,
      monthlyRent: apartment.monthlyRent,
      status: apartment.status,
      notes: apartment.notes ?? '',
    );
  }
}
