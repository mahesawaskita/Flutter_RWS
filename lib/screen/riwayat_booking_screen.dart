import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../main.dart';
import '../models/booking_model.dart';
import '../services/booking_service.dart';
import '../theme/app_theme.dart';
import 'layanan_screen.dart';

class RiwayatBookingScreen extends StatefulWidget {
  final bool showBackButton;

  const RiwayatBookingScreen({super.key, this.showBackButton = false});

  @override
  State<RiwayatBookingScreen> createState() => _RiwayatBookingScreenState();
}

class _RiwayatBookingScreenState extends State<RiwayatBookingScreen> {
  final BookingService _bookingService = BookingService();

  String _selectedFilter = 'Semua';
  final List<String> _filters = ['Semua', 'Aktif', 'Selesai', 'Dibatalkan'];
  String? _cancellingId;

  List<BookingModel> _applyFilter(List<BookingModel> list) {
    switch (_selectedFilter) {
      case 'Aktif':
        return list
            .where(
              (b) =>
                  b.status == BookingStatus.pending ||
                  b.status == BookingStatus.confirmed ||
                  b.status == BookingStatus.processing,
            )
            .toList();
      case 'Selesai':
        return list.where((b) => b.status == BookingStatus.completed).toList();
      case 'Dibatalkan':
        return list.where((b) => b.status == BookingStatus.cancelled).toList();
      default:
        return list;
    }
  }

  Color _statusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return const Color(0xFFF59E0B);
      case BookingStatus.confirmed:
        return const Color(0xFF0EA5E9);
      case BookingStatus.processing:
        return const Color(0xFF8B5CF6);
      case BookingStatus.completed:
        return const Color(0xFF10B981);
      case BookingStatus.cancelled:
        return const Color(0xFFEF4444);
    }
  }

  IconData _statusIcon(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Icons.schedule_rounded;
      case BookingStatus.confirmed:
        return Icons.verified_rounded;
      case BookingStatus.processing:
        return Icons.build_circle_rounded;
      case BookingStatus.completed:
        return Icons.check_circle_rounded;
      case BookingStatus.cancelled:
        return Icons.cancel_rounded;
    }
  }

  String _formatDate(String rawDate) {
    try {
      final parsed = DateTime.parse(rawDate);
      return DateFormat('EEE, d MMM yyyy', 'id_ID').format(parsed);
    } catch (_) {
      return rawDate;
    }
  }

  Future<void> _confirmCancel(BookingModel booking) async {
    final reasonController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Batalkan Booking?',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Slot jadwal ${booking.jamBooking} pada ${_formatDate(booking.tanggalBooking)} akan dilepaskan kembali.',
              style: TextStyle(
                fontSize: 13,
                color: RwsTheme.mutedColor(context),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: reasonController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Alasan pembatalan (opsional)',
                filled: true,
                fillColor: RwsTheme.inputFillColor(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) {
      reasonController.dispose();
      return;
    }

    final reasonText = reasonController.text.trim();
    reasonController.dispose();

    setState(() => _cancellingId = booking.bookingId);
    try {
      await _bookingService.cancelBooking(
        booking.bookingId,
        reason: reasonText.isNotEmpty ? reasonText : null,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking berhasil dibatalkan dan slot telah dilepas.'),
          backgroundColor: RwsTheme.teal,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membatalkan booking: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _cancellingId = null);
    }
  }

  void _showDetailSheet(BookingModel booking) {
    final statusColor = _statusColor(booking.status);
    final canCancel =
        booking.status == BookingStatus.pending ||
        booking.status == BookingStatus.confirmed;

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
        final border = RwsTheme.borderColor(ctx);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: muted.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _statusIcon(booking.status),
                        color: statusColor,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.namaLayanan,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              booking.status.label,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: RwsTheme.inputFillColor(ctx),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    children: [
                      _detailRow(
                        'ID Booking',
                        '#${booking.bookingId.length >= 8 ? booking.bookingId.substring(0, 8).toUpperCase() : booking.bookingId.toUpperCase()}',
                        textColor,
                        muted,
                      ),
                      _detailRow(
                        'Jadwal',
                        '${_formatDate(booking.tanggalBooking)} • ${booking.jamBooking}',
                        textColor,
                        muted,
                      ),
                      _detailRow(
                        'Kendaraan',
                        booking.kendaraan.ringkasan,
                        textColor,
                        muted,
                      ),
                      if (booking.kendaraan.nomorPolisi != null &&
                          booking.kendaraan.nomorPolisi!.isNotEmpty)
                        _detailRow(
                          'Nomor Polisi',
                          booking.kendaraan.nomorPolisi!,
                          textColor,
                          muted,
                        ),
                      _detailRow(
                        'Detail Layanan',
                        booking.detailLayanan,
                        textColor,
                        muted,
                      ),
                      if (booking.catatanTambahan != null &&
                          booking.catatanTambahan!.isNotEmpty)
                        _detailRow(
                          'Catatan',
                          booking.catatanTambahan!,
                          textColor,
                          muted,
                        ),
                      const Divider(height: 18),
                      _detailRow(
                        'Estimasi Biaya',
                        booking.hargaFormatted,
                        RwsTheme.brandTextColor(ctx),
                        muted,
                        boldValue: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    if (canCancel) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _cancellingId == booking.bookingId
                              ? null
                              : () {
                                  Navigator.pop(ctx);
                                  _confirmCancel(booking);
                                },
                          icon: const Icon(Icons.close_rounded, size: 18),
                          label: const Text('Batalkan'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            side: const BorderSide(color: Colors.redAccent),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: FilledButton.styleFrom(
                          backgroundColor: RwsTheme.teal,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Text(
                          'Tutup',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(
    String label,
    String value,
    Color valueColor,
    Color muted, {
    bool boldValue = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Text(label, style: TextStyle(fontSize: 12, color: muted)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                fontWeight: boldValue ? FontWeight.w900 : FontWeight.w700,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final muted = RwsTheme.mutedColor(context);
    final border = RwsTheme.borderColor(context);
    final canPop = widget.showBackButton && Navigator.canPop(context);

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
              'Riwayat Booking',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Filter Chips Interaktif
          SizedBox(
            height: 54,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              itemCount: _filters.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final active = _selectedFilter == filter;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = filter),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active
                          ? RwsTheme.teal
                          : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: active ? RwsTheme.teal : border,
                      ),
                    ),
                    child: Text(
                      filter,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: active ? Colors.white : textColor,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Daftar Booking Realtime dari Firestore
          Expanded(
            child: StreamBuilder<List<BookingModel>>(
              stream: _bookingService.streamUserBookings(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: RwsTheme.teal),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.cloud_off_rounded, size: 52, color: muted),
                          const SizedBox(height: 12),
                          Text(
                            'Gagal memuat riwayat booking',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Periksa koneksi internet atau konfigurasi indeks Firestore Anda.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final allBookings = snapshot.data ?? [];
                final filtered = _applyFilter(allBookings);

                if (filtered.isEmpty) {
                  return _buildEmptyState(textColor, muted);
                }

                return ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                  itemCount: filtered.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return _buildBookingCard(
                      filtered[index],
                      textColor,
                      muted,
                      border,
                      isDark,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(
    BookingModel booking,
    Color textColor,
    Color muted,
    Color border,
    bool isDark,
  ) {
    final statusColor = _statusColor(booking.status);
    final isCancelling = _cancellingId == booking.bookingId;

    return RwsInteractiveCard(
      onTap: () => _showDetailSheet(booking),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: RwsTheme.teal.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.two_wheeler_rounded,
                    color: RwsTheme.teal,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.namaLayanan,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        booking.kendaraan.ringkasan,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _statusIcon(booking.status),
                        size: 13,
                        color: statusColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        booking.status.label,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 14, color: muted),
                const SizedBox(width: 6),
                Text(
                  '${_formatDate(booking.tanggalBooking)} • ${booking.jamBooking}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const Spacer(),
                Text(
                  booking.hargaFormatted,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: RwsTheme.brandTextColor(context),
                  ),
                ),
              ],
            ),
            if (isCancelling) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(
                color: Colors.redAccent,
                minHeight: 3,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(Color textColor, Color muted) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: RwsTheme.teal.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.event_note_rounded,
                size: 38,
                color: RwsTheme.teal,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _selectedFilter == 'Semua'
                  ? 'Belum Ada Riwayat Booking'
                  : 'Tidak Ada Booking "$_selectedFilter"',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Jadwalkan servis motor Anda sekarang agar tidak perlu antre di bengkel.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: muted, height: 1.4),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {
                if (widget.showBackButton && Navigator.canPop(context)) {
                  Navigator.push(context, rwsPageRoute(const LayananScreen()));
                } else {
                  RwsRacingApp.homeTabNotifier.value = 1;
                }
              },
              icon: const Icon(Icons.calendar_month_rounded, size: 18),
              label: const Text(
                'Booking Servis Sekarang',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: RwsTheme.teal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
