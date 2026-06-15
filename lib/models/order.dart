import 'package:cloud_firestore/cloud_firestore.dart';
import 'order_item.dart';

enum OrderStatus {
  pending,
  inProgress,
  completed,
}

extension OrderStatusExtension on OrderStatus {
  String get dbValue {
    switch (this) {
      case OrderStatus.pending:
        return 'pending';
      case OrderStatus.inProgress:
        return 'in_progress';
      case OrderStatus.completed:
        return 'completed';
    }
  }

  String get displayName {
    switch (this) {
      case OrderStatus.pending:
        return 'Order Received';
      case OrderStatus.inProgress:
        return 'Sizzling in Kitchen';
      case OrderStatus.completed:
        return 'Delivered & Done';
    }
  }

  static OrderStatus fromDbValue(String value) {
    switch (value) {
      case 'in_progress':
        return OrderStatus.inProgress;
      case 'completed':
        return OrderStatus.completed;
      case 'pending':
      default:
        return OrderStatus.pending;
    }
  }
}

class Order {
  final String? id; // Changed from int? to String?
  final String? customerPhone;
  final String? customerName;
  final double discount;
  final double deliveryCharge;
  final double subtotal;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;
  final List<OrderItem> items;

  Order({
    this.id,
    this.customerPhone,
    this.customerName,
    required this.discount,
    this.deliveryCharge = 0.0,
    required this.subtotal,
    required this.total,
    required this.status,
    required this.createdAt,
    this.items = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'customer_phone': customerPhone,
      'customer_name': customerName,
      'discount': discount,
      'delivery_charge': deliveryCharge,
      'subtotal': subtotal,
      'total': total,
      'status': status.dbValue,
      'created_at': Timestamp.fromDate(createdAt), // Support Firebase Timestamp
      'items': items.map((item) => item.toMap()).toList(), // Nested list mapping
    };
  }

  factory Order.fromMap(Map<String, dynamic> map, {String? documentId}) {
    DateTime parsedDate;
    final dynamic dateField = map['created_at'];
    if (dateField is Timestamp) {
      parsedDate = dateField.toDate();
    } else if (dateField is String) {
      parsedDate = DateTime.parse(dateField);
    } else {
      parsedDate = DateTime.now();
    }

    final rawItems = map['items'] as List<dynamic>? ?? [];
    final itemsList = rawItems.map((itemMap) => OrderItem.fromMap(Map<String, dynamic>.from(itemMap))).toList();

    return Order(
      id: documentId ?? map['id'] as String?,
      customerPhone: map['customer_phone'] as String?,
      customerName: map['customer_name'] as String?,
      discount: (map['discount'] as num? ?? 0.0).toDouble(),
      deliveryCharge: (map['delivery_charge'] as num? ?? 0.0).toDouble(),
      subtotal: (map['subtotal'] as num? ?? 0.0).toDouble(),
      total: (map['total'] as num? ?? 0.0).toDouble(),
      status: OrderStatusExtension.fromDbValue(map['status'] as String? ?? 'pending'),
      createdAt: parsedDate,
      items: itemsList,
    );
  }

  Order copyWith({
    String? id,
    String? customerPhone,
    String? customerName,
    double? discount,
    double? deliveryCharge,
    double? subtotal,
    double? total,
    OrderStatus? status,
    DateTime? createdAt,
    List<OrderItem>? items,
  }) {
    return Order(
      id: id ?? this.id,
      customerPhone: customerPhone ?? this.customerPhone,
      customerName: customerName ?? this.customerName,
      discount: discount ?? this.discount,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      subtotal: subtotal ?? this.subtotal,
      total: total ?? this.total,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
    );
  }
}
