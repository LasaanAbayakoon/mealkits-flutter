import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../models/cart_item.dart';

class OrderServiceWeb {
  static OrderServiceWeb? _instance;
  SharedPreferences? _prefs;
  static const String _ordersKey = 'orders';

  OrderServiceWeb._internal();

  static Future<OrderServiceWeb> getInstance() async {
    if (_instance == null) {
      _instance = OrderServiceWeb._internal();
      _instance!._prefs = await SharedPreferences.getInstance();
    }
    return _instance!;
  }

  // Create a new order from cart items
  Future<Order> createOrderFromCart({
    required String userId,
    required List<CartItem> cartItems,
    required String customerName,
    required String customerEmail,
    required String deliveryAddress,
    String? phone,
    String? notes,
    double deliveryFee = 5.99,
    double taxRate = 0.08,
  }) async {
    try {
      print('� Creating order for user: $userId');

      if (cartItems.isEmpty) {
        throw Exception('Cannot create order with empty cart');
      }

      // Generate order ID
      final orderId = 'order_${DateTime.now().millisecondsSinceEpoch}';
      
      // Calculate subtotal
      final subtotal = cartItems.fold(0.0, (sum, item) => sum + (item.quantity * item.meal!.price));
      
      // Calculate tax
      final taxAmount = subtotal * taxRate;
      
      // Calculate total
      final totalAmount = subtotal + deliveryFee + taxAmount;

      // Create order items from cart items
      final orderItems = cartItems.map((cartItem) {
        return OrderItem(
          id: 'item_${DateTime.now().millisecondsSinceEpoch}_${cartItem.mealId}',
          orderId: orderId,
          mealId: cartItem.mealId,
          mealName: cartItem.meal?.name ?? 'Unknown Meal',
          quantity: cartItem.quantity,
          price: cartItem.meal?.price ?? 0.0,
          totalPrice: cartItem.quantity * (cartItem.meal?.price ?? 0.0),
          createdAt: DateTime.now(),
        );
      }).toList();

      // Create order
      final order = Order(
        id: orderId,
        userId: userId,
        customerName: customerName,
        customerEmail: customerEmail,
        deliveryAddress: deliveryAddress,
        phone: phone,
        notes: notes,
        orderItems: orderItems,
        subtotalAmount: subtotal,
        deliveryFee: deliveryFee,
        taxAmount: taxAmount,
        totalAmount: totalAmount,
        status: 'pending',
        createdAt: DateTime.now(),
      );

      // Save order
      await _saveOrder(order);

      print('✅ Order created successfully: ${order.id}');
      return order;
    } catch (e) {
      print('❌ Error creating order: $e');
      rethrow;
    }
  }

  // Save order to storage
  Future<void> _saveOrder(Order order) async {
    try {
      final orders = await getAllOrders();
      orders.add(order);
      
      final ordersJson = orders.map((order) => order.toJson()).toList();
      await _prefs?.setString(_ordersKey, json.encode(ordersJson));
      
      print('� Order saved: ${order.id}');
    } catch (e) {
      print('❌ Error saving order: $e');
      throw Exception('Failed to save order');
    }
  }

  // Get all orders
  Future<List<Order>> getAllOrders() async {
    try {
      final ordersJson = _prefs?.getString(_ordersKey);
      if (ordersJson == null || ordersJson.isEmpty) {
        return [];
      }

      final List<dynamic> ordersList = json.decode(ordersJson);
      return ordersList.map((json) => Order.fromJson(json)).toList();
    } catch (e) {
      print('❌ Error retrieving orders: $e');
      return [];
    }
  }

  // Get orders for a specific user
  Future<List<Order>> getUserOrders(String userId) async {
    try {
      final allOrders = await getAllOrders();
      return allOrders.where((order) => order.userId == userId).toList();
    } catch (e) {
      print('❌ Error retrieving user orders: $e');
      return [];
    }
  }

  // Get order by ID
  Future<Order?> getOrderById(String orderId) async {
    try {
      final orders = await getAllOrders();
      return orders.firstWhere(
        (order) => order.id == orderId,
        orElse: () => throw Exception('Order not found'),
      );
    } catch (e) {
      print('❌ Order not found: $orderId');
      return null;
    }
  }

  // Update order status
  Future<bool> updateOrderStatus(String orderId, String newStatus) async {
    try {
      final orders = await getAllOrders();
      final orderIndex = orders.indexWhere((order) => order.id == orderId);
      
      if (orderIndex == -1) {
        throw Exception('Order not found');
      }

      orders[orderIndex] = orders[orderIndex].copyWith(
        status: newStatus,
        updatedAt: DateTime.now(),
      );

      final ordersJson = orders.map((order) => order.toJson()).toList();
      await _prefs?.setString(_ordersKey, json.encode(ordersJson));

      print('✅ Order status updated: $orderId -> $newStatus');
      return true;
    } catch (e) {
      print('❌ Error updating order status: $e');
      return false;
    }
  }

  // Legacy methods for compatibility
  Future<int> addOrder(Order order) async {
    try {
      await _saveOrder(order);
      return 1; // Success
    } catch (e) {
      return -1; // Error
    }
  }

  Future<Order?> getOrder(int id) async {
    // Convert int ID to string for new system
    return await getOrderById(id.toString());
  }

  Future<List<Order>> getOrdersByStatus(String status) async {
    try {
      final orders = await getAllOrders();
      return orders.where((order) => order.status == status).toList();
    } catch (e) {
      print('❌ Error getting orders by status: $e');
      return [];
    }
  }
}