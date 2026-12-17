import 'package:flutter/material.dart';

import '../main.dart';
import '../theme/app_theme.dart';
import 'booking_screen.dart';
import 'riwayat_booking_screen.dart';

class LayananScreen extends StatelessWidget {
  final bool showBackButton;

  const LayananScreen({super.key, this.showBackButton = true});

  static const Color teal = RwsTheme.teal;
  static const Color navy = RwsTheme.navy;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final mutedColor = RwsTheme.mutedColor(context);
    final canPop = showBackButton && Navigator.canPop(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: canPop
            ? IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white10 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_back_rounded, size: 20),
                ),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                gradient: RwsTheme.brandGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'RWS',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Katalog Layanan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Riwayat Booking',
            onPressed: () {
              if (canPop) {
                Navigator.push(
                  context,
                  rwsPageRoute(
                    const RiwayatBookingScreen(showBackButton: true),
                  ),
                );
              } else {
                RwsRacingApp.homeTabNotifier.value = 2;
              }
            },
            icon: const Icon(Icons.history_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // JUDUL HALAMAN

              Text(
                'Layanan Kami',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 7),

              Text(
                'Temukan perawatan terbaik untuk motor kesayangan Anda.',
                style: TextStyle(fontSize: 13, height: 1.5, color: mutedColor),
              ),

              const SizedBox(height: 22),

              // BANNER
              _buildBanner(),

              const SizedBox(height: 28),

              // JUDUL DAFTAR LAYANAN
              Row(
                children: [
                  Container(
                    width: 5,
                    height: 25,
                    decoration: BoxDecoration(
                      color: teal,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Paket Perawatan',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              Text(
                'Pilih paket sesuai kebutuhan kendaraan Anda.',
                style: TextStyle(color: mutedColor, fontSize: 12),
              ),

              const SizedBox(height: 19),

              // LAYANAN 1
              _buildServiceCard(
                context: context,
                title: 'Regular Service',
                subtitle: 'Perawatan Rutin',
                description:
                    'Perawatan rutin untuk menjaga performa '
                    'motor tetap optimal dan nyaman digunakan.',
                price: 'Rp1.900.000',
                icon: Icons.build_circle_outlined,
                color: teal,
                features: [
                  'Pemeriksaan kondisi motor',
                  'Pengecekan komponen utama',
                  'Pemeriksaan sistem kendaraan',
                ],
              ),

              const SizedBox(height: 18),

              // LAYANAN 2
              _buildServiceCard(
                context: context,
                title: 'Paket Full Service',
                subtitle: 'Paling Lengkap',
                description:
                    'Paket perawatan menyeluruh untuk membantu '
                    'menjaga kondisi dan performa motor Anda.',
                price: 'Rp4.900.000',
                icon: Icons.engineering_outlined,
                color: navy,
                features: [
                  'Pemeriksaan menyeluruh',
                  'Perawatan komponen motor',
                  'Pengecekan performa kendaraan',
                ],
              ),

              const SizedBox(height: 18),

              // LAYANAN 3
              _buildServiceCard(
                context: context,
                title: 'Paket Komplit',
                subtitle: 'Pilihan Populer',
                description:
                    'Pilihan perawatan komplit untuk membantu '
                    'mengembalikan kenyamanan berkendara.',
                price: 'Rp700.000',
                icon: Icons.settings_suggest_outlined,
                color: teal,
                features: [
                  'Pemeriksaan kendaraan',
                  'Perawatan bagian penting',
                  'Pengecekan kondisi motor',
                ],
              ),

              const SizedBox(height: 25),

              // INFORMASI TAMBAHAN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: teal.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: teal.withValues(alpha: 0.15)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: teal,
                      size: 23,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Pilih paket layanan yang sesuai dengan '
                        'kebutuhan motor Anda. Informasi lebih lanjut '
                        'dapat dilihat melalui tombol detail layanan.',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // FOOTER
              Center(
                child: Column(
                  children: [
                    const Text(
                      'RWS RACING',
                      style: TextStyle(
                        color: teal,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Partner Terbaik Perawatan Motor Anda',
                      style: TextStyle(color: mutedColor, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BANNER
  // ============================================================

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [teal, navy],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: teal.withValues(alpha: 0.20),
            blurRadius: 15,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: -15,
            child: Icon(
              Icons.two_wheeler_rounded,
              size: 115,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'RWS PROFESSIONAL SERVICE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),

              const SizedBox(height: 17),

              const Text(
                'Perawatan Terbaik,\nPerforma Maksimal.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  height: 1.3,
                  fontWeight: FontWeight.w900,
                ),
              ),

              const SizedBox(height: 9),

              const Text(
                'Percayakan perawatan motor Anda '
                'kepada RWS Racing.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // KARTU LAYANAN
  // ============================================================

  Widget _buildServiceCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String description,
    required String price,
    required IconData icon,
    required Color color,
    required List<String> features,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ICON DAN LABEL

          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: color, size: 28),
              ),

              const Spacer(),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star_rounded, color: color, size: 15),
                    const SizedBox(width: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: color,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // NAMA LAYANAN
          Text(
            title,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            description,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontSize: 12,
              height: 1.6,
            ),
          ),

          const SizedBox(height: 17),

          // FITUR LAYANAN
          ...features.map(
            (feature) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: color, size: 17),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      feature,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 13),

          Divider(color: Theme.of(context).dividerColor.withValues(alpha: 0.3)),

          const SizedBox(height: 12),

          // HARGA
          Text(
            'Harga mulai dari',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodySmall?.color,
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            price,
            style: TextStyle(
              color: color,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 18),

          // TOMBOL DETAIL
          SizedBox(
            width: double.infinity,
            height: 47,
            child: ElevatedButton(
              onPressed: () {
                _showServiceDetail(
                  context,
                  title,
                  description,
                  price,
                  features,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.visibility_outlined, size: 18),
                  SizedBox(width: 9),
                  Text(
                    'Lihat Detail Layanan',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DETAIL LAYANAN
  // ============================================================

  void _showServiceDetail(
    BuildContext context,
    String title,
    String description,
    String price,
    List<String> features,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final mutedColor = isDark
        ? const Color(0xFFB8C4CC)
        : const Color(0xFF718096);

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Container(
                  width: 55,
                  height: 55,
                  decoration: BoxDecoration(
                    color: teal.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.build_circle_outlined,
                    color: teal,
                    size: 30,
                  ),
                ),

                const SizedBox(height: 17),

                Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  description,
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 22),

                Text(
                  'Yang termasuk dalam layanan:',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 13),

                ...features.map(
                  (feature) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: teal,
                          size: 19,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            feature,
                            style: TextStyle(color: textColor, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: teal.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Harga layanan',
                        style: TextStyle(color: mutedColor, fontSize: 11),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Harga mulai dari',
                        style: TextStyle(
                          color: teal,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        price,
                        style: const TextStyle(
                          color: teal,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 51,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);

                      Navigator.push(
                        context,
                        rwsPageRoute(
                          BookingScreen(
                            namaLayanan: title,
                            hargaLayanan: price,
                            detailLayanan: features.join(', '),
                            catatanTambahan: description,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: teal,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_month_rounded, size: 19),
                        SizedBox(width: 9),
                        Text(
                          'Booking Sekarang',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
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
}
