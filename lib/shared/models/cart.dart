class Cart {
  final String? id;        // Changed to String for Firebase compatibility
  final String? key;       // Firebase key
  final String userId;     // Changed to String for Firebase Auth compatibility
  final String mealId;     // Changed to String for Firebase compatibility
  final int quantity;
  final String? createdAt;
  final String? updatedAt;

  Cart({
    this.id,
    this.key,
    required this.userId,
    required this.mealId,
    this.quantity = 1,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'key': key,
      'userId': userId,  // Changed from user_id to userId for Firebase
      'mealId': mealId,  // Changed from meal_id to mealId for Firebase
      'quantity': quantity,
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
      'updated_at': updatedAt ?? DateTime.now().toIso8601String(),
    };
  }

  factory Cart.fromMap(Map<String, dynamic> map) {
    return Cart(
      id: map['id']?.toString(),
      key: map['key']?.toString(),
      userId: map['userId']?.toString() ?? map['user_id']?.toString() ?? '',  // Support both formats
      mealId: map['mealId']?.toString() ?? map['meal_id']?.toString() ?? '',  // Support both formats
      quantity: map['quantity'] ?? 1,
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  Cart copyWith({
    String? id,
    String? key,
    String? userId,
    String? mealId,
    int? quantity,
    String? createdAt,
    String? updatedAt,
  }) {
    return Cart(
      id: id ?? this.id,
      key: key ?? this.key,
      userId: userId ?? this.userId,
      mealId: mealId ?? this.mealId,
      quantity: quantity ?? this.quantity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // JSON serialization methods for web storage
  Map<String, dynamic> toJson() => toMap();
  
  factory Cart.fromJson(Map<String, dynamic> json) => Cart.fromMap(json);

  @override
  String toString() {
    return 'Cart{id: $id, userId: $userId, mealId: $mealId, quantity: $quantity}';
  }
}