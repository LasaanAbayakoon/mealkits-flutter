import '../models/meal.dart';

class CartItem {
  final String? id;
  final String mealId;
  final String userId;
  final int quantity;
  final Meal? meal; // Associated meal object

  CartItem({
    this.id,
    required this.mealId,
    required this.userId,
    this.quantity = 1,
    this.meal,
  });

  double get totalPrice => (meal?.price ?? 0) * quantity;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mealId': mealId,
      'userId': userId,
      'quantity': quantity,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id']?.toString(),
      mealId: json['mealId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      quantity: json['quantity'] ?? 1,
    );
  }

  CartItem copyWith({
    String? id,
    String? mealId,
    String? userId,
    int? quantity,
    Meal? meal,
  }) {
    return CartItem(
      id: id ?? this.id,
      mealId: mealId ?? this.mealId,
      userId: userId ?? this.userId,
      quantity: quantity ?? this.quantity,
      meal: meal ?? this.meal,
    );
  }

  @override
  String toString() {
    return 'CartItem{id: $id, mealId: $mealId, userId: $userId, quantity: $quantity}';
  }
}