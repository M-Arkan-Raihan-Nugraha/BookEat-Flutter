import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_item_model.dart';
import '../services/firebase_service.dart';

class MenuRepository {
  final _db = FirebaseService.db;

  // Sub-collections di bawah restaurant
  CollectionReference _categories(String restaurantId) =>
      _db.collection('restaurants').doc(restaurantId).collection('menu_categories');

  CollectionReference _items(String restaurantId) =>
      _db.collection('restaurants').doc(restaurantId).collection('menu_items');

  // ── Categories ────────────────────────────────────────────────────────────

  Future<List<MenuCategoryModel>> getCategories(String restaurantId) async {
    final snap = await _categories(restaurantId).orderBy('sortOrder').get();
    return snap.docs
        .map((d) => MenuCategoryModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
        .toList();
  }

  Future<MenuCategoryModel> createCategory(MenuCategoryModel category) async {
    final data = {'name': category.name, 'restaurantId': category.restaurantId, 'sortOrder': category.sortOrder};
    final ref = await _categories(category.restaurantId).add(data);
    return category.copyWith(id: ref.id);
  }

  Future<void> updateCategory(MenuCategoryModel category) async {
    await _categories(category.restaurantId).doc(category.id).update({
      'name': category.name,
      'sortOrder': category.sortOrder,
    });
  }

  Future<void> deleteCategory(String restaurantId, String categoryId) async {
    await _categories(restaurantId).doc(categoryId).delete();
  }

  // ── Menu Items ────────────────────────────────────────────────────────────

  Future<List<MenuItemModel>> getMenuItems(String restaurantId) async {
    final snap = await _items(restaurantId).orderBy('name').get();
    return snap.docs
        .map((d) => MenuItemModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
        .toList();
  }

  Future<List<MenuItemModel>> getMenuItemsByCategory(String restaurantId, String categoryId) async {
    final snap = await _items(restaurantId)
        .where('categoryId', isEqualTo: categoryId)
        .where('isAvailable', isEqualTo: true)
        .orderBy('name')
        .get();
    return snap.docs
        .map((d) => MenuItemModel.fromJson({'id': d.id, ...d.data() as Map<String, dynamic>}))
        .toList();
  }

  Future<MenuItemModel> createMenuItem(MenuItemModel item) async {
    final data = {
      'categoryId': item.categoryId,
      'restaurantId': item.restaurantId,
      'name': item.name,
      'description': item.description,
      'price': item.price,
      'imageUrl': item.imageUrl,
      'isAvailable': item.isAvailable,
    };
    final ref = await _items(item.restaurantId).add(data);
    return item.copyWith(id: ref.id);
  }

  Future<void> updateMenuItem(MenuItemModel item) async {
    await _items(item.restaurantId).doc(item.id).update({
      'categoryId': item.categoryId,
      'name': item.name,
      'description': item.description,
      'price': item.price,
      'imageUrl': item.imageUrl,
      'isAvailable': item.isAvailable,
    });
  }

  Future<void> deleteMenuItem(String restaurantId, String itemId) async {
    await _items(restaurantId).doc(itemId).delete();
  }
}
