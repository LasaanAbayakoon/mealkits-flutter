class Meal {
  final int? mealId;      // meal_id (SQLite auto-increment primary key)
  final String name;      // name
  final String description; // description  
  final double price;     // price
  final int quantity;     // quantity (available stock)
  final String imageUrl;  // image_url

  Meal({
    this.mealId,
    required this.name,
    required this.description,
    required this.price,
    required this.quantity,
    required this.imageUrl,
  });

  // Convert Meal to Map for SQLite storage
  Map<String, dynamic> toMap() {
    return {
      'meal_id': mealId,
      'name': name,
      'description': description,
      'price': price,
      'quantity': quantity,
      'image_url': imageUrl,
    };
  }

  // Create Meal from Map (SQLite retrieval)
  factory Meal.fromMap(Map<String, dynamic> map) {
    return Meal(
      mealId: map['meal_id']?.toInt(),
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      price: map['price']?.toDouble() ?? 0.0,
      quantity: map['quantity']?.toInt() ?? 0,
      imageUrl: map['image_url']?.toString() ?? '',
    );
  }

  // Create a copy with updated fields
  Meal copyWith({
    int? mealId,
    String? name,
    String? description,
    double? price,
    int? quantity,
    String? imageUrl,
  }) {
    return Meal(
      mealId: mealId ?? this.mealId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  String toString() {
    return 'Meal{mealId: $mealId, name: $name, price: $price, quantity: $quantity}';
  }
}