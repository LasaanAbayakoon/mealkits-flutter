import '../models/cart_sqlite.dart';
import 'sqlite_helper.dart';

class CartService {
  final SQLiteHelper _db = SQLiteHelper();

  // Add item to cart
  Future<bool> addToCart(String userId, int mealId, int quantity) async {
    try {
      // Check if item already exists in cart
      final existingItems = await _db.getCartItems(userId);
      final existingItem = existingItems.where((item) => item.mealId == mealId).firstOrNull;
      
      if (existingItem != null) {
        // Update existing item quantity
        final updatedCart = existingItem.copyWith(
          quantity: existingItem.quantity + quantity
        );
        final rowsAffected = await _db.updateCartItem(updatedCart);
        return rowsAffected > 0;
      } else {
        // Add new item to cart
        final cart = Cart(
          userId: userId,
          mealId: mealId,
          quantity: quantity,
        );
        final id = await _db.addToCart(cart);
        return id > 0;
      }
    } catch (e) {
      print('Error adding to cart: $e');
      return false;
    }
  }

  // Get cart items for user
  Future<List<Cart>> getCartItems(String userId) async {
    try {
      return await _db.getCartItems(userId);
    } catch (e) {
      print('Error getting cart items: $e');
      return [];
    }
  }

  // Get cart items with meal details (for display)
  Future<List<Map<String, dynamic>>> getCartWithMealDetails(String userId) async {
    try {
      return await _db.getCartWithMealDetails(userId);
    } catch (e) {
      print('Error getting cart with meal details: $e');
      return [];
    }
  }

  // Update cart item quantity
  Future<bool> updateCartQuantity(int cartId, int quantity) async {
    try {
      final cartItems = await _db.getCartItems(''); // Get all to find by ID
      final existingItem = cartItems.where((item) => item.cartId == cartId).firstOrNull;
      
      if (existingItem != null) {
        final updatedCart = existingItem.copyWith(quantity: quantity);
        final rowsAffected = await _db.updateCartItem(updatedCart);
        return rowsAffected > 0;
      }
      return false;
    } catch (e) {
      print('Error updating cart quantity: $e');
      return false;
    }
  }

  // Remove item from cart
  Future<bool> removeFromCart(int cartId) async {
    try {
      final rowsAffected = await _db.removeFromCart(cartId);
      return rowsAffected > 0;
    } catch (e) {
      print('Error removing from cart: $e');
      return false;
    }
  }

  // Clear entire cart for user
  Future<bool> clearCart(String userId) async {
    try {
      final rowsAffected = await _db.clearCart(userId);
      return rowsAffected >= 0; // 0 is OK if cart was already empty
    } catch (e) {
      print('Error clearing cart: $e');
      return false;
    }
  }

  // Get cart total (sum of all item prices * quantities)
  Future<double> getCartTotal(String userId) async {
    try {
      final cartWithDetails = await _db.getCartWithMealDetails(userId);
      double total = 0.0;
      for (final item in cartWithDetails) {
        total += (item['total_price'] as num).toDouble();
      }
      return total;
    } catch (e) {
      print('Error getting cart total: $e');
      return 0.0;
    }
  }

  // Get cart item count for user
  Future<int> getCartItemCount(String userId) async {
    try {
      final cartItems = await _db.getCartItems(userId);
      int totalItems = 0;
      for (final item in cartItems) {
        totalItems += item.quantity;
      }
      return totalItems;
    } catch (e) {
      print('Error getting cart item count: $e');
      return 0;
    }
  }
}