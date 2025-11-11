import 'package:flutter/material.dart';

import 'my_apartments_screen.dart';
import 'my_rooms_screen.dart';
import 'my_guests_screen.dart';

void main() {
  runApp(const ApartmentMgmtApp());
}

class ApartmentMgmtApp extends StatelessWidget {
  const ApartmentMgmtApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Apartment Management',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B998B)),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        textTheme: Theme.of(context).textTheme.apply(
              bodyColor: const Color(0xFF1B1F3B),
              displayColor: const Color(0xFF1B1F3B),
            ),
      ),
      home: const ManagementDashboard(),
    );
  }
}

class ManagementDashboard extends StatefulWidget {
  const ManagementDashboard({super.key});

  @override
  State<ManagementDashboard> createState() => _ManagementDashboardState();
}

class _ManagementDashboardState extends State<ManagementDashboard> {
  late final List<_DashboardSection> _sections;
  late final MyApartmentsController _apartmentsController;
  late final MyRoomsController _roomsController;
  late final MyGuestsController _guestsController;

  @override
  void initState() {
    super.initState();
    _apartmentsController = MyApartmentsController(seed: const [
      Apartment(
        id: 'apt-001',
        name: 'Victoria Island Suites',
        address: '12 Admiralty Way, Lekki Phase 1',
        bedrooms: 3,
        monthlyRent: 650000,
        status: ApartmentStatus.occupied,
        notes: 'Renewal due December 15th',
      ),
      Apartment(
        id: 'apt-002',
        name: 'Palm Grove Residences',
        address: '45B Awolowo Road, Ikoyi',
        bedrooms: 2,
        monthlyRent: 450000,
        status: ApartmentStatus.available,
        notes: 'Schedule viewing with potential tenant',
      ),
      Apartment(
        id: 'apt-003',
        name: 'Harbour View Loft',
        address: '8 Marina Street, Oniru Estate',
        bedrooms: 1,
        monthlyRent: 320000,
        status: ApartmentStatus.maintenance,
        notes: 'Deep cleaning in progress',
      ),
    ]);
    _roomsController = MyRoomsController(seed: const [
      Room(
        id: 'room-101',
        name: 'Executive Suite 101',
        floor: '10',
        capacity: 2,
        nightlyRate: 95000,
        status: RoomStatus.occupied,
        notes: 'VIP guest checkout on Friday',
      ),
      Room(
        id: 'room-205',
        name: 'Deluxe Room 205',
        floor: '12',
        capacity: 3,
        nightlyRate: 62000,
        status: RoomStatus.ready,
        notes: 'Welcome basket prepared',
      ),
      Room(
        id: 'room-308',
        name: 'Standard Room 308',
        floor: 'Executive Wing',
        capacity: 1,
        nightlyRate: 45000,
        status: RoomStatus.cleaning,
        notes: 'Deep clean scheduled 3 PM',
      ),
    ]);
    _guestsController = MyGuestsController(seed: [
      Guest(
        id: 'guest-001',
        fullName: 'Amina Yusuf',
        apartment: 'Victoria Island Suites',
        phoneNumber: '+234 803 123 4567',
        email: 'amina.yusuf@example.com',
        contractStart: DateTime.now().subtract(const Duration(days: 120)),
        contractEnd: DateTime.now().add(const Duration(days: 245)),
        monthlyRent: 650000,
        securityDeposit: 650000,
        documents: [
          GuestDocument(
            id: 'doc-001',
            title: 'Signed tenancy agreement',
            uploadedAt: DateTime.now().subtract(Duration(days: 120)),
            fileName: 'signed-tenancy-agreement.pdf',
            fileExtension: 'pdf',
            fileSize: 256000,
            note: 'Expires with contract',
          ),
        ],
        payments: [
          PaymentRecord(
            id: 'pay-001',
            amount: 650000,
            paidAt: DateTime.now().subtract(Duration(days: 30)),
            method: 'Bank transfer',
            reference: 'INV-0123',
          ),
        ],
        notes: 'Prefers monthly reminders via WhatsApp.',
      ),
      Guest(
        id: 'guest-002',
        fullName: 'John Obi',
        apartment: 'Palm Grove Residences',
        phoneNumber: '+234 809 555 2211',
        contractStart: DateTime.now().subtract(const Duration(days: 280)),
        contractEnd: DateTime.now().add(const Duration(days: 80)),
        monthlyRent: 450000,
        securityDeposit: 450000,
        documents: const [],
        payments: [
          PaymentRecord(
            id: 'pay-002',
            amount: 450000,
            paidAt: DateTime.now().subtract(Duration(days: 20)),
            method: 'POS payment',
          ),
        ],
        notes: 'Has outstanding utility bills to settle.',
      ),
    ]);

    _sections = [
      _DashboardSection(
        title: 'My Apartments',
        description: 'Manage units, lease terms, and availability.',
        icon: Icons.apartment,
        gradient: const [Color(0xFF1B998B), Color(0xFF38B000)],
      ),
      _DashboardSection(
        title: 'My Guests',
        description: 'Track stays, check-ins, and communication.',
        icon: Icons.people_alt,
        gradient: const [Color(0xFF845EF7), Color(0xFF5A4AE3)],
      ),
      _DashboardSection(
        title: 'My Rooms',
        description: 'Monitor room readiness and assignments.',
        icon: Icons.meeting_room,
        gradient: const [Color(0xFFFF6B6B), Color(0xFFF06595)],
      ),
      _DashboardSection(
        title: 'Expenses Report',
        description: 'View spending trends and payable reminders.',
        icon: Icons.receipt_long,
        gradient: const [Color(0xFFFAA307), Color(0xFFF77F00)],
      ),
      _DashboardSection(
        title: 'Document Manager',
        description: 'Store and share leases, IDs, and invoices.',
        icon: Icons.folder_shared,
        gradient: const [Color(0xFF4CC9F0), Color(0xFF4361EE)],
      ),
    ];
  }

  void _handleSectionTap(_DashboardSection section) {
    if (section.title == 'My Apartments') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MyApartmentsScreen(controller: _apartmentsController),
        ),
      );
      return;
    }

    if (section.title == 'My Rooms') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MyRoomsScreen(controller: _roomsController),
        ),
      );
      return;
    }

    if (section.title == 'My Guests') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MyGuestsScreen(controller: _guestsController),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${section.title} – coming soon'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  void dispose() {
    _apartmentsController.dispose();
    _roomsController.dispose();
    _guestsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;

    final int crossAxisCount = width >= 1200
        ? 4
        : width >= 900
            ? 3
            : width >= 600
                ? 2
                : 1;
    final double horizontalPadding = width < 600 ? 16 : 20;
    final double crossAxisSpacing = crossAxisCount == 1 ? 0 : 16;
    const double mainAxisSpacing = 16;

    double availableWidth = width - (horizontalPadding * 2);
    if (availableWidth <= 0) {
      availableWidth = width;
    }

    final double totalSpacing = crossAxisSpacing * (crossAxisCount - 1);
    double cardWidth = (availableWidth - totalSpacing) / crossAxisCount;
    if (cardWidth <= 0) {
      cardWidth = width / crossAxisCount;
    }

    final double desiredHeight = crossAxisCount == 1
        ? 260
        : crossAxisCount == 2
            ? 240
            : 220;

    double childAspectRatio = cardWidth / desiredHeight;
    if (childAspectRatio < 0.85) {
      childAspectRatio = 0.85;
    } else if (childAspectRatio > 1.35) {
      childAspectRatio = 1.35;
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _DashboardHeader(sections: _sections),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 12,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: mainAxisSpacing,
                  crossAxisSpacing: crossAxisSpacing,
                  childAspectRatio: childAspectRatio,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _DashboardCard(
                    section: _sections[index],
                    index: index,
                    onTap: () => _handleSectionTap(_sections[index]),
                  ),
                  childCount: _sections.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.sections});

  final List<_DashboardSection> sections;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, (1 - value) * 16),
                  child: child,
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ZAM - Apps',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Monitor everything from apartments and guests to financial health in one glance.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.black.withOpacity(0.6),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _QuickStatsRow(totalSections: sections.length),
        ],
      ),
    );
  }
}

class _QuickStatsRow extends StatelessWidget {
  const _QuickStatsRow({required this.totalSections});

  final int totalSections;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutExpo,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(
            scale: 0.98 + (value * 0.02),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 18,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final statChips = [
              _StatChip(
                label: 'Active Sections',
                value: '$totalSections',
                icon: Icons.dashboard_customize,
                background: const Color(0xFFEEFCEF),
                iconColor: const Color(0xFF2D6A4F),
              ),
              _StatChip(
                label: 'New Alerts',
                value: '3',
                icon: Icons.notifications_active,
                background: const Color(0xFFFFF4E6),
                iconColor: const Color(0xFFD97706),
              ),
              _StatChip(
                label: 'Occupancy',
                value: '92%',
                icon: Icons.trending_up,
                background: const Color(0xFFE9F1FF),
                iconColor: const Color(0xFF1D4ED8),
              ),
            ];

            final maxWidth = constraints.maxWidth;

            if (maxWidth >= 720) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: statChips[0]),
                  const SizedBox(width: 16),
                  Expanded(child: statChips[1]),
                  const SizedBox(width: 16),
                  Expanded(child: statChips[2]),
                ],
              );
            }

            if (maxWidth >= 480) {
              final double itemWidth = (maxWidth - 16) / 2;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: statChips
                    .map(
                      (chip) => SizedBox(
                        width: itemWidth,
                        child: chip,
                      ),
                    )
                    .toList(),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < statChips.length; i++) ...[
                  SizedBox(width: double.infinity, child: statChips[i]),
                  if (i != statChips.length - 1) const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.background,
    required this.iconColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color background;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, size: 22, color: iconColor),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: textTheme.labelSmall?.copyWith(color: Colors.black54),
            ),
            Text(
              value,
              style:
                  textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ],
    );
  }
}

class _DashboardCard extends StatefulWidget {
  const _DashboardCard({
    required this.section,
    required this.index,
    required this.onTap,
  });

  final _DashboardSection section;
  final int index;
  final VoidCallback onTap;

  @override
  State<_DashboardCard> createState() => _DashboardCardState();
}

class _DashboardCardState extends State<_DashboardCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    Future<void>.delayed(Duration(milliseconds: 120 * widget.index), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    setState(() => _pressed = true);
  }

  void _handleTapCancel() {
    setState(() => _pressed = false);
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.section;
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: GestureDetector(
            onTapDown: _handleTapDown,
            onTapCancel: _handleTapCancel,
            onTapUp: _handleTapUp,
            onTap: widget.onTap,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: section.gradient.last.withOpacity(0.22),
                    blurRadius: 22,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    colors: section.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          section.icon,
                          size: 26,
                          color: section.gradient.last,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        section.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        section.description,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.85),
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardSection {
  const _DashboardSection({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
  });

  final String title;
  final String description;
  final IconData icon;
  final List<Color> gradient;
}
