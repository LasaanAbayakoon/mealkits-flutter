class Order {
  final int? orderId;   // order_id (SQLite auto-increment primary key)
  final String userId;  // user_id (references Firebase user ID)
  final String name;    // name
  final String email;   // email
  final String address; // address

  Order({
    this.orderId,
    required this.userId,
    required this.name,
    required this.email,
    required this.address,
  });

  // Convert Order to Map for SQLite storage
  Map<String, dynamic> toMap() {
    return {
      'order_id': orderId,
      'user_id': userId,
      'name': name,
      'email': email,
      'address': address,
    };
  }

  // Create Order from Map (SQLite retrieval)
  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      orderId: map['order_id']?.toInt(),
      userId: map['user_id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
    );
  }

  // Create a copy with updated fields
  Order copyWith({
    int? orderId,
    String? userId,
    String? name,
    String? email,
    String? address,
  }) {
    return Order(
      orderId: orderId ?? this.orderId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      address: address ?? this.address,
    );
  }

  @override
  String toString() {
    return 'Order{orderId: $orderId, userId: $userId, name: $name, email: $email}';
  }
}