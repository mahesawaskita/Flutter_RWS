import 'package:flutter/material.dart';

import 'booking_screen.dart';
import '../models/vehicle_model.dart';

class TuneUpScreen extends StatefulWidget {
  const TuneUpScreen({super.key});

  @override
  State<TuneUpScreen> createState() => _TuneUpScreenState();
}

class _TuneUpScreenState extends State<TuneUpScreen> {
  static const Color teal = Color(0xFF105A6A);
  static const Color navy = Color(0xFF102F49);
  static const Color mint = Color(0xFFB8E3DA);

  int currentStep = 0;

  String? selectedTuneUp;
  String? selectedBrand;
  String? selectedModel;
  String? selectedYear;
  String? selectedCC;
  String? selectedSeverity;

  final TextEditingController kilometerController = TextEditingController();

  final List<String> tuneUpOptions = [
    'Tune Up Ringan',
    'Tune Up Lengkap',
    'Rekomendasi Mekanik',
  ];

  final List<String> brands = [
    'Honda',
    'Yamaha',
    'Suzuki',
    'Kawasaki',
    'Vespa',
    'Lainnya',
  ];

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
      'XSR 155',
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
    'Kawasaki': [
      'Ninja 250',
      'Ninja ZX-25R',
      'KLX 150',
      'W175',
      'Versys',
      'Lainnya',
    ],
    'Vespa': ['LX', 'S', 'Sprint', 'Primavera', 'GTS', 'Lainnya'],
    'Lainnya': ['Model lainnya'],
  };

  final List<String> years = [
    for (int year = 2026; year >= 2000; year--) '$year',
  ];

  final List<String> ccOptions = [
    '50 - 110 CC',
    '111 - 125 CC',
    '126 - 150 CC',
    '151 - 160 CC',
    '161 - 200 CC',
    '201 - 250 CC',
    '251 - 400 CC',
    'Di atas 400 CC',
  ];

  final List<String> additionalJobs = [
    'Pembersihan filter udara',
    'Pembersihan throttle body / karburator',
    'Pemeriksaan busi',
    'Pemeriksaan sistem injeksi',
    'Penyetelan langsam / idle',
    'Pemeriksaan sistem bahan bakar',
    'Pemeriksaan sistem pengapian',
    'Pemeriksaan kondisi aki',
  ];

  final Set<String> selectedJobs = {};

  @override
  void dispose() {
    kilometerController.dispose();
    super.dispose();
  }

  void nextStep() {
    if (currentStep == 0 && selectedTuneUp == null) {
      showMessage('Silakan pilih jenis Tune Up terlebih dahulu.');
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
        showMessage('Masukkan angka kilometer yang valid.');
        return;
      }
    }

    if (currentStep < 3) {
      setState(() {
        currentStep++;
      });
    } else {
      goToBooking();
    }
  }

  void previousStep() {
    if (currentStep > 0) {
      setState(() {
        currentStep--;
      });
    } else {
      Navigator.pop(context);
    }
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

  void goToBooking() {
    final vehicle = VehicleModel(
      merek: selectedBrand ?? '-',
      model: selectedModel ?? '-',
      tahun: selectedYear,
      kapasitasCC: selectedCC,
      kilometer: int.tryParse(kilometerController.text.trim()),
    );

    final tuneUpPackage = selectedTuneUp ?? 'Tune Up Standar';
    final jobsText = selectedJobs.isNotEmpty
        ? selectedJobs.join(', ')
        : 'Standar';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingScreen(
          namaLayanan: 'Tune Up - $tuneUpPackage',
          hargaLayanan: 'Menyesuaikan jenis dan pekerjaan tambahan',
          vehicle: vehicle,
          detailLayanan: 'Pekerjaan tambahan: $jobsText',
          catatanTambahan: 'Paket: $tuneUpPackage',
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
            Text('Layanan Tune Up', style: TextStyle(fontSize: 11)),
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
    final steps = ['Jenis Tune Up', 'Kendaraan', 'Tambahan', 'Ringkasan'];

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
              final active = index <= currentStep;

              return Expanded(
                child: Container(
                  height: 5,
                  margin: EdgeInsets.only(right: index == 3 ? 0 : 6),
                  decoration: BoxDecoration(
                    color: active ? mint : Colors.white24,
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
        return buildTuneUpStep(cardColor, textColor, mutedColor);
      case 1:
        return buildVehicleStep(cardColor, textColor, mutedColor);
      case 2:
        return buildAdditionalStep(cardColor, textColor, mutedColor);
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

  Widget buildTuneUpStep(Color cardColor, Color textColor, Color mutedColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle(
          'Pilih Jenis Tune Up',
          'Tentukan jenis perawatan yang ingin dilakukan.',
          textColor,
          mutedColor,
        ),
        ...tuneUpOptions.map((option) {
          final selected = selectedTuneUp == option;

          String description;

          switch (option) {
            case 'Tune Up Ringan':
              description = 'Pemeriksaan dan penyetelan dasar untuk menjaga performa motor.';
              break;
            case 'Tune Up Lengkap':
              description =
                  'Pemeriksaan lebih menyeluruh pada beberapa komponen motor.';
              break;
            default:
              description = 'Mekanik akan membantu menentukan perawatan sesuai kondisi motor.';
          }

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedTuneUp = option;
              });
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
                  Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: selected ? teal : mutedColor,
                    size: 24,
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
                            fontSize: 15,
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
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget buildVehicleStep(Color cardColor, Color textColor, Color mutedColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle(
          'Data Kendaraan',
          'Masukkan informasi motor yang akan di-Tune Up.',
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
            setState(() {
              selectedModel = value;
            });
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
            setState(() {
              selectedYear = value;
            });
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
            setState(() {
              selectedCC = value;
            });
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
        const SizedBox(height: 12),
        Text(
          'Pastikan data kendaraan sudah sesuai agar mekanik dapat mempersiapkan pemeriksaan.',
          style: TextStyle(color: mutedColor, fontSize: 12),
        ),
      ],
    );
  }

  Widget buildAdditionalStep(
    Color cardColor,
    Color textColor,
    Color mutedColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle(
          'Pekerjaan Tambahan',
          'Pilih pekerjaan tambahan yang ingin diperiksa. Kamu boleh memilih lebih dari satu.',
          textColor,
          mutedColor,
        ),
        ...additionalJobs.map((job) {
          final selected = selectedJobs.contains(job);

          return CheckboxListTile(
            value: selected,
            onChanged: (value) {
              setState(() {
                if (value == true) {
                  selectedJobs.add(job);
                } else {
                  selectedJobs.remove(job);
                }
              });
            },
            activeColor: teal,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            title: Text(job, style: TextStyle(color: textColor, fontSize: 13)),
            tileColor: cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            controlAffinity: ListTileControlAffinity.leading,
          );
        }),
        const SizedBox(height: 12),
        Text(
          'Catatan: Pekerjaan tambahan akan dikonfirmasi kembali oleh mekanik sebelum pengerjaan.',
          style: TextStyle(fontSize: 12, color: mutedColor),
        ),
      ],
    );
  }

  Widget buildSummaryStep(Color cardColor, Color textColor, Color mutedColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle(
          'Ringkasan Tune Up',
          'Periksa kembali pilihan dan data kendaraan kamu.',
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
                  Icon(Icons.build_circle, color: teal, size: 25),
                  SizedBox(width: 10),
                  Text(
                    'DETAIL LAYANAN',
                    style: TextStyle(
                      color: teal,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              summaryRow('Jenis Tune Up', selectedTuneUp ?? '-'),
              const Divider(height: 22),
              summaryRow('Merek Motor', selectedBrand ?? '-'),
              summaryRow('Model Motor', selectedModel ?? '-'),
              summaryRow('Tahun Motor', selectedYear ?? '-'),
              summaryRow('Kapasitas Mesin', selectedCC ?? '-'),
              summaryRow('Kilometer', '${kilometerController.text} KM'),
              const Divider(height: 22),
              Text(
                'PEKERJAAN TAMBAHAN',
                style: TextStyle(
                  color: teal,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
              if (selectedJobs.isEmpty)
                Text(
                  'Tidak ada pekerjaan tambahan dipilih.',
                  style: TextStyle(color: mutedColor, fontSize: 13),
                )
              else
                ...selectedJobs.map(
                  (job) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle, color: teal, size: 17),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            job,
                            style: TextStyle(color: textColor, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: teal.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: teal),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Harga dan pekerjaan akhir akan dikonfirmasi oleh pihak bengkel setelah pemeriksaan kendaraan.',
                  style: TextStyle(color: teal, fontSize: 12),
                ),
              ),
            ],
          ),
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
