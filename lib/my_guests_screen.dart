import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';
import 'models/guest.dart';
import 'repositories/data_repository.dart';
import 'controllers/document_controller.dart' as doc_mgr;
import 'widgets/entity_document_section.dart';

abstract class GuestsRepository {
  const GuestsRepository();

  static GuestsRepository get instance =>
      SupabaseGuestsRepository(SupabaseConfig.client!);

  Future<List<Guest>> fetchGuests();
  Future<void> createGuest(Guest guest);
  Future<void> updateGuest(Guest guest);
  Future<void> deleteGuest(String id);

  /// Subscribe to realtime changes
  Stream<List<Guest>> subscribeToGuests();
}

class SupabaseGuestsRepository implements GuestsRepository {
  SupabaseGuestsRepository(this._client);

  final SupabaseClient _client;
  static const String _tableName = 'guests';
  static const String _documentsTableName = 'guest_documents';
  static const String _paymentsTableName = 'guest_payments';

  @override
  Future<List<Guest>> fetchGuests() async {
    final response = await _client.from(_tableName).select().order('full_name');

    final guests = <Guest>[];
    for (final json in response as List) {
      final guest = await _fromJson(json);
      if (guest != null) guests.add(guest);
    }
    return guests;
  }

  @override
  Future<void> createGuest(Guest guest) async {
    await _client.from(_tableName).insert(_toJson(guest));

    // Insert documents
    if (guest.documents.isNotEmpty) {
      await _client.from(_documentsTableName).insert(
            guest.documents
                .map((doc) => _documentToJson(doc, guest.id))
                .toList(),
          );
    }

    // Insert payments
    if (guest.payments.isNotEmpty) {
      await _client.from(_paymentsTableName).insert(
            guest.payments
                .map((payment) => _paymentToJson(payment, guest.id))
                .toList(),
          );
    }
  }

  @override
  Future<void> updateGuest(Guest guest) async {
    await _client.from(_tableName).update(_toJson(guest)).eq('id', guest.id);

    // Delete and recreate documents (simpler than updating)
    await _client.from(_documentsTableName).delete().eq('guest_id', guest.id);
    if (guest.documents.isNotEmpty) {
      await _client.from(_documentsTableName).insert(
            guest.documents
                .map((doc) => _documentToJson(doc, guest.id))
                .toList(),
          );
    }

    // Delete and recreate payments
    await _client.from(_paymentsTableName).delete().eq('guest_id', guest.id);
    if (guest.payments.isNotEmpty) {
      await _client.from(_paymentsTableName).insert(
            guest.payments
                .map((payment) => _paymentToJson(payment, guest.id))
                .toList(),
          );
    }
  }

  @override
  Future<void> deleteGuest(String id) async {
    // Delete related documents and payments first
    await _client.from(_documentsTableName).delete().eq('guest_id', id);
    await _client.from(_paymentsTableName).delete().eq('guest_id', id);
    await _client.from(_tableName).delete().eq('id', id);
  }

  @override
  Stream<List<Guest>> subscribeToGuests() {
    return _client
        .from(_tableName)
        .stream(primaryKey: ['id'])
        .order('full_name')
        .asyncMap((data) async {
          final guests = <Guest>[];
          for (final json in data) {
            final guest = await _fromJson(json);
            if (guest != null) guests.add(guest);
          }
          return guests;
        });
  }

  Map<String, dynamic> _toJson(Guest guest) {
    return {
      'id': guest.id,
      'full_name': guest.fullName,
      'apartment_id': guest.apartmentId,
      'room_id': guest.roomId,
      'phone_number': guest.phoneNumber,
      'email': guest.email,
      'contract_start': guest.contractStart.toIso8601String(),
      'contract_end': guest.contractEnd.toIso8601String(),
      'monthly_rent': guest.monthlyRent,
      'security_deposit': guest.securityDeposit,
      'notes': guest.notes,
    };
  }

  Map<String, dynamic> _documentToJson(GuestDocument doc, String guestId) {
    return {
      'id': doc.id,
      'guest_id': guestId,
      'title': doc.title,
      'uploaded_at': doc.uploadedAt.toIso8601String(),
      'file_name': doc.fileName,
      'file_extension': doc.fileExtension,
      'file_size': doc.fileSize,
      'note': doc.note,
    };
  }

  Map<String, dynamic> _paymentToJson(PaymentRecord payment, String guestId) {
    return {
      'id': payment.id,
      'guest_id': guestId,
      'amount': payment.amount,
      'paid_at': payment.paidAt.toIso8601String(),
      'method': payment.method,
      'reference': payment.reference,
    };
  }

  Future<Guest?> _fromJson(Map<String, dynamic> json) async {
    try {
      final guestId = json['id'] as String;

      // Fetch documents
      final docsResponse = await _client
          .from(_documentsTableName)
          .select()
          .eq('guest_id', guestId);
      final documents = (docsResponse as List)
          .map((doc) => _documentFromJson(doc))
          .whereType<GuestDocument>()
          .toList();

      // Fetch payments
      final paymentsResponse = await _client
          .from(_paymentsTableName)
          .select()
          .eq('guest_id', guestId);
      final payments = (paymentsResponse as List)
          .map((payment) => _paymentFromJson(payment))
          .whereType<PaymentRecord>()
          .toList();

      return Guest(
        id: guestId,
        fullName: (json['full_name'] as String?) ?? 'Unknown',
        apartment: (json['apartment'] as String?) ?? 'Unknown',
        apartmentId: json['apartment_id'] as String?,
        roomId: json['room_id'] as String?,
        phoneNumber: (json['phone_number'] as String?) ?? '',
        email: json['email'] as String?,
        contractStart: DateTime.parse(json['contract_start'] as String),
        contractEnd: DateTime.parse(json['contract_end'] as String),
        monthlyRent: (json['monthly_rent'] as num?)?.toDouble() ?? 0,
        securityDeposit: (json['security_deposit'] as num?)?.toDouble() ?? 0,
        documents: documents,
        payments: payments,
        notes: json['notes'] as String?,
      );
    } catch (e) {
      debugPrint('Error parsing guest: $e');
      return null;
    }
  }

  GuestDocument? _documentFromJson(Map<String, dynamic> json) {
    try {
      return GuestDocument(
        id: json['id'] as String,
        title: (json['title'] as String?) ?? 'Untitled',
        uploadedAt: DateTime.parse(json['uploaded_at'] as String),
        fileName: (json['file_name'] as String?) ?? 'unknown',
        fileExtension: (json['file_extension'] as String?) ?? 'txt',
        fileSize: (json['file_size'] as num?)?.toInt() ?? 0,
        note: json['note'] as String?,
      );
    } catch (e) {
      debugPrint('Error parsing document: $e');
      return null;
    }
  }

  PaymentRecord? _paymentFromJson(Map<String, dynamic> json) {
    try {
      return PaymentRecord(
        id: json['id'] as String,
        guestId: json['guest_id'] as String,
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        paidAt: DateTime.parse(json['paid_at'] as String),
        method: (json['method'] as String?) ?? 'Unknown',
        reference: json['reference'] as String?,
      );
    } catch (e) {
      debugPrint('Error parsing payment: $e');
      return null;
    }
  }
}

class MyGuestsController extends ChangeNotifier {
  MyGuestsController({List<Guest>? seed, GuestsRepository? repository})
      : _repository = repository ?? GuestsRepository.instance {
    _guests = List.of(seed ?? const []);
    _init();
  }

  final GuestsRepository _repository;
  late final List<Guest> _guests;
  StreamSubscription<List<Guest>>? _subscription;

  List<Guest> get guests => List.unmodifiable(_guests);

  Future<void> _init() async {
    try {
      // Initial fetch
      final fetched = await _repository.fetchGuests();
      _guests
        ..clear()
        ..addAll(fetched);
      notifyListeners();

      // Subscribe to realtime updates
      _subscription = _repository.subscribeToGuests().listen(
        (guests) {
          _guests
            ..clear()
            ..addAll(guests);
          notifyListeners();
        },
        onError: (error) {
          debugPrint('Realtime subscription error: $error');
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to load guests from repository: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> addGuest(Guest guest) async {
    await _repository.createGuest(guest);
    // Realtime subscription will update the list automatically
  }

  Future<void> updateGuest(String id, Guest updatedGuest) async {
    await _repository.updateGuest(updatedGuest);
    // Realtime subscription will update the list automatically
  }

  Future<void> removeGuest(String id) async {
    await _repository.deleteGuest(id);
    // Realtime subscription will update the list automatically
  }

  Guest? guestById(String id) {
    for (final guest in _guests) {
      if (guest.id == id) {
        return guest;
      }
    }
    return null;
  }

  Future<void> addDocument(String guestId, GuestDocument document) async {
    final guest = guestById(guestId);
    if (guest == null) return;

    final updatedDocuments = List<GuestDocument>.of(guest.documents)
      ..add(document);
    final updatedGuest = guest.copyWith(documents: updatedDocuments);
    await _repository.updateGuest(updatedGuest);
  }

  Future<void> updateDocument(
      String guestId, String documentId, GuestDocument document) async {
    final guest = guestById(guestId);
    if (guest == null) return;

    final updatedDocuments = guest.documents
        .map((item) => item.id == documentId ? document : item)
        .toList(growable: false);
    final updatedGuest = guest.copyWith(documents: updatedDocuments);
    await _repository.updateGuest(updatedGuest);
  }

  Future<void> removeDocument(String guestId, String documentId) async {
    final guest = guestById(guestId);
    if (guest == null) return;

    final updatedDocuments = guest.documents
        .where((item) => item.id != documentId)
        .toList(growable: false);
    final updatedGuest = guest.copyWith(documents: updatedDocuments);
    await _repository.updateGuest(updatedGuest);
  }

  Future<void> addPayment(String guestId, PaymentRecord payment) async {
    final guest = guestById(guestId);
    if (guest == null) return;

    final updatedPayments = List<PaymentRecord>.of(guest.payments)
      ..add(payment);
    final updatedGuest = guest.copyWith(payments: updatedPayments);
    await _repository.updateGuest(updatedGuest);
  }

  Future<void> removePayment(String guestId, String paymentId) async {
    final guest = guestById(guestId);
    if (guest == null) return;

    final updatedPayments = guest.payments
        .where((item) => item.id != paymentId)
        .toList(growable: false);
    final updatedGuest = guest.copyWith(payments: updatedPayments);
    await _repository.updateGuest(updatedGuest);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

class MyGuestsScreen extends StatefulWidget {
  const MyGuestsScreen({
    super.key,
    required this.controller,
    this.filterApartmentId,
    this.filterRoomId,
  });

  final MyGuestsController controller;
  final String? filterApartmentId;
  final String? filterRoomId;

  @override
  State<MyGuestsScreen> createState() => _MyGuestsScreenState();
}

class _MyGuestsScreenState extends State<MyGuestsScreen> {
  String? _selectedApartmentFilter;
  String? _selectedRoomFilter;

  @override
  void initState() {
    super.initState();
    _selectedApartmentFilter = widget.filterApartmentId;
    _selectedRoomFilter = widget.filterRoomId;
  }

  List<Guest> _getFilteredGuests(List<Guest> allGuests) {
    var filtered = allGuests;

    // Apply apartment filter
    if (_selectedApartmentFilter != null &&
        _selectedApartmentFilter!.isNotEmpty) {
      filtered = filtered
          .where((guest) => guest.apartmentId == _selectedApartmentFilter)
          .toList();
    }

    // Apply room filter
    if (_selectedRoomFilter != null && _selectedRoomFilter!.isNotEmpty) {
      filtered = filtered
          .where((guest) => guest.roomId == _selectedRoomFilter)
          .toList();
    }

    return filtered;
  }

  void _clearFilters() {
    setState(() {
      _selectedApartmentFilter = null;
      _selectedRoomFilter = null;
    });
  }

  Future<void> _openCreateGuestSheet() async {
    final draft = await showModalBottomSheet<_GuestDraft>(
      context: context,
      isScrollControlled: true,
      builder: (context) => GuestFormSheet(
        initialDraft: _GuestDraft(
          fullName: '',
          apartment: '',
          phoneNumber: '',
          email: '',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: 0,
          securityDeposit: 0,
          notes: '',
        ),
      ),
    );

    if (draft == null || !mounted) {
      return;
    }

    final guest = Guest(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      fullName: draft.fullName.trim(),
      apartment: draft.apartment.trim(),
      apartmentId: draft.apartmentId,
      roomId: draft.roomId,
      phoneNumber: draft.phoneNumber.trim(),
      email: draft.email.trim().isEmpty ? null : draft.email.trim(),
      contractStart: draft.contractStart,
      contractEnd: draft.contractEnd,
      monthlyRent: draft.monthlyRent,
      securityDeposit: draft.securityDeposit,
      documents: const [],
      payments: const [],
      notes: draft.notes.trim().isEmpty ? null : draft.notes.trim(),
    );

    await widget.controller.addGuest(guest);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Guest added')),
    );
  }

  Future<void> _openEditGuestSheet(Guest guest) async {
    final draft = await showModalBottomSheet<_GuestDraft>(
      context: context,
      isScrollControlled: true,
      builder: (context) => GuestFormSheet(
        initialDraft: _GuestDraft.fromGuest(guest),
      ),
    );

    if (draft == null || !mounted) {
      return;
    }

    final updated = guest.copyWith(
      fullName: draft.fullName.trim(),
      apartment: draft.apartment.trim(),
      apartmentId: draft.apartmentId,
      roomId: draft.roomId,
      phoneNumber: draft.phoneNumber.trim(),
      email: draft.email.trim().isEmpty ? null : draft.email.trim(),
      contractStart: draft.contractStart,
      contractEnd: draft.contractEnd,
      monthlyRent: draft.monthlyRent,
      securityDeposit: draft.securityDeposit,
      notes: draft.notes.trim().isEmpty ? null : draft.notes.trim(),
    );

    await widget.controller.updateGuest(guest.id, updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Guest updated')),
    );
  }

  Future<void> _confirmDeleteGuest(Guest guest) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove guest'),
        content: Text('Are you sure you want to remove ${guest.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.delete_outline),
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.of(context).pop(true),
            label: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && mounted) {
      await widget.controller.removeGuest(guest.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${guest.fullName} removed')),
      );
    }
  }

  Future<void> _openGuestDetails(Guest guest) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => GuestDetailsSheet(
        controller: widget.controller,
        guestId: guest.id,
        onEdit: () => _openEditGuestSheet(guest),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dataRepo = DataRepository();
    final hasActiveFilters =
        _selectedApartmentFilter != null || _selectedRoomFilter != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Guests'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        actions: [
          if (hasActiveFilters)
            TextButton.icon(
              onPressed: _clearFilters,
              icon: const Icon(Icons.clear),
              label: const Text('Clear filters'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateGuestSheet,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add guest'),
      ),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final allGuests = widget.controller.guests;
          final filteredGuests = _getFilteredGuests(allGuests);
          final apartments = dataRepo.apartments;
          final rooms = dataRepo.rooms;

          return Column(
            children: [
              // Filter UI
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filter guests',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedApartmentFilter,
                            isDense: true,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              hintText: 'Apartment',
                              prefixIcon: Icon(Icons.apartment_outlined, size: 18),
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 8),
                            ),
                            items: [
                              const DropdownMenuItem<String>(
                                value: null,
                                child: Text('All', overflow: TextOverflow.ellipsis),
                              ),
                              ...apartments
                                  .map((apt) => DropdownMenuItem<String>(
                                        value: apt.id,
                                        child: Text(
                                          apt.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      )),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedApartmentFilter = value;
                                // Clear room filter if apartment changes
                                if (value == null) {
                                  _selectedRoomFilter = null;
                                }
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedRoomFilter,
                            isDense: true,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              hintText: 'Room',
                              prefixIcon: Icon(Icons.meeting_room_outlined, size: 18),
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 8),
                            ),
                            items: [
                              const DropdownMenuItem<String>(
                                value: null,
                                child: Text('All', overflow: TextOverflow.ellipsis),
                              ),
                              ...rooms
                                  .where((room) =>
                                      _selectedApartmentFilter == null ||
                                      room.apartmentId ==
                                          _selectedApartmentFilter)
                                  .map((room) => DropdownMenuItem<String>(
                                        value: room.id,
                                        child: Text(
                                          room.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      )),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedRoomFilter = value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    if (hasActiveFilters) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Showing ${filteredGuests.length} of ${allGuests.length} guests',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.black54,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              // Guest list
              Expanded(
                child: filteredGuests.isEmpty
                    ? _EmptyGuestsPlaceholder(
                        hasFilters: hasActiveFilters,
                        onClearFilters: _clearFilters,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                        itemCount: filteredGuests.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final guest = filteredGuests[index];
                          return _GuestCard(
                            guest: guest,
                            onTap: () => _openGuestDetails(guest),
                            onEdit: () => _openEditGuestSheet(guest),
                            onDelete: () => _confirmDeleteGuest(guest),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GuestCard extends StatelessWidget {
  const _GuestCard({
    required this.guest,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Guest guest;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String _formatCurrency(double value) {
    final hasCents = (value - value.truncateToDouble()).abs() > 0.001;
    return '₦${hasCents ? value.toStringAsFixed(2) : value.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = guest.contractProgress(DateTime.now()).clamp(0.0, 1.0);
    final daysRemaining = guest.daysRemaining(DateTime.now());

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
                      guest.fullName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit guest',
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Delete guest',
                    onPressed: onDelete,
                    color: Colors.redAccent,
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.apartment_outlined,
                      size: 18, color: Colors.black54),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      guest.apartment,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: Colors.black87),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade200,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    daysRemaining >= 0
                        ? 'Lease ends in $daysRemaining day${daysRemaining == 1 ? '' : 's'}'
                        : 'Lease ended ${daysRemaining.abs()} day${daysRemaining == -1 ? '' : 's'} ago',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: Colors.black54),
                  ),
                  Text(
                    '${(progress * 100).toStringAsFixed(0)}% complete',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _SummaryStat(
                      label: 'Monthly rent',
                      value: _formatCurrency(guest.monthlyRent),
                      icon: Icons.payments_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryStat(
                      label: 'Outstanding',
                      value: _formatCurrency(guest.outstandingBalance),
                      icon: Icons.warning_amber_rounded,
                      iconColor: guest.outstandingBalance > 0
                          ? Colors.redAccent
                          : const Color(0xFF2D6A4F),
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

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.label,
    required this.value,
    required this.icon,
    this.iconColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.grey.shade100,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (iconColor ?? theme.colorScheme.primary).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon,
                color: iconColor ?? theme.colorScheme.primary, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyGuestsPlaceholder extends StatelessWidget {
  const _EmptyGuestsPlaceholder({
    this.hasFilters = false,
    this.onClearFilters,
  });

  final bool hasFilters;
  final VoidCallback? onClearFilters;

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
                hasFilters ? Icons.filter_list_off : Icons.people_alt_outlined,
                size: 48,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              hasFilters ? 'No guests match filters' : 'No guests yet',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              'Tap the “Add guest” button to register a new lease.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(color: Colors.black54),
            ),
            if (hasFilters && onClearFilters != null) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: onClearFilters,
                icon: const Icon(Icons.clear),
                label: const Text('Clear filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class GuestFormSheet extends StatefulWidget {
  const GuestFormSheet({
    super.key,
    required this.initialDraft,
    this.prefilledApartmentId,
    this.prefilledRoomId,
    this.lockApartmentRoom = false,
  });

  final _GuestDraft initialDraft;
  final String? prefilledApartmentId;
  final String? prefilledRoomId;
  final bool lockApartmentRoom;

  @override
  State<GuestFormSheet> createState() => _GuestFormSheetState();
}

class _GuestFormSheetState extends State<GuestFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _apartmentController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _rentController;
  late final TextEditingController _depositController;
  late final TextEditingController _notesController;
  late DateTime _startDate;
  late DateTime _endDate;
  String? _selectedApartmentId;
  String? _selectedRoomId;

  final _formKey = GlobalKey<FormState>();
  final _dataRepo = DataRepository();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialDraft.fullName);
    _apartmentController =
        TextEditingController(text: widget.initialDraft.apartment);
    _phoneController =
        TextEditingController(text: widget.initialDraft.phoneNumber);
    _emailController = TextEditingController(text: widget.initialDraft.email);
    _rentController = TextEditingController(
      text: widget.initialDraft.monthlyRent == 0
          ? ''
          : widget.initialDraft.monthlyRent.toStringAsFixed(0),
    );
    _depositController = TextEditingController(
      text: widget.initialDraft.securityDeposit == 0
          ? ''
          : widget.initialDraft.securityDeposit.toStringAsFixed(0),
    );
    _notesController = TextEditingController(text: widget.initialDraft.notes);
    _startDate = widget.initialDraft.contractStart;
    _endDate = widget.initialDraft.contractEnd;
    _selectedApartmentId = widget.initialDraft.apartmentId ?? widget.prefilledApartmentId;
    _selectedRoomId = widget.initialDraft.roomId ?? widget.prefilledRoomId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _apartmentController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _rentController.dispose();
    _depositController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(DateTime.now().year - 5),
      lastDate: DateTime(DateTime.now().year + 10),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (!_endDate.isAfter(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 30));
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate.isAfter(_startDate)
          ? _endDate
          : _startDate.add(const Duration(days: 30)),
      firstDate: _startDate.add(const Duration(days: 1)),
      lastDate: DateTime(DateTime.now().year + 15),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final rent = double.tryParse(_rentController.text.trim());
    final deposit = double.tryParse(_depositController.text.trim());
    if (rent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid monthly rent amount.')),
      );
      return;
    }

    // Validate date range: end date must be after start date
    if (!_endDate.isAfter(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contract end date must be after start date.')),
      );
      return;
    }

    // Validate referential integrity
    if (_selectedApartmentId != null) {
      final apartmentExists = _dataRepo.apartments.any((apt) => apt.id == _selectedApartmentId);
      if (!apartmentExists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selected apartment no longer exists. Please select another.')),
        );
        return;
      }
    }

    if (_selectedRoomId != null) {
      final roomExists = _dataRepo.rooms.any((room) => room.id == _selectedRoomId);
      if (!roomExists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selected room no longer exists. Please select another.')),
        );
        return;
      }
    }

    if (!Navigator.of(context).canPop()) {
      return;
    }

    Navigator.of(context).pop(
      _GuestDraft(
        fullName: _nameController.text,
        apartment: _apartmentController.text,
        apartmentId: _selectedApartmentId,
        roomId: _selectedRoomId,
        phoneNumber: _phoneController.text,
        email: _emailController.text,
        contractStart: _startDate,
        contractEnd: _endDate,
        monthlyRent: rent,
        securityDeposit: deposit ?? 0,
        notes: _notesController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;
    final theme = Theme.of(context);
    final dateFormatter = MaterialLocalizations.of(context);
    final isLocked = widget.lockApartmentRoom;
    final hasContext =
        widget.prefilledApartmentId != null && widget.prefilledRoomId != null;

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
                widget.initialDraft.fullName.isEmpty
                    ? 'Add guest'
                    : 'Edit guest',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (hasContext && isLocked) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Creating guest in room context',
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
                  labelText: 'Guest full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a guest name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Apartment dropdown selector
              DropdownButtonFormField<String>(
                value: _selectedApartmentId,
                decoration: InputDecoration(
                  labelText: 'Apartment',
                  prefixIcon: const Icon(Icons.apartment_outlined),
                  suffixIcon: isLocked
                      ? const Icon(Icons.lock_outline, size: 18)
                      : null,
                ),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('No apartment'),
                  ),
                  ..._dataRepo.apartments.map((apt) => DropdownMenuItem<String>(
                        value: apt.id,
                        child: Text(apt.name),
                      )),
                ],
                onChanged: isLocked ? null : (value) {
                  setState(() {
                    _selectedApartmentId = value;
                    // Clear room selection when apartment changes
                    if (value == null) {
                      _selectedRoomId = null;
                    } else {
                      // Clear room if it doesn't belong to the selected apartment
                      if (_selectedRoomId != null) {
                        final room = _dataRepo.rooms.firstWhere(
                          (r) => r.id == _selectedRoomId,
                          orElse: () => _dataRepo.rooms.first,
                        );
                        if (room.apartmentId != value) {
                          _selectedRoomId = null;
                        }
                      }
                    }
                    // Update apartment text field for backward compatibility
                    if (value != null) {
                      final apt = _dataRepo.apartments.firstWhere((a) => a.id == value);
                      _apartmentController.text = apt.name;
                    } else {
                      _apartmentController.text = '';
                    }
                  });
                },
              ),
              const SizedBox(height: 16),
              // Room dropdown selector
              DropdownButtonFormField<String>(
                value: _selectedRoomId,
                decoration: InputDecoration(
                  labelText: 'Room (optional)',
                  prefixIcon: const Icon(Icons.meeting_room_outlined),
                  suffixIcon: isLocked
                      ? const Icon(Icons.lock_outline, size: 18)
                      : null,
                ),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('No room'),
                  ),
                  ..._dataRepo.rooms
                      .where((room) =>
                          _selectedApartmentId == null ||
                          room.apartmentId == _selectedApartmentId)
                      .map((room) => DropdownMenuItem<String>(
                            value: room.id,
                            child: Text(room.name),
                          )),
                ],
                onChanged: isLocked ? null : (value) {
                  setState(() {
                    _selectedRoomId = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a contact phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email (optional)',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (value) {
                  // Email is optional, so empty is valid
                  if (value == null || value.trim().isEmpty) {
                    return null;
                  }
                  // Check for @ symbol and domain (no spaces allowed)
                  final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
                  if (!emailRegex.hasMatch(value.trim())) {
                    return 'Enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickStartDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Contract start date',
                          prefixIcon: Icon(Icons.calendar_month_outlined),
                        ),
                        child: Text(dateFormatter.formatMediumDate(_startDate)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickEndDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Contract end date',
                          prefixIcon: Icon(Icons.event_outlined),
                        ),
                        child: Text(dateFormatter.formatMediumDate(_endDate)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _rentController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Monthly rent (₦)',
                        prefixIcon: Icon(Icons.payments_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter monthly rent';
                        }
                        final parsed = double.tryParse(value.trim());
                        if (parsed == null) {
                          return 'Enter a valid amount';
                        }
                        if (parsed <= 0) {
                          return 'Monthly rent must be positive';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _depositController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Security deposit (₦)',
                        prefixIcon: Icon(Icons.savings_outlined),
                      ),
                      validator: (value) {
                        // Security deposit is optional
                        if (value == null || value.trim().isEmpty) {
                          return null;
                        }
                        final parsed = double.tryParse(value.trim());
                        if (parsed == null) {
                          return 'Enter a valid amount';
                        }
                        if (parsed < 0) {
                          return 'Security deposit cannot be negative';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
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
                      child: Text(widget.initialDraft.fullName.isEmpty
                          ? 'Create'
                          : 'Save changes'),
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

class _GuestDraft {
  const _GuestDraft({
    required this.fullName,
    required this.apartment,
    this.apartmentId,
    this.roomId,
    required this.phoneNumber,
    required this.email,
    required this.contractStart,
    required this.contractEnd,
    required this.monthlyRent,
    required this.securityDeposit,
    required this.notes,
  });

  final String fullName;
  final String apartment;
  final String? apartmentId;
  final String? roomId;
  final String phoneNumber;
  final String email;
  final DateTime contractStart;
  final DateTime contractEnd;
  final double monthlyRent;
  final double securityDeposit;
  final String notes;

  factory _GuestDraft.fromGuest(Guest guest) {
    return _GuestDraft(
      fullName: guest.fullName,
      apartment: guest.apartment,
      apartmentId: guest.apartmentId,
      roomId: guest.roomId,
      phoneNumber: guest.phoneNumber,
      email: guest.email ?? '',
      contractStart: guest.contractStart,
      contractEnd: guest.contractEnd,
      monthlyRent: guest.monthlyRent,
      securityDeposit: guest.securityDeposit,
      notes: guest.notes ?? '',
    );
  }
}

class GuestDetailsSheet extends StatefulWidget {
  const GuestDetailsSheet({
    super.key,
    required this.controller,
    required this.guestId,
    required this.onEdit,
  });

  final MyGuestsController controller;
  final String guestId;
  final VoidCallback onEdit;

  @override
  State<GuestDetailsSheet> createState() => _GuestDetailsSheetState();
}

class _GuestDetailsSheetState extends State<GuestDetailsSheet> {
  late final doc_mgr.DocumentController _documentController;
  bool _isOnline = true;
  String? _errorMessage;
  bool _isRetrying = false;

  @override
  void initState() {
    super.initState();
    _documentController = doc_mgr.DocumentController();
    _checkConnectivity();
  }

  @override
  void dispose() {
    _documentController.dispose();
    super.dispose();
  }

  Future<void> _checkConnectivity() async {
    try {
      // Try to ping Supabase to check connectivity
      await SupabaseConfig.client!.from('guests').select('id').limit(1);
      if (mounted) {
        setState(() {
          _isOnline = true;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isOnline = false;
          _errorMessage = 'Network connection lost';
        });
      }
    }
  }

  Future<void> _retryConnection() async {
    setState(() {
      _isRetrying = true;
      _errorMessage = null;
    });

    await _checkConnectivity();

    if (mounted) {
      setState(() {
        _isRetrying = false;
      });

      if (_isOnline) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Connection restored'),
            backgroundColor: Color(0xFF2D6A4F),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Still unable to connect. Please check your network.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  String _formatCurrency(double value) {
    final hasCents = (value - value.truncateToDouble()).abs() > 0.001;
    return '₦${hasCents ? value.toStringAsFixed(2) : value.toStringAsFixed(0)}';
  }

  Future<void> _addPayment(BuildContext context, Guest guest) async {
    if (!_isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot add payment while offline'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final result = await showDialog<_PaymentDraft>(
      context: context,
      builder: (context) => const _PaymentDialog(),
    );

    if (result == null || !context.mounted) {
      return;
    }

    final payment = PaymentRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      guestId: guest.id,
      amount: result.amount,
      paidAt: result.paidAt,
      method: result.method.trim(),
      reference:
          result.reference.trim().isEmpty ? null : result.reference.trim(),
    );

    try {
      await widget.controller.addPayment(guest.id, payment);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment recorded')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        setState(() {
          _errorMessage = 'Failed to record payment';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to record payment: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () => _addPayment(context, guest),
            ),
          ),
        );
      }
    }
  }

  Future<void> _deletePayment(
      BuildContext context, Guest guest, PaymentRecord payment) async {
    if (!_isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot delete payment while offline'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete payment'),
        content: Text('Remove payment of ${_formatCurrency(payment.amount)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.delete_outline),
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.of(context).pop(true),
            label: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && context.mounted) {
      try {
        await widget.controller.removePayment(guest.id, payment.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Payment removed')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          setState(() {
            _errorMessage = 'Failed to delete payment';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete payment: ${e.toString()}'),
              backgroundColor: Colors.redAccent,
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: () => _deletePayment(context, guest, payment),
              ),
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteGuest(BuildContext context, Guest guest) async {
    if (!_isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot delete guest while offline'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete guest'),
        content: Text(
          'Are you sure you want to delete ${guest.fullName}? This will also remove all associated documents and payment records.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.delete_outline),
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.of(context).pop(true),
            label: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && context.mounted) {
      try {
        await widget.controller.removeGuest(guest.id);
        if (context.mounted) {
          Navigator.of(context).pop(); // Close the detail sheet
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${guest.fullName} deleted successfully')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          setState(() {
            _errorMessage = 'Failed to delete guest';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete guest: ${e.toString()}'),
              backgroundColor: Colors.redAccent,
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: () => _deleteGuest(context, guest),
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final localizations = MaterialLocalizations.of(context);

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final guest = widget.controller.guestById(widget.guestId);
        if (guest == null) {
          return const SizedBox.shrink();
        }

        final progress = guest.contractProgress(DateTime.now()).clamp(0.0, 1.0);
        final daysRemaining = guest.daysRemaining(DateTime.now());
        final totalPaid = guest.totalPaid;
        final outstanding = guest.outstandingBalance;

        return DraggableScrollableSheet(
          expand: false,
          maxChildSize: 0.95,
          initialChildSize: 0.85,
          minChildSize: 0.5,
          builder: (context, scrollController) {
            return DecoratedBox(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SafeArea(
                top: false,
                child: CustomScrollView(
                  controller: scrollController,
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                          24, 16, 24, mediaQuery.viewInsets.bottom + 24),
                      sliver: SliverList.list(
                        children: [
                          // Network status indicator
                          if (!_isOnline || _errorMessage != null)
                            Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.redAccent.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _isRetrying
                                        ? Icons.refresh
                                        : Icons.cloud_off_outlined,
                                    color: Colors.redAccent,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _errorMessage ??
                                          'You are offline. Edit and delete operations are disabled.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: Colors.redAccent.shade700,
                                          ),
                                    ),
                                  ),
                                  if (!_isRetrying)
                                    TextButton(
                                      onPressed: _retryConnection,
                                      child: const Text('Retry'),
                                    ),
                                  if (_isRetrying)
                                    const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      guest.fullName,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      guest.apartment,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(color: Colors.black87),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: _isOnline
                                    ? 'Edit guest'
                                    : 'Cannot edit while offline',
                                onPressed: _isOnline
                                    ? () {
                                        Navigator.of(context).pop();
                                        widget.onEdit();
                                      }
                                    : null,
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: _isOnline
                                    ? 'Delete guest'
                                    : 'Cannot delete while offline',
                                onPressed: _isOnline
                                    ? () => _deleteGuest(context, guest)
                                    : null,
                                icon: const Icon(Icons.delete_outline),
                                color: _isOnline ? Colors.redAccent : null,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _DetailChip(
                                icon: Icons.phone_outlined,
                                label: guest.phoneNumber,
                                background: const Color(0xFFE6F4EA),
                                iconColor: const Color(0xFF1B998B),
                              ),
                              if (guest.email != null &&
                                  guest.email!.isNotEmpty)
                                _DetailChip(
                                  icon: Icons.email_outlined,
                                  label: guest.email!,
                                  background: const Color(0xFFE9F1FF),
                                  iconColor: const Color(0xFF1D4ED8),
                                ),
                            ],
                          ),
                          if (guest.notes != null &&
                              guest.notes!.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            _SectionHeader(title: 'Notes'),
                            Text(
                              guest.notes!,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                          const SizedBox(height: 24),
                          _SectionHeader(title: 'Contract timeline'),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 10,
                              backgroundColor: Colors.grey.shade200,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${localizations.formatMediumDate(guest.contractStart)} → ${localizations.formatMediumDate(guest.contractEnd)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: Colors.black54),
                              ),
                              Text(
                                '${(progress * 100).toStringAsFixed(0)}% complete',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            daysRemaining >= 0
                                ? 'Lease ends in $daysRemaining day${daysRemaining == 1 ? '' : 's'}'
                                : 'Lease ended ${daysRemaining.abs()} day${daysRemaining == -1 ? '' : 's'} ago',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: Colors.black54),
                          ),
                          const SizedBox(height: 24),
                          _SectionHeader(title: 'Financial summary'),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _SummaryStat(
                                  label: 'Monthly rent',
                                  value: _formatCurrency(guest.monthlyRent),
                                  icon: Icons.payments_outlined,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SummaryStat(
                                  label: 'Security deposit',
                                  value: _formatCurrency(guest.securityDeposit),
                                  icon: Icons.savings_outlined,
                                  iconColor: const Color(0xFF1D4ED8),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _SummaryStat(
                                  label: 'Total paid',
                                  value: _formatCurrency(totalPaid),
                                  icon: Icons.task_alt,
                                  iconColor: const Color(0xFF2D6A4F),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SummaryStat(
                                  label: 'Outstanding balance',
                                  value: _formatCurrency(outstanding),
                                  icon: Icons.warning_amber_rounded,
                                  iconColor: outstanding > 0
                                      ? Colors.redAccent
                                      : const Color(0xFF2D6A4F),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _SectionHeader(
                            title: 'Managed Documents',
                            action: TextButton.icon(
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  builder: (context) => Container(
                                    height: MediaQuery.of(context).size.height *
                                        0.9,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(20)),
                                    ),
                                    child: EntityDocumentSection(
                                      controller: _documentController,
                                      guestId: guest.id,
                                      entityName: guest.fullName,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.folder_outlined),
                              label: const Text('View documents'),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'View and manage documents using the document manager system.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: Colors.black54),
                            ),
                          ),
                          const SizedBox(height: 24),
                          _SectionHeader(
                            title: 'Payment history',
                            action: TextButton.icon(
                              onPressed: _isOnline
                                  ? () => _addPayment(context, guest)
                                  : null,
                              icon: const Icon(Icons.playlist_add),
                              label: const Text('Record payment'),
                            ),
                          ),
                          if (guest.payments.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'No payments recorded yet.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: Colors.black54),
                              ),
                            )
                          else
                            ...guest.payments
                                .map(
                                  (payment) => Card(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    elevation: 0,
                                    color: Colors.grey.shade50,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(16)),
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor:
                                            const Color(0xFFE6F4EA),
                                        child: Icon(Icons.payments_outlined,
                                            color: Colors.green.shade700),
                                      ),
                                      title:
                                          Text(_formatCurrency(payment.amount)),
                                      subtitle: Text(
                                        '${localizations.formatMediumDate(payment.paidAt)} · '
                                        '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(payment.paidAt))}\n'
                                        '${payment.method}${payment.reference != null ? ' · ${payment.reference}' : ''}',
                                      ),
                                      trailing: IconButton(
                                        tooltip: _isOnline
                                            ? 'Delete payment'
                                            : 'Cannot delete while offline',
                                        onPressed: _isOnline
                                            ? () => _deletePayment(
                                                context, guest, payment)
                                            : null,
                                        color:
                                            _isOnline ? Colors.redAccent : null,
                                        icon: const Icon(Icons.delete_outline),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (action != null) action!,
      ],
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({
    required this.icon,
    required this.label,
    required this.background,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}

class _PaymentDialog extends StatefulWidget {
  const _PaymentDialog();

  @override
  State<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<_PaymentDialog> {
  late final TextEditingController _amountController;
  late final TextEditingController _methodController;
  late final TextEditingController _referenceController;
  DateTime _paidAt = DateTime.now();

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _methodController = TextEditingController(text: 'Bank transfer');
    _referenceController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _methodController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _paidAt,
      firstDate: DateTime(DateTime.now().year - 5),
      lastDate: DateTime(DateTime.now().year + 5),
    );
    if (pickedDate == null) {
      return;
    }
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_paidAt),
    );
    if (pickedTime == null) {
      setState(() {
        _paidAt = DateTime(pickedDate.year, pickedDate.month, pickedDate.day,
            _paidAt.hour, _paidAt.minute);
      });
      return;
    }
    setState(() {
      _paidAt = DateTime(pickedDate.year, pickedDate.month, pickedDate.day,
          pickedTime.hour, pickedTime.minute);
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid payment amount.')),
      );
      return;
    }
    Navigator.of(context).pop(
      _PaymentDraft(
        amount: amount,
        paidAt: _paidAt,
        method: _methodController.text,
        reference: _referenceController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    return AlertDialog(
      title: const Text('Record payment'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount (₦)',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an amount';
                }
                final parsed = double.tryParse(value.trim());
                if (parsed == null || parsed <= 0) {
                  return 'Enter a valid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _methodController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Payment method',
                prefixIcon: Icon(Icons.account_balance_wallet_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a payment method';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _referenceController,
              decoration: const InputDecoration(
                labelText: 'Reference (optional)',
                prefixIcon: Icon(Icons.receipt_long_outlined),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: const Text('Payment date & time'),
              subtitle: Text(
                '${localizations.formatMediumDate(_paidAt)} · '
                '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(_paidAt))}',
              ),
              onTap: _pickDate,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _PaymentDraft {
  const _PaymentDraft({
    required this.amount,
    required this.paidAt,
    required this.method,
    required this.reference,
  });

  final double amount;
  final DateTime paidAt;
  final String method;
  final String reference;
}
