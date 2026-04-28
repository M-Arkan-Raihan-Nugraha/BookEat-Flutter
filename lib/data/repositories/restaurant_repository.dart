import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/restaurant_model.dart';
import '../models/review_model.dart';
import '../models/table_model.dart';
import '../services/firebase_service.dart';

class RestaurantRepository {
  final _db = FirebaseService.db;

  CollectionReference get _restaurants => _db.collection('restaurants');
  CollectionReference get _reviews => _db.collection('reviews');

  // ── Restaurants ──────────────────────────────────────────────────────────

  Future<List<RestaurantModel>> getRestaurants() async {
    final snap = await _restaurants.where('isActive', isEqualTo: true).get();

    final list = snap.docs
        .map((d) => RestaurantModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
        .toList();
        
    // Sort locally to avoid Firestore index requirements
    list.sort((a, b) {
      if (a.isFeatured != b.isFeatured) return a.isFeatured ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  Future<List<RestaurantModel>> getFeaturedRestaurants() async {
    final snap = await _restaurants.where('isActive', isEqualTo: true).get();

    final list = snap.docs
        .map((d) => RestaurantModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
        .toList();
        
    // Sort by avgRating descending
    list.sort((a, b) => (b.avgRating ?? 0.0).compareTo(a.avgRating ?? 0.0));
    return list.take(5).toList();
  }

  /// Search — Firestore tidak support ILIKE, gunakan client-side filter
  Future<List<RestaurantModel>> searchRestaurants(String query) async {
    final all = await getRestaurants();
    final q = query.toLowerCase();
    return all.where((r) {
      return r.name.toLowerCase().contains(q) ||
          r.category.toLowerCase().contains(q) ||
          r.address.toLowerCase().contains(q);
    }).toList();
  }

  Future<RestaurantModel> getRestaurantById(String id) async {
    final doc = await _restaurants.doc(id).get();
    if (!doc.exists) throw Exception('Restoran tidak ditemukan.');
    return RestaurantModel.fromJson({'id': doc.id, ...doc.data() as Map<String, dynamic>});
  }

  Future<List<RestaurantModel>> getMyRestaurants(String ownerId) async {
    final snap = await _restaurants
        .where('ownerId', isEqualTo: ownerId)
        .where('isActive', isEqualTo: true)
        .get();

    final list = snap.docs
        .map((d) => RestaurantModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
        .toList();
        
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<RestaurantModel> createRestaurant(RestaurantModel restaurant, {String openTime = '08:00', String closeTime = '21:00'}) async {
    final ref = await _restaurants.add(restaurant.toFirestoreJson());
    
    // Auto-seed default operating hours (Mon-Sun, 08:00 - 21:00)
    for (int i = 1; i <= 7; i++) {
      await _hours(ref.id).add({
        'restaurantId': ref.id,
        'dayOfWeek': i,
        'openTime': openTime,
        'closeTime': closeTime,
      });
    }

    final doc = await ref.get();
    return RestaurantModel.fromJson({'id': doc.id, ...doc.data() as Map<String, dynamic>});
  }

  Future<void> updateRestaurant(RestaurantModel restaurant) async {
    await _restaurants.doc(restaurant.id).update(restaurant.toFirestoreJson());
  }

  Future<void> deleteRestaurant(String id) async {
    await _restaurants.doc(id).update({'isActive': false});
  }

  // ── Tables ───────────────────────────────────────────────────────────────

  CollectionReference _tables(String restaurantId) =>
      _restaurants.doc(restaurantId).collection('tables');

  Future<List<TableModel>> getTables(String restaurantId) async {
    final snap = await _tables(restaurantId)
        .where('isActive', isEqualTo: true)
        .orderBy('label')
        .get();

    return snap.docs
        .map((d) => TableModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
        .toList();
  }

  Future<TableModel> createTable(TableModel table) async {
    final ref = await _tables(table.restaurantId).add(table.toFirestoreJson());
    return table.copyWith(id: ref.id);
  }

  Future<void> updateTable(TableModel table) async {
    await _tables(table.restaurantId).doc(table.id).update(table.toFirestoreJson());
  }

  Future<void> deleteTable(String restaurantId, String tableId) async {
    await _tables(restaurantId).doc(tableId).update({'isActive': false});
  }

  // ── Operating Hours ───────────────────────────────────────────────────────

  CollectionReference _hours(String restaurantId) =>
      _restaurants.doc(restaurantId).collection('operating_hours');

  Future<List<OperatingHoursModel>> getOperatingHours(String restaurantId) async {
    final snap = await _hours(restaurantId).orderBy('dayOfWeek').get();
    return snap.docs
        .map((d) => OperatingHoursModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
        .toList();
  }

  // ── Reviews ───────────────────────────────────────────────────────────────

  Future<List<ReviewModel>> getReviews(String restaurantId) async {
    final snap = await _reviews
        .where('restaurantId', isEqualTo: restaurantId)
        .orderBy('createdAt', descending: true)
        .get();

    return snap.docs
        .map((d) => ReviewModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
        .toList();
  }

  Future<void> createReview(ReviewModel review) async {
    await _reviews.add(review.toFirestoreJson());
  }
}
