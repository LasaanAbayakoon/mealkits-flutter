class Meal {
  final String? id;        // Changed to String for Firebase compatibility
  final String? key;       // Firebase key
  final String name;
  final String? description;
  final double price;
  final String? image;
  final int quantity;
  final String? category;  // Added category field
  final String? createdAt;
  final String? updatedAt;

  Meal({
    this.id,
    this.key,
    required this.name,
    this.description,
    required this.price,
    this.image,
    this.quantity = 0,
    this.category,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'key': key,
      'name': name,
      'description': description,
      'price': price,
      'image': image,
      'quantity': quantity,
      'category': category,
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
      'updated_at': updatedAt ?? DateTime.now().toIso8601String(),
    };
  }

  factory Meal.fromMap(Map<String, dynamic> map) {
    return Meal(
      id: map['id']?.toString(),
      key: map['key']?.toString(),
      name: map['name'] ?? '',
      description: map['description'],
      price: (map['price'] ?? 0.0).toDouble(),
      image: map['image'],
      quantity: map['quantity'] ?? 0,
      category: map['category'],
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
    );
  }

  Meal copyWith({
    String? id,
    String? key,
    String? name,
    String? description,
    double? price,
    String? image,
    int? quantity,
    String? category,
    String? createdAt,
    String? updatedAt,
  }) {
    return Meal(
      id: id ?? this.id,
      key: key ?? this.key,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      image: image ?? this.image,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // JSON serialization methods for web storage
  Map<String, dynamic> toJson() => toMap();
  
  factory Meal.fromJson(Map<String, dynamic> json) => Meal.fromMap(json);

  @override
  String toString() {
    return 'Meal{id: $id, name: $name, price: $price, quantity: $quantity}';
  }
}