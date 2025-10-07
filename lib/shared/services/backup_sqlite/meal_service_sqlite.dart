import '../models/meal_sqlite.dart';
import 'sqlite_helper.dart';

class MealService {
  final SQLiteHelper _db = SQLiteHelper();

  // Get all meals
  Future<List<Meal>> getAllMeals() async {
    try {
      return await _db.getAllMeals();
    } catch (e) {
      print('Error getting all meals: $e');
      return [];
    }
  }

  // Get meal by ID
  Future<Meal?> getMealById(int id) async {
    try {
      return await _db.getMealById(id);
    } catch (e) {
      print('Error getting meal by id: $e');
      return null;
    }
  }

  // Add new meal (admin function)
  Future<bool> addMeal(Meal meal) async {
    try {
      final id = await _db.insertMeal(meal);
      return id > 0;
    } catch (e) {
      print('Error adding meal: $e');
      return false;
    }
  }

  // Update meal (admin function)
  Future<bool> updateMeal(Meal meal) async {
    try {
      final rowsAffected = await _db.updateMeal(meal);
      return rowsAffected > 0;
    } catch (e) {
      print('Error updating meal: $e');
      return false;
    }
  }

  // Delete meal (admin function)
  Future<bool> deleteMeal(int id) async {
    try {
      final rowsAffected = await _db.deleteMeal(id);
      return rowsAffected > 0;
    } catch (e) {
      print('Error deleting meal: $e');
      return false;
    }
  }

  // Update meal quantity (when items are ordered)
  Future<bool> updateMealQuantity(int mealId, int newQuantity) async {
    try {
      final meal = await _db.getMealById(mealId);
      if (meal != null) {
        final updatedMeal = meal.copyWith(quantity: newQuantity);
        final rowsAffected = await _db.updateMeal(updatedMeal);
        return rowsAffected > 0;
      }
      return false;
    } catch (e) {
      print('Error updating meal quantity: $e');
      return false;
    }
  }

  // Search meals by name
  Future<List<Meal>> searchMealsByName(String searchTerm) async {
    try {
      final allMeals = await _db.getAllMeals();
      return allMeals
          .where((meal) => meal.name.toLowerCase().contains(searchTerm.toLowerCase()))
          .toList();
    } catch (e) {
      print('Error searching meals: $e');
      return [];
    }
  }

  // Get available meals (quantity > 0)
  Future<List<Meal>> getAvailableMeals() async {
    try {
      final allMeals = await _db.getAllMeals();
      return allMeals.where((meal) => meal.quantity > 0).toList();
    } catch (e) {
      print('Error getting available meals: $e');
      return [];
    }
  }

  // Decrease meal quantity (for orders)
  Future<bool> decreaseMealQuantity(int mealId, int quantityToDecrease) async {
    try {
      final meal = await _db.getMealById(mealId);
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
      final meal = await _db.getMealById(mealId);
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
}