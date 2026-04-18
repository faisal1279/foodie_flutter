import 'package:foodie/core/cart_model.dart';

class OrderModel {
  final int? id;
  final List<CartItem> items;
  final double deliveryFee;
  final double totalAmount;
  final DateTime orderedAt;
  final String? customerEmail;
  final String? customerName;
  final String status;
  final String deliveryStatus;
  final String? assignedRiderEmail;
  final String? assignedRiderName;

  OrderModel({
    this.id,
    required this.items,
    required this.deliveryFee,
    required this.totalAmount,
    required this.orderedAt,
    this.customerEmail,
    this.customerName,
    this.status = 'pending',
    this.deliveryStatus = 'not assigned',
    this.assignedRiderEmail,
    this.assignedRiderName,
  });

  double get subtotal {
    return items.fold<double>(
      0,
      (sum, item) => sum + (item.price * item.quantity),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'items': items.map((item) => item.toMap()).toList(),
      'deliveryFee': deliveryFee,
      'totalAmount': totalAmount,
      'orderedAt': orderedAt.toIso8601String(),
      'customerEmail': customerEmail,
      'customerName': customerName,
      'status': status,
      'deliveryStatus': deliveryStatus,
      'assignedRiderEmail': assignedRiderEmail,
      'assignedRiderName': assignedRiderName,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'],
      items: (map['items'] as List<dynamic>)
          .map((item) => CartItem.fromMap(Map<String, dynamic>.from(item)))
          .toList(),
      deliveryFee: map['deliveryFee'] is int
          ? (map['deliveryFee'] as int).toDouble()
          : map['deliveryFee'],
      totalAmount: map['totalAmount'] is int
          ? (map['totalAmount'] as int).toDouble()
          : map['totalAmount'],
      orderedAt: DateTime.parse(map['orderedAt']),
      customerEmail: map['customerEmail']?.toString(),
      customerName: map['customerName']?.toString(),
      status: (map['status'] ?? 'pending').toString(),
      deliveryStatus: (map['deliveryStatus'] ?? 'not assigned').toString(),
      assignedRiderEmail: map['assignedRiderEmail']?.toString(),
      assignedRiderName: map['assignedRiderName']?.toString(),
    );
  }

  OrderModel copyWith({
    int? id,
    List<CartItem>? items,
    double? deliveryFee,
    double? totalAmount,
    DateTime? orderedAt,
    String? customerEmail,
    String? customerName,
    String? status,
    String? deliveryStatus,
    String? assignedRiderEmail,
    String? assignedRiderName,
  }) {
    return OrderModel(
      id: id ?? this.id,
      items: items ?? this.items,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      totalAmount: totalAmount ?? this.totalAmount,
      orderedAt: orderedAt ?? this.orderedAt,
      customerEmail: customerEmail ?? this.customerEmail,
      customerName: customerName ?? this.customerName,
      status: status ?? this.status,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      assignedRiderEmail: assignedRiderEmail ?? this.assignedRiderEmail,
      assignedRiderName: assignedRiderName ?? this.assignedRiderName,
    );
  }
}
