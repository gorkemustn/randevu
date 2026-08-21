class Service {
  final int? id;
  final String name;
  final int durationMinutes;
  final double? price;
  final bool isActive;
  final int sortOrder;

  const Service({
    this.id,
    required this.name,
    required this.durationMinutes,
    this.price,
    this.isActive = true,
    this.sortOrder = 0,
  });

  Service copyWith({
    int? id,
    String? name,
    int? durationMinutes,
    double? price,
    bool? isActive,
    int? sortOrder,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      price: price ?? this.price,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'duration_minutes': durationMinutes,
        'price': price,
        'is_active': isActive ? 1 : 0,
        'sort_order': sortOrder,
      };

  factory Service.fromMap(Map<String, dynamic> map) => Service(
        id: map['id'] as int?,
        name: map['name'] as String,
        durationMinutes: map['duration_minutes'] as int,
        price: (map['price'] as num?)?.toDouble(),
        isActive: (map['is_active'] as int) == 1,
        sortOrder: map['sort_order'] as int? ?? 0,
      );
}
