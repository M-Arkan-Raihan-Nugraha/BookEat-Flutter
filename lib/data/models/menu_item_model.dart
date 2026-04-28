class MenuCategoryModel {
  final String id;
  final String restaurantId;
  final String name;
  final int sortOrder;

  const MenuCategoryModel({
    required this.id,
    required this.restaurantId,
    required this.name,
    this.sortOrder = 0,
  });

  factory MenuCategoryModel.fromJson(Map<String, dynamic> json) {
    return MenuCategoryModel(
      id: json['id'] as String? ?? '',
      restaurantId: (json['restaurantId'] ?? json['restaurant_id']) as String? ?? '',
      name: json['name'] as String? ?? '',
      sortOrder: ((json['sortOrder'] ?? json['sort_order']) as num?)?.toInt() ?? 0,
    );
  }

  MenuCategoryModel copyWith({String? id, String? name, int? sortOrder}) {
    return MenuCategoryModel(
      id: id ?? this.id,
      restaurantId: restaurantId,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

class MenuItemModel {
  final String id;
  final String categoryId;
  final String restaurantId;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final bool isAvailable;

  const MenuItemModel({
    required this.id,
    required this.categoryId,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl,
    this.isAvailable = true,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'] as String? ?? '',
      categoryId: (json['categoryId'] ?? json['category_id']) as String? ?? '',
      restaurantId: (json['restaurantId'] ?? json['restaurant_id']) as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: ((json['price']) as num?)?.toDouble() ?? 0,
      imageUrl: (json['imageUrl'] ?? json['image_url']) as String?,
      isAvailable: (json['isAvailable'] ?? json['is_available']) as bool? ?? true,
    );
  }

  MenuItemModel copyWith({String? id, bool? isAvailable}) {
    return MenuItemModel(
      id: id ?? this.id,
      categoryId: categoryId,
      restaurantId: restaurantId,
      name: name,
      description: description,
      price: price,
      imageUrl: imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
