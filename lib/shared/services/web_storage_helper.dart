import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';
import '../models/cart.dart';
import '../models/order.dart';

class WebStorageHelper {
  static const String _mealsKey = 'meals_data';
  static const String _cartKey = 'cart_data';
  static const String _ordersKey = 'orders_data';

  static WebStorageHelper? _instance;
  static SharedPreferences? _prefs;

  WebStorageHelper._internal();

  static Future<WebStorageHelper> getInstance() async {
    if (_instance == null) {
      _instance = WebStorageHelper._internal();
      _prefs = await SharedPreferences.getInstance();
      await _instance!._initializeDefaultData();
    }
    return _instance!;
  }

  // Initialize with default meal data
  Future<void> _initializeDefaultData() async {
    print('🔧 Initializing web storage with default data...');
    
    // Check if meals already exist
    final existingMeals = await getAllMeals();
    if (existingMeals.isEmpty) {
      print('No existing meals found, adding default data...');
      
      final defaultMeals = [
        Meal(
          id: '1',
          name: 'Rice and Curry',
          price: 15.99,
          description: 'Traditional Sri Lankan rice and curry with various side dishes including dal curry, vegetable curry, and pickle.',
          category: 'Main Courses',
          image: 'images/rice and curry.jpg',
        ),
        Meal(
          id: '2',
          name: 'Hoppers (Appa)',
          price: 12.49,
          description: 'Bowl-shaped pancakes made from fermented rice flour and coconut milk, perfect for breakfast or dinner.',
          category: 'Traditional',
          image: 'images/creeemypasta.jpg',
        ),
        Meal(
          id: '3',
          name: 'Kottu Roti',
          price: 14.99,
          description: 'Stir-fried chopped flatbread mixed with vegetables, egg, and your choice of chicken or beef.',
          category: 'Street Food',
          image: 'images/garlicchiken.jpg',
        ),
        Meal(
          id: '4',
          name: 'String Hoppers',
          price: 11.99,
          description: 'Steamed rice flour noodles served in nest-like portions, typically enjoyed with curry.',
          category: 'Traditional',
          image: 'images/spagete.jpg',
        ),
        Meal(
          id: '5',
          name: 'Fish Curry',
          price: 18.99,
          description: 'Fresh fish cooked in aromatic Sri Lankan spices with coconut milk and curry leaves.',
          category: 'Seafood',
          image: 'images/lemonbuttersalmon.jpg',
        ),
        Meal(
          id: '6',
          name: 'Chicken Curry',
          price: 16.99,
          description: 'Tender chicken pieces cooked in traditional Sri Lankan curry with coconut milk and spices.',
          category: 'Main Courses',
          image: 'images/teriakichiken.jpg',
        ),
        Meal(
          id: '7',
          name: 'Pol Sambol',
          price: 8.99,
          description: 'Fresh coconut relish mixed with red chili, onions, and lime juice - a perfect side dish.',
          category: 'Sides',
          image: 'images/italianpasta.jpg',
        ),
        Meal(
          id: '8',
          name: 'Lamprais',
          price: 22.99,
          description: 'Dutch Burgher dish of rice boiled in stock with meat curry, wrapped in banana leaf.',
          category: 'Special',
          image: 'images/beeffthing.jpg',
        ),
        Meal(
          id: '9',
          name: 'Pittu',
          price: 13.49,
          description: 'Cylindrical steamed dish made from a mixture of freshly grated coconut and rice flour.',
          category: 'Traditional',
          image: 'images/macandcheese.jpg',
        ),
        Meal(
          id: '10',
          name: 'Wambatu Curry',
          price: 10.99,
          description: 'Eggplant curry cooked in coconut milk with traditional Sri Lankan spices.',
          category: 'Vegetarian',
          image: 'images/meditarianchicken.jpg',
        ),
        Meal(
          id: '11',
          name: 'Kiribath',
          price: 9.99,
          description: 'Milk rice, a traditional Sri Lankan dish often served during special occasions.',
          category: 'Traditional',
          image: 'images/rice and curry.jpg',
        ),
      ];

      for (final meal in defaultMeals) {
        await insertMeal(meal);
      }
      
      print('Added ${defaultMeals.length} default meals to storage');
    } else {
      print('Found ${existingMeals.length} existing meals in storage');
    }
  }

  // Meals operations
  Future<List<Meal>> getAllMeals() async {
    try {
      final mealsJson = _prefs?.getString(_mealsKey);
      if (mealsJson == null || mealsJson.isEmpty) {
        print('No meals found in storage');
        return [];
      }
      
      final List<dynamic> mealsList = json.decode(mealsJson);
      final meals = mealsList.map((json) => Meal.fromJson(json)).toList();
      print('Retrieved ${meals.length} meals from storage');
      return meals;
    } catch (e) {
      print('Error retrieving meals: $e');
      return [];
    }
  }

  Future<String> insertMeal(Meal meal) async {
    try {
      final meals = await getAllMeals();
      
      // Generate new ID if not provided
      final newId = meal.id ?? DateTime.now().millisecondsSinceEpoch.toString();
      final newMeal = Meal(
        id: newId,
        name: meal.name,
        price: meal.price,
        description: meal.description,
        category: meal.category,
        image: meal.image,
        quantity: meal.quantity,
      );
      
      meals.add(newMeal);
      
      final mealsJson = json.encode(meals.map((m) => m.toJson()).toList());
      await _prefs?.setString(_mealsKey, mealsJson);
      
      print('Inserted meal: ${newMeal.name} (ID: $newId)');
      return newId;
    } catch (e) {
      print('Error inserting meal: $e');
      return '';
    }
  }

  Future<int> updateMeal(Meal meal) async {
    try {
      final meals = await getAllMeals();
      final index = meals.indexWhere((m) => m.id == meal.id);
      
      if (index != -1) {
        meals[index] = meal;
        final mealsJson = json.encode(meals.map((m) => m.toJson()).toList());
        await _prefs?.setString(_mealsKey, mealsJson);
        print('Updated meal: ${meal.name}');
        return 1;
      } else {
        print('Meal not found for update: ${meal.id}');
        return 0;
      }
    } catch (e) {
      print('Error updating meal: $e');
      return 0;
    }
  }

  Future<int> deleteMeal(int id) async {
    try {
      final meals = await getAllMeals();
      final initialLength = meals.length;
      meals.removeWhere((meal) => meal.id == id);
      
      if (meals.length < initialLength) {
        final mealsJson = json.encode(meals.map((m) => m.toJson()).toList());
        await _prefs?.setString(_mealsKey, mealsJson);
        print('Deleted meal with ID: $id');
        return 1;
      } else {
        print('Meal not found for deletion: $id');
        return 0;
      }
    } catch (e) {
      print('Error deleting meal: $e');
      return 0;
    }
  }

  // Cart operations
  Future<List<Cart>> getCartItems(String userId) async {
    try {
      final cartJson = _prefs?.getString('${_cartKey}_$userId');
      if (cartJson == null || cartJson.isEmpty) {
        return [];
      }
      
      final List<dynamic> cartList = json.decode(cartJson);
      return cartList.map((json) => Cart.fromJson(json)).toList();
    } catch (e) {
      print('Error retrieving cart items: $e');
      return [];
    }
  }

  Future<String> addToCart(Cart cartItem) async {
    try {
      final cartItems = await getCartItems(cartItem.userId);
      
      // Check if item already exists in cart
      final existingIndex = cartItems.indexWhere((item) => 
        item.mealId == cartItem.mealId && item.userId == cartItem.userId);
      
      if (existingIndex != -1) {
        // Update quantity
        cartItems[existingIndex] = Cart(
          id: cartItems[existingIndex].id,
          mealId: cartItem.mealId,
          userId: cartItem.userId,
          quantity: cartItems[existingIndex].quantity + cartItem.quantity,
        );
      } else {
        // Add new item
        final newId = DateTime.now().millisecondsSinceEpoch.toString();
        cartItems.add(Cart(
          id: newId,
          mealId: cartItem.mealId,
          userId: cartItem.userId,
          quantity: cartItem.quantity,
        ));
      }
      
      final cartJson = json.encode(cartItems.map((item) => item.toJson()).toList());
      await _prefs?.setString('${_cartKey}_${cartItem.userId}', cartJson);
      
      print('Added to cart: Meal ID ${cartItem.mealId}');
      return cartItems.last.id!;
    } catch (e) {
      print('Error adding to cart: $e');
      return '';
    }
  }

  // Orders operations
  Future<List<Order>> getAllOrders() async {
    try {
      final ordersJson = _prefs?.getString(_ordersKey);
      if (ordersJson == null || ordersJson.isEmpty) {
        return [];
      }
      
      final List<dynamic> ordersList = json.decode(ordersJson);
      return ordersList.map((json) => Order.fromJson(json)).toList();
    } catch (e) {
      print('Error retrieving orders: $e');
      return [];
    }
  }

  Future<List<Order>> getUserOrders(String userId) async {
    try {
      final allOrders = await getAllOrders();
      return allOrders.where((order) => order.userId == userId).toList();
    } catch (e) {
      print('Error retrieving user orders: $e');
      return [];
    }
  }

  Future<String> insertOrder(Order order) async {
    try {
      final orders = await getAllOrders();
      
      final newId = DateTime.now().millisecondsSinceEpoch.toString();
      
      final newOrder = Order(
        id: newId,
        userId: order.userId,
        customerName: order.customerName,
        customerEmail: order.customerEmail,
        deliveryAddress: order.deliveryAddress,
        phone: order.phone,
        notes: order.notes,
        orderItems: order.orderItems,
        subtotalAmount: order.subtotalAmount,
        deliveryFee: order.deliveryFee,
        taxAmount: order.taxAmount,
        totalAmount: order.totalAmount,
        status: order.status,
        createdAt: order.createdAt,
      );
      
      orders.add(newOrder);
      
      final ordersJson = json.encode(orders.map((o) => o.toJson()).toList());
      await _prefs?.setString(_ordersKey, ordersJson);
      
      print('Inserted order: ID $newId for user ${order.userId}');
      return newId;
    } catch (e) {
      print('Error inserting order: $e');
      return '';
    }
  }

  // Clear all data (for testing)
  Future<void> clearAllData() async {
    await _prefs?.remove(_mealsKey);
    await _prefs?.remove(_cartKey);
    await _prefs?.remove(_ordersKey);
    print('🗑️ Cleared all storage data');
  }
}