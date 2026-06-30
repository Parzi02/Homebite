import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

// Providers (New Imports added here)
import 'providers/auth_provider.dart';
import 'providers/order_provider.dart';
import 'providers/menu_provider.dart';

// Auth
import 'auth/auth_gate.dart';

// Pages
import 'pages/dashboard_page.dart';
import 'pages/menu_management_page.dart';
import 'pages/recipes_list_page.dart';
import 'pages/settings_page.dart';
import 'pages/analytics_page.dart';

// Models
import 'models/order_model.dart'; // OrderStatus, FoodOrder

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // FIX: Use try-catch to handle the "duplicate-app" error during Hot Restarts
  // This ensures the app doesn't crash if Firebase is already initialized natively.
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        // NOTE: Make sure your `firebase_options.dart` file contains the
        // configuration for the SAME project the Customer App uses!
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint("Firebase initialization warning (safe to ignore): $e");
  }

  runApp(const CookApp());
}

class CookApp extends StatelessWidget {
  const CookApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Theme Colors
    const mochaColor = Color(0xFF4E342E);
    const beigeColor = Color(0xFFF5F5DC);
    const accentColor = Color(0xFF8D6E63);

    return MultiProvider(
      providers: [
        // Core Services
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // Data Streams
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => MenuProvider()),
      ],
      child: MaterialApp(
        title: 'Cook Dashboard',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: mochaColor,
            primary: mochaColor,
            secondary: accentColor,
            surface: beigeColor,
            background: beigeColor,
            onPrimary: beigeColor,
          ),
          scaffoldBackgroundColor: beigeColor,

          // AppBar Theme
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            foregroundColor: mochaColor,
            elevation: 0,
            centerTitle: true,
            titleTextStyle: TextStyle(
              color: mochaColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            iconTheme: IconThemeData(color: mochaColor),
          ),

          // Bottom Navigation Bar Theme
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: Color(0xFFEFEBE9), // Light Mocha/Grey
            selectedItemColor: mochaColor,
            unselectedItemColor: Colors.grey,
            elevation: 8,
            type: BottomNavigationBarType.fixed,
          ),

          // Card Theme
          cardTheme: const CardThemeData(
            elevation: 0,
            color: Color(0x99FFFFFF), // Semi-transparent white
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            margin: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          ),

          // Button Themes
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: mochaColor,
              foregroundColor: beigeColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              elevation: 2,
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: mochaColor,
              side: const BorderSide(color: mochaColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            ),
          ),

          // Input Decoration Theme
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white.withOpacity(0.8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: accentColor.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: mochaColor, width: 2),
            ),
            labelStyle: const TextStyle(color: accentColor),
            prefixIconColor: mochaColor,
          ),
        ),

        // Ensure AuthGate routes to MainScaffold if user is logged in
        home: const AuthGate(),
      ),
    );
  }
}

// Main Scaffold with Bottom Navigation Bar
class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    DashboardPage(), // 0: Orders
    MenuManagementPage(), // 1: Menu
    RecipesListPage(), // 2: Recipes
    AnalyticsPage(), // 3: Analytics
    SettingsPage(), // 4: Settings
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // We use IndexedStack to keep the state of pages alive when switching tabs
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0xFFD7CCC8), width: 0.5)),
        ),
        child: StreamBuilder<List<FoodOrder>>(
          stream: context.read<OrderProvider>().activeOrdersStream,
          builder: (context, snapshot) {
            final hasPendingOrders = snapshot.hasData &&
                snapshot.data!.any((order) => order.status == OrderStatus.pending);
            
            return BottomNavigationBar(
              items: <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.dashboard_outlined),
                      if (hasPendingOrders)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  activeIcon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.dashboard),
                      if (hasPendingOrders)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  label: 'Orders',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.restaurant_menu_outlined),
                  activeIcon: Icon(Icons.restaurant_menu),
                  label: 'Menu',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.menu_book_outlined),
                  activeIcon: Icon(Icons.menu_book),
                  label: 'Recipes',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.bar_chart_outlined),
                  activeIcon: Icon(Icons.bar_chart),
                  label: 'Analytics',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.settings_outlined),
                  activeIcon: Icon(Icons.settings),
                  label: 'Settings',
                ),
              ],
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
            );
          },
        ),
      ),
    );
  }
}
