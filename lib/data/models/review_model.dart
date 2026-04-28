class ReviewModel {
  final String id;
  final String reservationId;
  final String customerId;
  final String restaurantId;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  // Joined
  final String? customerName;
  final String? customerAvatarUrl;

  const ReviewModel({
    required this.id,
    required this.reservationId,
    required this.customerId,
    required this.restaurantId,
    required this.rating,
    this.comment,
    required this.createdAt,
    this.customerName,
    this.customerAvatarUrl,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] as String? ?? '',
      reservationId: (json['reservationId'] ?? json['reservation_id']) as String? ?? '',
      customerId: (json['customerId'] ?? json['customer_id']) as String? ?? '',
      restaurantId: (json['restaurantId'] ?? json['restaurant_id']) as String? ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      comment: json['comment'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      customerName: (json['customerName'] ?? json['profiles']?['name']) as String?,
      customerAvatarUrl: (json['customerAvatarUrl'] ?? json['profiles']?['avatar_url']) as String?,
    );
  }

  Map<String, dynamic> toFirestoreJson() {
    return {
      'reservationId': reservationId,
      'customerId': customerId,
      'restaurantId': restaurantId,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class OperatingHoursModel {
  final String id;
  final String restaurantId;
  final int dayOfWeek; // 1=Monday, 7=Sunday
  final String openTime; // "HH:mm"
  final String closeTime; // "HH:mm"

  const OperatingHoursModel({
    required this.id,
    required this.restaurantId,
    required this.dayOfWeek,
    required this.openTime,
    required this.closeTime,
  });

  factory OperatingHoursModel.fromJson(Map<String, dynamic> json) {
    return OperatingHoursModel(
      id: json['id'] as String? ?? '',
      restaurantId: (json['restaurantId'] ?? json['restaurant_id']) as String? ?? '',
      dayOfWeek: ((json['dayOfWeek'] ?? json['day_of_week']) as num?)?.toInt() ?? 1,
      openTime: (json['openTime'] ?? json['open_time']) as String? ?? '08:00',
      closeTime: (json['closeTime'] ?? json['close_time']) as String? ?? '21:00',
    );
  }

  Map<String, dynamic> toFirestoreJson() {
    return {
      'restaurantId': restaurantId,
      'dayOfWeek': dayOfWeek,
      'openTime': openTime,
      'closeTime': closeTime,
    };
  }

  /// Generate time slots between open and close time
  List<String> generateTimeSlots({int intervalMinutes = 60}) {
    final slots = <String>[];
    final openParts = openTime.split(':');
    final closeParts = closeTime.split(':');

    var currentHour = int.parse(openParts[0]);
    var currentMinute = int.parse(openParts[1]);
    final closeHour = int.parse(closeParts[0]);
    final closeMinute = int.parse(closeParts[1]);

    while (currentHour < closeHour ||
        (currentHour == closeHour && currentMinute < closeMinute)) {
      final hour = currentHour.toString().padLeft(2, '0');
      final minute = currentMinute.toString().padLeft(2, '0');
      slots.add('$hour:$minute');

      currentMinute += intervalMinutes;
      if (currentMinute >= 60) {
        currentHour += currentMinute ~/ 60;
        currentMinute = currentMinute % 60;
      }
    }

    return slots;
  }
}
