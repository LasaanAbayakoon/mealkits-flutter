import 'package:flutter/material.dart';
import '../services/firebase_user_http_service.dart';

class HamburgerMenu {
  // Check if user is logged in using Firebase Auth
  static bool _isUserLoggedIn() {
    return FirebaseUserHttpService().isLoggedIn;
  }

  // Check if current user is admin
  static bool _isAdmin() {
    final currentUser = FirebaseUserHttpService().currentUser;
    return currentUser?.isAdmin ?? false;
  }

  static void _handleProtectedAction(BuildContext context, String routeName) {
    Navigator.pop(context); // Close drawer first
    if (_isUserLoggedIn()) {
      Navigator.pushNamed(context, routeName);
    } else {
      Navigator.pushNamed(context, '/login');
    }
  }

  // Create AppBar with hamburger menu
  static AppBar createAppBar({
    required String title,
    Color backgroundColor = Colors.white,
    Color titleColor = const Color(0xFF059669),
  }) {
    return AppBar(
      title: Text(
        title,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: titleColor,
        ),
      ),
      backgroundColor: backgroundColor,
      elevation: 1,
      iconTheme: IconThemeData(color: titleColor),
    );
  }

  // Create Drawer with navigation menu
  static Drawer createDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Drawer Header
          Container(
            height: 120,
            child: DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFDCFCE7), Color(0xFFBBF7D0)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: const Text(
                'MealKits',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF059669),
                ),
              ),
            ),
          ),

          // Home
          ListTile(
            leading: const Icon(Icons.home, color: Color(0xFF059669)),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/home');
            },
          ),

          // About Us
          ListTile(
            leading: const Icon(Icons.info, color: Color(0xFF059669)),
            title: const Text('About Us'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/about');
            },
          ),

          // Meals
          ListTile(
            leading: const Icon(Icons.restaurant_menu, color: Color(0xFF059669)),
            title: const Text('Meals'),
            onTap: () => _handleProtectedAction(context, '/meals'),
          ),

          // Recipes
          ListTile(
            leading: const Icon(Icons.book, color: Color(0xFF059669)),
            title: const Text('Recipes'),
            onTap: () => _handleProtectedAction(context, '/recipes'),
          ),

          // Cart
          ListTile(
            leading: const Icon(Icons.shopping_cart, color: Color(0xFF059669)),
            title: const Text('Cart'),
            onTap: () => _handleProtectedAction(context, '/cart'),
          ),

          const Divider(),

          // User-specific menu items
          if (_isUserLoggedIn()) ...[
            // Dashboard
            ListTile(
              leading: const Icon(Icons.dashboard, color: Color(0xFF059669)),
              title: const Text('Dashboard'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/home');
              },
            ),

            // Admin Dashboard (only for admins)
            if (_isAdmin())
              ListTile(
                leading: const Icon(Icons.admin_panel_settings, color: Color(0xFFD97706)),
                title: const Text('Admin Dashboard'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/admin-dashboard');
                },
              ),

            const Divider(),

            // Logout
            ListTile(
              leading: const Icon(Icons.logout, color: Color(0xFFDC2626)),
              title: const Text('Logout'),
              onTap: () async {
                Navigator.pop(context);
                await FirebaseUserHttpService().logout();
                Navigator.pushReplacementNamed(context, '/');
              },
            ),
          ] else ...[
            // Login
            ListTile(
              leading: const Icon(Icons.login, color: Color(0xFF059669)),
              title: const Text('Login'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/login');
              },
            ),

            // Register
            ListTile(
              leading: const Icon(Icons.person_add, color: Color(0xFF059669)),
              title: const Text('Register'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/register');
              },
            ),
          ],
        ],
      ),
    );
  }
}

// Reusable Scaffold with Hamburger Menu
class MealKitsScaffold extends StatelessWidget {
  final Widget body;
  final String title;
  final Color? backgroundColor;
  final FloatingActionButton? floatingActionButton;

  const MealKitsScaffold({
    Key? key,
    required this.body,
    required this.title,
    this.backgroundColor,
    this.floatingActionButton,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HamburgerMenu.createAppBar(title: title),
      drawer: HamburgerMenu.createDrawer(context),
      body: body,
      backgroundColor: backgroundColor,
      floatingActionButton: floatingActionButton,
    );
  }
}