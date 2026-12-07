import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/booking_model.dart';
import '../models/vehicle_model.dart';

/// Exception khusus jika slot tanggal & jam sudah diambil oleh pelanggan lain
class SlotAlreadyBookedException implements Exception {
  final String message;
  const SlotAlreadyBookedException([
    this.message = 'Jadwal pada jam tersebut sudah dipesan oleh pelanggan lain. Silakan pilih jam lainnya.',
  ]);

  @override
  String toString() => message;
}

/// Exception umum terkait operasional booking
class BookingServiceException implements Exception {
  final String message;
  const BookingServiceException(this.message);

  @override
  String toString() => message;
}

class BookingService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  BookingService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _bookingsCollection =>
      _firestore.collection('bookings');

  CollectionReference<Map<String, dynamic>> get _slotsCollection =>
      _firestore.collection('booking_slots');

  /// Helper untuk membuat ID slot unik berbasis tanggal & jam (misal: 2026-11-20_08.30)
  static String formatSlotId(String tanggal, String jam) {
    final sanitizedTanggal = tanggal.replaceAll('/', '-').trim();
    final sanitizedJam = jam.replaceAll(':', '.').trim();
    return '${sanitizedTanggal}_$sanitizedJam';
  }

  // ============================================================
  // 1. MEMBUAT BOOKING (DENGAN TRANSAKSI ATOMIK UNTUK CEGAH DOUBLE BOOKING)
  // ============================================================
  Future<BookingModel> createBooking({
    required String namaLayanan,
    required String detailLayanan,
    required int hargaEstimasi,
    required String hargaFormatted,
    required String tanggalBooking, // 'YYYY-MM-DD'
    required String jamBooking, // '08.00'
    required VehicleModel kendaraan,
    String? nomorTelepon,
    String? catatanTambahan,
  }) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw const BookingServiceException(
        'Sesi telah berakhir. Silakan login kembali untuk melakukan booking.',
      );
    }

    final userId = currentUser.uid;
    final userEmail = currentUser.email;
    final namaPelanggan =
        currentUser.displayName ?? userEmail?.split('@').first;

    final bookingDocRef = _bookingsCollection.doc();
    final bookingId = bookingDocRef.id;

    final slotId = formatSlotId(tanggalBooking, jamBooking);
    final slotDocRef = _slotsCollection.doc(slotId);

    late BookingModel newBooking;

    // Jalankan transaksi Firestore untuk menjamin atomicity
    await _firestore.runTransaction((transaction) async {
      // 1. Periksa ketersediaan slot dalam transaksi
      final slotSnapshot = await transaction.get(slotDocRef);

      if (slotSnapshot.exists) {
        final data = slotSnapshot.data();
        final isBooked = data?['isBooked'] as bool? ?? false;
        final slotStatus = data?['status'] as String? ?? '';

        if (isBooked && slotStatus != 'cancelled') {
          throw SlotAlreadyBookedException(
            'Jadwal $jamBooking pada tanggal $tanggalBooking sudah dipesan. '
            'Silakan pilih jam atau tanggal lain.',
          );
        }
      }

      final now = Timestamp.now();

      newBooking = BookingModel(
        bookingId: bookingId,
        userId: userId,
        userEmail: userEmail,
        namaPelanggan: namaPelanggan,
        nomorTelepon: nomorTelepon,
        namaLayanan: namaLayanan,
        detailLayanan: detailLayanan,
        hargaEstimasi: hargaEstimasi,
        hargaFormatted: hargaFormatted,
        tanggalBooking: tanggalBooking,
        jamBooking: jamBooking,
        kendaraan: kendaraan,
        catatanTambahan: catatanTambahan,
        status: BookingStatus.pending,
        createdAt: now,
        updatedAt: now,
      );

      // 2. Simpan data booking
      transaction.set(bookingDocRef, newBooking.toMap());

      // 3. Kunci slot secara atomik
      transaction.set(slotDocRef, {
        'slotId': slotId,
        'bookingId': bookingId,
        'userId': userId,
        'tanggal': tanggalBooking,
        'jam': jamBooking,
        'isBooked': true,
        'status': 'confirmed',
        'createdAt': now,
        'updatedAt': now,
      });
    });

    // Kembalikan model booking yang telah diverifikasi dan tersimpan secara atomik
    return newBooking;
  }

  // ============================================================
  // 2. MEMBACA BOOKING MILIK PENGGUNA AKTIF (STREAM & FUTURE)
  // ============================================================
  Stream<List<BookingModel>> streamUserBookings() {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      return Stream.value([]);
    }

    return _bookingsCollection
        .where('userId', isEqualTo: currentUser.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BookingModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<List<BookingModel>> getUserBookings() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return [];

    final querySnapshot = await _bookingsCollection
        .where('userId', isEqualTo: currentUser.uid)
        .orderBy('createdAt', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => BookingModel.fromFirestore(doc))
        .toList();
  }

  // ============================================================
  // 3. MEMBACA DETAIL BOOKING BERDASARKAN ID
  // ============================================================
  Future<BookingModel?> getBookingById(String bookingId) async {
    final doc = await _bookingsCollection.doc(bookingId).get();
    if (!doc.exists || doc.data() == null) {
      return null;
    }
    return BookingModel.fromFirestore(doc);
  }

  // ============================================================
  // 4. MENGAMBIL DAFTAR SLOT YANG SUDAH TERPAKAI PADA TANGGAL TERTENTU
  // ============================================================
  Future<Set<String>> getBookedSlotsForDate(String tanggalBooking) async {
    final querySnapshot = await _slotsCollection
        .where('tanggal', isEqualTo: tanggalBooking)
        .where('isBooked', isEqualTo: true)
        .get();

    final bookedTimes = <String>{};
    for (final doc in querySnapshot.docs) {
      final jam = doc.data()['jam'] as String?;
      final status = doc.data()['status'] as String?;
      if (jam != null && status != 'cancelled') {
        bookedTimes.add(jam);
      }
    }
    return bookedTimes;
  }

  Stream<Set<String>> streamBookedSlotsForDate(String tanggalBooking) {
    return _slotsCollection
        .where('tanggal', isEqualTo: tanggalBooking)
        .where('isBooked', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final bookedTimes = <String>{};
          for (final doc in snapshot.docs) {
            final jam = doc.data()['jam'] as String?;
            final status = doc.data()['status'] as String?;
            if (jam != null && status != 'cancelled') {
              bookedTimes.add(jam);
            }
          }
          return bookedTimes;
        });
  }

  // ============================================================
  // 5. MEMBATALKAN BOOKING (TRANSAKSI ATOMIK PELEPASAN SLOT)
  // ============================================================
  Future<void> cancelBooking(String bookingId, {String? reason}) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw const BookingServiceException(
        'Sesi telah berakhir. Silakan login kembali.',
      );
    }

    final bookingDocRef = _bookingsCollection.doc(bookingId);

    await _firestore.runTransaction((transaction) async {
      final bookingSnapshot = await transaction.get(bookingDocRef);

      if (!bookingSnapshot.exists || bookingSnapshot.data() == null) {
        throw const BookingServiceException('Data booking tidak ditemukan.');
      }

      final bookingData = bookingSnapshot.data()!;
      final bookingUserId = bookingData['userId'] as String?;

      if (bookingUserId != currentUser.uid) {
        throw const BookingServiceException(
          'Anda tidak memiliki akses untuk membatalkan pesanan ini.',
        );
      }

      final currentStatus = bookingData['status'] as String? ?? '';
      if (currentStatus == BookingStatus.cancelled.value) {
        throw const BookingServiceException('Pesanan ini sudah dibatalkan.');
      }
      if (currentStatus == BookingStatus.completed.value) {
        throw const BookingServiceException(
          'Pesanan yang sudah selesai tidak dapat dibatalkan.',
        );
      }

      final tanggal = bookingData['tanggalBooking'] as String? ?? '';
      final jam = bookingData['jamBooking'] as String? ?? '';
      final slotId = formatSlotId(tanggal, jam);
      final slotDocRef = _slotsCollection.doc(slotId);

      final now = Timestamp.now();

      final updateData = <String, dynamic>{
        'status': BookingStatus.cancelled.value,
        'updatedAt': now,
      };
      if (reason != null) {
        updateData['alasanPembatalan'] = reason;
      }

      // Update status booking menjadi cancelled
      transaction.update(bookingDocRef, updateData);

      // Lepaskan slot secara atomik
      final slotSnapshot = await transaction.get(slotDocRef);
      if (slotSnapshot.exists) {
        transaction.update(slotDocRef, {
          'isBooked': false,
          'status': 'cancelled',
          'updatedAt': now,
        });
      }
    });
  }

  // ============================================================
  // 6. MEMPERBARUI STATUS BOOKING (OTORISASI ADMIN/BENGKEL)
  // ============================================================
  Future<void> updateBookingStatus(
    String bookingId,
    BookingStatus newStatus,
  ) async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw const BookingServiceException('Pengguna belum terautentikasi.');
    }

    final bookingDocRef = _bookingsCollection.doc(bookingId);
    final now = Timestamp.now();

    await bookingDocRef.update({'status': newStatus.value, 'updatedAt': now});
  }
}
