class ReservationModel {
  final String id;
  final String customerId;
  final String restaurantId;
  final String tableId;
  final DateTime date;
  final String timeSlot;
  final int pax;
  final String status;
  final double totalAmount;
  final String? notes;
  final DateTime createdAt;

  // Denormalized (disimpan saat create di Firestore)
  final String? restaurantName;
  final String? restaurantCoverUrl;
  final String? tableLabel;
  final String? customerName;

  const ReservationModel({
    required this.id,
    required this.customerId,
    required this.restaurantId,
    required this.tableId,
    required this.date,
    required this.timeSlot,
    required this.pax,
    required this.status,
    this.totalAmount = 0,
    this.notes,
    required this.createdAt,
    this.restaurantName,
    this.restaurantCoverUrl,
    this.tableLabel,
    this.customerName,
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    return ReservationModel(
      id: json['id'] as String? ?? '',
      customerId: (json['customerId'] ?? json['customer_id']) as String? ?? '',
      restaurantId: (json['restaurantId'] ?? json['restaurant_id']) as String? ?? '',
      tableId: (json['tableId'] ?? json['table_id']) as String? ?? '',
      date: DateTime.parse((json['date'] ?? DateTime.now().toIso8601String()) as String),
      timeSlot: (json['timeSlot'] ?? json['time_slot']) as String? ?? '',
      pax: (json['pax'] as num?)?.toInt() ?? 1,
      status: json['status'] as String? ?? 'pending',
      totalAmount: ((json['totalAmount'] ?? json['total_amount']) as num?)?.toDouble() ?? 0,
      notes: json['notes'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      restaurantName: (json['restaurantName'] ?? json['restaurants']?['name']) as String?,
      restaurantCoverUrl: (json['restaurantCoverUrl'] ?? json['restaurants']?['cover_url']) as String?,
      tableLabel: (json['tableLabel'] ?? json['tables']?['label']) as String?,
      customerName: (json['customerName'] ?? json['profiles']?['name']) as String?,
    );
  }

  Map<String, dynamic> toFirestoreJson() {
    return {
      'customerId': customerId,
      'restaurantId': restaurantId,
      'tableId': tableId,
      'date': date.toIso8601String().split('T')[0],
      'timeSlot': timeSlot,
      'pax': pax,
      'status': status,
      'totalAmount': totalAmount,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  ReservationModel copyWith({
    String? id,
    String? status,
    String? restaurantName,
    String? tableLabel,
    String? customerName,
  }) {
    return ReservationModel(
      id: id ?? this.id,
      customerId: customerId,
      restaurantId: restaurantId,
      tableId: tableId,
      date: date,
      timeSlot: timeSlot,
      pax: pax,
      status: status ?? this.status,
      totalAmount: totalAmount,
      notes: notes,
      createdAt: createdAt,
      restaurantName: restaurantName ?? this.restaurantName,
      restaurantCoverUrl: restaurantCoverUrl,
      tableLabel: tableLabel ?? this.tableLabel,
      customerName: customerName ?? this.customerName,
    );
  }

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isSeated => status == 'seated';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  bool get isNoShow => status == 'no_show';
  bool get isActive => isPending || isConfirmed || isSeated;
}

class ReservationItemModel {
  final String id;
  final String reservationId;
  final String menuItemId;
  final int qty;
  final double priceAtOrder;
  final String? menuItemName;
  final String? menuItemImageUrl;

  const ReservationItemModel({
    required this.id,
    required this.reservationId,
    required this.menuItemId,
    required this.qty,
    required this.priceAtOrder,
    this.menuItemName,
    this.menuItemImageUrl,
  });

  factory ReservationItemModel.fromJson(Map<String, dynamic> json) {
    return ReservationItemModel(
      id: json['id'] as String? ?? '',
      reservationId: (json['reservationId'] ?? json['reservation_id']) as String? ?? '',
      menuItemId: (json['menuItemId'] ?? json['menu_item_id']) as String? ?? '',
      qty: (json['qty'] as num?)?.toInt() ?? 1,
      priceAtOrder: ((json['priceAtOrder'] ?? json['price_at_order']) as num?)?.toDouble() ?? 0,
      menuItemName: (json['menuItemName'] ?? json['menu_items']?['name']) as String?,
      menuItemImageUrl: (json['menuItemImageUrl'] ?? json['menu_items']?['image_url']) as String?,
    );
  }

  Map<String, dynamic> toFirestoreJson() {
    return {
      'reservationId': reservationId,
      'menuItemId': menuItemId,
      'qty': qty,
      'priceAtOrder': priceAtOrder,
    };
  }

  double get totalPrice => priceAtOrder * qty;
}
