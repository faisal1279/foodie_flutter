import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/core/order_model.dart';
import 'package:foodie/widget/bottom_nav.dart';
import 'package:latlong2/latlong.dart';

class OrderTrackingPage extends StatefulWidget {
  final OrderModel order;
  final LatLng deliveryLocation;

  const OrderTrackingPage({
    super.key,
    required this.order,
    required this.deliveryLocation,
  });

  @override
  State<OrderTrackingPage> createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage> {
  final List<String> statuses = const [
    "Order Placed",
    "Preparing",
    "On the way",
    "Delivered",
  ];

  static const LatLng _riderStart = LatLng(23.86736, 90.30951);
  Timer? _timer;
  late OrderModel currentOrder;

  @override
  void initState() {
    super.initState();
    currentOrder = widget.order;
    _startOrderRefresh();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startOrderRefresh() {
    _refreshOrder();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      _refreshOrder();
    });
  }

  Future<void> _refreshOrder() async {
    if (currentOrder.id == null) return;

    final latestOrder = await DatabaseHelper.instance.getOrderById(currentOrder.id!);

    if (latestOrder == null || !mounted) return;

    setState(() {
      currentOrder = latestOrder;
    });
  }

  int get currentStatusIndex {
    if (currentOrder.deliveryStatus == 'delivered' ||
        currentOrder.status == 'delivered') {
      return 3;
    }

    if (currentOrder.deliveryStatus == 'picked up' ||
        currentOrder.deliveryStatus == 'on the way') {
      return 2;
    }

    if (currentOrder.status == 'preparing' ||
        currentOrder.status == 'accepted' ||
        currentOrder.status == 'ready for pickup') {
      return 1;
    }

    return 0;
  }

  double get riderProgress {
    switch (currentOrder.deliveryStatus) {
      case 'picked up':
        return 0.45;
      case 'on the way':
        return 0.75;
      case 'delivered':
        return 1.0;
      default:
        return currentOrder.status == 'ready for pickup' ? 0.25 : 0.15;
    }
  }

  @override
  Widget build(BuildContext context) {
    final mapCenter = LatLng(
      (_riderStart.latitude + widget.deliveryLocation.latitude) / 2,
      (_riderStart.longitude + widget.deliveryLocation.longitude) / 2,
    );
    final riderLocation = LatLng(
      _riderStart.latitude +
          (widget.deliveryLocation.latitude - _riderStart.latitude) *
              riderProgress,
      _riderStart.longitude +
          (widget.deliveryLocation.longitude - _riderStart.longitude) *
              riderProgress,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Track Order"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 5,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  height: 54,
                  width: 54,
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.delivery_dining,
                    color: Colors.orange,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Current Status",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        statuses[currentStatusIndex],
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 250,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: mapCenter,
                initialZoom: 13.2,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  userAgentPackageName: 'com.foodie.app',
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [_riderStart, widget.deliveryLocation],
                      strokeWidth: 4,
                      color: Colors.orange,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _riderStart,
                      width: 50,
                      height: 50,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.storefront_outlined,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Marker(
                      point: riderLocation,
                      width: 46,
                      height: 46,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.delivery_dining,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Marker(
                      point: widget.deliveryLocation,
                      width: 48,
                      height: 48,
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      height: 12,
                      width: 12,
                      decoration: const BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        "Restaurant / Pickup Point",
                        style: TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      height: 12,
                      width: 12,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Delivery Location: ${widget.deliveryLocation.latitude.toStringAsFixed(5)}, ${widget.deliveryLocation.longitude.toStringAsFixed(5)}",
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      height: 12,
                      width: 12,
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Rider Progress: ${(riderProgress * 100).toStringAsFixed(0)}%",
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      height: 12,
                      width: 12,
                      decoration: const BoxDecoration(
                        color: Colors.indigo,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Restaurant Status: ${currentOrder.status}",
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      height: 12,
                      width: 12,
                      decoration: const BoxDecoration(
                        color: Colors.teal,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Delivery Status: ${currentOrder.deliveryStatus}",
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Order Progress",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(statuses.length, (index) {
            final isCompleted = index <= currentStatusIndex;
            final isCurrent = index == currentStatusIndex;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Container(
                    height: 28,
                    width: 28,
                    decoration: BoxDecoration(
                      color: isCompleted ? Colors.orange : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isCompleted
                            ? Colors.orange
                            : Colors.grey.shade400,
                      ),
                    ),
                    child: Icon(
                      isCompleted ? Icons.check : Icons.circle,
                      size: 15,
                      color:
                          isCompleted ? Colors.white : Colors.grey.shade400,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      statuses[index],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight:
                            isCurrent ? FontWeight.bold : FontWeight.w500,
                        color: isCompleted ? Colors.black : Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        child: SizedBox(
          height: 55,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const BottomNavPage(),
                ),
                (route) => false,
              );
            },
            child: const Text(
              "Back to Home",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
