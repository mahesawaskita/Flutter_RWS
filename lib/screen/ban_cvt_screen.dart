import 'package:flutter/material.dart';

import 'booking_screen.dart';
import '../models/vehicle_model.dart';

class BanCvtScreen extends StatefulWidget {
  const BanCvtScreen({super.key});

  @override
  State<BanCvtScreen> createState() => _BanCvtScreenState();
}

class _BanCvtScreenState extends State<BanCvtScreen> {
  static const Color teal = Color(0xFF105A6A);
  static const Color navy = Color(0xFF102F49);
  static const Color mint = Color(0xFFB8E3DA);

  int currentStep = 0;

  String? selectedService;
  String? selectedBrand;
  String? selectedModel;
  String? selectedYear;
  String? selectedCC;
  String? selectedTirePosition;
  String? selectedTireType;
  String? selectedTireBrand;

  final Set<String> selectedCvtJobs = {};

  final kilometerController = TextEditingController();
  final tireSizeController = TextEditingController();
  final complaintController = TextEditingController();

  final serviceOptions = [
    'Ganti Ban',
    'Tambal Ban',
    'Pemeriksaan Ban',
    'Servis CVT',
    'Ganti Komponen CVT',
    'Rekomendasi Mekanik',
  ];

  final brands = ['Honda', 'Yamaha', 'Suzuki', 'Kawasaki', 'Vespa', 'Lainnya'];

  final Map<String, List<String>> motorcycleModels = {
    'Honda': [
      'Beat',
      'Vario 125',
      'Vario 150',
      'Vario 160',
      'Scoopy',
      'PCX 160',
      'ADV 160',
      'CB150R',
      'CBR150R',
      'Supra X',
      'Revo',
      'Lainnya',
    ],
    'Yamaha': [
      'Mio',
      'Gear',
      'Fazzio',
      'Grand Filano',
      'FreeGo',
      'NMAX',
      'Aerox',
      'Lexi',
      'Vixion',
      'R15',
      'Lainnya',
    ],
    'Suzuki': [
      'Nex II',
      'Address',
      'Satria FU',
      'GSX-R150',
      'GSX-S150',
      'Lainnya',
    ],
    'Kawasaki': ['Ninja 250', 'Ninja ZX-25R', 'KLX 150', 'W175', 'Lainnya'],
    'Vespa': ['LX', 'Sprint', 'Primavera', 'GTS', 'Lainnya'],
    'Lainnya': ['Model lainnya'],
  };

  final List<String> years = [
    for (int year = 2026; year >= 2000; year--) '$year',
  ];

  final ccOptions = [
    '50 - 110 CC',
    '111 - 125 CC',
    '126 - 150 CC',
    '151 - 160 CC',
    '161 - 200 CC',
    '201 - 250 CC',
    '251 - 400 CC',
    'Di atas 400 CC',
  ];

  final tirePositions = ['Ban Depan', 'Ban Belakang', 'Ban Depan dan Belakang'];

  final tireTypes = [
    'Tubeless',
    'Tube Type (Menggunakan ban dalam)',
    'Belum tahu',
  ];

  final tireBrands = [
    'Michelin',
    'Pirelli',
    'IRC',
    'FDR',
    'Aspira',
    'Corsa',
    'Bridgestone',
    'Tidak ada preferensi',
    'Rekomendasi mekanik',
  ];

  final cvtJobs = [
    'Pembersihan ruang CVT',
    'Pemeriksaan V-belt',
    'Pemeriksaan roller',
    'Pemeriksaan kampas ganda',
    'Pemeriksaan pulley',
    'Pemeriksaan rumah roller',
    'Penggantian V-belt',
    'Penggantian roller',
    'Penggantian kampas ganda',
  ];

  bool get isTireService =>
      selectedService == 'Ganti Ban' ||
      selectedService == 'Tambal Ban' ||
      selectedService == 'Pemeriksaan Ban';

  bool get isCvtService =>
      selectedService == 'Servis CVT' ||
      selectedService == 'Ganti Komponen CVT';

  bool get isRecommendation => selectedService == 'Rekomendasi Mekanik';

  @override
  void dispose() {
    kilometerController.dispose();
    tireSizeController.dispose();
    complaintController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: navy,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void nextStep() {
    if (currentStep == 0 && selectedService == null) {
      showMessage('Silakan pilih jenis layanan terlebih dahulu.');
      return;
    }

    if (currentStep == 1) {
      if (selectedBrand == null ||
          selectedModel == null ||
          selectedYear == null ||
          selectedCC == null ||
          kilometerController.text.trim().isEmpty) {
        showMessage('Lengkapi semua data kendaraan terlebih dahulu.');
        return;
      }

      if (int.tryParse(kilometerController.text.trim()) == null) {
        showMessage('Masukkan kilometer kendaraan dalam angka.');
        return;
      }
    }

    if (currentStep == 2) {
      if (isTireService) {
        if (selectedTirePosition == null) {
          showMessage('Pilih posisi ban terlebih dahulu.');
          return;
        }

        if (selectedService == 'Ganti Ban' &&
            tireSizeController.text.trim().isEmpty) {
          showMessage('Masukkan ukuran ban yang ingin digunakan.');
          return;
        }

        if (selectedService == 'Ganti Ban' && selectedTireType == null) {
          showMessage('Pilih jenis ban terlebih dahulu.');
          return;
        }
      }

      if (isCvtService && selectedCvtJobs.isEmpty) {
        showMessage('Pilih minimal satu pekerjaan CVT.');
        return;
      }

      if (isRecommendation && complaintController.text.trim().isEmpty) {
        showMessage('Ceritakan keluhan kendaraan terlebih dahulu.');
        return;
      }
    }

    if (currentStep < 3) {
      setState(() => currentStep++);
    } else {
      goToBooking();
    }
  }

  void previousStep() {
    if (currentStep > 0) {
      setState(() => currentStep--);
    } else {
      Navigator.pop(context);
    }
  }

  void goToBooking() {
    final vehicle = VehicleModel(
      merek: selectedBrand ?? '-',
      model: selectedModel ?? '-',
      tahun: selectedYear,
      kapasitasCC: selectedCC,
      kilometer: int.tryParse(kilometerController.text.trim()),
    );

    final details = <String>[];
    if (selectedTireBrand != null) {
      details.add(
        'Ban: $selectedTireBrand ($selectedTirePosition - $selectedTireType)',
      );
    }
    if (tireSizeController.text.trim().isNotEmpty) {
      details.add('Ukuran: ${tireSizeController.text.trim()}');
    }
    if (selectedCvtJobs.isNotEmpty) {
      details.add('CVT: ${selectedCvtJobs.join(", ")}');
    }

    final detailText = details.isNotEmpty
        ? details.join(' | ')
        : (selectedService ?? 'Ban & CVT');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingScreen(
          namaLayanan: 'Ban & CVT - $selectedService',
          hargaLayanan: 'Menyesuaikan jenis layanan dan hasil pemeriksaan',
          vehicle: vehicle,
          detailLayanan: detailText,
          catatanTambahan: complaintController.text.trim().isNotEmpty
              ? complaintController.text.trim()
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = Theme.of(context).scaffoldBackgroundColor;
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final mutedColor = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'RWS RACING',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                letterSpacing: 1,
              ),
            ),
            Text('Layanan Ban & CVT', style: TextStyle(fontSize: 11)),
          ],
        ),
      ),
      body: Column(
        children: [
          buildProgress(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: SingleChildScrollView(
                key: ValueKey(currentStep),
                padding: const EdgeInsets.all(20),
                child: buildCurrentStep(cardColor, textColor, mutedColor),
              ),
            ),
          ),
          buildBottomButtons(),
        ],
      ),
    );
  }

  Widget buildProgress() {
    const steps = ['Jenis Layanan', 'Kendaraan', 'Detail', 'Ringkasan'];

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [navy, teal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(4, (index) {
              return Expanded(
                child: Container(
                  height: 5,
                  margin: EdgeInsets.only(right: index == 3 ? 0 : 6),
                  decoration: BoxDecoration(
                    color: index <= currentStep ? mint : Colors.white24,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(4, (index) {
              return Text(
                steps[index],
                style: TextStyle(
                  color: index == currentStep ? Colors.white : Colors.white60,
                  fontSize: 10,
                  fontWeight: index == currentStep
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget buildCurrentStep(Color cardColor, Color textColor, Color mutedColor) {
    switch (currentStep) {
      case 0:
        return buildServiceStep(cardColor, textColor, mutedColor);
      case 1:
        return buildVehicleStep(cardColor, textColor, mutedColor);
      case 2:
        return buildDetailStep(cardColor, textColor, mutedColor);
      default:
        return buildSummaryStep(cardColor, textColor, mutedColor);
    }
  }

  Widget buildSectionTitle(
    String title,
    String subtitle,
    Color textColor,
    Color mutedColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(subtitle, style: TextStyle(fontSize: 13, color: mutedColor)),
        const SizedBox(height: 20),
      ],
    );
  }

  // TAHAP 1: PILIH LAYANAN

  Widget buildServiceStep(Color cardColor, Color textColor, Color mutedColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle(
          'Pilih Layanan Ban & CVT',
          'Pilih layanan yang sesuai dengan kebutuhan motor kamu.',
          textColor,
          mutedColor,
        ),
        ...serviceOptions.map((option) {
          final selected = selectedService == option;

          IconData icon;
          String description;

          switch (option) {
            case 'Ganti Ban':
              icon = Icons.tire_repair;
              description = 'Penggantian ban motor depan atau belakang.';
              break;
            case 'Tambal Ban':
              icon = Icons.build_circle_outlined;
              description = 'Perbaikan ban yang bocor atau tertusuk benda.';
              break;
            case 'Pemeriksaan Ban':
              icon = Icons.search;
              description = 'Pemeriksaan kondisi dan kelayakan ban motor.';
              break;
            case 'Servis CVT':
              icon = Icons.settings;
              description = 'Pembersihan dan pemeriksaan komponen CVT.';
              break;
            case 'Ganti Komponen CVT':
              icon = Icons.settings_suggest;
              description = 'Penggantian komponen CVT yang sudah aus.';
              break;
            default:
              icon = Icons.support_agent;
              description =
                  'Konsultasikan masalah ban atau CVT dengan mekanik.';
          }

          return GestureDetector(
            onTap: () {
              setState(() => selectedService = option);
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? teal : Colors.grey.withValues(alpha: 0.25),
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: teal.withValues(alpha: 0.1),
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
                          option,
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          description,
                          style: TextStyle(color: mutedColor, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: selected ? teal : mutedColor,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // TAHAP 2: DATA KENDARAAN

  Widget buildVehicleStep(Color cardColor, Color textColor, Color mutedColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle(
          'Data Kendaraan',
          'Masukkan informasi motor yang akan ditangani.',
          textColor,
          mutedColor,
        ),
        buildDropdown(
          label: 'Merek Motor',
          hint: 'Pilih merek motor',
          value: selectedBrand,
          items: brands,
          onChanged: (value) {
            setState(() {
              selectedBrand = value;
              selectedModel = null;
            });
          },
          cardColor: cardColor,
          textColor: textColor,
        ),
        const SizedBox(height: 16),
        buildDropdown(
          label: 'Model Motor',
          hint: 'Pilih model motor',
          value: selectedModel,
          items: selectedBrand == null
              ? []
              : motorcycleModels[selectedBrand] ?? [],
          onChanged: (value) {
            setState(() => selectedModel = value);
          },
          cardColor: cardColor,
          textColor: textColor,
        ),
        const SizedBox(height: 16),
        buildDropdown(
          label: 'Tahun Motor',
          hint: 'Pilih tahun motor',
          value: selectedYear,
          items: years,
          onChanged: (value) {
            setState(() => selectedYear = value);
          },
          cardColor: cardColor,
          textColor: textColor,
        ),
        const SizedBox(height: 16),
        buildDropdown(
          label: 'Kapasitas Mesin',
          hint: 'Pilih kapasitas CC motor',
          value: selectedCC,
          items: ccOptions,
          onChanged: (value) {
            setState(() => selectedCC = value);
          },
          cardColor: cardColor,
          textColor: textColor,
        ),
        const SizedBox(height: 16),
        buildTextField(
          label: 'Kilometer Kendaraan',
          hint: 'Contoh: 15000',
          controller: kilometerController,
          icon: Icons.speed,
          cardColor: cardColor,
          textColor: textColor,
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  // TAHAP 3: FORMULIR DINAMIS

  Widget buildDetailStep(Color cardColor, Color textColor, Color mutedColor) {
    if (isTireService) {
      return buildTireDetail(cardColor, textColor, mutedColor);
    }

    if (isCvtService) {
      return buildCvtDetail(cardColor, textColor, mutedColor);
    }

    return buildRecommendationDetail(cardColor, textColor, mutedColor);
  }

  Widget buildTireDetail(Color cardColor, Color textColor, Color mutedColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle(
          'Detail Layanan Ban',
          'Lengkapi informasi ban yang ingin ditangani.',
          textColor,
          mutedColor,
        ),
        buildDropdown(
          label: 'Posisi Ban',
          hint: 'Pilih posisi ban',
          value: selectedTirePosition,
          items: tirePositions,
          onChanged: (value) {
            setState(() => selectedTirePosition = value);
          },
          cardColor: cardColor,
          textColor: textColor,
        ),
        if (selectedService == 'Ganti Ban') ...[
          const SizedBox(height: 16),
          buildTextField(
            label: 'Ukuran Ban',
            hint: 'Contoh: 80/90-14',
            controller: tireSizeController,
            icon: Icons.tire_repair,
            cardColor: cardColor,
            textColor: textColor,
          ),
          const SizedBox(height: 16),
          buildDropdown(
            label: 'Jenis Ban',
            hint: 'Pilih jenis ban',
            value: selectedTireType,
            items: tireTypes,
            onChanged: (value) {
              setState(() => selectedTireType = value);
            },
            cardColor: cardColor,
            textColor: textColor,
          ),
          const SizedBox(height: 16),
          buildDropdown(
            label: 'Merek Ban yang Diinginkan',
            hint: 'Pilih merek ban',
            value: selectedTireBrand,
            items: tireBrands,
            onChanged: (value) {
              setState(() => selectedTireBrand = value);
            },
            cardColor: cardColor,
            textColor: textColor,
          ),
        ],
        if (selectedService == 'Tambal Ban') ...[
          const SizedBox(height: 16),
          infoCard(
            'Informasi',
            'Mekanik akan memeriksa titik kebocoran dan menentukan metode perbaikan yang sesuai.',
          ),
        ],
        if (selectedService == 'Pemeriksaan Ban') ...[
          const SizedBox(height: 16),
          infoCard(
            'Informasi',
            'Mekanik akan memeriksa kondisi permukaan ban, ketebalan tapak, dan tekanan angin.',
          ),
        ],
      ],
    );
  }

  Widget buildCvtDetail(Color cardColor, Color textColor, Color mutedColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle(
          'Detail Layanan CVT',
          'Pilih komponen atau pekerjaan CVT yang ingin diperiksa.',
          textColor,
          mutedColor,
        ),
        ...cvtJobs.map((job) {
          final selected = selectedCvtJobs.contains(job);

          return Container(
            margin: const EdgeInsets.only(bottom: 9),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? teal : Colors.grey.withValues(alpha: 0.2),
              ),
            ),
            child: CheckboxListTile(
              value: selected,
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    selectedCvtJobs.add(job);
                  } else {
                    selectedCvtJobs.remove(job);
                  }
                });
              },
              activeColor: teal,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              title: Text(
                job,
                style: TextStyle(color: textColor, fontSize: 13),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          );
        }),
        const SizedBox(height: 10),
        infoCard(
          'Catatan',
          'Mekanik akan memeriksa kondisi komponen dan mengonfirmasi kebutuhan penggantian sebelum pengerjaan.',
        ),
      ],
    );
  }

  Widget buildRecommendationDetail(
    Color cardColor,
    Color textColor,
    Color mutedColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle(
          'Ceritakan Keluhan Motor',
          'Jelaskan masalah yang kamu alami agar mekanik dapat melakukan pemeriksaan.',
          textColor,
          mutedColor,
        ),
        buildTextField(
          label: 'Keluhan Kendaraan',
          hint:
              'Contoh: Ban sering kempes atau muncul suara berisik dari CVT...',
          controller: complaintController,
          icon: Icons.edit_note,
          cardColor: cardColor,
          textColor: textColor,
          maxLines: 5,
        ),
        const SizedBox(height: 16),
        infoCard(
          'Rekomendasi Mekanik',
          'Mekanik akan menentukan apakah motor membutuhkan pemeriksaan ban, servis CVT, atau keduanya.',
        ),
      ],
    );
  }

  // TAHAP 4: RINGKASAN

  Widget buildSummaryStep(Color cardColor, Color textColor, Color mutedColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle(
          'Ringkasan Pesanan',
          'Periksa kembali data layanan dan kendaraan kamu.',
          textColor,
          mutedColor,
        ),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.receipt_long, color: teal, size: 24),
                  SizedBox(width: 10),
                  Text(
                    'DETAIL PESANAN',
                    style: TextStyle(
                      color: teal,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              summaryRow('Jenis Layanan', selectedService ?? '-'),
              const Divider(height: 22),
              summaryRow('Merek Motor', selectedBrand ?? '-'),
              summaryRow('Model Motor', selectedModel ?? '-'),
              summaryRow('Tahun Motor', selectedYear ?? '-'),
              summaryRow('Kapasitas Mesin', selectedCC ?? '-'),
              summaryRow('Kilometer', '${kilometerController.text} KM'),
              const Divider(height: 22),
              if (isTireService) ...[
                const Text(
                  'DETAIL BAN',
                  style: TextStyle(
                    color: teal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                summaryRow('Posisi Ban', selectedTirePosition ?? '-'),
                if (selectedService == 'Ganti Ban') ...[
                  summaryRow(
                    'Ukuran Ban',
                    tireSizeController.text.isEmpty
                        ? '-'
                        : tireSizeController.text,
                  ),
                  summaryRow('Jenis Ban', selectedTireType ?? '-'),
                  summaryRow('Merek Ban', selectedTireBrand ?? 'Belum dipilih'),
                ],
              ],
              if (isCvtService) ...[
                const Text(
                  'PEKERJAAN CVT',
                  style: TextStyle(
                    color: teal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                ...selectedCvtJobs.map((job) => summaryBullet(job, textColor)),
              ],
              if (isRecommendation) ...[
                const Text(
                  'KELUHAN KENDARAAN',
                  style: TextStyle(
                    color: teal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  complaintController.text,
                  style: TextStyle(color: textColor, fontSize: 13),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        infoCard(
          'Informasi Harga',
          'Harga layanan dan kebutuhan penggantian komponen akan dikonfirmasi oleh pihak bengkel setelah pemeriksaan.',
        ),
      ],
    );
  }

  Widget summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget summaryBullet(String value, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: teal, size: 17),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: textColor, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDropdown({
    required String label,
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required Color cardColor,
    required Color textColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: items.contains(value) ? value : null,
              isExpanded: true,
              hint: Text(
                hint,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
              items: items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(
                    item,
                    style: TextStyle(color: textColor, fontSize: 13),
                  ),
                );
              }).toList(),
              onChanged: items.isEmpty ? null : onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    required Color cardColor,
    required Color textColor,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: TextStyle(color: textColor, fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
            prefixIcon: Icon(icon, color: teal),
            filled: true,
            fillColor: cardColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: teal, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget infoCard(String title, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: teal.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: teal),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: teal,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: const TextStyle(color: teal, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildBottomButtons() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: previousStep,
              style: OutlinedButton.styleFrom(
                foregroundColor: teal,
                side: const BorderSide(color: teal),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(currentStep == 0 ? 'Kembali' : 'Sebelumnya'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: nextStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                currentStep == 3 ? 'Lanjut Booking' : 'Selanjutnya',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
