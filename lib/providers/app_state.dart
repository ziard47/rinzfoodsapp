import 'dart:async';
import 'package:flutter/material.dart';
import '../models/customer.dart';
import '../models/food_item.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../services/firestore_service.dart';

class AppState extends ChangeNotifier {
  final FirestoreService _db = FirestoreService.instance;

  List<FoodItem> _foodItems = [];
  List<Customer> _customers = [];
  List<Order> _orders = [];
  bool _isLoading = false;

  // Stream Subscriptions
  StreamSubscription<List<FoodItem>>? _foodItemsSub;
  StreamSubscription<List<Customer>>? _customersSub;
  StreamSubscription<List<Order>>? _ordersSub;

  // Cart State
  final Map<String, int> _cart = {}; // Map of foodItemId (String) -> quantity
  String _cartCustomerPhone = '';
  String _cartCustomerName = '';
  double _cartDiscount = 0.0;
  double _cartDeliveryCharge = 0.0;

  // Getters
  List<FoodItem> get foodItems => _foodItems.where((f) => !f.isArchived).toList();
  List<FoodItem> get archivedFoodItems => _foodItems.where((f) => f.isArchived).toList();
  List<Customer> get customers => _customers.where((c) => !c.isArchived).toList();
  List<Customer> get archivedCustomers => _customers.where((c) => c.isArchived).toList();
  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;

  Map<String, int> get cart => _cart;
  String get cartCustomerPhone => _cartCustomerPhone;
  String get cartCustomerName => _cartCustomerName;
  double get cartDiscount => _cartDiscount;
  double get cartDeliveryCharge => _cartDeliveryCharge;

  // Cart Details Helper
  List<OrderItem> get cartItems {
    List<OrderItem> list = [];
    _cart.forEach((itemId, qty) {
      final foodIndex = _foodItems.indexWhere((f) => f.id == itemId);
      if (foodIndex != -1) {
        final food = _foodItems[foodIndex];
        list.add(OrderItem(
          foodItemId: food.id,
          name: food.name,
          price: food.price,
          portion: food.portion,
          quantity: qty,
        ));
      }
    });
    return list;
  }

  double get cartSubtotal {
    double subtotal = 0;
    _cart.forEach((itemId, qty) {
      final foodIndex = _foodItems.indexWhere((f) => f.id == itemId);
      if (foodIndex != -1) {
        final food = _foodItems[foodIndex];
        subtotal += food.price * qty;
      }
    });
    return subtotal;
  }

  double get cartTotal {
    final total = cartSubtotal - _cartDiscount + _cartDeliveryCharge;
    return total < 0 ? 0.0 : total;
  }

  // Initial load & Stream subscriptions setup
  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Seed default menu items if Firestore is completely empty
      await _db.seedInitialDataIfEmpty();

      // Listen to real-time changes in food catalogue
      await _foodItemsSub?.cancel();
      _foodItemsSub = _db.getFoodItemsStream().listen((items) {
        _foodItems = items;
        _isLoading = false;
        notifyListeners();
      });

      // Listen to real-time changes in customers directory
      await _customersSub?.cancel();
      _customersSub = _db.getCustomersStream().listen((customersList) {
        _customers = customersList;
        notifyListeners();
      });

      // Listen to real-time changes in kitchen orders
      await _ordersSub?.cancel();
      _ordersSub = _db.getOrdersStream().listen((ordersList) {
        _orders = ordersList;
        notifyListeners();
      });
    } catch (e) {
      debugPrint("Error subscribing to Firestore collections: $e");
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Food Item Operations ---
  Future<void> addFoodItem(FoodItem item) async {
    await _db.insertFoodItem(item);
  }

  Future<void> updateFoodItem(FoodItem item) async {
    await _db.updateFoodItem(item);
  }

  Future<void> archiveFoodItem(String id) async {
    await _db.archiveFoodItem(id);
  }

  Future<void> reactivateFoodItem(String id) async {
    await _db.reactivateFoodItem(id);
  }

  // --- Customer Operations ---
  Future<void> addCustomer(Customer customer) async {
    await _db.insertCustomer(customer);
  }

  Future<void> updateCustomer(Customer customer) async {
    await _db.updateCustomer(customer);
  }

  Future<void> deleteCustomer(String id) async {
    await _db.deleteCustomer(id);
  }

  Future<void> reactivateCustomer(String id) async {
    await _db.reactivateCustomer(id);
  }

  // --- Cart Operations ---
  void addToCart(FoodItem item) {
    if (item.id == null) return;
    if (_cart.containsKey(item.id)) {
      _cart[item.id!] = _cart[item.id!]! + 1;
    } else {
      _cart[item.id!] = 1;
    }
    notifyListeners();
  }

  void removeFromCart(FoodItem item) {
    if (item.id == null) return;
    if (_cart.containsKey(item.id)) {
      if (_cart[item.id!]! > 1) {
        _cart[item.id!] = _cart[item.id!]! - 1;
      } else {
        _cart.remove(item.id);
      }
    }
    notifyListeners();
  }

  void removeEntireItemFromCart(FoodItem item) {
    if (item.id == null) return;
    _cart.remove(item.id);
    notifyListeners();
  }

  void updateCartQuantity(FoodItem item, int quantity) {
    if (item.id == null) return;
    if (quantity <= 0) {
      _cart.remove(item.id);
    } else {
      _cart[item.id!] = quantity;
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    _cartCustomerPhone = '';
    _cartCustomerName = '';
    _cartDiscount = 0.0;
    _cartDeliveryCharge = 0.0;
    notifyListeners();
  }

  void setCartCustomer(String phone, String name) {
    _cartCustomerPhone = phone;
    _cartCustomerName = name;
    notifyListeners();
  }

  void setCartDiscount(double discount) {
    _cartDiscount = discount;
    notifyListeners();
  }

  void setCartDeliveryCharge(double charge) {
    _cartDeliveryCharge = charge;
    notifyListeners();
  }

  // --- Order Operations ---
  Future<Order?> placeOrder() async {
    if (_cart.isEmpty) return null;
    
    _isLoading = true;
    notifyListeners();

    try {
      // Create/ensure customer exists if phone number is provided
      if (_cartCustomerPhone.trim().isNotEmpty) {
        final phone = _cartCustomerPhone.trim();
        final name = _cartCustomerName.trim().isEmpty ? 'Customer ($phone)' : _cartCustomerName.trim();
        
        final existingIndex = _customers.indexWhere((c) => c.phone == phone);
        if (existingIndex == -1) {
          final newCustomer = Customer(
            id: '',
            phone: phone,
            name: name,
            isArchived: false,
          );
          await addCustomer(newCustomer);
        }
      }

      final items = cartItems;
      final order = Order(
        customerPhone: _cartCustomerPhone.trim().isEmpty ? null : _cartCustomerPhone.trim(),
        customerName: _cartCustomerName.trim().isEmpty ? null : _cartCustomerName.trim(),
        discount: _cartDiscount,
        deliveryCharge: _cartDeliveryCharge,
        subtotal: cartSubtotal,
        total: cartTotal,
        status: OrderStatus.pending,
        createdAt: DateTime.now(),
        items: items,
      );

      final docId = await _db.insertOrder(order, items);
      final finalOrder = order.copyWith(id: docId);
      
      clearCart();
      return finalOrder;
    } catch (e) {
      debugPrint("Error placing Firestore order: $e");
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _db.updateOrderStatus(orderId, status.dbValue);
  }

  Future<void> deleteOrder(String orderId) async {
    await _db.deleteOrder(orderId);
  }

  // --- Reports & Calculations ---
  
  double getEarningsForPeriod(DateTime start, DateTime end) {
    return _orders
        .where((o) => o.status == OrderStatus.completed && o.createdAt.isAfter(start) && o.createdAt.isBefore(end))
        .fold(0.0, (sum, o) => sum + o.total);
  }

  int getOrderCountForPeriod(DateTime start, DateTime end) {
    return _orders
        .where((o) => o.status == OrderStatus.completed && o.createdAt.isAfter(start) && o.createdAt.isBefore(end))
        .length;
  }

  // Reports
  double get todayEarnings {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    return getEarningsForPeriod(startOfDay, endOfDay);
  }

  int get todayOrderCount {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    return getOrderCountForPeriod(startOfDay, endOfDay);
  }

  double get weekEarnings {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfMon = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final endOfWeek = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    return getEarningsForPeriod(startOfMon, endOfWeek);
  }

  int get weekOrderCount {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfMon = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    final endOfWeek = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    return getOrderCountForPeriod(startOfMon, endOfWeek);
  }

  double get monthEarnings {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    return getEarningsForPeriod(startOfMonth, endOfMonth);
  }

  int get monthOrderCount {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    return getOrderCountForPeriod(startOfMonth, endOfMonth);
  }

  double get yearEarnings {
    final now = DateTime.now();
    final startOfYear = DateTime(now.year, 1, 1);
    final endOfYear = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    return getEarningsForPeriod(startOfYear, endOfYear);
  }

  int get yearOrderCount {
    final now = DateTime.now();
    final startOfYear = DateTime(now.year, 1, 1);
    final endOfYear = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    return getOrderCountForPeriod(startOfYear, endOfYear);
  }

  // Last 7 days statistics for custom chart
  List<double> get dailyEarningsForLast7Days {
    final now = DateTime.now();
    List<double> earnings = [];
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final start = DateTime(date.year, date.month, date.day);
      final end = DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
      earnings.add(getEarningsForPeriod(start, end));
    }
    return earnings;
  }

  List<String> get labelsForLast7Days {
    final now = DateTime.now();
    final weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    List<String> labels = [];
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      labels.add(weekDays[date.weekday - 1]);
    }
    return labels;
  }

  Map<String, int> get topSellingItems {
    final Map<String, int> counts = {};
    for (final order in _orders) {
      if (order.status == OrderStatus.completed) {
        for (final item in order.items) {
          counts[item.name] = (counts[item.name] ?? 0) + item.quantity;
        }
      }
    }
    final sorted = Map.fromEntries(
      counts.entries.toList()..sort((e1, e2) => e2.value.compareTo(e1.value))
    );
    return sorted;
  }

  @override
  void dispose() {
    _foodItemsSub?.cancel();
    _customersSub?.cancel();
    _ordersSub?.cancel();
    super.dispose();
  }
}
