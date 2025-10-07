class Cart {
  final int? cartId;   // cart_id (SQLite auto-increment primary key)
  final String userId; // user_id (references Firebase user ID)
  final int mealId;    // meal_id (references SQLite meal table)
  final int quantity;  // quantity

  Cart({
    this.cartId,
    required this.userId,
    required this.mealId,
    required this.quantity,
  });

  // Convert Cart to Map for SQLite storage
  Map<String, dynamic> toMap() {
    return {
      'cart_id': cartId,
      'user_id': userId,
      'meal_id': mealId,
      'quantity': quantity,
    };
  }

  // Create Cart from Map (SQLite retrieval)
  factory Cart.fromMap(Map<String, dynamic> map) {
    return Cart(
      cartId: map['cart_id']?.toInt(),
      userId: map['user_id']?.toString() ?? '',
      mealId: map['meal_id']?.toInt() ?? 0,
      quantity: map['quantity']?.toInt() ?? 0,
    );
  }

  // Create a copy with updated fields
  Cart copyWith({
    int? cartId,
    String? userId,
    int? mealId,
    int? quantity,
  }) {
    return Cart(
      cartId: cartId ?? this.cartId,
      userId: userId ?? this.userId,
      mealId: mealId ?? this.mealId,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  String toString() {
    return 'Cart{cartId: $cartId, userId: $userId, mealId: $mealId, quantity: $quantity}';
  }
}