import 'package:cloud_firestore/cloud_firestore.dart';
import 'vehicle_model.dart';

enum BookingStatus {
  pending('pending', 'Menunggu Konfirmasi'),
  confirmed('confirmed', 'Dikonfirmasi'),
  processing('processing', 'Sedang Dikerjakan'),
  completed('completed', 'Selesai'),
  cancelled('cancelled', 'Dibatalkan');

  final String value;
  final String label;
  const BookingStatus(this.value, this.label);

  static BookingStatus fromString(String? value) {
    if (value == null) return BookingStatus.pending;
    return BookingStatus.values.firstWhere(
      (s) => s.value.toLowerCase() == value.toLowerCase(),
      orElse: () => BookingStatus.pending,
    );
  }
}

class BookingModel {
  final String bookingId;
  final String userId;
  final String? userEmail;
  final String? namaPelanggan;
  final String? nomorTelepon;
  final String namaLayanan;
  final String detailLayanan;
  final int hargaEstimasi;
  final String hargaFormatted;
  final String tanggalBooking; // Format: 'YYYY-MM-DD'
  final String jamBooking; // Format: '09.00'
  final VehicleModel kendaraan;
  final String? catatanTambahan;
  final BookingStatus status;
  final Timestamp createdAt;
  final Timestamp updatedAt;

  const BookingModel({
    required this.bookingId,
    required this.userId,
    this.userEmail,
    this.namaPelanggan,
    this.nomorTelepon,
    required this.namaLayanan,
    required this.detailLayanan,
    required this.hargaEstimasi,
    required this.hargaFormatted,
    required this.tanggalBooking,
    required this.jamBooking,
    required this.kendaraan,
    this.catatanTambahan,
    this.status = BookingStatus.pending,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Konversi data model ke Map untuk disimpan di Cloud Firestore
  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'userId': userId,
      if (userEmail != null) 'userEmail': userEmail,
      if (namaPelanggan != null) 'namaPelanggan': namaPelanggan,
      if (nomorTelepon != null) 'nomorTelepon': nomorTelepon,
      'namaLayanan': namaLayanan,
      'detailLayanan': detailLayanan,
      'hargaEstimasi': hargaEstimasi,
      'hargaFormatted': hargaFormatted,
      'tanggalBooking': tanggalBooking,
      'jamBooking': jamBooking,
      'kendaraan': kendaraan.toMap(),
      if (catatanTambahan != null) 'catatanTambahan': catatanTambahan,
      'status': status.value,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  /// Membuat instance BookingModel dari Map data Firestore
  factory BookingModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return BookingModel(
      bookingId: id ?? map['bookingId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      userEmail: map['userEmail'] as String?,
      namaPelanggan: map['namaPelanggan'] as String?,
      nomorTelepon: map['nomorTelepon'] as String?,
      namaLayanan: map['namaLayanan'] as String? ?? 'Layanan Servis',
      detailLayanan: map['detailLayanan'] as String? ?? '-',
      hargaEstimasi: (map['hargaEstimasi'] as num?)?.toInt() ?? 0,
      hargaFormatted: map['hargaFormatted'] as String? ?? 'Rp 0',
      tanggalBooking: map['tanggalBooking'] as String? ?? '',
      jamBooking: map['jamBooking'] as String? ?? '',
      kendaraan: map['kendaraan'] is Map<String, dynamic>
          ? VehicleModel.fromMap(map['kendaraan'] as Map<String, dynamic>)
          : const VehicleModel(merek: '-', model: '-'),
      catatanTambahan: map['catatanTambahan'] as String?,
      status: BookingStatus.fromString(map['status'] as String?),
      createdAt: map['createdAt'] is Timestamp
          ? map['createdAt'] as Timestamp
          : Timestamp.now(),
      updatedAt: map['updatedAt'] is Timestamp
          ? map['updatedAt'] as Timestamp
          : Timestamp.now(),
    );
  }

  /// Factory dari DocumentSnapshot Cloud Firestore
  factory BookingModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    if (data == null) {
      throw StateError('Snapshot data is null for document: ${snapshot.id}');
    }
    return BookingModel.fromMap(data, id: snapshot.id);
  }

  BookingModel copyWith({
    String? bookingId,
    String? userId,
    String? userEmail,
    String? namaPelanggan,
    String? nomorTelepon,
    String? namaLayanan,
    String? detailLayanan,
    int? hargaEstimasi,
    String? hargaFormatted,
    String? tanggalBooking,
    String? jamBooking,
    VehicleModel? kendaraan,
    String? catatanTambahan,
    BookingStatus? status,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return BookingModel(
      bookingId: bookingId ?? this.bookingId,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      namaPelanggan: namaPelanggan ?? this.namaPelanggan,
      nomorTelepon: nomorTelepon ?? this.nomorTelepon,
      namaLayanan: namaLayanan ?? this.namaLayanan,
      detailLayanan: detailLayanan ?? this.detailLayanan,
      hargaEstimasi: hargaEstimasi ?? this.hargaEstimasi,
      hargaFormatted: hargaFormatted ?? this.hargaFormatted,
      tanggalBooking: tanggalBooking ?? this.tanggalBooking,
      jamBooking: jamBooking ?? this.jamBooking,
      kendaraan: kendaraan ?? this.kendaraan,
      catatanTambahan: catatanTambahan ?? this.catatanTambahan,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
