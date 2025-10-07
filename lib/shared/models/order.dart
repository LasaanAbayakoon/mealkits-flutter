import 'order_item.dart';

class Order {
  final String? id;
  final String userId;
  final String customerName;
  final String customerEmail;
  final String deliveryAddress;
  final String? phone;
  final String? notes;
  final List<OrderItem> orderItems;
  final double subtotalAmount;
  final double deliveryFee;
  final double taxAmount;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Order({
    this.id,
    required this.userId,
    required this.customerName,
    required this.customerEmail,
    required this.deliveryAddress,
    this.phone,
    this.notes,
    required this.orderItems,
    required this.subtotalAmount,
    required this.deliveryFee,
    required this.taxAmount,
    required this.totalAmount,
    this.status = 'pending',
    required this.createdAt,
    this.updatedAt,
  });

  // Generate order number from ID
  String get orderNumber {
    if (id == null) return 'N/A';
    return id!.length >= 8 ? id!.substring(id!.length - 8) : id!;
  }

  // Get formatted address
  String get formattedAddress {
    return deliveryAddress.replaceAll('\n', ', ');
  }

  // Calculate total items count
  int get totalItemsCount {
    return orderItems.fold(0, (sum, item) => sum + item.quantity);
  }

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'deliveryAddress': deliveryAddress,
      'phone': phone,
      'notes': notes,
      'orderItems': orderItems.map((item) => item.toJson()).toList(),
      'subtotalAmount': subtotalAmount,
      'deliveryFee': deliveryFee,
      'taxAmount': taxAmount,
      'totalAmount': totalAmount,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Create from JSON
  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      userId: json['userId'] ?? '',
      customerName: json['customerName'] ?? '',
      customerEmail: json['customerEmail'] ?? '',
      deliveryAddress: json['deliveryAddress'] ?? '',
      phone: json['phone'],
      notes: json['notes'],
      orderItems: (json['orderItems'] as List<dynamic>?)
          ?.map((item) => OrderItem.fromJson(item))
          .toList() ?? [],
      subtotalAmount: (json['subtotalAmount'] ?? 0.0).toDouble(),
      deliveryFee: (json['deliveryFee'] ?? 0.0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0.0).toDouble(),
      totalAmount: (json['totalAmount'] ?? 0.0).toDouble(),
      status: json['status'] ?? 'pending',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  // Legacy support for SQLite mapping
  Map<String, dynamic> toMap() {
    return toJson();
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order.fromJson(map);
  }

  // Create copy with modifications
  Order copyWith({
    String? id,
    String? userId,
    String? customerName,
    String? customerEmail,
    String? deliveryAddress,
    String? phone,
    String? notes,
    List<OrderItem>? orderItems,
    double? subtotalAmount,
    double? deliveryFee,
    double? taxAmount,
    double? totalAmount,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      orderItems: orderItems ?? this.orderItems,
      subtotalAmount: subtotalAmount ?? this.subtotalAmount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      taxAmount: taxAmount ?? this.taxAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Order{id: $id, customerName: $customerName, totalAmount: $totalAmount, status: $status}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Order &&
        other.id == id &&
        other.userId == userId &&
        other.customerEmail == customerEmail &&
        other.totalAmount == totalAmount;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        customerEmail.hashCode ^
        totalAmount.hashCode;
  }
}