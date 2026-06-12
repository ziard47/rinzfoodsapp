import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../models/customer.dart';
import '../models/food_item.dart';
import '../models/order.dart';
import '../models/order_item.dart';

class FirestoreService {
  static final FirestoreService instance = FirestoreService._init();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  FirestoreService._init();

  // --- Real-time Streams ---

  Stream<List<FoodItem>> getFoodItemsStream() {
    return _db
        .collection('food_items')
        .orderBy('category')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return FoodItem.fromMap(doc.data(), documentId: doc.id);
          }).toList();
        });
  }

  Stream<List<Customer>> getCustomersStream() {
    return _db
        .collection('customers')
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Customer.fromMap(doc.data(), documentId: doc.id);
          }).toList();
        });
  }

  Stream<List<Order>> getOrdersStream() {
    return _db
        .collection('orders')
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Order.fromMap(doc.data(), documentId: doc.id);
          }).toList();
        });
  }

  // --- Food Items Operations ---

  Future<void> insertFoodItem(FoodItem item) async {
    await _db.collection('food_items').add(item.toMap());
  }

  Future<void> updateFoodItem(FoodItem item) async {
    if (item.id == null) return;
    await _db.collection('food_items').doc(item.id).update(item.toMap());
  }

  Future<void> archiveFoodItem(String id) async {
    await _db.collection('food_items').doc(id).update({'isArchived': true});
  }

  Future<void> reactivateFoodItem(String id) async {
    await _db.collection('food_items').doc(id).update({'isArchived': false});
  }

  // --- Customers Operations ---

  Future<void> insertCustomer(Customer customer) async {
    final docRef = customer.id.isNotEmpty
        ? _db.collection('customers').doc(customer.id)
        : _db.collection('customers').doc();
    final updatedCustomer = customer.copyWith(id: docRef.id);
    await docRef.set(updatedCustomer.toMap());
  }

  Future<void> updateCustomer(Customer customer) async {
    await _db.collection('customers').doc(customer.id).update(customer.toMap());
  }

  Future<void> deleteCustomer(String id) async {
    await _db.collection('customers').doc(id).update({'isArchived': true});
  }

  Future<void> reactivateCustomer(String id) async {
    await _db.collection('customers').doc(id).update({'isArchived': false});
  }



  Future<void> insertOrder(Order order, List<OrderItem> items) async {
    final batch = _db.batch();

    // Prepare Order Document
    final orderDocRef = _db.collection('orders').doc();
    final Map<String, dynamic> orderData = order.toMap();
    
    // Attach Snapshotted Items
    orderData['items'] = items.map((i) => i.toMap()).toList();
    
    batch.set(orderDocRef, orderData);

    // Commit Transactional batch
    await batch.commit();
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _db.collection('orders').doc(orderId).update({'status': status});
  }

  Future<void> deleteOrder(String orderId) async {
    await _db.collection('orders').doc(orderId).delete();
  }

  // --- Seeder Script ---

  Future<void> seedInitialDataIfEmpty() async {
    final foodQuery = await _db.collection('food_items').limit(1).get();
    if (foodQuery.docs.isEmpty) {
      final initialFoods = [
        FoodItem(name: 'Chicken Kottu Roti', price: 950.0, portion: 'Regular', category: 'Mains'),
        FoodItem(name: 'Cheese Chicken Kottu', price: 1350.0, portion: 'Large', category: 'Mains'),
        FoodItem(name: 'Fish Rice & Curry', price: 450.0, portion: 'Regular', category: 'Mains'),
        FoodItem(name: 'Chicken Rice & Curry', price: 550.0, portion: 'Regular', category: 'Mains'),
        FoodItem(name: 'Special Chicken Biryani', price: 1200.0, portion: 'Full Portion', category: 'Mains'),
        FoodItem(name: 'Egg Hoppers Set (2 Egg + 1 Plain)', price: 300.0, portion: '3 Pcs', category: 'Snacks'),
        FoodItem(name: 'Pol Roti with Lunu Miris', price: 250.0, portion: '3 Pcs', category: 'Snacks'),
        FoodItem(name: 'Fresh Woodapple Juice', price: 350.0, portion: 'Glass', category: 'Beverages'),
        FoodItem(name: 'Ceylon Ginger Tea', price: 150.0, portion: 'Cup', category: 'Beverages'),
        FoodItem(name: 'Creamy Faluda', price: 400.0, portion: 'Glass', category: 'Beverages'),
        FoodItem(name: 'Traditional Watalappan', price: 300.0, portion: 'Cup', category: 'Desserts'),
        FoodItem(name: 'Caramel Pudding', price: 280.0, portion: 'Cup', category: 'Desserts'),
      ];

      for (final food in initialFoods) {
        await insertFoodItem(food);
      }
    }

    final customerQuery = await _db.collection('customers').limit(1).get();
    if (customerQuery.docs.isEmpty) {
      final initialCustomers = [
        Customer(id: '', phone: '0771234567', name: 'Nimal Perera'),
        Customer(id: '', phone: '0719876543', name: 'Dilini Fernando'),
        Customer(id: '', phone: '0754443322', name: 'Asanka De Silva'),
      ];

      for (final customer in initialCustomers) {
        await insertCustomer(customer);
      }
    }
  }
}
