import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

import '../main.dart';
import '../models/booking_model.dart';
import '../services/booking_service.dart';
import '../theme/app_theme.dart';
import 'layanan_screen.dart';
import 'riwayat_booking_screen.dart';
import 'service_motor_screen.dart';
import 'ganti_oli_screen.dart';
import 'tune_up_screen.dart';
import 'ban_cvt_screen.dart';
import 'toko_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color teal = RwsTheme.teal;

  final BookingService _bookingService = BookingService();
  final PageController _promoController = PageController(
    viewportFraction: 0.92,
  );
  Timer? _promoTimer;
  int _promoIndex = 0;

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;
  Color get mutedTextColor => RwsTheme.mutedColor(context);
  Color get brandTextColor => RwsTheme.brandTextColor(context);
  Color get borderColor => RwsTheme.borderColor(context);
  User? get currentUser => FirebaseAuth.instance.currentUser;

  String get userName {
    final name = currentUser?.displayName;
    if (name != null && name.trim().isNotEmpty) {
      return name.trim().split(' ').first;
    }

    final email = currentUser?.email;
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }

    return 'Pengguna';
  }

  @override
  void initState() {
    super.initState();
    _promoTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_promoController.hasClients) return;
      final next = (_promoIndex + 1) % 3;
      _promoController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _promoTimer?.cancel();
    _promoController.dispose();
    super.dispose();
  }

  // NAVIGASI

  void _switchTab(int index) {
    RwsRacingApp.homeTabNotifier.value = index;
  }

  void _openServiceMotor() {
    Navigator.push(context, rwsPageRoute(const ServiceMotorScreen()));
  }

  void _openGantiOli() {
    Navigator.push(context, rwsPageRoute(const GantiOliScreen()));
  }

  void _openTuneUp() {
    Navigator.push(context, rwsPageRoute(const TuneUpScreen()));
  }

  void _openBanCvt() {
    Navigator.push(context, rwsPageRoute(const BanCvtScreen()));
  }

  void _showProductPreview(String name, String price, String description) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: mutedTextColor.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(ctx).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  price,
                  style: TextStyle(
                    color: brandTextColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  description,
                  style: TextStyle(color: mutedTextColor, height: 1.5),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _switchTab(3);
                    },
                    icon: const Icon(Icons.storefront_rounded, size: 18),
                    label: const Text('Lihat Produk di Toko'),
                    style: FilledButton.styleFrom(
                      backgroundColor: teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showNotificationsSheet(List<BookingModel> bookings) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final textColor = Theme.of(ctx).colorScheme.onSurface;
        final muted = RwsTheme.mutedColor(ctx);
        final latest = bookings.take(4).toList();

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: muted.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.notifications_active_rounded, color: teal),
                    const SizedBox(width: 10),
                    Text(
                      'Notifikasi & Aktivitas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (latest.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: RwsTheme.inputFillColor(ctx),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: RwsTheme.borderColor(ctx)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.celebration_rounded, color: teal),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Selamat Datang di RWS Racing!',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Belum ada jadwal servis aktif. Yuk booking servis pertamamu!',
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...latest.map((b) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: RwsTheme.inputFillColor(ctx),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: RwsTheme.borderColor(ctx)),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          _switchTab(2);
                        },
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: teal.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.event_available_rounded,
                                color: teal,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${b.namaLayanan} • ${b.status.label}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                      color: textColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${b.tanggalBooking} jam ${b.jamBooking} (${b.kendaraan.ringkasan})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: muted,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Keluar dari akun?',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: const Text(
          'Anda perlu login kembali untuk menggunakan layanan RWS Racing.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Batal', style: TextStyle(color: mutedTextColor)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: teal,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 12),
              Text('Sedang keluar...'),
            ],
          ),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      RwsRacingApp.homeTabNotifier.value = 0;
      await FirebaseAuth.instance.signOut();
    }
  }

  // BUILD

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: RwsRacingApp.homeTabNotifier,
      builder: (context, currentIndex, child) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          endDrawer: _buildDrawer(),
          body: IndexedStack(
            index: currentIndex,
            children: [
              _buildHomeTab(),
              const LayananScreen(showBackButton: false),
              const RiwayatBookingScreen(showBackButton: false),
              const TokoScreen(showBackButton: false),
            ],
          ),
          bottomNavigationBar: _buildBottomNav(currentIndex),
        );
      },
    );
  }

  Widget _buildBottomNav(int currentIndex) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: borderColor)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDarkMode ? 0.25 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: _switchTab,
        backgroundColor: Theme.of(context).cardColor,
        indicatorColor: teal.withValues(alpha: isDarkMode ? 0.28 : 0.14),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 66,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: mutedTextColor),
            selectedIcon: Icon(Icons.home_rounded, color: brandTextColor),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_circle_outlined, color: mutedTextColor),
            selectedIcon: Icon(
              Icons.build_circle_rounded,
              color: brandTextColor,
            ),
            label: 'Layanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined, color: mutedTextColor),
            selectedIcon: Icon(
              Icons.receipt_long_rounded,
              color: brandTextColor,
            ),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined, color: mutedTextColor),
            selectedIcon: Icon(Icons.storefront_rounded, color: brandTextColor),
            label: 'Toko',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    return StreamBuilder<List<BookingModel>>(
      stream: _bookingService.streamUserBookings(),
      builder: (context, snapshot) {
        final bookings = snapshot.data ?? [];
        final activeBookings = bookings
            .where(
              (b) =>
                  b.status == BookingStatus.pending ||
                  b.status == BookingStatus.confirmed ||
                  b.status == BookingStatus.processing,
            )
            .toList();

        return SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(bookings, activeBookings.isNotEmpty),
                    _buildHero(),

                    // LIVE BOOKING AKTIF (MUNCUL JIKA ADA BOOKING BERJALAN)
                    if (activeBookings.isNotEmpty)
                      _buildActiveBookingBanner(activeBookings.first),

                    // INTERACTIVE PROMO & TIPS CAROUSEL
                    _buildPromoCarousel(),

                    _buildSectionTitle(
                      'Menu Utama',
                      'Pilih layanan perawatan motor RWS Bengkel',
                    ),
                    _buildQuickMenus(),

                    // PREVIEW SPAREPART
                    _buildSparepartPreview(),

                    _buildStatistics(),
                    _buildAdvantages(),
                    _buildFooter(),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // HEADER

  Widget _buildHeader(List<BookingModel> bookings, bool hasActive) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: RwsTheme.brandGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Image.asset(
                'assets/images/logo_rws.png',
                width: 36,
                height: 36,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.two_wheeler_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RWS RACING',
                  style: TextStyle(
                    color: brandTextColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Bengkel Motor Profesional',
                  style: TextStyle(color: mutedTextColor, fontSize: 11),
                ),
              ],
            ),
          ),
          // Quick Theme Toggle
          _headerButton(
            isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            () {
              RwsRacingApp.setThemeMode(
                isDarkMode ? ThemeMode.light : ThemeMode.dark,
              );
            },
          ),
          const SizedBox(width: 8),
          // Interactive Notification Button with Active Dot
          Stack(
            clipBehavior: Clip.none,
            children: [
              _headerButton(
                Icons.notifications_none_rounded,
                () => _showNotificationsSheet(bookings),
              ),
              if (hasActive)
                Positioned(
                  right: 7,
                  top: 7,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).cardColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
          Builder(
            builder: (context) => _headerButton(
              Icons.menu_rounded,
              () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.onSurface,
            size: 20,
          ),
        ),
      ),
    );
  }

  // HERO

  Widget _buildHero() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: RwsTheme.brandGradient,
        boxShadow: [
          BoxShadow(
            color: teal.withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -25,
            bottom: -30,
            child: Icon(
              Icons.two_wheeler_rounded,
              size: 145,
              color: Colors.white.withValues(alpha: 0.09),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'WELCOME TO RWS RACING',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Halo,',
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
              const SizedBox(height: 2),
              Text(
                '$userName!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Rawat motor kesayanganmu bersama mekanik profesional RWS Racing.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () => _switchTab(1),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: teal,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Jelajahi Layanan',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(width: 7),
                        Icon(Icons.arrow_forward_rounded, size: 16),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () => _switchTab(2),
                    icon: const Icon(Icons.history_rounded, size: 16),
                    label: const Text(
                      'Riwayat',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // LIVE ACTIVE BOOKING CARD

  Widget _buildActiveBookingBanner(BookingModel booking) {
    String formattedDate = booking.tanggalBooking;
    try {
      formattedDate = DateFormat(
        'd MMM yyyy',
        'id_ID',
      ).format(DateTime.parse(booking.tanggalBooking));
    } catch (_) {}

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: RwsInteractiveCard(
        onTap: () => _switchTab(2),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: teal.withValues(alpha: 0.4)),
            boxShadow: [
              BoxShadow(
                color: teal.withValues(alpha: isDarkMode ? 0.16 : 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: teal.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.event_available_rounded,
                  color: teal,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Booking Aktif • ${booking.status.label}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: brandTextColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      booking.namaLayanan,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$formattedDate • Jam ${booking.jamBooking}',
                      style: TextStyle(fontSize: 12, color: mutedTextColor),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: mutedTextColor),
            ],
          ),
        ),
      ),
    );
  }

  // INTERACTIVE PROMO & TIPS CAROUSEL

  Widget _buildPromoCarousel() {
    final slides = [
      (
        'TIPS PERAWATAN',
        'Ganti Oli Setiap 2.000 KM',
        'Jaga tarikan mesin tetap halus & hemat BBM dengan oli original.',
        Icons.oil_barrel_rounded,
        const [Color(0xFF105A6A), Color(0xFF1B7A8E)],
        _openGantiOli,
      ),
      (
        'REKOMENDASI MEKANIK',
        'Paket Tune Up Performa',
        'Bersihkan throttle body, filter udara & cek kelistrikan lengkap.',
        Icons.speed_rounded,
        const [Color(0xFF102F49), Color(0xFF1E4E75)],
        _openTuneUp,
      ),
      (
        'CEK KESELAMATAN',
        'Servis CVT & Ban Anti Slip',
        'Cegah gredek pada motor matic dan pastikan cengkeraman ban optimal.',
        Icons.tire_repair_rounded,
        const [Color(0xFF0F4C5C), Color(0xFF102F49)],
        _openBanCvt,
      ),
    ];

    return Column(
      children: [
        const SizedBox(height: 20),
        SizedBox(
          height: 132,
          child: PageView.builder(
            controller: _promoController,
            itemCount: slides.length,
            onPageChanged: (idx) => setState(() => _promoIndex = idx),
            itemBuilder: (context, index) {
              final s = slides[index];
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: RwsInteractiveCard(
                  onTap: s.$6,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: s.$5,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                s.$1,
                                style: const TextStyle(
                                  color: RwsTheme.mint,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                s.$2,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                s.$3,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(s.$4, color: Colors.white, size: 28),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(slides.length, (i) {
            final active = i == _promoIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 22 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: active ? teal : mutedTextColor.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(10),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // STATISTICS

  Widget _buildStatistics() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 26, 20, 4),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: RwsTheme.brandGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: teal.withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'KENAPA RWS RACING?',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Lebih dari sekadar bengkel.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _highlightItem(
                Icons.engineering_rounded,
                'Mekanik',
                'Berpengalaman',
              ),
              _highlightDivider(),
              _highlightItem(Icons.verified_rounded, 'Kualitas', 'Diutamakan'),
              _highlightDivider(),
              _highlightItem(
                Icons.handshake_rounded,
                'Pelayanan',
                'Terpercaya',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _highlightItem(IconData icon, String title, String subtitle) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: RwsTheme.mint, size: 29),
          const SizedBox(height: 9),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 9),
          ),
        ],
      ),
    );
  }

  Widget _highlightDivider() {
    return Container(
      width: 1,
      height: 55,
      margin: const EdgeInsets.symmetric(horizontal: 7),
      color: Colors.white24,
    );
  }

  // JUDUL SECTION

  Widget _buildSectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 6, 22, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 12, color: mutedTextColor)),
        ],
      ),
    );
  }

  // MENU UTAMA - KHUSUS LAYANAN BENGKEL

  Widget _buildQuickMenus() {
    final menus = [
      (
        Icons.build_circle_outlined,
        'Service Motor',
        'Cek & perbaiki',
        _openServiceMotor,
      ),
      (
        Icons.oil_barrel_outlined,
        'Ganti Oli',
        'Oli mesin & gardan',
        _openGantiOli,
      ),
      (Icons.settings_outlined, 'Tune Up', 'Optimalkan mesin', _openTuneUp),
      (Icons.tire_repair_outlined, 'Ban & CVT', 'Transmisi & ban', _openBanCvt),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: menus.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.05,
        ),
        itemBuilder: (context, index) {
          final item = menus[index];

          return RwsInteractiveCard(
            onTap: item.$4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: isDarkMode ? 0.18 : 0.03,
                    ),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: teal.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(item.$1, color: brandTextColor, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.$3,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: mutedTextColor, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // PREVIEW SPAREPART DI HOMESCREEN

  Widget _buildSparepartPreview() {
    final products = [
      (
        'Oli Mesin',
        'Rp65.000',
        Icons.oil_barrel_rounded,
        'Oli mesin untuk membantu menjaga performa dan perlindungan mesin motor.',
      ),
      (
        'Busi Motor',
        'Rp25.000',
        Icons.electrical_services_rounded,
        'Busi motor untuk mendukung proses pembakaran mesin.',
      ),
      (
        'Kampas Rem',
        'Rp45.000',
        Icons.disc_full_rounded,
        'Komponen pengereman untuk membantu menjaga keamanan berkendara.',
      ),
      (
        'V-Belt',
        'Rp95.000',
        Icons.settings_rounded,
        'Komponen CVT untuk meneruskan tenaga pada sistem transmisi motor.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sparepart Pilihan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Produk pilihan dari RWS Racing',
                      style: TextStyle(fontSize: 12, color: mutedTextColor),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _switchTab(3),
                style: TextButton.styleFrom(
                  foregroundColor: brandTextColor,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat Semua',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(width: 3),
                    Icon(Icons.arrow_forward_rounded, size: 15),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 200,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: products.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final product = products[index];

              return SizedBox(
                width: 146,
                child: RwsInteractiveCard(
                  onTap: () =>
                      _showProductPreview(product.$1, product.$2, product.$4),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: teal.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              product.$3,
                              size: 50,
                              color: brandTextColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          product.$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          product.$2,
                          style: TextStyle(
                            color: brandTextColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // KEUNGGULAN RWS

  Widget _buildAdvantages() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 6),
          child: Text(
            'Keunggulan RWS',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
          child: Text(
            'Kenali fasilitas dan proses kerja kami.',
            style: TextStyle(color: mutedTextColor, fontSize: 12),
          ),
        ),
        SizedBox(
          height: 220,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            physics: const BouncingScrollPhysics(),
            children: [
              _advantagePhotoCard(
                image: 'assets/images/apa.jpeg',
                title: 'Bengkel Profesional',
                description: 'Lingkungan kerja yang nyaman dan tertata.',
              ),
              _advantagePhotoCard(
                image: 'assets/images/geblek.jpeg',
                title: 'Mekanik Berpengalaman',
                description: 'Pengerjaan dengan perhatian pada detail.',
              ),
              _advantagePhotoCard(
                image: 'assets/images/tes.jpeg',
                title: 'Peralatan Berkualitas',
                description: 'Mendukung proses perawatan kendaraan.',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _advantagePhotoCard({
    required String image,
    required String title,
    required String description,
  }) {
    return Container(
      width: 270,
      margin: const EdgeInsets.only(right: 14),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            image,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: isDarkMode
                  ? const Color(0xFF263746)
                  : const Color(0xFFE2EAED),
              child: Center(
                child: Icon(
                  Icons.image_outlined,
                  size: 48,
                  color: mutedTextColor,
                ),
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xDD000000)],
                stops: [0.35, 1.0],
              ),
            ),
          ),
          Positioned(
            left: 17,
            right: 17,
            bottom: 17,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // FOOTER

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
      child: Center(
        child: Column(
          children: [
            Text(
              'RWS RACING',
              style: TextStyle(
                color: brandTextColor,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Partner Terbaik Perawatan Motor Anda',
              style: TextStyle(color: mutedTextColor, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  // DRAWER

  Widget _buildDrawer() {
    final user = currentUser;

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.80,
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
              decoration: BoxDecoration(gradient: RwsTheme.brandGradient),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: teal,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    user?.displayName?.isNotEmpty == true
                        ? user!.displayName!
                        : 'Pengguna RWS',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? 'Email tidak tersedia',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'MEMBER RWS RACING',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _drawerItem(
              icon: Icons.person_outline_rounded,
              title: 'Profil Saya',
              subtitle: 'Informasi akun pengguna',
              onTap: () {
                Navigator.pop(context);
                _showProfile();
              },
            ),
            _drawerItem(
              icon: Icons.receipt_long_rounded,
              title: 'Riwayat Booking',
              subtitle: 'Pantau & kelola jadwal servis',
              onTap: () {
                Navigator.pop(context);
                _switchTab(2);
              },
            ),
            _drawerItem(
              icon: Icons.storefront_outlined,
              title: 'Toko Sparepart',
              subtitle: 'Lihat suku cadang original',
              onTap: () {
                Navigator.pop(context);
                _switchTab(3);
              },
            ),
            const Divider(height: 22, indent: 20, endIndent: 20),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'PENGATURAN TAMPILAN',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    color: mutedTextColor,
                  ),
                ),
              ),
            ),
            ValueListenableBuilder<ThemeMode>(
              valueListenable: RwsRacingApp.themeNotifier,
              builder: (context, mode, child) {
                final darkActive = mode == ThemeMode.dark;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _themeOptionButton(
                            icon: Icons.light_mode_rounded,
                            label: 'Terang',
                            selected: !darkActive,
                            onTap: () =>
                                RwsRacingApp.setThemeMode(ThemeMode.light),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: _themeOptionButton(
                            icon: Icons.dark_mode_rounded,
                            label: 'Gelap',
                            selected: darkActive,
                            onTap: () =>
                                RwsRacingApp.setThemeMode(ThemeMode.dark),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const Spacer(),
            const Divider(indent: 20, endIndent: 20),
            _drawerItem(
              icon: Icons.logout_rounded,
              title: 'Keluar',
              subtitle: 'Keluar dari akun RWS',
              iconColor: Colors.redAccent,
              onTap: () {
                Navigator.pop(context);
                _logout();
              },
            ),
            const SizedBox(height: 10),
            Text(
              'RWS RACING • Version 1.0.0',
              style: TextStyle(color: mutedTextColor, fontSize: 10),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _themeOptionButton({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? teal : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : mutedTextColor,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : mutedTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = teal,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 2),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 21),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: mutedTextColor, fontSize: 11),
      ),
      onTap: onTap,
    );
  }

  // PROFIL

  void _showProfile() {
    final user = currentUser;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  color: teal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(Icons.person_rounded, color: teal, size: 42),
              ),
              const SizedBox(height: 14),
              Text(
                user?.displayName?.isNotEmpty == true
                    ? user!.displayName!
                    : 'Pengguna RWS',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: brandTextColor,
                ),
              ),
              const SizedBox(height: 18),
              _profileInfo(Icons.email_outlined, 'Email', user?.email ?? '-'),
              _profileInfo(
                Icons.verified_user_outlined,
                'Status Akun',
                user?.emailVerified == true
                    ? 'Terverifikasi'
                    : 'Belum terverifikasi',
              ),
              _profileInfo(Icons.badge_outlined, 'User ID', user?.uid ?? '-'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Tutup',
                style: TextStyle(
                  color: brandTextColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _profileInfo(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 25,
            child: Icon(icon, color: brandTextColor, size: 18),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 11, color: mutedTextColor),
                ),
                const SizedBox(height: 3),
                SelectableText(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
