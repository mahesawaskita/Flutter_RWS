
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'booking_screen.dart';
import '../models/vehicle_model.dart';

class ServiceMotorScreen extends StatefulWidget {
  const ServiceMotorScreen({super.key});

  @override
  State<ServiceMotorScreen> createState() => _ServiceMotorScreenState();
}

class _ServiceMotorScreenState extends State<ServiceMotorScreen> {
  static const Color teal = Color(0xFF105A6A);
  static const Color navy = Color(0xFF102F49);
  static const Color mint = Color(0xFF80CBC4);

  final PageController _pageController = PageController();
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _kmController = TextEditingController();
  final TextEditingController _detailController = TextEditingController();

  int currentStep = 0;

  final List<String> complaints = [
    'Mesin sulit dinyalakan',
    'Mesin mengeluarkan suara berisik',
    'Motor terasa bergetar',
    'Rem kurang pakem',
    'Motor kehilangan tenaga',
    'Kelistrikan bermasalah',
    'Motor sering mati mendadak',
    'Lampu tidak berfungsi',
    'Motor terasa tidak stabil',
    'Lainnya',
  ];

  final List<String> selectedComplaints = [];

  // XFile menyimpan referensi file.
  // Uint8List menyimpan isi foto agar bisa ditampilkan di Chrome dan Android.
  final List<XFile> selectedImages = [];
  final List<Uint8List> selectedImageBytes = [];

  String severity = 'Sedang';
  String problemDuration = 'Baru terjadi';

  bool isPickingImage = false;

  bool get isDarkMode =>
      Theme.of(context).brightness == Brightness.dark;

  Color get textColor => Theme.of(context).colorScheme.onSurface;

  Color get secondaryTextColor =>
      Theme.of(context).textTheme.bodySmall?.color ??
      Colors.grey;

  Color get cardColor => Theme.of(context).cardColor;

  Color get pageColor => isDarkMode
      ? const Color(0xFF101820)
      : const Color(0xFFF3F6F8);

  @override
  void dispose() {
    _pageController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _kmController.dispose();
    _detailController.dispose();
    super.dispose();
  }

  // ============================================================
  // NAVIGASI
  // ============================================================

  void _nextStep() {
    if (!_validateCurrentStep()) return;

    if (currentStep < 3) {
      setState(() => currentStep++);

      _pageController.animateToPage(
        currentStep,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (currentStep > 0) {
      setState(() => currentStep--);

      _pageController.animateToPage(
        currentStep,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pop(context);
    }
  }

  bool _validateCurrentStep() {
    if (currentStep == 0 && selectedComplaints.isEmpty) {
      _showMessage('Pilih minimal satu keluhan motor.');
      return false;
    }

    if (currentStep == 1) {
      if (_brandController.text.trim().isEmpty ||
          _modelController.text.trim().isEmpty) {
        _showMessage('Isi merek dan tipe motor terlebih dahulu.');
        return false;
      }

      if (_yearController.text.trim().isNotEmpty &&
          int.tryParse(_yearController.text.trim()) == null) {
        _showMessage('Tahun kendaraan harus berupa angka.');
        return false;
      }

      if (_kmController.text.trim().isNotEmpty &&
          int.tryParse(_kmController.text.trim()) == null) {
        _showMessage('Kilometer kendaraan harus berupa angka.');
        return false;
      }
    }

    if (currentStep == 2 &&
        _detailController.text.trim().isEmpty) {
      _showMessage('Ceritakan sedikit tentang keluhan motor Anda.');
      return false;
    }

    return true;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: navy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ============================================================
  // FOTO MOTOR - KOMPATIBEL CHROME DAN ANDROID
  // ============================================================

  Future<void> _pickImages(ImageSource source) async {
    if (isPickingImage) return;

    final remaining = 5 - selectedImages.length;

    if (remaining <= 0) {
      _showMessage('Maksimal 5 foto.');
      return;
    }

    try {
      setState(() => isPickingImage = true);

      if (source == ImageSource.camera) {
        final image = await _imagePicker.pickImage(
          source: ImageSource.camera,
          imageQuality: 75,
        );

        if (image != null) {
          // Baca foto menjadi bytes, bukan menggunakan File.
          final bytes = await image.readAsBytes();

          if (!mounted) return;

          setState(() {
            selectedImages.add(image);
            selectedImageBytes.add(bytes);
          });
        }
      } else {
        final images = await _imagePicker.pickMultiImage(
          imageQuality: 75,
          limit: remaining,
        );

        if (images.isNotEmpty) {
          final acceptedImages = images.take(remaining).toList();

          // Baca semua foto yang dipilih.
          final bytesList = await Future.wait(
            acceptedImages.map((image) => image.readAsBytes()),
          );

          if (!mounted) return;

          setState(() {
            selectedImages.addAll(acceptedImages);
            selectedImageBytes.addAll(bytesList);
          });

          if (images.length > remaining) {
            _showMessage(
              'Maksimal 5 foto. Sebagian foto tidak ditambahkan.',
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        _showMessage('Gagal mengambil foto. Silakan coba lagi.');
      }
    } finally {
      if (mounted) {
        setState(() => isPickingImage = false);
      }
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: secondaryTextColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Tambahkan Foto Motor',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 18),
                _imageOption(
                  sheetContext,
                  icon: Icons.camera_alt_rounded,
                  title: 'Ambil Foto',
                  subtitle: 'Gunakan kamera perangkat',
                  source: ImageSource.camera,
                ),
                const SizedBox(height: 10),
                _imageOption(
                  sheetContext,
                  icon: Icons.photo_library_rounded,
                  title: 'Pilih dari Galeri',
                  subtitle: 'Pilih foto yang sudah tersedia',
                  source: ImageSource.gallery,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _imageOption(
    BuildContext sheetContext, {
    required IconData icon,
    required String title,
    required String subtitle,
    required ImageSource source,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () {
        Navigator.pop(sheetContext);
        _pickImages(source);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: teal.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: teal.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: teal),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: secondaryTextColor,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: teal,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }

  void _removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
      selectedImageBytes.removeAt(index);
    });
  }

  // ============================================================
  // BOOKING
  // ============================================================

  void _continueBooking() {
    final vehicle = VehicleModel(
      merek: _brandController.text.trim().isNotEmpty
          ? _brandController.text.trim()
          : '-',
      model: _modelController.text.trim().isNotEmpty
          ? _modelController.text.trim()
          : '-',
      tahun: _yearController.text.trim().isNotEmpty
          ? _yearController.text.trim()
          : null,
      kilometer: int.tryParse(_kmController.text.trim()),
      catatanKendaraan: 'Keparahan: $severity | Durasi: $problemDuration',
    );

    final complaintsText = selectedComplaints.isNotEmpty
        ? selectedComplaints.join(', ')
        : 'Pemeriksaan umum';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingScreen(
          namaLayanan: 'Service Motor',
          hargaLayanan: 'Menyesuaikan hasil pemeriksaan',
          vehicle: vehicle,
          detailLayanan: 'Keluhan: $complaintsText',
          catatanTambahan: _detailController.text.trim().isNotEmpty
              ? _detailController.text.trim()
              : null,
        ),
      ),
    );
  }

  // ============================================================
  // BUILD UTAMA
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageColor,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 5,
        leading: IconButton(
          onPressed: _previousStep,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'RWS RACING',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
                color: mint,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'Service Motor',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildProgressHeader(),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildComplaintStep(),
                _buildVehicleStep(),
                _buildDetailStep(),
                _buildSummaryStep(),
              ],
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  // ============================================================
  // HEADER PROGRESS
  // ============================================================

  Widget _buildProgressHeader() {
    const titles = [
      'Keluhan',
      'Kendaraan',
      'Detail',
      'Ringkasan',
    ];

    const descriptions = [
      'Ceritakan masalah motor Anda',
      'Lengkapi informasi kendaraan',
      'Jelaskan kondisi motor',
      'Periksa data sebelum booking',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 15, 22, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [navy, teal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'TAHAP ${currentStep + 1} DARI 4',
                style: const TextStyle(
                  color: mint,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const Spacer(),
              Text(
                '${((currentStep + 1) / 4 * 100).round()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: (currentStep + 1) / 4,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(mint),
            ),
          ),
          const SizedBox(height: 17),
          Text(
            titles[currentStep],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            descriptions[currentStep],
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TAHAP 1: KELUHAN
  // ============================================================

  Widget _buildComplaintStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepNumber('IDENTIFIKASI MASALAH'),
          const SizedBox(height: 13),
          _sectionTitle('Apa masalah motor Anda?'),
          const SizedBox(height: 8),
          _sectionDescription(
            'Pilih semua keluhan yang sedang dialami motor Anda.',
          ),
          const SizedBox(height: 20),
          _infoBanner(
            Icons.info_outline_rounded,
            'Anda dapat memilih lebih dari satu keluhan.',
          ),
          const SizedBox(height: 22),
          _fieldLabel('PILIHAN KELUHAN'),
          const SizedBox(height: 10),
          ...complaints.map(_complaintTile),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: teal.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: teal,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  '${selectedComplaints.length} keluhan dipilih',
                  style: const TextStyle(
                    color: teal,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
        ],
      ),
    );
  }

  Widget _complaintTile(String complaint) {
    final selected = selectedComplaints.contains(complaint);

    final icons = <String, IconData>{
      'Mesin sulit dinyalakan': Icons.power_settings_new_rounded,
      'Mesin mengeluarkan suara berisik': Icons.volume_up_rounded,
      'Motor terasa bergetar': Icons.vibration_rounded,
      'Rem kurang pakem': Icons.disc_full_rounded,
      'Motor kehilangan tenaga': Icons.speed_rounded,
      'Kelistrikan bermasalah': Icons.bolt_rounded,
      'Motor sering mati mendadak': Icons.warning_amber_rounded,
      'Lampu tidak berfungsi': Icons.lightbulb_outline_rounded,
      'Motor terasa tidak stabil': Icons.two_wheeler_rounded,
      'Lainnya': Icons.more_horiz_rounded,
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: selected
            ? teal.withValues(alpha: 0.09)
            : cardColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: selected
              ? teal
              : Theme.of(context).dividerColor.withValues(alpha: 0.2),
          width: selected ? 1.5 : 1,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: teal.withValues(alpha: 0.07),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () {
          setState(() {
            if (selected) {
              selectedComplaints.remove(complaint);
            } else {
              selectedComplaints.add(complaint);
            }
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: selected
                      ? teal
                      : teal.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icons[complaint] ?? Icons.build_rounded,
                  color: selected ? Colors.white : teal,
                  size: 21,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  complaint,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 23,
                height: 23,
                decoration: BoxDecoration(
                  color: selected ? teal : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? teal
                        : secondaryTextColor.withValues(alpha: 0.5),
                  ),
                ),
                child: selected
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 16,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // TAHAP 2: DATA KENDARAAN
  // ============================================================

  Widget _buildVehicleStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepNumber('INFORMASI KENDARAAN'),
          const SizedBox(height: 13),
          _sectionTitle('Kenali kendaraan Anda'),
          const SizedBox(height: 8),
          _sectionDescription(
            'Informasi ini membantu mekanik mengenali motor yang akan diperiksa.',
          ),
          const SizedBox(height: 24),
          _formCard(
            icon: Icons.two_wheeler_rounded,
            title: 'Identitas Motor',
            subtitle: 'Masukkan merek dan tipe kendaraan.',
            children: [
              _fieldLabel('Merek motor'),
              _textField(
                controller: _brandController,
                hint: 'Contoh: Honda, Yamaha, Suzuki',
                icon: Icons.motorcycle_rounded,
              ),
              const SizedBox(height: 19),
              _fieldLabel('Tipe atau model motor'),
              _textField(
                controller: _modelController,
                hint: 'Contoh: Vario 160, NMAX, Beat',
                icon: Icons.two_wheeler_rounded,
              ),
            ],
          ),
          const SizedBox(height: 15),
          _formCard(
            icon: Icons.speed_rounded,
            title: 'Kondisi Kendaraan',
            subtitle: 'Lengkapi informasi tahun dan kilometer.',
            children: [
              _fieldLabel('Tahun kendaraan'),
              _textField(
                controller: _yearController,
                hint: 'Contoh: 2023',
                icon: Icons.calendar_month_rounded,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 19),
              _fieldLabel('Kilometer kendaraan'),
              _textField(
                controller: _kmController,
                hint: 'Contoh: 12500',
                icon: Icons.speed_rounded,
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          const SizedBox(height: 15),
          _infoBanner(
            Icons.lightbulb_outline_rounded,
            'Isi kilometer berdasarkan angka yang terlihat pada odometer motor.',
          ),
          const SizedBox(height: 15),
        ],
      ),
    );
  }

  // ============================================================
  // TAHAP 3: DETAIL KELUHAN
  // ============================================================

  Widget _buildDetailStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepNumber('DETAIL PERMASALAHAN'),
          const SizedBox(height: 13),
          _sectionTitle('Ceritakan lebih detail'),
          const SizedBox(height: 8),
          _sectionDescription(
            'Semakin jelas informasi yang diberikan, semakin mudah mekanik memahami keluhan Anda.',
          ),
          const SizedBox(height: 22),
          _formCard(
            icon: Icons.description_outlined,
            title: 'Deskripsi Keluhan',
            subtitle: 'Jelaskan kondisi motor yang sedang dialami.',
            children: [
              TextField(
                controller: _detailController,
                maxLines: 5,
                maxLength: 500,
                style: TextStyle(
                  color: textColor,
                  fontSize: 13,
                ),
                decoration: _inputDecoration(
                  'Contoh: motor terasa bergetar saat kecepatan 40 km/jam...',
                  Icons.edit_note_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _formCard(
            icon: Icons.warning_amber_rounded,
            title: 'Tingkat Masalah',
            subtitle: 'Pilih tingkat keparahan masalah motor.',
            children: [
              _selectionTile(
                title: 'Ringan',
                subtitle: 'Motor masih bisa digunakan',
                icon: Icons.sentiment_satisfied_alt_rounded,
                selected: severity == 'Ringan',
                onTap: () => setState(() => severity = 'Ringan'),
              ),
              _selectionTile(
                title: 'Sedang',
                subtitle: 'Mulai mengganggu kenyamanan',
                icon: Icons.sentiment_neutral_rounded,
                selected: severity == 'Sedang',
                onTap: () => setState(() => severity = 'Sedang'),
              ),
              _selectionTile(
                title: 'Berat',
                subtitle: 'Sulit atau tidak aman digunakan',
                icon: Icons.warning_amber_rounded,
                selected: severity == 'Berat',
                onTap: () => setState(() => severity = 'Berat'),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _formCard(
            icon: Icons.access_time_rounded,
            title: 'Durasi Masalah',
            subtitle: 'Sejak kapan masalah mulai terjadi?',
            children: [
              _selectionTile(
                title: 'Baru terjadi',
                subtitle: 'Masalah baru muncul',
                icon: Icons.fiber_new_rounded,
                selected: problemDuration == 'Baru terjadi',
                onTap: () => setState(
                  () => problemDuration = 'Baru terjadi',
                ),
              ),
              _selectionTile(
                title: 'Beberapa hari terakhir',
                subtitle: 'Sudah terjadi beberapa hari',
                icon: Icons.calendar_today_rounded,
                selected: problemDuration == 'Beberapa hari terakhir',
                onTap: () => setState(
                  () => problemDuration = 'Beberapa hari terakhir',
                ),
              ),
              _selectionTile(
                title: 'Sudah lama',
                subtitle: 'Masalah sudah berlangsung cukup lama',
                icon: Icons.history_rounded,
                selected: problemDuration == 'Sudah lama',
                onTap: () => setState(
                  () => problemDuration = 'Sudah lama',
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _formCard(
            icon: Icons.photo_library_outlined,
            title: 'Foto Kondisi Motor',
            subtitle: 'Foto opsional untuk membantu mekanik.',
            children: [
              Row(
                children: [
                  Text(
                    'Foto pendukung',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${selectedImages.length}/5 foto',
                    style: TextStyle(
                      color: secondaryTextColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              if (selectedImages.isNotEmpty) ...[
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: selectedImages.length,
                    itemBuilder: (context, index) {
                      return Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 10),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: Image.memory(
                                selectedImageBytes[index],
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 5,
                              right: 5,
                              child: GestureDetector(
                                onTap: () => _removeImage(index),
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 13),
              ],
              if (selectedImages.length < 5)
                InkWell(
                  onTap: isPickingImage ? null : _showImageOptions,
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 23),
                    decoration: BoxDecoration(
                      color: teal.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: teal.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      children: [
                        if (isPickingImage)
                          const SizedBox(
                            width: 25,
                            height: 25,
                            child: CircularProgressIndicator(
                              color: teal,
                              strokeWidth: 2.5,
                            ),
                          )
                        else
                          const Icon(
                            Icons.add_a_photo_outlined,
                            color: teal,
                            size: 29,
                          ),
                        const SizedBox(height: 9),
                        Text(
                          isPickingImage
                              ? 'Memproses foto...'
                              : 'Tambah Foto Motor',
                          style: const TextStyle(
                            color: teal,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Maksimal 5 foto',
                          style: TextStyle(
                            color: secondaryTextColor,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 15),
        ],
      ),
    );
  }

  // ============================================================
  // TAHAP 4: RINGKASAN
  // ============================================================

  Widget _buildSummaryStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepNumber('KONFIRMASI DATA'),
          const SizedBox(height: 13),
          _sectionTitle('Periksa kembali data Anda'),
          const SizedBox(height: 8),
          _sectionDescription(
            'Pastikan informasi kendaraan dan keluhan sudah benar sebelum melanjutkan booking.',
          ),
          const SizedBox(height: 22),
          _summaryCard(
            title: 'Keluhan Motor',
            icon: Icons.build_circle_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: selectedComplaints.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: teal,
                        size: 17,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          item,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          _summaryCard(
            title: 'Informasi Kendaraan',
            icon: Icons.two_wheeler_rounded,
            child: Column(
              children: [
                _summaryRow('Merek', _brandController.text),
                _summaryRow('Tipe', _modelController.text),
                _summaryRow(
                  'Tahun',
                  _yearController.text.isEmpty
                      ? '-'
                      : _yearController.text,
                ),
                _summaryRow(
                  'Kilometer',
                  _kmController.text.isEmpty
                      ? '-'
                      : '${_kmController.text} km',
                ),
              ],
            ),
          ),
          _summaryCard(
            title: 'Detail Keluhan',
            icon: Icons.description_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _summaryRow('Tingkat masalah', severity),
                _summaryRow('Mulai terjadi', problemDuration),
                const SizedBox(height: 9),
                Text(
                  'Penjelasan keluhan',
                  style: TextStyle(
                    color: secondaryTextColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: teal.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _detailController.text,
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
          if (selectedImages.isNotEmpty)
            _summaryCard(
              title: 'Foto Pendukung',
              icon: Icons.photo_library_outlined,
              child: SizedBox(
                height: 75,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: selectedImages.length,
                  itemBuilder: (context, index) {
                    return Container(
                      width: 75,
                      margin: const EdgeInsets.only(right: 9),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          selectedImageBytes[index],
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          Container(
            margin: const EdgeInsets.only(top: 5, bottom: 15),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: teal.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: teal.withValues(alpha: 0.12),
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: teal,
                  size: 21,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Informasi ini membantu mekanik memahami keluhan Anda. '
                    'Penyebab kerusakan dan biaya akhir tetap perlu diperiksa '
                    'oleh mekanik.',
                    style: TextStyle(
                      color: teal,
                      fontSize: 11,
                      height: 1.5,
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
  // KOMPONEN UI
  // ============================================================

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: textColor,
        fontSize: 22,
        fontWeight: FontWeight.w900,
        letterSpacing: -0.5,
      ),
    );
  }

  Widget _sectionDescription(String description) {
    return Text(
      description,
      style: TextStyle(
        color: secondaryTextColor,
        fontSize: 12,
        height: 1.6,
      ),
    );
  }

  Widget _stepNumber(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: teal.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: teal,
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _infoBanner(IconData icon, String message) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: teal.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: teal.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: teal, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: teal,
                fontSize: 11,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: secondaryTextColor,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _formCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: teal.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: teal, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(
        color: textColor,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      decoration: _inputDecoration(hint, icon),
    );
  }

  InputDecoration _inputDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: secondaryTextColor.withValues(alpha: 0.8),
        fontSize: 11,
      ),
      prefixIcon: Icon(
        icon,
        color: teal,
        size: 20,
      ),
      filled: true,
      fillColor: isDarkMode
          ? const Color(0xFF182630)
          : const Color(0xFFF7F9FA),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: teal,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _selectionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: selected
            ? teal.withValues(alpha: 0.09)
            : (isDarkMode
                ? const Color(0xFF182630)
                : const Color(0xFFF7F9FA)),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: selected
              ? teal
              : Theme.of(context).dividerColor.withValues(alpha: 0.2),
          width: selected ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: selected ? teal : teal.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: selected ? Colors.white : teal,
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined,
                color: selected ? teal : secondaryTextColor,
                size: 21,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: teal.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: teal, size: 20),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          child,
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: TextStyle(
                color: secondaryTextColor,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: textColor,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TOMBOL BAWAH
  // ============================================================

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 15),
      decoration: BoxDecoration(
        color: cardColor,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.15),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (currentStep > 0) ...[
              SizedBox(
                width: 112,
                child: OutlinedButton(
                  onPressed: _previousStep,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: teal,
                    side: const BorderSide(
                      color: teal,
                      width: 1.2,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'Kembali',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: ElevatedButton(
                onPressed: currentStep == 3
                    ? _continueBooking
                    : _nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: teal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      currentStep == 3
                          ? 'Lanjutkan Booking'
                          : 'Lanjutkan',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
