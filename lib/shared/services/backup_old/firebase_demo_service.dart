import '../models/meal.dart';
import '../models/user.dart';
import 'firebase_meal_service.dart';
import 'firebase_user_service.dart';

class FirebaseDemoService {
  // Add sample meals to Firebase Realtime Database
  static Future<void> addSampleMeals() async {
    try {
      final sampleMeals = [
        Meal(
          name: 'Grilled Chicken Salad',
          description: 'Fresh grilled chicken with mixed greens and vegetables',
          price: 12.99,
          quantity: 50,
          category: 'Salads',
          image: 'images/garlicchiken.jpg',
        ),
        Meal(
          name: 'Italian Pasta',
          description: 'Traditional Italian pasta with rich tomato sauce',
          price: 15.99,
          quantity: 30,
          category: 'Pasta',
          image: 'images/italianpasta.jpg',
        ),
        Meal(
          name: 'Beef Burger',
          description: 'Juicy beef burger with fresh lettuce and tomato',
          price: 13.99,
          quantity: 25,
          category: 'Burgers',
          image: 'images/beeffthing.jpg',
        ),
        Meal(
          name: 'Lemon Butter Salmon',
          description: 'Fresh salmon with lemon butter sauce',
          price: 18.99,
          quantity: 20,
          category: 'Seafood',
          image: 'images/lemonbuttersalmon.jpg',
        ),
        Meal(
          name: 'Mac and Cheese',
          description: 'Creamy macaroni and cheese comfort food',
          price: 9.99,
          quantity: 40,
          category: 'Comfort Food',
          image: 'images/macandcheese.jpg',
        ),
      ];

      print('Adding sample meals to Firebase...');
      for (final meal in sampleMeals) {
        final key = await FirebaseMealService.createMeal(meal);
        if (key != null) {
          print('Added meal: ${meal.name} with key: $key');
        } else {
          print('Failed to add meal: ${meal.name}');
        }
      }
      print('Sample meals added successfully!');
    } catch (e) {
      print('Error adding sample meals: $e');
    }
  }

  // Add sample users to Firebase Realtime Database
  static Future<void> addSampleUsers() async {
    try {
      final sampleUsers = [
        User(
          id: 'user_1',
          name: 'John Doe',
          email: 'john@example.com',
        ),
        User(
          id: 'user_2',
          name: 'Jane Smith',
          email: 'jane@example.com',
        ),
        User(
          id: 'user_3',
          name: 'Mike Johnson',
          email: 'mike@example.com',
        ),
      ];

      print('Adding sample users to Firebase...');
      for (final user in sampleUsers) {
        final key = await FirebaseUserService.createUser(user);
        if (key != null) {
          print('Added user: ${user.name} with key: $key');
        } else {
          print('Failed to add user: ${user.name}');
        }
      }
      print('Sample users added successfully!');
    } catch (e) {
      print('Error adding sample users: $e');
    }
  }

  // Initialize demo data
  static Future<void> initializeDemoData() async {
    try {
      print('🚀 Initializing Firebase Realtime Database demo data...');
      
      // Check if we already have meals
      final existingMeals = await FirebaseMealService.getAllMeals();
      if (existingMeals.isEmpty) {
        await addSampleMeals();
      } else {
        print('Meals already exist in database. Skipping sample meal creation.');
      }

      // Check if we already have users
      final existingUsers = await FirebaseUserService.getAllUsers();
      if (existingUsers.isEmpty) {
        await addSampleUsers();
      } else {
        print('Users already exist in database. Skipping sample user creation.');
      }

      print('✅ Demo data initialization complete!');
    } catch (e) {
      print('❌ Error initializing demo data: $e');
    }
  }

  // Test Firebase connectivity
  static Future<bool> testFirebaseConnection() async {
    try {
      print('🔥 Testing Firebase Realtime Database connection...');
      
      // Try to read meals
      final meals = await FirebaseMealService.getAllMeals();
      print('✅ Successfully connected! Found ${meals.length} meals in database.');
      
      return true;
    } catch (e) {
      print('❌ Firebase connection test failed: $e');
      return false;
    }
  }

  // Clear all demo data (use with caution!)
  static Future<void> clearDemoData() async {
    try {
      print('🗑️ Clearing demo data...');
      
      // This would need to be implemented to clear data
      // For now, just log the intention
      print('Demo data clearing would be implemented here');
      
    } catch (e) {
      print('Error clearing demo data: $e');
    }
  }
}