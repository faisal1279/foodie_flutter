import 'package:flutter/material.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/core/order_model.dart';
import 'package:foodie/pages/order_tracking.dart';
import 'package:foodie/widget/bottom_nav.dart';
import 'package:latlong2/latlong.dart';

class OrderSuccessPage extends StatefulWidget {
  final OrderModel order;
  final LatLng deliveryLocation;

  const OrderSuccessPage({
    super.key,
    required this.order,
    required this.deliveryLocation,
  });

  @override
  State<OrderSuccessPage> createState() => _OrderSuccessPageState();
}

class _OrderSuccessPageState extends State<OrderSuccessPage> {
  bool _isSaving = true;
  String? _errorMessage;
  OrderModel? _savedOrder;

  @override
  void initState() {
    super.initState();
    if (widget.order.id != null) {
      _isSaving = false;
      _savedOrder = widget.order;
    } else {
      _saveOrder();
    }
  }

  Future<void> _saveOrder() async {
    try {
      final savedOrderId =
          await DatabaseHelper.instance.saveOrder(widget.order);
      await DatabaseHelper.instance.clearCart();

      if (!mounted) return;

      setState(() {
        _isSaving = false;
        _savedOrder = widget.order.copyWith(id: savedOrderId);
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isSaving = false;
        _errorMessage = "We couldn't save your order. Please try again.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 110,
                width: 110,
                decoration: const BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                "Order Placed Successfully!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                _errorMessage ??
                    "Your food is on the way.\nThank you for ordering with Foodie.",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  color: Colors.grey,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 35),
              if (_isSaving) ...[
                const CircularProgressIndicator(color: Colors.orange),
                const SizedBox(height: 24),
              ],
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isSaving
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OrderTrackingPage(
                                order: _savedOrder ?? widget.order,
                                deliveryLocation: widget.deliveryLocation,
                              ),
                            ),
                          );
                        },
                  child: const Text(
                    "Track Order",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isSaving
                      ? null
                      : () {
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
              )
            ],
          ),
        ),
      ),
    );
  }
}
