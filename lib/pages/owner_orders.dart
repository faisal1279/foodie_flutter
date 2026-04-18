import 'package:flutter/material.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/core/order_model.dart';

class OwnerOrdersPage extends StatefulWidget {
  const OwnerOrdersPage({super.key});

  @override
  State<OwnerOrdersPage> createState() => _OwnerOrdersPageState();
}

class _OwnerOrdersPageState extends State<OwnerOrdersPage> {
  static const List<String> _statuses = [
    'pending',
    'accepted',
    'preparing',
    'ready for pickup',
    'delivered',
  ];

  late Future<List<OrderModel>> _ordersFuture;

  @override
  void initState() {
    super.initState();
    _ordersFuture = DatabaseHelper.instance.getAllOrders();
  }

  Future<void> _reloadOrders() async {
    if (!mounted) return;
    setState(() {
      _ordersFuture = DatabaseHelper.instance.getAllOrders();
    });
  }

  Future<void> _updateStatus(OrderModel order, String status) async {
    if (order.id == null) return;

    final isUpdated = await DatabaseHelper.instance.updateOrderStatus(
      orderId: order.id!,
      status: status,
    );

    if (!mounted) return;

    if (!isUpdated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'A rider must accept the order before it can be marked as delivered.',
          ),
        ),
      );
      return;
    }

    await _reloadOrders();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Order #${order.id} updated to $status'),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year;
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$day/$month/$year  $hour:$minute';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'accepted':
        return const Color(0xff2563eb);
      case 'preparing':
        return const Color(0xff7c3aed);
      case 'ready for pickup':
        return const Color(0xff15803d);
      case 'delivered':
        return const Color(0xff0f766e);
      case 'pending':
      default:
        return const Color(0xffc2410c);
    }
  }

  Color _statusBackground(String status) {
    switch (status) {
      case 'accepted':
        return const Color(0xffdbeafe);
      case 'preparing':
        return const Color(0xffede9fe);
      case 'ready for pickup':
        return const Color(0xffdcfce7);
      case 'delivered':
        return const Color(0xffccfbf1);
      case 'pending':
      default:
        return const Color(0xffffedd5);
    }
  }

  List<String> _availableStatuses(OrderModel order) {
    final statuses = List<String>.from(_statuses);
    final hasAcceptedRider = order.assignedRiderEmail != null &&
        order.assignedRiderEmail!.isNotEmpty;

    if (!hasAcceptedRider) {
      statuses.remove('delivered');
    }

    return statuses;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfffff8f1),
      appBar: AppBar(
        title: const Text('Owner Orders'),
        centerTitle: true,
        backgroundColor: const Color(0xfffff8f1),
      ),
      body: FutureBuilder<List<OrderModel>>(
        future: _ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return const Center(
              child: Text(
                'No orders available',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _reloadOrders,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                final availableStatuses = _availableStatuses(order);
                final statusColor = _statusColor(order.status);
                final statusBackground = _statusBackground(order.status);

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xffffe7d6),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xfff97316).withOpacity(0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Order #${order.id ?? '-'}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xff2f1b12),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatDateTime(order.orderedAt),
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: statusBackground,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              order.status,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if ((order.customerName ?? '').trim().isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xfffffbf7),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.person_outline_rounded,
                                size: 18,
                                color: Colors.deepOrange,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Customer: ${order.customerName}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xff3f2a20),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if ((order.customerName ?? '').trim().isNotEmpty)
                        const SizedBox(height: 14),
                      const Text(
                        'Ordered Items',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff2f1b12),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xfffffbf7),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          children: order.items
                              .map(
                                (item) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xff3f2a20),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        'x${item.quantity}',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        '\$${(item.price * item.quantity).toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _InfoChip(
                              label: 'Delivery: ${order.deliveryStatus}',
                              background: const Color(0xffeef2ff),
                              color: const Color(0xff4338ca),
                            ),
                          ),
                          if ((order.assignedRiderName ?? '')
                              .trim()
                              .isNotEmpty) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: _InfoChip(
                                label: 'Rider: ${order.assignedRiderName}',
                                background: const Color(0xffdcfce7),
                                color: const Color(0xff15803d),
                              ),
                            ),
                          ],
                          const SizedBox(width: 10),
                          Text(
                            'Total: \$${order.totalAmount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xff2f1b12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: availableStatuses.contains(order.status)
                            ? order.status
                            : availableStatuses.first,
                        decoration: InputDecoration(
                          labelText: 'Update Restaurant Status',
                          filled: true,
                          fillColor: const Color(0xfffffbf7),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: availableStatuses
                            .map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value == null) return;
                          _updateStatus(order, value);
                        },
                      ),
                      if (order.assignedRiderEmail == null ||
                          order.assignedRiderEmail!.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text(
                            'Delivered will stay locked until a rider accepts this order.',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final Color background;
  final Color color;

  const _InfoChip({
    required this.label,
    required this.background,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
