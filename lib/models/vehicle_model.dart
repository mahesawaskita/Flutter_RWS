class VehicleModel {
  final String merek;
  final String model;
  final String? tahun;
  final String? kapasitasCC;
  final int? kilometer;
  final String? nomorPolisi;
  final String? catatanKendaraan;

  const VehicleModel({
    required this.merek,
    required this.model,
    this.tahun,
    this.kapasitasCC,
    this.kilometer,
    this.nomorPolisi,
    this.catatanKendaraan,
  });

  /// Konversi dari Object ke Map untuk disimpan di Cloud Firestore
  Map<String, dynamic> toMap() {
    return {
      'merek': merek,
      'model': model,
      if (tahun != null) 'tahun': tahun,
      if (kapasitasCC != null) 'kapasitasCC': kapasitasCC,
      if (kilometer != null) 'kilometer': kilometer,
      if (nomorPolisi != null) 'nomorPolisi': nomorPolisi,
      if (catatanKendaraan != null) 'catatanKendaraan': catatanKendaraan,
    };
  }

  /// Factory untuk membuat instance VehicleModel dari Map Firestore
  factory VehicleModel.fromMap(Map<String, dynamic> map) {
    return VehicleModel(
      merek: map['merek'] as String? ?? '-',
      model: map['model'] as String? ?? '-',
      tahun: map['tahun'] as String?,
      kapasitasCC: map['kapasitasCC'] as String?,
      kilometer: (map['kilometer'] as num?)?.toInt(),
      nomorPolisi: map['nomorPolisi'] as String?,
      catatanKendaraan: map['catatanKendaraan'] as String?,
    );
  }

  VehicleModel copyWith({
    String? merek,
    String? model,
    String? tahun,
    String? kapasitasCC,
    int? kilometer,
    String? nomorPolisi,
    String? catatanKendaraan,
  }) {
    return VehicleModel(
      merek: merek ?? this.merek,
      model: model ?? this.model,
      tahun: tahun ?? this.tahun,
      kapasitasCC: kapasitasCC ?? this.kapasitasCC,
      kilometer: kilometer ?? this.kilometer,
      nomorPolisi: nomorPolisi ?? this.nomorPolisi,
      catatanKendaraan: catatanKendaraan ?? this.catatanKendaraan,
    );
  }

  /// Ringkasan kendaraan untuk ditampilkan pada UI
  String get ringkasan {
    final parts = <String>[];
    if (merek.isNotEmpty && merek != '-') parts.add(merek);
    if (model.isNotEmpty && model != '-') parts.add(model);
    if (tahun != null && tahun!.isNotEmpty) parts.add('($tahun)');
    return parts.isEmpty ? 'Data motor belum lengkap' : parts.join(' ');
  }

  @override
  String toString() =>
      'VehicleModel(merek: $merek, model: $model, tahun: $tahun, cc: $kapasitasCC, km: $kilometer, plat: $nomorPolisi)';
}
