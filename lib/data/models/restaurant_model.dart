class RestaurantModel {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String address;
  final String category;
  final String? coverUrl;
  final bool isFeatured;
  final bool isActive;
  final double? avgRating;
  final int? totalReviews;
  final DateTime createdAt;

  const RestaurantModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.address,
    required this.category,
    this.coverUrl,
    this.isFeatured = false,
    this.isActive = true,
    this.avgRating,
    this.totalReviews,
    required this.createdAt,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) {
    return RestaurantModel(
      id: json['id'] as String? ?? '',
      ownerId: (json['ownerId'] ?? json['owner_id']) as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      address: json['address'] as String? ?? '',
      category: json['category'] as String? ?? '',
      coverUrl: (json['coverUrl'] ?? json['cover_url']) as String?,
      isFeatured: (json['isFeatured'] ?? json['is_featured']) as bool? ?? false,
      isActive: (json['isActive'] ?? json['is_active']) as bool? ?? true,
      avgRating: (json['avgRating'] ?? json['avg_rating'] as num?)?.toDouble(),
      totalReviews: (json['totalReviews'] ?? json['total_reviews']) as int?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestoreJson() {
    return {
      'ownerId': ownerId,
      'name': name,
      'description': description,
      'address': address,
      'category': category,
      'coverUrl': coverUrl,
      'isFeatured': isFeatured,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
