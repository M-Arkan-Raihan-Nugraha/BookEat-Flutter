import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/restaurant_model.dart';
import '../data/models/table_model.dart';
import '../data/models/review_model.dart';
import '../data/repositories/restaurant_repository.dart';

final restaurantRepositoryProvider =
    Provider((ref) => RestaurantRepository());

/// All restaurants
final restaurantsProvider =
    FutureProvider<List<RestaurantModel>>((ref) async {
  return ref.read(restaurantRepositoryProvider).getRestaurants();
});

/// Featured restaurants
final featuredRestaurantsProvider =
    FutureProvider<List<RestaurantModel>>((ref) async {
  return ref.read(restaurantRepositoryProvider).getFeaturedRestaurants();
});

/// Search restaurants
final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider =
    FutureProvider<List<RestaurantModel>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) {
    return ref.read(restaurantRepositoryProvider).getRestaurants();
  }
  return ref.read(restaurantRepositoryProvider).searchRestaurants(query);
});

/// Restaurant detail
final restaurantDetailProvider =
    FutureProvider.family<RestaurantModel, String>((ref, id) async {
  return ref.read(restaurantRepositoryProvider).getRestaurantById(id);
});

/// Tables for restaurant
final tablesProvider =
    FutureProvider.family<List<TableModel>, String>((ref, restaurantId) async {
  return ref.read(restaurantRepositoryProvider).getTables(restaurantId);
});

/// Operating hours
final operatingHoursProvider = FutureProvider.family<List<OperatingHoursModel>,
    String>((ref, restaurantId) async {
  return ref
      .read(restaurantRepositoryProvider)
      .getOperatingHours(restaurantId);
});

/// Reviews
final reviewsProvider =
    FutureProvider.family<List<ReviewModel>, String>((ref, restaurantId) async {
  return ref.read(restaurantRepositoryProvider).getReviews(restaurantId);
});

/// Merchant's own restaurants
final myRestaurantsProvider =
    FutureProvider.family<List<RestaurantModel>, String>(
        (ref, ownerId) async {
  return ref.read(restaurantRepositoryProvider).getMyRestaurants(ownerId);
});
