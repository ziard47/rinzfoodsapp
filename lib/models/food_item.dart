class FoodItem {
  final String? id; // Changed from int? to support Firestore Document IDs
  final String name;
  final double price;
  final String portion;
  final String category;
  final bool isArchived;

  FoodItem({
    this.id,
    required this.name,
    required this.price,
    required this.portion,
    required this.category,
    this.isArchived = false,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'price': price,
      'portion': portion,
      'category': category,
      'isArchived': isArchived,
    };
  }

  factory FoodItem.fromMap(Map<String, dynamic> map, {String? documentId}) {
    return FoodItem(
      id: documentId ?? map['id'] as String?,
      name: map['name'] as String? ?? '',
      price: (map['price'] as num? ?? 0.0).toDouble(),
      portion: map['portion'] as String? ?? '',
      category: map['category'] as String? ?? 'Mains',
      isArchived: map['isArchived'] as bool? ?? false,
    );
  }

  FoodItem copyWith({
    String? id,
    String? name,
    double? price,
    String? portion,
    String? category,
    bool? isArchived,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      portion: portion ?? this.portion,
      category: category ?? this.category,
      isArchived: isArchived ?? this.isArchived,
    );
  }
}
