import '../models/meal.dart';
import 'web_storage_helper.dart';

class MealServiceWeb {
  static MealServiceWeb? _instance;
  WebStorageHelper? _storage;

  MealServiceWeb._internal();

  static Future<MealServiceWeb> getInstance() async {
    if (_instance == null) {
      _instance = MealServiceWeb._internal();
      _instance!._storage = await WebStorageHelper.getInstance();
    }
    return _instance!;
  }

  Future<List<Meal>> getAllMeals() async {
    try {
      print('MealServiceWeb: Getting all meals...');
      final meals = await _storage!.getAllMeals();
      print('MealServiceWeb: Retrieved ${meals.length} meals');
      return meals;
    } catch (e) {
      print('MealServiceWeb error getting meals: $e');
      return [];
    }
  }

  Future<String> addMeal(Meal meal) async {
    try {
      print('➕ MealServiceWeb: Adding meal ${meal.name}...');
      final id = await _storage!.insertMeal(meal);
      print('MealServiceWeb: Added meal with ID $id');
      return id;
    } catch (e) {
      print('MealServiceWeb error adding meal: $e');
      return '';
    }
  }

  Future<bool> updateMeal(Meal meal) async {
    try {
      print('MealServiceWeb: Updating meal ${meal.name}...');
      final result = await _storage!.updateMeal(meal);
      print('MealServiceWeb: Update result $result');
      return result > 0;
    } catch (e) {
      print('MealServiceWeb error updating meal: $e');
      return false;
    }
  }

  Future<bool> deleteMeal(String id) async {
    try {
      print('MealServiceWeb: Deleting meal $id...');
      final result = await _storage!.deleteMeal(int.parse(id));
      print('MealServiceWeb: Delete result $result');
      return result > 0;
    } catch (e) {
      print('MealServiceWeb error deleting meal: $e');
      return false;
    }
  }

  Future<Meal?> getMeal(String id) async {
    try {
      final meals = await getAllMeals();
      return meals.firstWhere((meal) => meal.id == id);
    } catch (e) {
      print('MealServiceWeb error getting meal: $e');
      return null;
    }
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    try {
      final meals = await getAllMeals();
      return meals.where((meal) => meal.category == category).toList();
    } catch (e) {
      print('MealServiceWeb error getting meals by category: $e');
      return [];
    }
  }
}