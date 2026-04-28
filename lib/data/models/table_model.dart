class TableModel {
  final String id;
  final String restaurantId;
  final String label;
  final int capacity;
  final String zone; // 'indoor', 'outdoor', 'vip'
  final double xPos;
  final double yPos;
  final bool isActive;

  const TableModel({
    required this.id,
    required this.restaurantId,
    required this.label,
    required this.capacity,
    required this.zone,
    required this.xPos,
    required this.yPos,
    this.isActive = true,
  });

  factory TableModel.fromJson(Map<String, dynamic> json) {
    return TableModel(
      id: json['id'] as String? ?? '',
      restaurantId: (json['restaurantId'] ?? json['restaurant_id']) as String? ?? '',
      label: json['label'] as String? ?? '',
      capacity: (json['capacity'] as num?)?.toInt() ?? 4,
      zone: json['zone'] as String? ?? 'indoor',
      xPos: ((json['xPos'] ?? json['x_pos']) as num?)?.toDouble() ?? 10.0,
      yPos: ((json['yPos'] ?? json['y_pos']) as num?)?.toDouble() ?? 10.0,
      isActive: (json['isActive'] ?? json['is_active']) as bool? ?? true,
    );
  }

  Map<String, dynamic> toFirestoreJson() {
    return {
      'restaurantId': restaurantId,
      'label': label,
      'capacity': capacity,
      'zone': zone,
      'xPos': xPos,
      'yPos': yPos,
      'isActive': isActive,
    };
  }

  TableModel copyWith({
    String? id,
    String? restaurantId,
    String? label,
    int? capacity,
    String? zone,
    double? xPos,
    double? yPos,
    bool? isActive,
  }) {
    return TableModel(
      id: id ?? this.id,
      restaurantId: restaurantId ?? this.restaurantId,
      label: label ?? this.label,
      capacity: capacity ?? this.capacity,
      zone: zone ?? this.zone,
      xPos: xPos ?? this.xPos,
      yPos: yPos ?? this.yPos,
      isActive: isActive ?? this.isActive,
    );
  }
}
