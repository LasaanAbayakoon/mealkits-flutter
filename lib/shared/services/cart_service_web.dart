import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';

import 'meal_service_web.dart';

class CartServiceWeb {
  static CartServiceWeb? _instance;
  SharedPreferences? _prefs;
  static const String _cartKey = 'cart_items';

  CartServiceWeb._internal();

  static Future<CartServiceWeb> getInstance() async {
    if (_instance == null) {
      _instance = CartServiceWeb._internal();
      _instance!._prefs = await SharedPreferences.getInstance();
    }
    return _instance!;
  }

  // Get cart items for a user with meal details
  Future<List<CartItem>> getCartItems(String userId) async {
    try {
      print('🛒 Getting cart items for user: $userId');
      
      final cartJson = _prefs?.getString('${_cartKey}_$userId');
      if (cartJson == null || cartJson.isEmpty) {
        print('📋 No cart items found for user');
        return [];
      }

      final List<dynamic> cartList = json.decode(cartJson);
      final cartItems = cartList.map((json) => CartItem.fromJson(json)).toList();
      
      // Fetch meal details for each cart item
      final mealService = await MealServiceWeb.getInstance();
      final List<CartItem> cartWithMeals = [];

      for (final item in cartItems) {
        final meal = await mealService.getMeal(item.mealId);
        if (meal != null) {
          cartWithMeals.add(item.copyWith(meal: meal));
        }
      }

      print('🛒 Retrieved ${cartWithMeals.length} cart items with meal details');
      return cartWithMeals;
    } catch (e) {
      print('❌ Error retrieving cart items: $e');
      return [];
    }
  }

  // Add item to cart
  Future<bool> addToCart(String userId, String mealId, int quantity) async {
    try {
      print('➕ Adding to cart: User $userId, Meal $mealId, Quantity $quantity');
      
      final cartItems = await _getCartItemsRaw(userId);
      
      // Check if item already exists
      final existingIndex = cartItems.indexWhere((item) => item.mealId == mealId);
      
      if (existingIndex != -1) {
        // Update quantity
        cartItems[existingIndex] = cartItems[existingIndex].copyWith(
          quantity: cartItems[existingIndex].quantity + quantity,
        );
        print('📝 Updated existing item quantity');
      } else {
        // Add new item
        final newId = DateTime.now().millisecondsSinceEpoch.toString();
        cartItems.add(CartItem(
          id: newId,
          mealId: mealId,
          userId: userId,
          quantity: quantity,
        ));
        print('🆕 Added new item to cart');
      }
      
      await _saveCartItems(userId, cartItems);
      return true;
    } catch (e) {
      print('❌ Error adding to cart: $e');
      return false;
    }
  }

  // Update cart item quantity
  Future<bool> updateCartItemQuantity(String userId, String itemId, int quantity) async {
    try {
      print('📝 Updating cart item quantity: $itemId -> $quantity');
      
      final cartItems = await _getCartItemsRaw(userId);
      final index = cartItems.indexWhere((item) => item.id == itemId);
      
      if (index != -1) {
        if (quantity <= 0) {
          cartItems.removeAt(index);
          print('🗑️ Removed item with zero quantity');
        } else {
          cartItems[index] = cartItems[index].copyWith(quantity: quantity);
          print('✅ Updated item quantity');
        }
        
        await _saveCartItems(userId, cartItems);
        return true;
      }
      
      print('❌ Cart item not found: $itemId');
      return false;
    } catch (e) {
      print('❌ Error updating cart item: $e');
      return false;
    }
  }

  // Remove item from cart
  Future<bool> removeFromCart(String userId, String itemId) async {
    try {
      print('🗑️ Removing from cart: $itemId');
      
      final cartItems = await _getCartItemsRaw(userId);
      final initialLength = cartItems.length;
      cartItems.removeWhere((item) => item.id == itemId);
      
      if (cartItems.length < initialLength) {
        await _saveCartItems(userId, cartItems);
        print('✅ Item removed successfully');
        return true;
      }
      
      print('❌ Item not found for removal: $itemId');
      return false;
    } catch (e) {
      print('❌ Error removing from cart: $e');
      return false;
    }
  }

  // Clear cart
  Future<bool> clearCart(String userId) async {
    try {
      print('🗑️ Clearing cart for user: $userId');
      await _prefs?.remove('${_cartKey}_$userId');
      print('✅ Cart cleared successfully');
      return true;
    } catch (e) {
      print('❌ Error clearing cart: $e');
      return false;
    }
  }

  // Get cart count
  Future<int> getCartCount(String userId) async {
    try {
      final cartItems = await _getCartItemsRaw(userId);
      final totalCount = cartItems.fold(0, (sum, item) => sum + item.quantity);
      print('🔢 Cart count for user $userId: $totalCount');
      return totalCount;
    } catch (e) {
      print('❌ Error getting cart count: $e');
      return 0;
    }
  }

  // Get cart total
  Future<double> getCartTotal(String userId) async {
    try {
      final cartItems = await getCartItems(userId); // This includes meal details
      double total = 0;
      for (final item in cartItems) {
        total += item.totalPrice;
      }
      print('💰 Cart total for user $userId: \$${total.toStringAsFixed(2)}');
      return total;
    } catch (e) {
      print('❌ Error calculating cart total: $e');
      return 0.0;
    }
  }

  // Private helper methods
  Future<List<CartItem>> _getCartItemsRaw(String userId) async {
    try {
      final cartJson = _prefs?.getString('${_cartKey}_$userId');
      if (cartJson == null || cartJson.isEmpty) {
        return [];
      }
      
      final List<dynamic> cartList = json.decode(cartJson);
      return cartList.map((json) => CartItem.fromJson(json)).toList();
    } catch (e) {
      print('❌ Error getting raw cart items: $e');
      return [];
    }
  }

  Future<void> _saveCartItems(String userId, List<CartItem> cartItems) async {
    try {
      final cartJson = json.encode(cartItems.map((item) => item.toJson()).toList());
      await _prefs?.setString('${_cartKey}_$userId', cartJson);
      print('💾 Cart saved for user: $userId');
    } catch (e) {
      print('❌ Error saving cart items: $e');
      throw e;
    }
  }
}