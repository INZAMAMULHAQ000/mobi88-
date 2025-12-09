import 'package:flutter/material.dart';
import 'models/guest.dart';
import 'models/room.dart';
import 'models/apartment.dart';
import 'controllers/guest_controller.dart';
import 'my_guests_screen.dart';

class RoomGuestsScreen extends StatefulWidget {
  const RoomGuestsScreen({
    super.key,
    required this.controller,
    required this.roomId,
    required this.room,
    required this.apartment,
  });

  final GuestController controller;
  final String roomId;
  final Room room;
  final Apartment apartment;

  @override
  State<RoomGuestsScreen> createState() => _RoomGuestsScreenState();
}

class _RoomGuestsScreenState extends State<RoomGuestsScreen> {
  Future<void> _openCreateGuestSheet() async {
    final draft = await showModalBottomSheet<_GuestDraft>(
      context: context,
      isScrollControlled: true,
      builder: (context) => GuestFormSheet(
        initialDraft: _GuestDraft(
          fullName: '',
          phoneNumber: '',
          email: '',
          contractStart: DateTime.now(),
          contractEnd: DateTime.now().add(const Duration(days: 365)),
          monthlyRent: 0,
          securityDeposit: 0,
          notes: '',
        ),
        prefilledApartmentId: widget.apartment.id,
        prefilledRoomId: widget.room.id,
        lockApartmentRoom: true,
      ),
    );

    if (draft == null || !mounted) {
      return;
    }

    final guest = Guest(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      fullName: draft.fullName.trim(),
      apartment: widget.apartment.name, // For compatibility
      apartmentId: widget.apartment.id,
      roomId: widget.room.id,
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

    await widget.controller.createGuest(guest);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Guest added')),
      );
    }
  }

  Future<void> _openGuestDetails(Guest guest) async {
    // Navigate to main guests module with guest details
    if (!mounted) return;

    // Create a MyGuestsController instance for the guest details sheet
    final guestsController = MyGuestsController();

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (context) => GuestDetailsSheet(
          controller: guestsController,
          guestId: guest.id,
          onEdit: () {
            // Close the details sheet and navigate back
            Navigator.of(context).pop();
            // The edit functionality will be handled by the main guests screen
          },
        ),
      );
    } finally {
      // Dispose the controller after the sheet is closed
      guestsController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.room.name),
            Text(
              widget.apartment.name,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.black54,
                  ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateGuestSheet,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add guest'),
      ),
      body: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          // Filter guests by room ID
          final guests = widget.controller.getGuestsForRoom(widget.roomId);

          if (guests.isEmpty) {
            return _EmptyGuestsPlaceholder(
              roomName: widget.room.name,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            itemCount: guests.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final guest = guests[index];
              return _GuestCard(
                guest: guest,
                onTap: () => _openGuestDetails(guest),
              );
            },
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
  });

  final Guest guest;
  final VoidCallback onTap;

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
              Text(
                guest.fullName,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.phone_outlined,
                      size: 18, color: Colors.black54),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      guest.phoneNumber,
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
              color: (iconColor ?? theme.colorScheme.primary).withValues(alpha: 0.15),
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
    required this.roomName,
  });

  final String roomName;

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
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.people_alt_outlined,
                  size: 48, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 24),
            Text(
              'No guests in $roomName',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              'Tap the "Add guest" button to assign a guest to this room.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(color: Colors.black54),
            ),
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
                widget.initialDraft.fullName.isEmpty ? 'Add guest' : 'Edit guest',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (hasContext && isLocked) ...[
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
                        child: Text(
                          '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                        ),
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
                        child: Text(
                          '${_endDate.day}/${_endDate.month}/${_endDate.year}',
                        ),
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
                      child: Text(
                        widget.initialDraft.fullName.isEmpty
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

class _GuestDraft {
  const _GuestDraft({
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.contractStart,
    required this.contractEnd,
    required this.monthlyRent,
    required this.securityDeposit,
    required this.notes,
  });

  final String fullName;
  final String phoneNumber;
  final String email;
  final DateTime contractStart;
  final DateTime contractEnd;
  final double monthlyRent;
  final double securityDeposit;
  final String notes;
}
