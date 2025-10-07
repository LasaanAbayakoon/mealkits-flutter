import 'package:flutter/material.dart';
// Temporarily disabled due to handleThenable compatibility issues
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
import 'features/about/about_view.dart';
import 'features/admin/admin_dashboard_view.dart';
import 'features/auth/login_view.dart';
import 'features/auth/register_view.dart';
import 'features/cart/cart_view.dart';
import 'features/checkout/checkout_view.dart';
import 'features/home/home_view.dart';
import 'features/home/landing_page.dart';
import 'features/meals/meals_view.dart';
import 'features/products/products_view.dart';
import 'features/recipes/recipes_view.dart';
// import 'features/sqlite_test/sqlite_test_view.dart'; // Temporarily disabled for web compatibility
import 'shared/services/protected_route.dart';
import 'shared/services/notification_service.dart';
import 'themes/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize notification service
  await NotificationService.initialize();
  
  // Temporarily disabled Firebase initialization due to compatibility issues
  // Using HTTP calls to Firebase Realtime Database instead
  // Firebase project: mealkits-4a262
  // Database URL: https://mealkits-4a262-default-rtdb.firebaseio.com/
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );
  
  print('🔥 Firebase configured for mealkits-4a262 project (ready to enable)');
  print('MealKits app starting with Firebase structure ready');
  print('📱 Using mock services until Firebase config is completed');
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FreshBite Auth',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,       
      darkTheme: AppTheme.darkTheme,    
      themeMode: ThemeMode.system,      
      initialRoute: '/',
      routes: {
        '/': (context) => const LandingPage(),
        '/about': (context) => const AboutView(),
        '/login': (context) => LoginPage(),
        '/register': (context) => RegisterPage(),
        '/home': (context) => ProtectedRoute(child: const HomePage()),
        '/admin-dashboard': (context) => ProtectedRoute(child: const AdminDashboardView()),
        // '/sqlite-test': (context) => ProtectedRoute(child: const SQLiteTestView()), // Disabled for web
        '/meals': (context) => ProtectedRoute(child: const MealsView()),
        '/products': (context) => ProtectedRoute(child: ProductsView()),
        '/recipes': (context) => ProtectedRoute(child: const RecipesView()),
        '/checkout': (context) => ProtectedRoute(child: const CheckoutView()),
        '/cart': (context) => ProtectedRoute(child: CartView()),
      },
    );
  }
}
