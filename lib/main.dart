import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'package:firebase_core/firebase_core.dart';

import 'my_apartments_screen.dart';
import 'my_rooms_screen.dart';
import 'my_guests_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ApartmentMgmtApp());
}

class ApartmentMgmtApp extends StatelessWidget {
  const ApartmentMgmtApp({super.key, this.apartmentsRepository});

  final ApartmentsRepository? apartmentsRepository;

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
      home: ManagementDashboard(apartmentsRepository: apartmentsRepository),
    );
  }
}

class ManagementDashboard extends StatefulWidget {
  const ManagementDashboard({super.key, this.apartmentsRepository});

  final ApartmentsRepository? apartmentsRepository;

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
    _apartmentsController = MyApartmentsController(
      seed: const [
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
      ],
      repository: widget.apartmentsRepository,
    );
    _roomsController = MyRoomsController(
      seed: const [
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
      ],
    );
    _guestsController = MyGuestsController(
      seed: [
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
      ],
    );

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
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF030617),
              Color(0xFF0D1630),
              Color(0xFF111A3A),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              const _AuroraBackground(),
              CustomScrollView(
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
            ],
          ),
        ),
      ),
    );
  }
}

class _AuroraBackground extends StatelessWidget {
  const _AuroraBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: const [
          Positioned(
            top: -80,
            left: -40,
            child: _GlowCircle(
              diameter: 220,
              opacity: 0.9,
              colors: [Color(0xFF5EFCE8), Color(0xFF736EFE)],
            ),
          ),
          Positioned(
            top: 180,
            right: -60,
            child: _GlowCircle(
              diameter: 260,
              opacity: 0.75,
              colors: [Color(0xFFFFA8C5), Color(0xFF7A5AF8)],
            ),
          ),
          Positioned(
            bottom: -90,
            left: 30,
            child: _GlowCircle(
              diameter: 300,
              opacity: 0.5,
              colors: [Color(0xFF45C4B0), Color(0xFF2E8BC0)],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({
    required this.diameter,
    required this.colors,
    this.opacity = 1,
  });

  final double diameter;
  final List<Color> colors;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.last.withOpacity(0.45),
              blurRadius: diameter * 0.45,
              spreadRadius: diameter * 0.12,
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
            child: _HeroHeader(sections: sections),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, (1 - value) * 16),
                  child: child,
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          _QuickStatsRow(totalSections: sections.length),
        ],
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({required this.sections});

  final List<_DashboardSection> sections;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B3DFF).withOpacity(0.35),
            blurRadius: 45,
            offset: const Offset(0, 25),
          ),
        ],
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2E1B8C),
            Color(0xFF6C33D1),
            Color(0xFFFA709A),
          ],
        ),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -10,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.2),
                ),
              ),
            ),
            Positioned(
              bottom: -80,
              left: -20,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.12),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ZAM - Apps',
                    style: textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Monitor apartments, guests, rooms, and finances in a single glossy control room.',
                    style: textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _InfoHighlightBadge(
                        icon: Icons.dashboard_customize,
                        label: 'Active modules',
                        value: '${sections.length} sections',
                      ),
                      const _InfoHighlightBadge(
                        icon: Icons.flash_on,
                        label: 'Priority alerts',
                        value: '3 new',
                      ),
                      const _InfoHighlightBadge(
                        icon: Icons.auto_graph,
                        label: 'Uptime score',
                        value: '99.2%',
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Wrap(
                    spacing: 14,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: () {},
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF2E1B8C),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 14,
                          ),
                        ),
                        icon: const Icon(Icons.explore),
                        label: const Text('Explore workspace'),
                      ),
                      TextButton.icon(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          textStyle: textTheme.titleMedium,
                        ),
                        icon: const Icon(Icons.play_circle_outline),
                        label: const Text('Watch quick tour'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoHighlightBadge extends StatelessWidget {
  const _InfoHighlightBadge({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.18),
        border: Border.all(color: Colors.white.withOpacity(0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
              Text(
                value,
                style: textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withOpacity(0.25)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withOpacity(0.22),
                  Colors.white.withOpacity(0.08),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 28,
                  offset: const Offset(0, 18),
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
              style: textTheme.labelSmall?.copyWith(color: Colors.white70),
            ),
            Text(
              value,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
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
                  border: Border.all(
                    color: Colors.white.withOpacity(0.12),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    children: [
                      Positioned(
                        top: -50,
                        right: -20,
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.18),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -80,
                        left: -20,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withOpacity(0.15),
                                Colors.white.withOpacity(0.02),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                        ),
                      ),
                      Padding(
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
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              section.description,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Colors.white.withOpacity(0.85),
                                  ),
                            ),
                          ],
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
