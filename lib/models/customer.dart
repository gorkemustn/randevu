class Customer {
  final int? id;
  final String phone;
  final String? name;

  const Customer({this.id, required this.phone, this.name});

  Customer copyWith({int? id, String? phone, String? name}) => Customer(
        id: id ?? this.id,
        phone: phone ?? this.phone,
        name: name ?? this.name,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'phone': phone,
        'name': name,
      };

  factory Customer.fromMap(Map<String, dynamic> map) => Customer(
        id: map['id'] as int?,
        phone: map['phone'] as String,
        name: map['name'] as String?,
      );
}
