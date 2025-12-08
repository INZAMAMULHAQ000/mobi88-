import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';
import 'models/guest.dart';
import 'models/apartment.dart';
import 'models/room.dart';
import 'repositories/data_repository.dart';
import 'controllers/document_controller.dart' as doc_mgr;
import 'widgets/entity_document_section.dart';
const List<String> _allowedDocumentExtensions = [
  'pdf',
  'doc',
  'docx',
  'txt',
  'jpg',
  'jpeg',
  'png',
  'gif',
  'heic',
  'mp4',
  'mov',
  'avi',
  'mkv',
  'mp3',
  'wav',
  'aac',
  'ogg',
];

String _humanReadableFileSize(int bytes) {
  const units = ['B', 'KB', 'MB', 'GB'];
  var size = bytes.toDouble();
  var unitIndex = 0;
  while (size >= 1024 && unitIndex < units.length - 1) {
    size /= 1024;
    unitIndex += 1;
  }
  final display =
      size % 1 == 0 ? size.toStringAsFixed(0) : size.toStringAsFixed(1);
  return '$display ${units[unitIndex]}';
}

({IconData icon, Color accent, Color background}) _documentIconStyle(
    String extension) {
  final lower = extension.toLowerCase();
  switch (lower) {
    case 'pdf':
      return (
        icon: Icons.picture_as_pdf_outlined,
        accent: const Color(0xFFCC2936),
        background: const Color(0xFFFFE5E7),
      );
    case 'jpg':
    case 'jpeg':
    case 'png':
    case 'gif':
    case 'heic':
      return (
        icon: Icons.image_outlined,
        accent: const Color(0xFF2563EB),
        background: const Color(0xFFE8EDFF),
      );
    case 'mp4':
    case 'mov':
    case 'avi':
    case 'mkv':
      return (
        icon: Icons.movie_outlined,
        accent: const Color(0xFFEA580C),
        background: const Color(0xFFFFEDD5),
      );
    case 'mp3':
    case 'wav':
    case 'aac':
    case 'ogg':
      return (
        icon: Icons.audiotrack_outlined,
        accent: const Color(0xFF7C3AED),
        background: const Color(0xFFEDE9FE),
      );
    case 'doc':
    case 'docx':
      return (
        icon: Icons.description_outlined,
        accent: const Color(0xFF1B998B),
        background: const Color(0xFFE6F4F1),
      );
    case 'txt':
      return (
        icon: Icons.note_outlined,
        accent: const Color(0xFF6366F1),
        background: const Color(0xFFE8E9FF),
      );
    default:
      return (
        icon: Icons.attach_file_outlined,
        accent: const Color(0xFF4B5563),
        background: const Color(0xFFE5E7EB),
      );
  }
}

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
      'apartment': guest.apartment,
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
    if (_selectedApartmentFilter != null && _selectedApartmentFilter!.isNotEmpty) {
      filtered = filtered.where((guest) => guest.apartmentId == _selectedApartmentFilter).toList();
    }

    // Apply room filter
    if (_selectedRoomFilter != null && _selectedRoomFilter!.isNotEmpty) {
      filtered = filtered.where((guest) => guest.roomId == _selectedRoomFilter).toList();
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
    final hasActiveFilters = _selectedApartmentFilter != null || _selectedRoomFilter != null;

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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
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
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedApartmentFilter,
                            decoration: const InputDecoration(
                              labelText: 'Apartment',
                              prefixIcon: Icon(Icons.apartment_outlined),
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            items: [
                              const DropdownMenuItem<String>(
                                value: null,
                                child: Text('All apartments'),
                              ),
                              ...apartments.map((apt) => DropdownMenuItem<String>(
                                    value: apt.id,
                                    child: Text(apt.name),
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedRoomFilter,
                            decoration: const InputDecoration(
                              labelText: 'Room',
                              prefixIcon: Icon(Icons.meeting_room_outlined),
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            items: [
                              const DropdownMenuItem<String>(
                                value: null,
                                child: Text('All rooms'),
                              ),
                              ...rooms
                                  .where((room) =>
                                      _selectedApartmentFilter == null ||
                                      room.apartmentId == _selectedApartmentFilter)
                                  .map((room) => DropdownMenuItem<String>(
                                        value: room.id,
                                        child: Text(room.name),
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
                        separatorBuilder: (context, index) => const SizedBox(height: 16),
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

  final _formKey = GlobalKey<FormState>();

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

    if (!Navigator.of(context).canPop()) {
      return;
    }

    Navigator.of(context).pop(
      _GuestDraft(
        fullName: _nameController.text,
        apartment: _apartmentController.text,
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
    final hasContext = widget.prefilledApartmentId != null && widget.prefilledRoomId != null;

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
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
              TextFormField(
                controller: _apartmentController,
                textCapitalization: TextCapitalization.words,
                enabled: !isLocked,
                decoration: InputDecoration(
                  labelText: 'Apartment or unit',
                  prefixIcon: const Icon(Icons.apartment_outlined),
                  suffixIcon: isLocked ? const Icon(Icons.lock_outline, size: 18) : null,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter the unit name or number';
                  }
                  return null;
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
                        if (parsed == null || parsed < 0) {
                          return 'Enter a valid amount';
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

  @override
  void initState() {
    super.initState();
    _documentController = doc_mgr.DocumentController();
  }

  @override
  void dispose() {
    _documentController.dispose();
    super.dispose();
  }

  String _formatCurrency(double value) {
    final hasCents = (value - value.truncateToDouble()).abs() > 0.001;
    return '₦${hasCents ? value.toStringAsFixed(2) : value.toStringAsFixed(0)}';
  }

  Future<void> _addDocument(BuildContext context, Guest guest) async {
    final result = await showDialog<_DocumentDraft>(
      context: context,
      builder: (context) => const _DocumentDialog(),
    );

    if (result == null || !context.mounted) {
      return;
    }

    if (!result.hasAttachment) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a document file to upload.')),
      );
      return;
    }

    final document = GuestDocument(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: result.title.trim(),
      uploadedAt: DateTime.now(),
      fileName: result.fileName!,
      fileExtension: result.fileExtension!,
      fileSize: result.fileSize!,
      fileBytes: result.fileBytes,
      filePath: result.filePath,
      note: result.note.trim().isEmpty ? null : result.note.trim(),
    );

    widget.controller.addDocument(guest.id, document);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Document added')),
    );
  }

  Future<void> _editDocument(
      BuildContext context, Guest guest, GuestDocument document) async {
    final result = await showDialog<_DocumentDraft>(
      context: context,
      builder: (context) => _DocumentDialog(initialDocument: document),
    );

    if (result == null || !context.mounted) {
      return;
    }

    final updated = document.copyWith(
      title: result.title.trim(),
      note: result.note.trim().isEmpty ? null : result.note.trim(),
      fileName: result.hasAttachment ? result.fileName : null,
      fileExtension: result.hasAttachment ? result.fileExtension : null,
      fileSize: result.hasAttachment ? result.fileSize : null,
      fileBytes: result.hasAttachment ? result.fileBytes : null,
      filePath: result.hasAttachment ? result.filePath : null,
    );

    widget.controller.updateDocument(guest.id, document.id, updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Document updated')),
    );
  }

  Future<void> _deleteDocument(
      BuildContext context, Guest guest, GuestDocument document) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete document'),
        content: Text('Are you sure you want to delete "${document.title}"?'),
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
      widget.controller.removeDocument(guest.id, document.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Document removed')),
      );
    }
  }

  Future<void> _viewDocument(
      BuildContext context, GuestDocument document) async {
    if (!context.mounted) {
      return;
    }

    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Document preview is not supported on web yet.')),
      );
      return;
    }

    try {
      final existingPath = document.filePath;
      if (existingPath != null && existingPath.isNotEmpty) {
        final existingFile = File(existingPath);
        if (await existingFile.exists()) {
          final result = await OpenFilex.open(existingFile.path);
          if (result.type != ResultType.done && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text(
                      'Could not open file: ${result.message ?? 'Unknown error'}')),
            );
          }
          return;
        }
      }

      final fileBytes = document.fileBytes;
      if (fileBytes == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Document file is not available. Try re-uploading it.')),
        );
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final sanitizedName =
          document.fileName.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');
      final tempFile = File('${tempDir.path}/${document.id}_$sanitizedName');
      await tempFile.writeAsBytes(fileBytes, flush: true);

      final result = await OpenFilex.open(tempFile.path);
      if (result.type != ResultType.done && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Could not open file: ${result.message ?? 'Unknown error'}')),
        );
      }
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open document: $error')),
      );
    }
  }

  Future<void> _addPayment(BuildContext context, Guest guest) async {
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

    widget.controller.addPayment(guest.id, payment);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Payment recorded')),
    );
  }

  Future<void> _deletePayment(
      BuildContext context, Guest guest, PaymentRecord payment) async {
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
      widget.controller.removePayment(guest.id, payment.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment removed')),
      );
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
                                tooltip: 'Edit guest',
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  widget.onEdit();
                                },
                                icon: const Icon(Icons.edit_outlined),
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
                            title: 'Documents',
                            action: TextButton.icon(
                              onPressed: () => _addDocument(context, guest),
                              icon: const Icon(Icons.upload_file_outlined),
                              label: const Text('Add document'),
                            ),
                          ),
                          if (guest.documents.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'No documents uploaded yet.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: Colors.black54),
                              ),
                            )
                          else
                            ...guest.documents.map(
                              (document) {
                                final style =
                                    _documentIconStyle(document.fileExtension);
                                final uploadedAtLabel =
                                    '${localizations.formatMediumDate(document.uploadedAt)} · '
                                    '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(document.uploadedAt))}';
                                final fileDetails =
                                    '${document.fileName} · ${_humanReadableFileSize(document.fileSize)}';
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  elevation: 0,
                                  color: Colors.grey.shade50,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16)),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 12),
                                    leading: CircleAvatar(
                                      backgroundColor: style.background,
                                      child:
                                          Icon(style.icon, color: style.accent),
                                    ),
                                    title: Text(document.title),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(fileDetails),
                                        Text(uploadedAtLabel),
                                        if (document.note != null &&
                                            document.note!.isNotEmpty)
                                          Text(document.note!),
                                      ],
                                    ),
                                    onTap: () =>
                                        _viewDocument(context, document),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'View',
                                          onPressed: () =>
                                              _viewDocument(context, document),
                                          icon: const Icon(
                                              Icons.visibility_outlined),
                                        ),
                                        IconButton(
                                          tooltip: 'Edit',
                                          onPressed: () => _editDocument(
                                              context, guest, document),
                                          icon: const Icon(Icons.edit_outlined),
                                        ),
                                        IconButton(
                                          tooltip: 'Delete',
                                          color: Colors.redAccent,
                                          onPressed: () => _deleteDocument(
                                              context, guest, document),
                                          icon:
                                              const Icon(Icons.delete_outline),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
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
                                    height: MediaQuery.of(context).size.height * 0.9,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                              onPressed: () => _addPayment(context, guest),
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
                                        tooltip: 'Delete payment',
                                        onPressed: () => _deletePayment(
                                            context, guest, payment),
                                        color: Colors.redAccent,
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

class _DocumentDialog extends StatefulWidget {
  const _DocumentDialog({this.initialDocument});

  final GuestDocument? initialDocument;

  @override
  State<_DocumentDialog> createState() => _DocumentDialogState();
}

class _DocumentDialogState extends State<_DocumentDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  final _formKey = GlobalKey<FormState>();
  String? _fileName;
  String? _fileExtension;
  int? _fileSize;
  Uint8List? _fileBytes;
  String? _filePath;

  bool get _hasNewFile {
    return _fileName != null &&
        _fileExtension != null &&
        _fileSize != null &&
        (_fileBytes != null || _filePath != null);
  }

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.initialDocument?.title ?? '');
    _noteController =
        TextEditingController(text: widget.initialDocument?.note ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final trimmedTitle = _titleController.text.trim();
    final trimmedNote = _noteController.text.trim();

    if (widget.initialDocument == null && !_hasNewFile) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a document file to upload.')),
      );
      return;
    }

    Navigator.of(context).pop(
      _DocumentDraft(
        title: trimmedTitle,
        note: trimmedNote,
        fileName: _fileName,
        fileExtension: _fileExtension,
        fileSize: _fileSize,
        fileBytes: _fileBytes,
        filePath: _filePath,
      ),
    );
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _allowedDocumentExtensions,
      withData: true,
    );

    if (result == null) {
      return;
    }

    final picked = result.files.single;
    final extension = picked.extension?.toLowerCase();

    if (extension == null || !_allowedDocumentExtensions.contains(extension)) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unsupported file type selected.')),
      );
      return;
    }

    setState(() {
      _fileName = picked.name;
      _fileExtension = extension;
      _fileSize = picked.size;
      _fileBytes = picked.bytes;
      _filePath = picked.path;
      if (_titleController.text.trim().isEmpty) {
        final baseName = picked.name.replaceAll(RegExp(r'\.[^\.]+$'), '');
        _titleController.text = baseName;
      }
    });
  }

  void _clearSelectedFile() {
    setState(() {
      _fileName = null;
      _fileExtension = null;
      _fileSize = null;
      _fileBytes = null;
      _filePath = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final existingDocument = widget.initialDocument;
    final previewExtension =
        _hasNewFile ? _fileExtension : existingDocument?.fileExtension;
    final previewFileName =
        _hasNewFile ? _fileName : existingDocument?.fileName;
    final previewFileSize =
        _hasNewFile ? _fileSize : existingDocument?.fileSize;
    final previewStyle =
        previewExtension != null ? _documentIconStyle(previewExtension) : null;

    return AlertDialog(
      title: Text(existingDocument == null ? 'Add document' : 'Edit document'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Document name',
                prefixIcon: Icon(Icons.description_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              maxLines: 3,
              minLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.edit_note_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: _pickFile,
                  icon: const Icon(Icons.upload_file_outlined),
                  label: const Text('Upload file'),
                ),
                if (previewFileName != null &&
                    previewFileSize != null &&
                    previewStyle != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        backgroundColor: previewStyle.background,
                        child:
                            Icon(previewStyle.icon, color: previewStyle.accent),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              previewFileName,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _humanReadableFileSize(previewFileSize),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.black54),
                            ),
                            if (!_hasNewFile && existingDocument != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  'Current file will be kept unless you upload a new one.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: Colors.black45,
                                          fontStyle: FontStyle.italic),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (_hasNewFile)
                        IconButton(
                          tooltip: 'Remove selected file',
                          onPressed: _clearSelectedFile,
                          icon: const Icon(Icons.close),
                        ),
                    ],
                  ),
                ],
              ],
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
          child: Text(existingDocument == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}

class _DocumentDraft {
  const _DocumentDraft({
    required this.title,
    required this.note,
    this.fileName,
    this.fileExtension,
    this.fileSize,
    this.fileBytes,
    this.filePath,
  });

  final String title;
  final String note;
  final String? fileName;
  final String? fileExtension;
  final int? fileSize;
  final Uint8List? fileBytes;
  final String? filePath;

  bool get hasAttachment {
    return fileName != null &&
        fileExtension != null &&
        fileSize != null &&
        (fileBytes != null || filePath != null);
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
