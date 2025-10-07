import '../models/order_sqlite.dart';
import '../models/order_item_sqlite.dart';
import '../models/cart_sqlite.dart';
import 'sqlite_helper.dart';
import 'meal_service_sqlite.dart';
import 'cart_service_sqlite.dart';

class OrderService {
  final SQLiteHelper _db = SQLiteHelper();
  final MealService _mealService = MealService();
  final CartService _cartService = CartService();

  // Create order from cart
  Future<int?> createOrderFromCart(String userId, String name, String email, String address) async {
    try {
      // Get cart items
      final cartItems = await _cartService.getCartItems(userId);
      if (cartItems.isEmpty) {
        print('Cart is empty');
        return null;
      }

      // Create the order
      final order = Order(
        userId: userId,
        name: name,
        email: email,
        address: address,
      );
      
      final orderId = await _db.createOrder(order);
      
      if (orderId > 0) {
        // Add order items from cart
        for (final cartItem in cartItems) {
          final meal = await _mealService.getMealById(cartItem.mealId);
          if (meal != null) {
            // Check if enough stock is available
            if (meal.quantity >= cartItem.quantity) {
              // Add order item
              final orderItem = OrderItem(
                orderId: orderId,
                mealId: cartItem.mealId,
                quantity: cartItem.quantity,
                price: meal.price,
              );
              await _db.addOrderItem(orderItem);
              
              // Decrease meal quantity
              await _mealService.decreaseMealQuantity(cartItem.mealId, cartItem.quantity);
            } else {
              print('Insufficient stock for meal: ${meal.name}');
              // You might want to handle this differently - maybe partial order?
            }
          }
        }
        
        // Clear the cart after successful order
        await _cartService.clearCart(userId);
        
        return orderId;
      }
      
      return null;
    } catch (e) {
      print('Error creating order from cart: $e');
      return null;
    }
  }

  // Get user orders
  Future<List<Order>> getUserOrders(String userId) async {
    try {
      return await _db.getUserOrders(userId);
    } catch (e) {
      print('Error getting user orders: $e');
      return [];
    }
  }

  // Get order by ID
  Future<Order?> getOrderById(int orderId) async {
    try {
      return await _db.getOrderById(orderId);
    } catch (e) {
      print('Error getting order by ID: $e');
      return null;
    }
  }

  // Get order items
  Future<List<OrderItem>> getOrderItems(int orderId) async {
    try {
      return await _db.getOrderItems(orderId);
    } catch (e) {
      print('Error getting order items: $e');
      return [];
    }
  }

  // Get order items with meal details
  Future<List<Map<String, dynamic>>> getOrderWithMealDetails(int orderId) async {
    try {
      return await _db.getOrderWithMealDetails(orderId);
    } catch (e) {
      print('Error getting order with meal details: $e');
      return [];
    }
  }

  // Calculate order total
  Future<double> getOrderTotal(int orderId) async {
    try {
      final orderItems = await _db.getOrderItems(orderId);
      double total = 0.0;
      for (final item in orderItems) {
        total += (item.quantity * item.price);
      }
      return total;
    } catch (e) {
      print('Error calculating order total: $e');
      return 0.0;
    }
  }

  // Get order summary with totals
  Future<Map<String, dynamic>?> getOrderSummary(int orderId) async {
    try {
      final order = await getOrderById(orderId);
      if (order == null) return null;

      final orderItems = await getOrderWithMealDetails(orderId);
      final total = await getOrderTotal(orderId);

      return {
        'order': order,
        'items': orderItems,
        'total': total,
        'itemCount': orderItems.length,
      };
    } catch (e) {
      print('Error getting order summary: $e');
      return null;
    }
  }

  // Create a direct order (not from cart)
  Future<int?> createDirectOrder({
    required String userId,
    required String name,
    required String email,
    required String address,
    required List<Map<String, dynamic>> items, // [{'mealId': int, 'quantity': int}]
  }) async {
    try {
      // Create the order
      final order = Order(
        userId: userId,
        name: name,
        email: email,
        address: address,
      );
      
      final orderId = await _db.createOrder(order);
      
      if (orderId > 0) {
        // Add order items
        for (final item in items) {
          final mealId = item['mealId'] as int;
          final quantity = item['quantity'] as int;
          
          final meal = await _mealService.getMealById(mealId);
          if (meal != null && meal.quantity >= quantity) {
            final orderItem = OrderItem(
              orderId: orderId,
              mealId: mealId,
              quantity: quantity,
              price: meal.price,
            );
            await _db.addOrderItem(orderItem);
            
            // Decrease meal quantity
            await _mealService.decreaseMealQuantity(mealId, quantity);
          }
        }
        
        return orderId;
      }
      
      return null;
    } catch (e) {
      print('Error creating direct order: $e');
      return null;
    }
  }
}