import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../main.dart';
import '../models/vehicle_model.dart';
import '../models/booking_model.dart';
import '../services/booking_service.dart';

class BookingScreen extends StatefulWidget {
  final String namaLayanan;
  final String hargaLayanan;
  final VehicleModel? vehicle;
  final String? detailLayanan;
  final int? hargaEstimasi;
  final String? catatanTambahan;

  const BookingScreen({
    super.key,
    required this.namaLayanan,
    required this.hargaLayanan,
    this.vehicle,
    this.detailLayanan,
    this.hargaEstimasi,
    this.catatanTambahan,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  // Brand color identity RWS Racing
  static const Color teal = Color(0xFF105A6A);
  static const Color tealLight = Color(0xFF1B7A8E);
  static const Color navy = Color(0xFF102F49);
  static const Color accentGold = Color(0xFFF59E0B);

  final BookingService _bookingService = BookingService();
  final _formKey = GlobalKey<FormState>();

  // State Pilihan Tanggal & Waktu
  int _selectedDateIndex = 0;
  String? _selectedTimeSlot;
  bool _isSubmitting = false;

  // Controllers Form Informasi Pelanggan & Kendaraan
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _plateController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  // Daftar Tanggal: 7 Hari ke Depan
  final List<DateTime> _tanggalBooking = List.generate(
    7,
    (index) => DateTime.now().add(Duration(days: index)),
  );

  // Slot Jam Sesi Pagi & Sore
  final List<String> _jamPagi = [
    '08.00',
    '08.30',
    '09.00',
    '09.30',
    '10.00',
    '10.30',
    '11.00',
    '11.30',
  ];

  final List<String> _jamSore = [
    '13.00',
    '13.30',
    '14.00',
    '14.30',
    '15.00',
    '15.30',
    '16.00',
    '16.30',
  ];

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    // 1. Prefill data pengguna dari Firebase Authentication jika tersedia
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      if (currentUser.displayName != null &&
          currentUser.displayName!.trim().isNotEmpty) {
        _nameController.text = currentUser.displayName!.trim();
      }
      if (currentUser.phoneNumber != null &&
          currentUser.phoneNumber!.trim().isNotEmpty) {
        _phoneController.text = currentUser.phoneNumber!.trim();
      }
    }

    // 2. Prefill catatan tambahan dari parameter
    if (widget.catatanTambahan != null) {
      _notesController.text = widget.catatanTambahan!;
    }

    // 3. Prefill data kendaraan jika dikirimkan dari form wizard
    if (widget.vehicle != null) {
      _brandController.text = widget.vehicle!.merek;
      _modelController.text = widget.vehicle!.model;
      if (widget.vehicle!.nomorPolisi != null) {
        _plateController.text = widget.vehicle!.nomorPolisi!;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _plateController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  DateTime get _currentSelectedDate => _tanggalBooking[_selectedDateIndex];

  String get _currentFormattedDateString =>
      DateFormat('yyyy-MM-dd').format(_currentSelectedDate);

  bool get _isPriceCustom {
    final lower = widget.hargaLayanan.toLowerCase();
    return lower.contains('menyesuaikan') ||
        lower.contains('hasil pemeriksaan');
  }

  int _resolvePriceInt() {
    if (widget.hargaEstimasi != null && widget.hargaEstimasi! > 0) {
      return widget.hargaEstimasi!;
    }
    final digits = widget.hargaLayanan.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  VehicleModel _buildFinalVehicle() {
    final plate = _plateController.text.trim();
    if (widget.vehicle != null) {
      return widget.vehicle!.copyWith(
        nomorPolisi: plate.isNotEmpty ? plate : widget.vehicle!.nomorPolisi,
      );
    }
    return VehicleModel(
      merek: _brandController.text.trim().isNotEmpty
          ? _brandController.text.trim()
          : 'Motor',
      model: _modelController.text.trim().isNotEmpty
          ? _modelController.text.trim()
          : 'Umum',
      nomorPolisi: plate.isNotEmpty ? plate : null,
    );
  }

  bool _isSlotPastToday(String timeStr) {
    final now = DateTime.now();
    final selected = _currentSelectedDate;
    if (selected.year == now.year &&
        selected.month == now.month &&
        selected.day == now.day) {
      final parts = timeStr.split('.');
      if (parts.length == 2) {
        final hour = int.tryParse(parts[0]) ?? 0;
        final minute = int.tryParse(parts[1]) ?? 0;
        if (now.hour > hour || (now.hour == hour && now.minute >= minute)) {
          return true;
        }
      }
    }
    return false;
  }

  Future<void> _confirmBooking() async {
    // 1. Validasi form input
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap lengkapi semua data wajib yang ditandai (*).'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // 2. Validasi slot jam
    if (_selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih jam servis terlebih dahulu.'),
          backgroundColor: Colors.amber,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final vehicle = _buildFinalVehicle();
    final tanggal = _currentFormattedDateString;
    final jam = _selectedTimeSlot!;
    final hargaInt = _resolvePriceInt();

    setState(() => _isSubmitting = true);

    try {
      final booking = await _bookingService.createBooking(
        namaLayanan: widget.namaLayanan,
        detailLayanan: widget.detailLayanan ?? widget.namaLayanan,
        hargaEstimasi: hargaInt,
        hargaFormatted: widget.hargaLayanan,
        tanggalBooking: tanggal,
        jamBooking: jam,
        kendaraan: vehicle,
        nomorTelepon: _phoneController.text.trim(),
        catatanTambahan: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
      );

      if (!mounted) return;

      // Tampilkan Dialog Sukses yang Elegan
      _showSuccessDialog(booking);
    } on SlotAlreadyBookedException catch (e) {
      if (!mounted) return;
      _showWarningDialog(
        title: 'Jadwal Sudah Penuh',
        message: e.message,
        actionText: 'Pilih Jam Lain',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan booking: $e'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSuccessDialog(BookingModel booking) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = Theme.of(context).colorScheme.onSurface;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon Success Circle
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: Colors.green,
                size: 46,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Booking Berhasil!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Jadwal servis motor Anda telah terdaftar resmi dalam antrean bengkel RWS Racing.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white70 : Colors.black54,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),

            // Card Rincian Ringkas
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: teal.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: teal.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _dialogInfoRow(
                    'ID Booking',
                    '#${booking.bookingId.substring(0, 8).toUpperCase()}',
                    isDark,
                  ),
                  const SizedBox(height: 6),
                  _dialogInfoRow('Layanan', booking.namaLayanan, isDark),
                  const SizedBox(height: 6),
                  _dialogInfoRow(
                    'Kendaraan',
                    booking.kendaraan.ringkasan,
                    isDark,
                  ),
                  const SizedBox(height: 6),
                  _dialogInfoRow(
                    'Jadwal',
                    '${DateFormat('d MMMM yyyy', 'id_ID').format(DateTime.parse(booking.tanggalBooking))} • ${booking.jamBooking}',
                    isDark,
                  ),
                  const SizedBox(height: 6),
                  _dialogInfoRow(
                    'Estimasi',
                    booking.hargaFormatted,
                    isDark,
                    isPrice: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Mohon tiba di bengkel 10 menit sebelum jam servis.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.white60 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
        actions: [
          Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton.icon(
                  onPressed: () {
                    RwsRacingApp.homeTabNotifier.value = 2;
                    Navigator.pop(ctx);
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  icon: const Icon(Icons.receipt_long_rounded, size: 18),
                  label: const Text(
                    'Lihat Riwayat Booking',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: teal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton(
                  onPressed: () {
                    RwsRacingApp.homeTabNotifier.value = 0;
                    Navigator.pop(ctx);
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: teal,
                    side: const BorderSide(color: teal),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Kembali ke Beranda',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dialogInfoRow(
    String label,
    String value,
    bool isDark, {
    bool isPrice = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white60 : Colors.grey.shade700,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isPrice ? teal : (isDark ? Colors.white : navy),
            ),
          ),
        ),
      ],
    );
  }

  void _showWarningDialog({
    required String title,
    required String message,
    required String actionText,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.amber,
              size: 28,
            ),
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              actionText,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Palet warna adaptif Theme
    final scaffoldBg = isDark
        ? const Color(0xFF121C26)
        : const Color(0xFFF5F7F8);
    final cardBg = isDark ? const Color(0xFF1D2B38) : Colors.white;
    final textColor = theme.colorScheme.onSurface;
    final subTextColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
    final borderColor = isDark
        ? const Color(0xFF2B3A48)
        : const Color(0xFFE2E8F0);
    final inputFill = isDark
        ? const Color(0xFF15222E)
        : const Color(0xFFF8FAFC);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: _buildModernAppBar(context, isDark),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header Banner Visual
                _buildHeaderBanner(isDark),
                const SizedBox(height: 20),

                // 2. Card Layanan Terpilih
                _buildSectionHeader(
                  '1. Layanan yang Dipilih',
                  Icons.build_circle_outlined,
                  textColor,
                ),
                const SizedBox(height: 10),
                _buildServiceCard(
                  cardBg,
                  textColor,
                  subTextColor,
                  borderColor,
                  isDark,
                ),
                const SizedBox(height: 24),

                // 3. Card Detail Kendaraan
                _buildSectionHeader(
                  '2. Data Kendaraan',
                  Icons.two_wheeler_rounded,
                  textColor,
                ),
                const SizedBox(height: 10),
                _buildVehicleInfoCard(
                  cardBg,
                  textColor,
                  subTextColor,
                  borderColor,
                  inputFill,
                  isDark,
                ),
                const SizedBox(height: 24),

                // 4. Form Data Pemesan
                _buildSectionHeader(
                  '3. Informasi Pemesan',
                  Icons.person_pin_rounded,
                  textColor,
                ),
                const SizedBox(height: 10),
                _buildCustomerFormCard(
                  cardBg,
                  textColor,
                  subTextColor,
                  borderColor,
                  inputFill,
                  isDark,
                ),
                const SizedBox(height: 24),

                // 5. Pemilihan Tanggal Servis
                _buildSectionHeader(
                  '4. Pilih Tanggal Booking',
                  Icons.calendar_month_rounded,
                  textColor,
                ),
                const SizedBox(height: 10),
                _buildModernDatePicker(
                  cardBg,
                  textColor,
                  subTextColor,
                  borderColor,
                  isDark,
                ),
                const SizedBox(height: 24),

                // 6. Pemilihan Jam & Ketersediaan Slot
                _buildSectionHeader(
                  '5. Pilih Jam Booking',
                  Icons.access_time_rounded,
                  textColor,
                ),
                const SizedBox(height: 10),
                _buildTimeSlotsSection(
                  cardBg,
                  textColor,
                  subTextColor,
                  borderColor,
                  isDark,
                ),
                const SizedBox(height: 24),

                // 7. Catatan Tambahan
                _buildSectionHeader(
                  '6. Catatan untuk Mekanik',
                  Icons.note_alt_outlined,
                  textColor,
                ),
                const SizedBox(height: 10),
                _buildNotesCard(
                  cardBg,
                  textColor,
                  subTextColor,
                  borderColor,
                  inputFill,
                ),
                const SizedBox(height: 26),

                // 8. Ringkasan Lengkap Booking
                _buildSectionHeader(
                  '7. Ringkasan Pesanan',
                  Icons.receipt_long_rounded,
                  textColor,
                ),
                const SizedBox(height: 10),
                _buildFullSummaryCard(
                  cardBg,
                  textColor,
                  subTextColor,
                  borderColor,
                  isDark,
                ),
                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),

      // Sticky Bottom Confirmation Bar
      bottomNavigationBar: _buildStickyBottomBar(
        cardBg,
        textColor,
        subTextColor,
        borderColor,
        isDark,
      ),
    );
  }

  // ============================================================
  // APPBAR MODERN
  // ============================================================
  PreferredSizeWidget _buildModernAppBar(BuildContext context, bool isDark) {
    return AppBar(
      backgroundColor: isDark ? const Color(0xFF1D2B38) : Colors.white,
      foregroundColor: isDark ? Colors.white : navy,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: false,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: isDark ? Colors.white10 : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.arrow_back_rounded, size: 20),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [teal, navy],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'RWS',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 13,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Formulir Booking',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : navy,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HEADER BANNER VISUAL
  // ============================================================
  Widget _buildHeaderBanner(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF105A6A), const Color(0xFF0D253B)]
              : [const Color(0xFF105A6A), const Color(0xFF102F49)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: teal.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -15,
            child: Icon(
              Icons.two_wheeler_rounded,
              size: 110,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified_rounded, size: 14, color: Colors.white),
                    SizedBox(width: 5),
                    Text(
                      'Reservasi Resmi Bengkel',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Jadwalkan Servis Motor Anda',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Hindari antrean panjang di bengkel dengan memilih tanggal dan jam pengerjaan yang tepat.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color textColor) {
    return Row(
      children: [
        Icon(icon, size: 20, color: teal),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: textColor,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // CARD LAYANAN TERPILIH
  // ============================================================
  Widget _buildServiceCard(
    Color cardBg,
    Color textColor,
    Color subTextColor,
    Color borderColor,
    bool isDark,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [teal, tealLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.handyman_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.namaLayanan,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                  ),
                ),
                if (widget.detailLayanan != null &&
                    widget.detailLayanan!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    widget.detailLayanan!,
                    style: TextStyle(
                      fontSize: 12,
                      color: subTextColor,
                      height: 1.3,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: teal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.hargaLayanan,
                    style: const TextStyle(
                      color: teal,
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CARD DATA KENDARAAN
  // ============================================================
  Widget _buildVehicleInfoCard(
    Color cardBg,
    Color textColor,
    Color subTextColor,
    Color borderColor,
    Color inputFill,
    bool isDark,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.vehicle != null) ...[
            // Motor yang diteruskan dari wizard
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: navy.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.two_wheeler_rounded,
                    color: teal,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.vehicle!.merek} ${widget.vehicle!.model}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Data terverifikasi dari form spesifikasi teknis',
                        style: TextStyle(fontSize: 11, color: subTextColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (widget.vehicle!.tahun != null)
                  _badgePill('Tahun: ${widget.vehicle!.tahun}', isDark),
                if (widget.vehicle!.kapasitasCC != null)
                  _badgePill('CC: ${widget.vehicle!.kapasitasCC}', isDark),
                if (widget.vehicle!.kilometer != null)
                  _badgePill('KM: ${widget.vehicle!.kilometer}', isDark),
              ],
            ),
            if (widget.vehicle!.catatanKendaraan != null) ...[
              const SizedBox(height: 10),
              Text(
                'Diagnosa: ${widget.vehicle!.catatanKendaraan}',
                style: TextStyle(
                  fontSize: 12,
                  color: subTextColor,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            const Divider(height: 24),
          ] else ...[
            // Jika booking langsung dari katalog, wajib isi merek & model
            TextFormField(
              controller: _brandController,
              decoration: _inputDecoration(
                label: 'Merek Motor *',
                hint: 'Contoh: Honda, Yamaha, Suzuki',
                icon: Icons.storefront_rounded,
                inputFill: inputFill,
                borderColor: borderColor,
                subTextColor: subTextColor,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Merek motor wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _modelController,
              decoration: _inputDecoration(
                label: 'Model / Tipe Motor *',
                hint: 'Contoh: Vario 160, NMAX, Beat',
                icon: Icons.electric_moped_rounded,
                inputFill: inputFill,
                borderColor: borderColor,
                subTextColor: subTextColor,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Model motor wajib diisi'
                  : null,
            ),
            const SizedBox(height: 12),
          ],

          // Form Nomor Polisi Kendaraan (Wajib diisi untuk identifikasi antrean motor di bengkel)
          TextFormField(
            controller: _plateController,
            textCapitalization: TextCapitalization.characters,
            decoration: _inputDecoration(
              label: 'Nomor Polisi / Plat Kendaraan *',
              hint: 'Contoh: B 1234 RWS',
              icon: Icons.confirmation_number_outlined,
              inputFill: inputFill,
              borderColor: borderColor,
              subTextColor: subTextColor,
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Nomor polisi kendaraan wajib diisi';
              }
              if (v.trim().length < 3) {
                return 'Format nomor polisi tidak valid';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _badgePill(String text, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF263747) : const Color(0xFFEDF4F7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isDark ? const Color(0xFFB8D0E0) : navy,
        ),
      ),
    );
  }

  // ============================================================
  // FORM INFORMASI PEMESAN
  // ============================================================
  Widget _buildCustomerFormCard(
    Color cardBg,
    Color textColor,
    Color subTextColor,
    Color borderColor,
    Color inputFill,
    bool isDark,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Nama Pemesan
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration(
              label: 'Nama Lengkap Pemesan *',
              hint: 'Masukkan nama lengkap Anda',
              icon: Icons.person_outline_rounded,
              inputFill: inputFill,
              borderColor: borderColor,
              subTextColor: subTextColor,
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Nama lengkap pemesan wajib diisi';
              }
              if (v.trim().length < 3) {
                return 'Nama terlalu pendek (minimal 3 karakter)';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          // Nomor Telepon / WA
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: _inputDecoration(
              label: 'Nomor WhatsApp / HP Aktif *',
              hint: 'Contoh: 081234567890',
              icon: Icons.phone_android_rounded,
              inputFill: inputFill,
              borderColor: borderColor,
              subTextColor: subTextColor,
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return 'Nomor WhatsApp aktif wajib diisi';
              }
              final clean = v.replaceAll(RegExp(r'[^0-9]'), '');
              if (clean.length < 10) {
                return 'Nomor HP minimal 10 digit angka';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PILIHAN TANGGAL SERVIS
  // ============================================================
  Widget _buildModernDatePicker(
    Color cardBg,
    Color textColor,
    Color subTextColor,
    Color borderColor,
    bool isDark,
  ) {
    const namaHari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    const namaBulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return SizedBox(
      height: 94,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _tanggalBooking.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final date = _tanggalBooking[index];
          final isSelected = _selectedDateIndex == index;

          String dayBadge;
          if (index == 0) {
            dayBadge = 'Hari Ini';
          } else if (index == 1) {
            dayBadge = 'Besok';
          } else {
            dayBadge = namaHari[date.weekday - 1];
          }

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDateIndex = index;
                _selectedTimeSlot = null; // Reset jam saat tanggal berganti
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 76,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              decoration: BoxDecoration(
                color: isSelected ? teal : cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? teal : borderColor,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: teal.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayBadge,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? Colors.white
                          : (isDark ? Colors.white70 : Colors.black54),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: isSelected ? Colors.white : textColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    namaBulan[date.month - 1],
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected
                          ? Colors.white70
                          : (isDark ? Colors.white54 : Colors.black45),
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

  // ============================================================
  // PILIHAN JAM SERVIS & REALTIME SLOT STREAM
  // ============================================================
  Widget _buildTimeSlotsSection(
    Color cardBg,
    Color textColor,
    Color subTextColor,
    Color borderColor,
    bool isDark,
  ) {
    return StreamBuilder<Set<String>>(
      stream: _bookingService.streamBookedSlotsForDate(
        _currentFormattedDateString,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor),
            ),
            child: const Column(
              children: [
                SizedBox(
                  height: 26,
                  width: 26,
                  child: CircularProgressIndicator(
                    color: teal,
                    strokeWidth: 2.5,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Memeriksa ketersediaan jadwal slot...',
                  style: TextStyle(fontSize: 13, color: teal),
                ),
              ],
            ),
          );
        }

        final bookedSlots = snapshot.data ?? <String>{};

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Legend Penjelasan Status Jam
              _buildSlotLegend(isDark, subTextColor),
              const SizedBox(height: 16),

              // Sesi Pagi
              _sessionHeader(
                'Sesi Pagi (08.00 - 11.30)',
                Icons.wb_sunny_rounded,
                Colors.orange,
              ),
              const SizedBox(height: 12),
              _buildTimeChipGrid(_jamPagi, bookedSlots, isDark, textColor),

              const SizedBox(height: 22),

              // Sesi Sore
              _sessionHeader(
                'Sesi Sore (13.00 - 16.30)',
                Icons.wb_twilight_rounded,
                Colors.deepOrange,
              ),
              const SizedBox(height: 12),
              _buildTimeChipGrid(_jamSore, bookedSlots, isDark, textColor),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSlotLegend(bool isDark, Color subTextColor) {
    return Row(
      children: [
        _legendDot(const Color(0xFF105A6A), 'Dipilih'),
        const SizedBox(width: 14),
        _legendDot(
          isDark ? const Color(0xFF243444) : Colors.grey.shade100,
          'Tersedia',
        ),
        const SizedBox(width: 14),
        _legendDot(Colors.red.shade400, 'Penuh'),
      ],
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }

  Widget _sessionHeader(String title, IconData icon, Color iconColor) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }

  Widget _buildTimeChipGrid(
    List<String> times,
    Set<String> bookedSlots,
    bool isDark,
    Color textColor,
  ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: times.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 2.1,
      ),
      itemBuilder: (context, index) {
        final timeStr = times[index];
        final isBooked = bookedSlots.contains(timeStr);
        final isPast = _isSlotPastToday(timeStr);
        final isUnavailable = isBooked || isPast;
        final isSelected = _selectedTimeSlot == timeStr;

        Color bg;
        Color fg;
        BorderSide border = BorderSide.none;

        if (isSelected) {
          bg = teal;
          fg = Colors.white;
        } else if (isUnavailable) {
          bg = isDark ? const Color(0xFF1B252E) : Colors.grey.shade200;
          fg = isDark ? Colors.white30 : Colors.grey.shade500;
        } else {
          bg = isDark ? const Color(0xFF223240) : const Color(0xFFF1F5F9);
          fg = textColor;
          border = BorderSide(
            color: isDark ? const Color(0xFF2E4050) : const Color(0xFFE2E8F0),
          );
        }

        return GestureDetector(
          onTap: isUnavailable
              ? () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isPast
                            ? 'Jam $timeStr sudah terlewat hari ini.'
                            : 'Jam $timeStr sudah dipesan penuh oleh pelanggan lain.',
                      ),
                      duration: const Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              : () => setState(() => _selectedTimeSlot = timeStr),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.fromBorderSide(border),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  timeStr,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: fg,
                    decoration: isUnavailable
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                if (isBooked)
                  Positioned(
                    top: 2,
                    right: 4,
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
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

  // ============================================================
  // CARD CATATAN TAMBAHAN
  // ============================================================
  Widget _buildNotesCard(
    Color cardBg,
    Color textColor,
    Color subTextColor,
    Color borderColor,
    Color inputFill,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: TextFormField(
        controller: _notesController,
        maxLines: 3,
        decoration: _inputDecoration(
          label: 'Catatan Khusus (Opsional)',
          hint: 'Tulis keluhan detail, permintaan oli khusus, atau pesan lain untuk mekanik.',
          icon: Icons.edit_note_rounded,
          inputFill: inputFill,
          borderColor: borderColor,
          subTextColor: subTextColor,
        ),
      ),
    );
  }

  // ============================================================
  // RINGKASAN LENGKAP BOOKING
  // ============================================================
  Widget _buildFullSummaryCard(
    Color cardBg,
    Color textColor,
    Color subTextColor,
    Color borderColor,
    bool isDark,
  ) {
    final tanggalText = DateFormat(
      'EEEE, d MMMM yyyy',
      'id_ID',
    ).format(_currentSelectedDate);
    final jamText = _selectedTimeSlot ?? 'Belum dipilih';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: teal.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 12,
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
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: teal.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: teal,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Review Pesanan Sebelum Konfirmasi',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _summaryRowItem(
            'Layanan',
            widget.namaLayanan,
            textColor,
            subTextColor,
          ),
          if (widget.detailLayanan != null)
            _summaryRowItem(
              'Detail Layanan',
              widget.detailLayanan!,
              textColor,
              subTextColor,
            ),
          _summaryRowItem(
            'Kendaraan',
            _brandController.text.trim().isNotEmpty
                ? '${_brandController.text.trim()} ${_modelController.text.trim()}'
                : (widget.vehicle?.ringkasan ?? '-'),
            textColor,
            subTextColor,
          ),
          _summaryRowItem('Tanggal', tanggalText, textColor, subTextColor),
          _summaryRowItem(
            'Jam Booking',
            jamText,
            textColor,
            subTextColor,
            isHighlight: true,
          ),
          const Divider(height: 22),

          // Estimasi Biaya
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estimasi Biaya',
                    style: TextStyle(fontSize: 13, color: subTextColor),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _isPriceCustom
                        ? 'Konfirmasi di Bengkel'
                        : 'Biaya Jasa Dasar',
                    style: TextStyle(
                      fontSize: 11,
                      color: _isPriceCustom ? accentGold : Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Text(
                widget.hargaLayanan,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: teal,
                ),
              ),
            ],
          ),

          if (_isPriceCustom) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accentGold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: accentGold,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Biaya akhir disesuaikan oleh mekanik setelah motor diperiksa secara fisik di bengkel.',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _summaryRowItem(
    String label,
    String value,
    Color textColor,
    Color subTextColor, {
    bool isHighlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: subTextColor),
            ),
          ),
          const Text(': ', style: TextStyle(color: Colors.grey)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isHighlight ? FontWeight.w900 : FontWeight.w600,
                color: isHighlight ? teal : textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STICKY BOTTOM BAR CONFIRMATION
  // ============================================================
  Widget _buildStickyBottomBar(
    Color cardBg,
    Color textColor,
    Color subTextColor,
    Color borderColor,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border(top: BorderSide(color: borderColor)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Estimasi Biaya di Kiri
            Expanded(
              flex: 4,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estimasi Biaya',
                    style: TextStyle(fontSize: 11, color: subTextColor),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.hargaLayanan,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: teal,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),

            // Tombol Konfirmasi di Kanan
            Expanded(
              flex: 6,
              child: SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: _isSubmitting ? null : _confirmBooking,
                  icon: _isSubmitting
                      ? const SizedBox.shrink()
                      : const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 20,
                        ),
                  label: _isSubmitting
                      ? const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.2,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Menyimpan...',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        )
                      : const Text(
                          'Konfirmasi Booking',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                  style: FilledButton.styleFrom(
                    backgroundColor: navy,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: navy.withValues(alpha: 0.75),
                    disabledForegroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // DEKORASI INPUT FORM HELPER
  // ============================================================
  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    required Color inputFill,
    required Color borderColor,
    required Color subTextColor,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: inputFill,
      prefixIcon: Icon(icon, color: teal, size: 20),
      isDense: true,
      labelStyle: TextStyle(fontSize: 13, color: subTextColor),
      hintStyle: TextStyle(
        fontSize: 12,
        color: subTextColor.withValues(alpha: 0.7),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: teal, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }
}
