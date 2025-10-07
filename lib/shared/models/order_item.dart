class OrderItem {
  final String? id;
  final String orderId;
  final String mealId;
  final String mealName;
  final int quantity;
  final double price;
  final double totalPrice;
  final DateTime createdAt;

  OrderItem({
    this.id,
    required this.orderId,
    required this.mealId,
    required this.mealName,
    required this.quantity,
    required this.price,
    required this.totalPrice,
    required this.createdAt,
  });

  // Calculate total price
  double get calculatedTotalPrice => quantity * price;

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'mealId': mealId,
      'mealName': mealName,
      'quantity': quantity,
      'price': price,
      'totalPrice': totalPrice,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create from JSON
  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      orderId: json['orderId'] ?? '',
      mealId: json['mealId'] ?? '',
      mealName: json['mealName'] ?? '',
      quantity: json['quantity'] ?? 0,
      price: (json['price'] ?? 0.0).toDouble(),
      totalPrice: (json['totalPrice'] ?? 0.0).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  // Legacy support for SQLite mapping
  Map<String, dynamic> toMap() {
    return toJson();
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem.fromJson(map);
  }

  OrderItem copyWith({
    String? id,
    String? orderId,
    String? mealId,
    String? mealName,
    int? quantity,
    double? price,
    double? totalPrice,
    DateTime? createdAt,
  }) {
    return OrderItem(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      mealId: mealId ?? this.mealId,
      mealName: mealName ?? this.mealName,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      totalPrice: totalPrice ?? this.totalPrice,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'OrderItem{id: $id, orderId: $orderId, mealId: $mealId, quantity: $quantity, price: $price}';
  }
}