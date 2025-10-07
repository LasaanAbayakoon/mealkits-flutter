import '../models/cart.dart';
import 'database_helper.dart';

class CartService {
  final DatabaseHelper _db = DatabaseHelper();

  // Add item to cart
  Future<String> addToCart(Cart cartItem) async {
    try {
      // Check if meal already exists in cart for this user
      final existing = await getCartItemByMeal(cartItem.userId, cartItem.mealId);
      
      if (existing != null) {
        // Update quantity if item already exists
        final updatedItem = existing.copyWith(
          quantity: existing.quantity + cartItem.quantity,
          updatedAt: DateTime.now().toIso8601String(),
        );
        await updateCartItem(updatedItem);
        return existing.id!;
      } else {
        // Add new item to cart
        final id = await _db.insert('cart', cartItem.toMap());
        return id.toString();
      }
    } catch (e) {
      print('Error adding to cart: $e');
      return '';
    }
  }

  // Get all cart items for a user
  Future<List<Cart>> getCartItems(String userId) async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'cart',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );
      return List.generate(maps.length, (i) => Cart.fromMap(maps[i]));
    } catch (e) {
      print('Error getting cart items: $e');
      return [];
    }
  }

  // Get specific cart item by meal ID for a user
  Future<Cart?> getCartItemByMeal(String userId, String mealId) async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'cart',
        where: 'user_id = ? AND meal_id = ?',
        whereArgs: [userId, mealId],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return Cart.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error getting cart item by meal: $e');
      return null;
    }
  }

  // Update cart item
  Future<bool> updateCartItem(Cart cartItem) async {
    try {
      final int count = await _db.update(
        'cart',
        cartItem.copyWith(updatedAt: DateTime.now().toIso8601String()).toMap(),
        where: 'id = ?',
        whereArgs: [cartItem.id],
      );
      return count > 0;
    } catch (e) {
      print('Error updating cart item: $e');
      return false;
    }
  }

  // Remove item from cart
  Future<bool> removeFromCart(int cartItemId) async {
    try {
      final int count = await _db.delete(
        'cart',
        where: 'id = ?',
        whereArgs: [cartItemId],
      );
      return count > 0;
    } catch (e) {
      print('Error removing from cart: $e');
      return false;
    }
  }

  // Clear all cart items for a user
  Future<bool> clearCart(int userId) async {
    try {
      final int count = await _db.delete(
        'cart',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      return count >= 0;
    } catch (e) {
      print('Error clearing cart: $e');
      return false;
    }
  }

  // Get cart total for a user (requires joining with meals table)
  Future<double> getCartTotal(int userId) async {
    try {
      final List<Map<String, dynamic>> result = await _db.rawQuery(
        'SELECT SUM(c.quantity * m.price) as total FROM cart c JOIN meals m ON c.meal_id = m.id WHERE c.user_id = ?',
        [userId],
      );
      
      if (result.isNotEmpty && result.first['total'] != null) {
        return result.first['total'];
      }
      return 0.0;
    } catch (e) {
      print('Error calculating cart total: $e');
      return 0.0;
    }
  }

  // Get cart item count for a user
  Future<int> getCartItemCount(int userId) async {
    try {
      final List<Map<String, dynamic>> result = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM cart WHERE user_id = ?',
        [userId],
      );
      
      if (result.isNotEmpty) {
        return result.first['count'];
      }
      return 0;
    } catch (e) {
      print('Error getting cart item count: $e');
      return 0;
    }
  }

  // Update cart item quantity
  Future<bool> updateQuantity(int cartItemId, int newQuantity) async {
    try {
      final int count = await _db.update(
        'cart',
        {
          'quantity': newQuantity,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [cartItemId],
      );
      return count > 0;
    } catch (e) {
      print('Error updating cart quantity: $e');
      return false;
    }
  }
}