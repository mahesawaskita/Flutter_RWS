import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../main.dart';
import 'layanan_screen.dart';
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
  static const Color teal = Color(0xFF105A6A);
  static const Color navy = Color(0xFF102F49);
  static const Color muted = Color(0xFF718096);

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;
  Color get mutedTextColor => isDarkMode ? const Color(0xFFB8C4CC) : muted;
  Color get brandTextColor => isDarkMode ? const Color(0xFF80CBC4) : teal;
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

  // NAVIGASI

  void _openLayanan() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LayananScreen()),
    );
  }

  void _openServiceMotor() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ServiceMotorScreen()),
    );
  }

  void _openGantiOli() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const GantiOliScreen()),
    );
  }

  void _openTuneUp() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TuneUpScreen()),
    );
  }

  void _openBanCvt() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BanCvtScreen()),
    );
  }

  void _openToko() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TokoScreen()),
    );
  }

  void _showProductPreview(String name, String price, String description) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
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
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                price,
                style: const TextStyle(
                  color: teal,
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
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _openToko();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: const Text('Lihat Produk di Toko'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // LOGOUT

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari aplikasi RWS Bengkel?',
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
      await FirebaseAuth.instance.signOut();
    }
  }

  // BUILD

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      endDrawer: _buildDrawer(),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  _buildHero(),
                  _buildStatistics(),

                  _buildSectionTitle(
                    'Menu Utama',
                    'Pilih layanan perawatan motor RWS Bengkel',
                  ),
                  _buildQuickMenus(),

                  // PREVIEW SPAREPART
                  _buildSparepartPreview(),

                  _buildAdvantages(),
                  _buildFooter(),
                  const SizedBox(height: 25),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
      color: Theme.of(context).cardColor,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: teal,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Center(
              child: Image.asset(
                'assets/images/logo_rws.png',
                width: 40,
                height: 40,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.image_not_supported,
                  color: Colors.white,
                  size: 22,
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
                const SizedBox(height: 3),
                Text(
                  'Bengkel Motor Profesional',
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          _headerButton(Icons.notifications_none_rounded, () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Belum ada notifikasi.')),
            );
          }),
          const SizedBox(width: 9),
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
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.onSurface,
            size: 21,
          ),
        ),
      ),
    );
  }

  // HERO

  Widget _buildHero() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      width: double.infinity,
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [teal, navy],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: teal.withValues(alpha: 0.20),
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
              size: 150,
              color: Colors.white.withValues(alpha: 0.09),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'WELCOME TO RWS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Halo,',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 3),
              Text(
                '$userName!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Rawat motor kesayanganmu bersama '
                'mekanik profesional RWS Racing.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: _openLayanan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: teal,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 13,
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
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded, size: 17),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // STATISTICS

  Widget _buildStatistics() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 25, 20, 28),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [teal, navy],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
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
          Icon(icon, color: const Color(0xFF80CBC4), size: 29),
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
      padding: const EdgeInsets.fromLTRB(22, 5, 22, 17),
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
          const SizedBox(height: 5),
          Text(subtitle, style: TextStyle(fontSize: 12, color: mutedTextColor)),
        ],
      ),
    );
  }

  // MENU UTAMA - KHUSUS LAYANAN BENGKEL

  Widget _buildQuickMenus() {
    final menus = [
      (Icons.build_circle_outlined, 'Service Motor', _openServiceMotor),
      (Icons.oil_barrel_outlined, 'Ganti Oli', _openGantiOli),
      (Icons.settings_outlined, 'Tune Up', _openTuneUp),
      (Icons.tire_repair_outlined, 'Ban & CVT', _openBanCvt),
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
          childAspectRatio: 2.15,
        ),
        itemBuilder: (context, index) {
          final item = menus[index];

          return Material(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(17),
            child: InkWell(
              onTap: item.$3,
              borderRadius: BorderRadius.circular(17),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                    color: Theme.of(context).dividerColor
                        .withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: teal.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(item.$1, color: teal, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.$2,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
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
          padding: const EdgeInsets.fromLTRB(22, 30, 22, 15),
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
                    const SizedBox(height: 5),
                    Text(
                      'Produk pilihan dari RWS Racing',
                      style: TextStyle(fontSize: 12, color: mutedTextColor),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _openToko,
                style: TextButton.styleFrom(
                  foregroundColor: teal,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat Lebih Banyak',
                      style: TextStyle(
                        fontSize: 11,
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
          height: 205,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final product = products[index];

              return SizedBox(
                width: 145,
                child: Material(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(17),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(17),
                    onTap: () =>
                        _showProductPreview(product.$1, product.$2, product.$4),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: Theme.of(context).dividerColor
                              .withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: teal.withValues(alpha: 0.09),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(product.$3, size: 52, color: teal),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            product.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            product.$2,
                            style: const TextStyle(
                              color: teal,
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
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
          padding: const EdgeInsets.fromLTRB(22, 30, 22, 6),
          child: Text(
            'Keunggulan RWS',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
          child: Text(
            'Kenali fasilitas dan proses kerja kami.',
            style: TextStyle(color: mutedTextColor, fontSize: 12),
          ),
        ),
        SizedBox(
          height: 225,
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
      width: 275,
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
            errorBuilder: (_, _, _) => Container(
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
                const SizedBox(height: 6),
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
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 0),
      child: Center(
        child: Column(
          children: [
            Text(
              'RWS RACING',
              style: TextStyle(
                color: brandTextColor,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Partner Terbaik Perawatan Motor Anda',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodySmall?.color,
                fontSize: 11,
              ),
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
              padding: const EdgeInsets.fromLTRB(22, 30, 22, 25),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [teal, navy],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 65,
                    height: 65,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: teal,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 17),
                  Text(
                    user?.displayName?.isNotEmpty == true
                        ? user!.displayName!
                        : 'Pengguna RWS',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    user?.email ?? 'Email tidak tersedia',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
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
            const SizedBox(height: 15),
            _drawerItem(
              icon: Icons.person_outline_rounded,
              title: 'Profil Saya',
              subtitle: 'Informasi akun pengguna',
              onTap: () {
                Navigator.pop(context);
                _showProfile();
              },
            ),
            const Divider(height: 25, indent: 20, endIndent: 20),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 5, 22, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'PENGATURAN TAMPILAN',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ),
            ),
            ValueListenableBuilder<ThemeMode>(
              valueListenable: RwsRacingApp.themeNotifier,
              builder: (context, mode, child) {
                return Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.light_mode_rounded,
                        color: teal,
                      ),
                      title: const Text(
                        'Tema Terang',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: Radio<ThemeMode>(
                        value: ThemeMode.light,
                        groupValue: mode,
                        activeColor: teal,
                        onChanged: (value) {
                          if (value != null) {
                            RwsRacingApp.themeNotifier.value = value;
                          }
                        },
                      ),
                      onTap: () {
                        RwsRacingApp.themeNotifier.value = ThemeMode.light;
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.dark_mode_rounded, color: teal),
                      title: const Text(
                        'Tema Gelap',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: Radio<ThemeMode>(
                        value: ThemeMode.dark,
                        groupValue: mode,
                        activeColor: teal,
                        onChanged: (value) {
                          if (value != null) {
                            RwsRacingApp.themeNotifier.value = value;
                          }
                        },
                      ),
                      onTap: () {
                        RwsRacingApp.themeNotifier.value = ThemeMode.dark;
                      },
                    ),
                  ],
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
            const SizedBox(height: 15),
            Text(
              'RWS RACING • Version 1.0.0',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodySmall?.color,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 20),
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
      leading: Container(
        width: 43,
        height: 43,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icon, color: iconColor, size: 22),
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
                width: 75,
                height: 75,
                decoration: BoxDecoration(
                  color: teal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(Icons.person_rounded, color: teal, size: 43),
              ),
              const SizedBox(height: 15),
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
              const SizedBox(height: 20),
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
