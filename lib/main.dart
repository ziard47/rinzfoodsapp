import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'providers/app_state.dart';
import 'theme/food_theme.dart';
import 'views/dashboard_view.dart';
import 'views/pos_view.dart';
import 'views/orders_view.dart';
import 'views/food_management_view.dart';
import 'views/customers_view.dart';
import 'views/splash_view.dart';

void main() async {
  // Ensure widgets are initialized before database boot
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Paste your Firebase Web Config parameters inside the constructor below.
    // This single block will initialize Firebase across Web (Edge/Chrome), Android, and iOS!
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
        appId: String.fromEnvironment('FIREBASE_APP_ID'),
        messagingSenderId: String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
        projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
        authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
        storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
      ),
    );
  } catch (e) {
    debugPrint(
      "Firebase options initialization failed: $e. Attempting native fallback.",
    );
    try {
      // Fallback to default native config files (google-services.json on Android)
      await Firebase.initializeApp();
    } catch (innerError) {
      debugPrint("Firebase native fallback failed: $innerError");
    }
  }

  final state = AppState();
  await state.loadData();

  runApp(MyApp(state: state));
}

class MyApp extends StatelessWidget {
  final AppState state;
  const MyApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rinz Foods',
      debugShowCheckedModeBanner: false,
      theme: FoodTheme.darkTheme,
      home: RinzFoodsSplash(state: state),
    );
  }
}

class RinzFoodsHome extends StatefulWidget {
  final AppState state;
  const RinzFoodsHome({super.key, required this.state});

  @override
  State<RinzFoodsHome> createState() => _RinzFoodsHomeState();
}

class _RinzFoodsHomeState extends State<RinzFoodsHome> {
  int _currentIndex = 0;
  late final List<Widget> _views;

  @override
  void initState() {
    super.initState();
    _views = [
      DashboardView(state: widget.state),
      PosView(state: widget.state),
      OrdersView(state: widget.state),
      FoodManagementView(state: widget.state),
      CustomersView(state: widget.state),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Rinz Foods',
      'Create Order',
      'Order Queue',
      'Menu',
      'Customers',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_currentIndex],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.8,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_sharp),
            onPressed: () => widget.state.loadData(),
            tooltip: 'Sync Local DB',
          ),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: _views),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.point_of_sale_outlined),
            activeIcon: Icon(Icons.point_of_sale),
            label: 'New Order',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.queue_play_next_outlined),
            activeIcon: Icon(Icons.queue_play_next),
            label: 'Queue',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu_outlined),
            activeIcon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: 'Customers',
          ),
        ],
      ),
    );
  }
}
