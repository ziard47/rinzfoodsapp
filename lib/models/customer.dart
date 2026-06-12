class Customer {
  final String id;
  final String phone;
  final String name;
  final bool isArchived;

  Customer({
    required this.id,
    required this.phone,
    required this.name,
    this.isArchived = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'phone': phone,
      'name': name,
      'isArchived': isArchived,
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map, {String? documentId}) {
    return Customer(
      id: documentId ?? map['id'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      name: map['name'] as String? ?? '',
      isArchived: map['isArchived'] as bool? ?? false,
    );
  }

  Customer copyWith({
    String? id,
    String? phone,
    String? name,
    bool? isArchived,
  }) {
    return Customer(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}
