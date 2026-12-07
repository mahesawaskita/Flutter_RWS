import 'package:flutter/material.dart';

import 'booking_screen.dart';
import '../models/vehicle_model.dart';

class GantiOliScreen extends StatefulWidget {
  const GantiOliScreen({super.key});

  @override
  State<GantiOliScreen> createState() => _GantiOliScreenState();
}

class _GantiOliScreenState extends State<GantiOliScreen> {
  static const Color teal = Color(0xFF105A6A);
  static const Color navy = Color(0xFF102F49);
  static const Color mint = Color(0xFF80CBC4);

  final PageController _pageController = PageController();
  final TextEditingController _kmController = TextEditingController();

  int currentStep = 0;

  String? selectedOilType;
  String? selectedBrand;
  String? selectedModel;
  String? selectedYear;
  String? selectedOilBrand;
  String? selectedViscosity;

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get textColor => Theme.of(context).colorScheme.onSurface;

  Color get secondaryTextColor =>
      Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey;

  Color get cardColor => Theme.of(context).cardColor;

  Color get pageColor =>
      isDarkMode ? const Color(0xFF101820) : const Color(0xFFF3F6F8);

  final Map<String, List<String>> motorcycleModels = {
    'Honda': [
      'Beat',
      'Vario 125',
      'Vario 160',
      'PCX 160',
      'Scoopy',
      'CB150R',
      'Supra X 125',
    ],
    'Yamaha': [
      'Mio',
      'Gear 125',
      'Fazzio',
      'Aerox 155',
      'NMAX',
      'Lexi',
      'R15',
      'Vixion',
    ],
    'Suzuki': ['Nex II', 'Address', 'Satria F150', 'GSX-R150'],
    'Kawasaki': ['Ninja 250', 'KLX 150', 'W175', 'ZX-25R'],
    'Vespa': ['LX 125', 'Sprint', 'Primavera', 'GTS'],
  };

  final List<String> years = List.generate(
    27,
    (index) => (2026 - index).toString(),
  );

  final List<String> oilBrands = [
    'Yamalube',
    'Shell',
    'Motul',
    'Castrol',
    'Federal Oil',
    'AHM Oil',
    'Rekomendasi mekanik',
  ];

  final List<String> viscosities = [
    '10W-30',
    '10W-40',
    '20W-40',
    '20W-50',
    '5W-30',
    'Rekomendasi mekanik',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _kmController.dispose();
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
    if (currentStep == 0 && selectedOilType == null) {
      _showMessage('Pilih jenis oli terlebih dahulu.');
      return false;
    }

    if (currentStep == 1) {
      if (selectedBrand == null ||
          selectedModel == null ||
          selectedYear == null ||
          _kmController.text.trim().isEmpty) {
        _showMessage('Lengkapi data kendaraan terlebih dahulu.');
        return false;
      }

      if (int.tryParse(_kmController.text.trim()) == null) {
        _showMessage('Kilometer harus berupa angka.');
        return false;
      }
    }

    if (currentStep == 2) {
      if (selectedOilBrand == null || selectedViscosity == null) {
        _showMessage('Pilih merek dan kekentalan oli terlebih dahulu.');
        return false;
      }
    }

    return true;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: navy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _continueBooking() {
    final vehicle = VehicleModel(
      merek: selectedBrand ?? '-',
      model: selectedModel ?? '-',
      tahun: selectedYear,
    );

    final oilType = selectedOilType ?? 'Oli Standar';
    final productInfo = [
      if (selectedOilBrand != null) selectedOilBrand,
      if (selectedViscosity != null) selectedViscosity,
    ].join(' ');

    final detail = productInfo.isNotEmpty
        ? 'Tipe: $oilType | Produk: $productInfo'
        : 'Tipe: $oilType';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingScreen(
          namaLayanan: 'Ganti Oli ($oilType)',
          hargaLayanan: 'Menyesuaikan jenis dan produk oli',
          vehicle: vehicle,
          detailLayanan: detail,
          catatanTambahan: productInfo.isNotEmpty
              ? 'Penggantian oli $productInfo'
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
              'Ganti Oli',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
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
                _buildOilTypeStep(),
                _buildVehicleStep(),
                _buildOilProductStep(),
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
    const titles = ['Jenis Oli', 'Kendaraan', 'Produk Oli', 'Ringkasan'];

    const descriptions = [
      'Tentukan jenis oli yang ingin diganti',
      'Lengkapi informasi kendaraan Anda',
      'Pilih produk oli yang diinginkan',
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
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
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
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TAHAP 1: JENIS OLI
  // ============================================================

  Widget _buildOilTypeStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepNumber('PILIH JENIS OLI'),
          const SizedBox(height: 13),
          _sectionTitle('Oli apa yang ingin diganti?'),
          const SizedBox(height: 8),
          _sectionDescription(
            'Pilih jenis oli yang sesuai dengan kebutuhan kendaraan Anda.',
          ),
          const SizedBox(height: 23),
          _formCard(
            icon: Icons.oil_barrel_rounded,
            title: 'Jenis Penggantian Oli',
            subtitle: 'Pilih salah satu jenis oli berikut.',
            children: [
              _fieldLabel('JENIS OLI'),
              _dropdown<String>(
                value: selectedOilType,
                hint: 'Pilih jenis oli',
                icon: Icons.oil_barrel_rounded,
                items: const [
                  DropdownMenuItem(
                    value: 'Oli mesin',
                    child: Text('Oli mesin'),
                  ),
                  DropdownMenuItem(
                    value: 'Oli gardan',
                    child: Text('Oli gardan'),
                  ),
                  DropdownMenuItem(
                    value: 'Belum tahu / rekomendasi mekanik',
                    child: Text('Belum tahu / rekomendasi mekanik'),
                  ),
                ],
                onChanged: (value) {
                  setState(() => selectedOilType = value);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          _infoBanner(
            Icons.info_outline_rounded,
            'Jika belum mengetahui jenis oli yang cocok, pilih opsi rekomendasi mekanik.',
          ),
          const SizedBox(height: 20),
          _buildOilIllustration(),
        ],
      ),
    );
  }

  Widget _buildOilIllustration() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: teal.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: teal.withValues(alpha: 0.12)),
      ),
      child: const Row(
        children: [
          Icon(Icons.settings_rounded, color: teal, size: 39),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perawatan Mesin Lebih Optimal',
                  style: TextStyle(
                    color: teal,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Gunakan oli yang sesuai dengan spesifikasi kendaraan.',
                  style: TextStyle(color: teal, fontSize: 10, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TAHAP 2: DATA KENDARAAN
  // ============================================================

  Widget _buildVehicleStep() {
    final models = selectedBrand == null
        ? <String>[]
        : motorcycleModels[selectedBrand] ?? [];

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
            'Lengkapi data kendaraan agar mekanik dapat menentukan oli yang sesuai.',
          ),
          const SizedBox(height: 24),
          _formCard(
            icon: Icons.two_wheeler_rounded,
            title: 'Identitas Motor',
            subtitle: 'Pilih merek dan tipe kendaraan.',
            children: [
              _fieldLabel('MEREK MOTOR'),
              _dropdown<String>(
                value: selectedBrand,
                hint: 'Pilih merek motor',
                icon: Icons.motorcycle_rounded,
                items: motorcycleModels.keys.map((brand) {
                  return DropdownMenuItem(value: brand, child: Text(brand));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedBrand = value;
                    selectedModel = null;
                  });
                },
              ),
              const SizedBox(height: 19),
              _fieldLabel('TIPE / MODEL MOTOR'),
              _dropdown<String>(
                value: selectedModel,
                hint: selectedBrand == null
                    ? 'Pilih merek motor terlebih dahulu'
                    : 'Pilih tipe motor',
                icon: Icons.two_wheeler_rounded,
                items: models.map((model) {
                  return DropdownMenuItem(value: model, child: Text(model));
                }).toList(),
                onChanged: selectedBrand == null
                    ? null
                    : (value) {
                        setState(() => selectedModel = value);
                      },
              ),
            ],
          ),
          const SizedBox(height: 15),
          _formCard(
            icon: Icons.speed_rounded,
            title: 'Kondisi Kendaraan',
            subtitle: 'Pilih tahun dan isi kilometer motor.',
            children: [
              _fieldLabel('TAHUN KENDARAAN'),
              _dropdown<String>(
                value: selectedYear,
                hint: 'Pilih tahun kendaraan',
                icon: Icons.calendar_month_rounded,
                items: years.map((year) {
                  return DropdownMenuItem(value: year, child: Text(year));
                }).toList(),
                onChanged: (value) {
                  setState(() => selectedYear = value);
                },
              ),
              const SizedBox(height: 19),
              _fieldLabel('KILOMETER KENDARAAN'),
              TextField(
                controller: _kmController,
                keyboardType: TextInputType.number,
                style: TextStyle(
                  color: textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                decoration: _inputDecoration(
                  'Contoh: 12500',
                  Icons.speed_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          _infoBanner(
            Icons.lightbulb_outline_rounded,
            'Isi kilometer sesuai angka yang terlihat pada odometer motor.',
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TAHAP 3: PILIH PRODUK OLI
  // ============================================================

  Widget _buildOilProductStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepNumber('PILIH PRODUK OLI'),
          const SizedBox(height: 13),
          _sectionTitle('Tentukan oli pilihan Anda'),
          const SizedBox(height: 8),
          _sectionDescription(
            'Pilih merek dan kekentalan oli. Jika belum yakin, Anda dapat meminta rekomendasi mekanik.',
          ),
          const SizedBox(height: 23),
          _formCard(
            icon: Icons.inventory_2_outlined,
            title: 'Pilihan Produk',
            subtitle: 'Tentukan merek oli yang ingin digunakan.',
            children: [
              _fieldLabel('MEREK OLI'),
              _dropdown<String>(
                value: selectedOilBrand,
                hint: 'Pilih merek oli',
                icon: Icons.oil_barrel_rounded,
                items: oilBrands.map((brand) {
                  return DropdownMenuItem(value: brand, child: Text(brand));
                }).toList(),
                onChanged: (value) {
                  setState(() => selectedOilBrand = value);
                },
              ),
              const SizedBox(height: 20),
              _fieldLabel('JENIS / KEKENTALAN OLI'),
              _dropdown<String>(
                value: selectedViscosity,
                hint: 'Pilih kekentalan oli',
                icon: Icons.water_drop_outlined,
                items: viscosities.map((viscosity) {
                  return DropdownMenuItem(
                    value: viscosity,
                    child: Text(viscosity),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => selectedViscosity = value);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          _infoBanner(
            Icons.engineering_rounded,
            'Pilihan merek dan kekentalan di atas merupakan contoh. Sesuaikan dengan produk yang benar-benar tersedia di bengkel RWS.',
          ),
          const SizedBox(height: 15),
          _formCard(
            icon: Icons.verified_outlined,
            title: 'Butuh Rekomendasi?',
            subtitle: 'Mekanik dapat membantu menentukan oli yang sesuai.',
            children: [
              _selectionInfo(
                icon: Icons.support_agent_rounded,
                title: 'Rekomendasi Mekanik',
                subtitle: 'Pilih opsi ini pada merek dan kekentalan jika ingin berkonsultasi.',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _selectionInfo({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: teal.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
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
            child: Icon(icon, color: teal),
          ),
          const SizedBox(width: 12),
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
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: secondaryTextColor,
                    fontSize: 10,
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
            'Pastikan jenis oli dan informasi kendaraan sudah benar sebelum melanjutkan booking.',
          ),
          const SizedBox(height: 22),
          _summaryCard(
            title: 'Jenis Penggantian Oli',
            icon: Icons.oil_barrel_rounded,
            child: Column(
              children: [_summaryRow('Jenis oli', selectedOilType ?? '-')],
            ),
          ),
          _summaryCard(
            title: 'Informasi Kendaraan',
            icon: Icons.two_wheeler_rounded,
            child: Column(
              children: [
                _summaryRow('Merek', selectedBrand ?? '-'),
                _summaryRow('Tipe', selectedModel ?? '-'),
                _summaryRow('Tahun', selectedYear ?? '-'),
                _summaryRow('Kilometer', '${_kmController.text} km'),
              ],
            ),
          ),
          _summaryCard(
            title: 'Pilihan Produk Oli',
            icon: Icons.inventory_2_outlined,
            child: Column(
              children: [
                _summaryRow('Merek oli', selectedOilBrand ?? '-'),
                _summaryRow('Kekentalan', selectedViscosity ?? '-'),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 5, bottom: 15),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: teal.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: teal.withValues(alpha: 0.12)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, color: teal, size: 21),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pilihan oli akan dikonfirmasi kembali oleh mekanik. '
                    'Ketersediaan produk dan biaya akhir mengikuti kondisi bengkel.',
                    style: TextStyle(color: teal, fontSize: 11, height: 1.5),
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
      style: TextStyle(color: secondaryTextColor, fontSize: 12, height: 1.6),
    );
  }

  Widget _stepNumber(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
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
        border: Border.all(color: teal.withValues(alpha: 0.12)),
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
        label,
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
                      style: TextStyle(color: secondaryTextColor, fontSize: 10),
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

  // Dropdown dengan desain seragam.
  Widget _dropdown<T>({
    required T? value,
    required String hint,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?>? onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: teal,
        size: 24,
      ),
      style: TextStyle(
        color: textColor,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      dropdownColor: cardColor,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: secondaryTextColor.withValues(alpha: 0.8),
          fontSize: 11,
        ),
        prefixIcon: Icon(icon, color: teal, size: 20),
        filled: true,
        fillColor: isDarkMode
            ? const Color(0xFF182630)
            : const Color(0xFFF7F9FA),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 14,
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
          borderSide: const BorderSide(color: teal, width: 1.5),
        ),
      ),
      items: items,
      onChanged: onChanged,
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: secondaryTextColor.withValues(alpha: 0.8),
        fontSize: 11,
      ),
      prefixIcon: Icon(icon, color: teal, size: 20),
      filled: true,
      fillColor: isDarkMode ? const Color(0xFF182630) : const Color(0xFFF7F9FA),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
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
        borderSide: const BorderSide(color: teal, width: 1.5),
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
              style: TextStyle(color: secondaryTextColor, fontSize: 11),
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
                    side: const BorderSide(color: teal, width: 1.2),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'Kembali',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: ElevatedButton(
                onPressed: currentStep == 3 ? _continueBooking : _nextStep,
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
                      currentStep == 3 ? 'Lanjutkan Booking' : 'Lanjutkan',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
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
