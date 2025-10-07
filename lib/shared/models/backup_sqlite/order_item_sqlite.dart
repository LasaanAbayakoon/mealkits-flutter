class OrderItem {
  final int? id;        // auto-increment primary key for the table
  final int orderId;    // order_id (references order table)
  final int mealId;     // meal_id (references meal table)
  final int quantity;   // quantity
  final double price;   // price (price at time of order)

  OrderItem({
    this.id,
    required this.orderId,
    required this.mealId,
    required this.quantity,
    required this.price,
  });

  // Convert OrderItem to Map for SQLite storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'meal_id': mealId,
      'quantity': quantity,
      'price': price,
    };
  }

  // Create OrderItem from Map (SQLite retrieval)
  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id']?.toInt(),
      orderId: map['order_id']?.toInt() ?? 0,
      mealId: map['meal_id']?.toInt() ?? 0,
      quantity: map['quantity']?.toInt() ?? 0,
      price: map['price']?.toDouble() ?? 0.0,
    );
  }

  // Create a copy with updated fields
  OrderItem copyWith({
    int? id,
    int? orderId,
    int? mealId,
    int? quantity,
    double? price,
  }) {
    return OrderItem(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      mealId: mealId ?? this.mealId,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
    );
  }

  @override
  String toString() {
    return 'OrderItem{id: $id, orderId: $orderId, mealId: $mealId, quantity: $quantity, price: $price}';
  }
}