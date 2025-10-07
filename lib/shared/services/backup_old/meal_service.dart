import '../models/meal_sqlite.dart';
import 'sqlite_helper.dart';

class MealService {
  final SQLiteHelper _db = SQLiteHelper();

  // Create new meal
  Future<int> createMeal(Meal meal) async {
    try {
      return await _db.insert('meals', meal.toMap());
    } catch (e) {
      print('Error creating meal: $e');
      return -1;
    }
  }

  // Get meal by ID
  Future<Meal?> getMealById(int id) async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'meals',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return Meal.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error getting meal by ID: $e');
      return null;
    }
  }

  // Get all meals
  Future<List<Meal>> getAllMeals() async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'meals',
        orderBy: 'name ASC',
      );
      return List.generate(maps.length, (i) => Meal.fromMap(maps[i]));
    } catch (e) {
      print('Error getting all meals: $e');
      return [];
    }
  }

  // Get available meals (quantity > 0)
  Future<List<Meal>> getAvailableMeals() async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'meals',
        where: 'quantity > ?',
        whereArgs: [0],
        orderBy: 'name ASC',
      );
      return List.generate(maps.length, (i) => Meal.fromMap(maps[i]));
    } catch (e) {
      print('Error getting available meals: $e');
      return [];
    }
  }

  // Update meal
  Future<bool> updateMeal(Meal meal) async {
    try {
      final int count = await _db.update(
        'meals',
        meal.copyWith(updatedAt: DateTime.now().toIso8601String()).toMap(),
        where: 'id = ?',
        whereArgs: [meal.id],
      );
      return count > 0;
    } catch (e) {
      print('Error updating meal: $e');
      return false;
    }
  }

  // Delete meal
  Future<bool> deleteMeal(int id) async {
    try {
      final int count = await _db.delete(
        'meals',
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      print('Error deleting meal: $e');
      return false;
    }
  }

  // Search meals by name
  Future<List<Meal>> searchMeals(String searchTerm) async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'meals',
        where: 'name LIKE ?',
        whereArgs: ['%$searchTerm%'],
        orderBy: 'name ASC',
      );
      return List.generate(maps.length, (i) => Meal.fromMap(maps[i]));
    } catch (e) {
      print('Error searching meals: $e');
      return [];
    }
  }

  // Get meals by price range
  Future<List<Meal>> getMealsByPriceRange(double minPrice, double maxPrice) async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'meals',
        where: 'price BETWEEN ? AND ?',
        whereArgs: [minPrice, maxPrice],
        orderBy: 'price ASC',
      );
      return List.generate(maps.length, (i) => Meal.fromMap(maps[i]));
    } catch (e) {
      print('Error getting meals by price range: $e');
      return [];
    }
  }

  // Update meal quantity
  Future<bool> updateMealQuantity(int mealId, int newQuantity) async {
    try {
      final int count = await _db.update(
        'meals',
        {
          'quantity': newQuantity,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [mealId],
      );
      return count > 0;
    } catch (e) {
      print('Error updating meal quantity: $e');
      return false;
    }
  }

  // Decrease meal quantity (for orders)
  Future<bool> decreaseMealQuantity(int mealId, int quantityToDecrease) async {
    try {
      final meal = await getMealById(mealId);
      if (meal == null || meal.quantity < quantityToDecrease) {
        return false;
      }

      final newQuantity = meal.quantity - quantityToDecrease;
      return await updateMealQuantity(mealId, newQuantity);
    } catch (e) {
      print('Error decreasing meal quantity: $e');
      return false;
    }
  }

  // Increase meal quantity (for restocking)
  Future<bool> increaseMealQuantity(int mealId, int quantityToAdd) async {
    try {
      final meal = await getMealById(mealId);
      if (meal == null) {
        return false;
      }

      final newQuantity = meal.quantity + quantityToAdd;
      return await updateMealQuantity(mealId, newQuantity);
    } catch (e) {
      print('Error increasing meal quantity: $e');
      return false;
    }
  }

  // Get meal count
  Future<int> getMealCount() async {
    try {
      final List<Map<String, dynamic>> result = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM meals',
      );
      
      if (result.isNotEmpty) {
        return result.first['count'];
      }
      return 0;
    } catch (e) {
      print('Error getting meal count: $e');
      return 0;
    }
  }

  // Check if meal exists
  Future<bool> mealExists(int id) async {
    try {
      final meal = await getMealById(id);
      return meal != null;
    } catch (e) {
      print('Error checking meal existence: $e');
      return false;
    }
  }

  // Add sample meals for testing
  Future<void> addSampleMeals() async {
    final sampleMeals = [
      Meal(
        name: 'Beef Stroganoff',
        description: 'Tender beef in creamy mushroom sauce served with pasta',
        price: 18.99,
        image: 'images/beeffthing.jpg',
        quantity: 10,
      ),
      Meal(
        name: 'Garlic Chicken',
        description: 'Juicy chicken breast with garlic herbs and vegetables',
        price: 16.99,
        image: 'images/garlicchiken.jpg',
        quantity: 15,
      ),
      Meal(
        name: 'Italian Pasta',
        description: 'Classic Italian pasta with tomato basil sauce',
        price: 14.99,
        image: 'images/italianpasta.jpg',
        quantity: 20,
      ),
      Meal(
        name: 'Lemon Butter Salmon',
        description: 'Fresh salmon fillet with lemon butter sauce',
        price: 22.99,
        image: 'images/lemonbuttersalmon.jpg',
        quantity: 8,
      ),
      Meal(
        name: 'Mac and Cheese',
        description: 'Creamy mac and cheese with premium cheeses',
        price: 12.99,
        image: 'images/macandcheese.jpg',
        quantity: 25,
      ),
    ];

    for (Meal meal in sampleMeals) {
      await createMeal(meal);
    }
  }
}