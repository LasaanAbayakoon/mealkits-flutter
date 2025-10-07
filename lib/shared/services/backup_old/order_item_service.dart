import '../models/order_item.dart';
import 'database_helper.dart';

class OrderItemService {
  final DatabaseHelper _db = DatabaseHelper();

  // Add item to order
  Future<int> addOrderItem(OrderItem orderItem) async {
    try {
      return await _db.insert('order_item', orderItem.toMap());
    } catch (e) {
      print('Error adding order item: $e');
      return -1;
    }
  }

  // Get all items for an order
  Future<List<OrderItem>> getOrderItems(int orderId) async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'order_item',
        where: 'order_id = ?',
        whereArgs: [orderId],
        orderBy: 'created_at ASC',
      );
      return List.generate(maps.length, (i) => OrderItem.fromMap(maps[i]));
    } catch (e) {
      print('Error getting order items: $e');
      return [];
    }
  }

  // Get order item by ID
  Future<OrderItem?> getOrderItemById(int id) async {
    try {
      final List<Map<String, dynamic>> maps = await _db.query(
        'order_item',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return OrderItem.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error getting order item by ID: $e');
      return null;
    }
  }

  // Update order item
  Future<bool> updateOrderItem(OrderItem orderItem) async {
    try {
      final int count = await _db.update(
        'order_item',
        orderItem.toMap(),
        where: 'id = ?',
        whereArgs: [orderItem.id],
      );
      return count > 0;
    } catch (e) {
      print('Error updating order item: $e');
      return false;
    }
  }

  // Delete order item
  Future<bool> deleteOrderItem(int id) async {
    try {
      final int count = await _db.delete(
        'order_item',
        where: 'id = ?',
        whereArgs: [id],
      );
      return count > 0;
    } catch (e) {
      print('Error deleting order item: $e');
      return false;
    }
  }

  // Delete all items for an order
  Future<bool> deleteOrderItems(int orderId) async {
    try {
      final int count = await _db.delete(
        'order_item',
        where: 'order_id = ?',
        whereArgs: [orderId],
      );
      return count >= 0;
    } catch (e) {
      print('Error deleting order items: $e');
      return false;
    }
  }

  // Get order total from items
  Future<double> getOrderTotal(int orderId) async {
    try {
      final List<Map<String, dynamic>> result = await _db.rawQuery(
        'SELECT SUM(subtotal) as total FROM order_item WHERE order_id = ?',
        [orderId],
      );
      
      if (result.isNotEmpty && result.first['total'] != null) {
        return result.first['total'];
      }
      return 0.0;
    } catch (e) {
      print('Error calculating order total: $e');
      return 0.0;
    }
  }

  // Get order item count
  Future<int> getOrderItemCount(int orderId) async {
    try {
      final List<Map<String, dynamic>> result = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM order_item WHERE order_id = ?',
        [orderId],
      );
      
      if (result.isNotEmpty) {
        return result.first['count'];
      }
      return 0;
    } catch (e) {
      print('Error getting order item count: $e');
      return 0;
    }
  }

  // Add multiple items to order (batch insert)
  Future<bool> addMultipleOrderItems(List<OrderItem> orderItems) async {
    try {
      final db = await _db.database;
      final batch = db.batch();
      
      for (OrderItem item in orderItems) {
        batch.insert('order_item', item.toMap());
      }
      
      await batch.commit();
      return true;
    } catch (e) {
      print('Error adding multiple order items: $e');
      return false;
    }
  }

  // Get order items with details (joins with order table)
  Future<List<Map<String, dynamic>>> getOrderItemsWithDetails(int orderId) async {
    try {
      return await _db.rawQuery('''
        SELECT 
          oi.*,
          o.status,
          o.order_date,
          o.delivery_date
        FROM order_item oi
        JOIN orders o ON oi.order_id = o.id
        WHERE oi.order_id = ?
        ORDER BY oi.created_at ASC
      ''', [orderId]);
    } catch (e) {
      print('Error getting order items with details: $e');
      return [];
    }
  }
}