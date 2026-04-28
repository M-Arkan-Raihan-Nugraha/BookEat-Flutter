import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/reservation_model.dart';
import '../data/repositories/reservation_repository.dart';

final reservationRepositoryProvider =
    Provider((ref) => ReservationRepository());

/// Customer reservations
final customerReservationsProvider =
    FutureProvider.family<List<ReservationModel>, String>(
        (ref, customerId) async {
  return ref
      .read(reservationRepositoryProvider)
      .getCustomerReservations(customerId);
});

/// Merchant reservations (by restaurant)
final merchantReservationsProvider =
    FutureProvider.family<List<ReservationModel>, String>(
        (ref, restaurantId) async {
  return ref
      .read(reservationRepositoryProvider)
      .getMerchantReservations(restaurantId);
});

/// Today's reservations
final todayReservationsProvider =
    FutureProvider.family<List<ReservationModel>, String>(
        (ref, restaurantId) async {
  return ref
      .read(reservationRepositoryProvider)
      .getTodayReservations(restaurantId);
});

/// Booked table IDs for a specific date/time
final bookedTableIdsProvider = FutureProvider.family<List<String>,
    ({String restaurantId, String date, String timeSlot})>(
  (ref, params) async {
    return ref.read(reservationRepositoryProvider).getBookedTableIds(
          restaurantId: params.restaurantId,
          date: params.date,
          timeSlot: params.timeSlot,
        );
  },
);

/// Merchant stats
final merchantStatsProvider =
    FutureProvider.family<Map<String, dynamic>, String>(
        (ref, restaurantId) async {
  return ref
      .read(reservationRepositoryProvider)
      .getMerchantStats(restaurantId);
});

/// Reservation items
final reservationItemsProvider =
    FutureProvider.family<List<ReservationItemModel>, String>(
        (ref, reservationId) async {
  return ref
      .read(reservationRepositoryProvider)
      .getReservationItems(reservationId);
});
