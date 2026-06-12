class OrderItem {
  final String? foodItemId; // Changed from int? to String?
  final String name;
  final double price;
  final String portion;
  final int quantity;

  OrderItem({
    this.foodItemId,
    required this.name,
    required this.price,
    required this.portion,
    required this.quantity,
  });

  double get totalAmount => price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'food_item_id': foodItemId,
      'name': name,
      'price': price,
      'portion': portion,
      'quantity': quantity,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      foodItemId: map['food_item_id'] as String?,
      name: map['name'] as String? ?? '',
      price: (map['price'] as num? ?? 0.0).toDouble(),
      portion: map['portion'] as String? ?? '',
      quantity: map['quantity'] as int? ?? 1,
    );
  }

  OrderItem copyWith({
    String? foodItemId,
    String? name,
    double? price,
    String? portion,
    int? quantity,
  }) {
    return OrderItem(
      foodItemId: foodItemId ?? this.foodItemId,
      name: name ?? this.name,
      price: price ?? this.price,
      portion: portion ?? this.portion,
      quantity: quantity ?? this.quantity,
    );
  }
}
