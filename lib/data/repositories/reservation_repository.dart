import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reservation_model.dart';
import '../services/firebase_service.dart';

class ReservationRepository {
  final _db = FirebaseService.db;

  CollectionReference get _reservations => _db.collection('reservations');

  // ── Create ────────────────────────────────────────────────────────────────

  Future<ReservationModel> createReservation(ReservationModel reservation) async {
    final data = reservation.toFirestoreJson();
    final ref = await _reservations.add(data);

    // Ambil data restaurant & table untuk denormalized fields
    final restaurantDoc = await _db.collection('restaurants').doc(reservation.restaurantId).get();
    final tableDoc = await _db.collection('restaurants')
        .doc(reservation.restaurantId)
        .collection('tables')
        .doc(reservation.tableId)
        .get();

    final restaurantName = restaurantDoc.data()?['name'] as String? ?? '';
    final tableLabel = tableDoc.data()?['label'] as String? ?? '';

    // Simpan denormalized info
    await ref.update({'restaurantName': restaurantName, 'tableLabel': tableLabel});

    return reservation.copyWith(id: ref.id, restaurantName: restaurantName, tableLabel: tableLabel);
  }

  /// Insert item pre-order sebagai sub-collection
  Future<void> insertReservationItems(List<ReservationItemModel> items) async {
    if (items.isEmpty) return;
    final batch = _db.batch();
    for (final item in items) {
      final ref = _reservations.doc(item.reservationId).collection('items').doc();
      batch.set(ref, item.toFirestoreJson());
    }
    await batch.commit();
  }

  // ── Read ──────────────────────────────────────────────────────────────────
  
  Future<ReservationModel> getReservation(String id) async {
    final doc = await _reservations.doc(id).get();
    if (!doc.exists) throw Exception('Reservation not found');
    return ReservationModel.fromJson({'id': doc.id, ...doc.data() as Map<String, dynamic>});
  }

  Future<List<ReservationModel>> getCustomerReservations(String customerId) async {
    final snap = await _reservations
        .where('customerId', isEqualTo: customerId)
        .get();

    final list = snap.docs
        .map((d) => ReservationModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
        .toList();
        
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<List<ReservationModel>> getMerchantReservations(String restaurantId) async {
    final snap = await _reservations
        .where('restaurantId', isEqualTo: restaurantId)
        .get();

    final list = snap.docs
        .map((d) => ReservationModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
        .toList();
        
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<List<ReservationModel>> getTodayReservations(String restaurantId) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final snap = await _reservations
        .where('restaurantId', isEqualTo: restaurantId)
        .get();

    final list = snap.docs
        .map((d) => ReservationModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
        .where((r) => r.date.toIso8601String().split('T')[0] == today)
        .toList();
        
    list.sort((a, b) => a.timeSlot.compareTo(b.timeSlot));
    return list;
  }

  Future<List<String>> getBookedTableIds({
    required String restaurantId,
    required String date,
    required String timeSlot,
  }) async {
    final snap = await _reservations
        .where('restaurantId', isEqualTo: restaurantId)
        .get();

    return snap.docs
        .map((d) => d.data() as Map<String, dynamic>)
        .where((data) {
          final s = data['status'] as String? ?? '';
          return data['date'] == date &&
                 data['timeSlot'] == timeSlot &&
                 (s == 'pending' || s == 'confirmed' || s == 'seated');
        })
        .map((data) => data['tableId'] as String)
        .toList();
  }

  Future<List<ReservationItemModel>> getReservationItems(String reservationId) async {
    final snap = await _reservations
        .doc(reservationId)
        .collection('items')
        .get();

    return snap.docs
        .map((d) => ReservationItemModel.fromJson({'id': d.id, ...d.data()}))
        .toList();
  }

  // ── Update ────────────────────────────────────────────────────────────────

  Future<void> updateReservationStatus(String reservationId, String status) async {
    await _reservations.doc(reservationId).update({'status': status});
  }

  // ── Stats ─────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getMerchantStats(String restaurantId) async {
    final today = DateTime.now().toIso8601String().split('T')[0];

    final snap = await _reservations
        .where('restaurantId', isEqualTo: restaurantId)
        .get();

    int todayBookings = 0;
    int pendingCount = 0;
    double totalRevenue = 0;

    for (final d in snap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final date = data['date'] as String? ?? '';
      final status = data['status'] as String? ?? '';
      
      if (date == today) {
        todayBookings++;
      }
      
      if (status == 'confirmed' || status == 'seated' || status == 'completed') {
        totalRevenue += (data['totalAmount'] as num?)?.toDouble() ?? 0;
      }
      
      if (status == 'pending') {
        pendingCount++;
      }
    }

    return {
      'todayBookings': todayBookings,
      'pendingCount': pendingCount,
      'todayRevenue': totalRevenue,
    };
  }

  // ── Realtime ──────────────────────────────────────────────────────────────

  Stream<List<ReservationModel>> listenReservations(String restaurantId) {
    return _reservations
        .where('restaurantId', isEqualTo: restaurantId)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((d) => ReservationModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
              .toList();
          list.sort((a, b) => b.date.compareTo(a.date));
          return list;
        });
  }
}
