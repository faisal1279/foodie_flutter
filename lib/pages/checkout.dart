import 'package:flutter/material.dart';
import 'package:foodie/core/cart_model.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/core/order_model.dart';
import 'package:foodie/pages/login.dart';
import 'package:foodie/pages/location_picker.dart';
import 'package:foodie/pages/order_success.dart';
import 'package:latlong2/latlong.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const Color _primaryGreen = Color(0xff2f8f67);
  static const Color _deepGreen = Color(0xff184c3a);
  static const Color _softGreen = Color(0xffeaf6ef);
  static const Color _mist = Color(0xfff7fbf8);
  static const Color _accentPink = Color(0xffe21b70);
  static const double _deliveryFee = DatabaseHelper.deliveryChargePerOrder;
  static const LatLng _defaultLocation = LatLng(23.87736, 90.32051);
  late Future<List<CartItem>> _cartItemsFuture;
  late Future<double> _walletBalanceFuture;
  final TextEditingController addressController = TextEditingController();
  String selectedPaymentMethod = "Wallet Payment";
  String deliveryMode = "location";
  bool isProcessingPayment = false;
  LatLng selectedLocation = _defaultLocation;
  String selectedLocationAddress = "DIU Campus, Dhaka, Bangladesh";

  @override
  void initState() {
    super.initState();
    _cartItemsFuture = DatabaseHelper.instance.getCartItems();
    _walletBalanceFuture = DatabaseHelper.instance.getWalletBalance();
    addressController.text = "DIU Campus, Dhaka, Bangladesh";
    _loadSavedDeliveryData();
  }

  @override
  void dispose() {
    addressController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedDeliveryData() async {
    try {
      final savedData = await DatabaseHelper.instance.getDeliveryData();

      if (!mounted) return;

      setState(() {
        deliveryMode = (savedData['mode'] ?? 'location').toString();
        addressController.text =
            (savedData['address'] ?? "DIU Campus, Dhaka, Bangladesh")
                .toString();
        selectedLocationAddress =
            (savedData['locationAddress'] ?? "DIU Campus, Dhaka, Bangladesh")
                .toString();
        selectedLocation = LatLng(
          ((savedData['latitude'] ?? _defaultLocation.latitude) as num)
              .toDouble(),
          ((savedData['longitude'] ?? _defaultLocation.longitude) as num)
              .toDouble(),
        );
      });
    } catch (_) {
      if (!mounted) return;
    }
  }

  Future<void> _saveDeliveryData() async {
    try {
      await DatabaseHelper.instance.saveDeliveryData(
        mode: deliveryMode,
        address: addressController.text.trim().isEmpty
            ? "DIU Campus, Dhaka, Bangladesh"
            : addressController.text.trim(),
        locationAddress: selectedLocationAddress,
        latitude: selectedLocation.latitude,
        longitude: selectedLocation.longitude,
      );
    } catch (_) {}
  }

  void _showMessage(String message, {Color backgroundColor = _deepGreen}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
      ),
    );
  }

  Future<void> _placeOrder({
    required List<CartItem> cartItems,
    required double total,
    required double walletBalance,
  }) async {
    final isSignedIn = await _ensureSignedIn();

    if (!isSignedIn || !mounted) return;

    if (deliveryMode == 'address' && addressController.text.trim().isEmpty) {
      _showMessage('Please enter your delivery address',
          backgroundColor: Colors.red);
      return;
    }

    if (selectedPaymentMethod == 'Wallet Payment' && walletBalance < total) {
      _showMessage('Not enough wallet balance', backgroundColor: Colors.red);
      return;
    }

    setState(() {
      isProcessingPayment = true;
    });

    try {
      if (selectedPaymentMethod == 'Wallet Payment') {
        final isDeducted =
            await DatabaseHelper.instance.deductFromWallet(total);

        if (!isDeducted) {
          if (!mounted) return;

          setState(() {
            isProcessingPayment = false;
          });

          _showMessage('Not enough wallet balance',
              backgroundColor: Colors.red);
          return;
        }
      }

      final profile = await DatabaseHelper.instance.getProfileData();
      final customerEmail = await DatabaseHelper.instance.getCurrentUserEmail();

      final order = OrderModel(
        items: cartItems
            .map(
              (item) => CartItem(
                id: item.id,
                name: item.name,
                image: item.image,
                price: item.price,
                quantity: item.quantity,
              ),
            )
            .toList(),
        deliveryFee: _deliveryFee,
        totalAmount: total,
        orderedAt: DateTime.now(),
        customerEmail: customerEmail,
        customerName: profile['name'],
        status: 'pending',
      );

      final savedOrderId = await DatabaseHelper.instance.saveOrder(order);
      await DatabaseHelper.instance.clearCart();

      if (!mounted) return;

      setState(() {
        isProcessingPayment = false;
        _cartItemsFuture = Future.value([]);
        _walletBalanceFuture = DatabaseHelper.instance.getWalletBalance();
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessPage(
            order: order.copyWith(id: savedOrderId),
            deliveryLocation: selectedLocation,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isProcessingPayment = false;
      });

      _showMessage(
        'We could not place your order. Please try again.',
        backgroundColor: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mist,
      appBar: AppBar(
        backgroundColor: _mist,
        elevation: 0,
        centerTitle: true,
        title: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Secure Checkout',
              style: TextStyle(
                color: _deepGreen,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Delivery, payment, and order review',
              style: TextStyle(
                color: Color(0xff6b7280),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: Future.wait<dynamic>([
          _cartItemsFuture,
          _walletBalanceFuture,
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data ?? [];
          final cartItems =
              data.isNotEmpty ? data[0] as List<CartItem> : <CartItem>[];
          final walletBalance = data.length > 1 ? data[1] as double : 0.0;
          final subtotal = cartItems.fold<double>(
            0,
            (sum, item) => sum + (item.price * item.quantity),
          );
          final total = cartItems.isEmpty ? 0.0 : subtotal + _deliveryFee;
          final itemCount = cartItems.fold<int>(
            0,
            (sum, item) => sum + item.quantity,
          );

          return LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 1000;
              final maxWidth = isDesktop ? 1180.0 : 760.0;
              final contentWidth = constraints.maxWidth < maxWidth
                  ? constraints.maxWidth
                  : maxWidth;

              final mainContent = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCheckoutHero(
                    itemCount: itemCount,
                    total: total,
                    isDesktop: isDesktop,
                  ),
                  const SizedBox(height: 22),
                  _buildSectionHeader(
                    'Delivery Address',
                    'Choose your saved location or enter a new destination.',
                  ),
                  const SizedBox(height: 12),
                  _buildSectionCard(
                    child: Column(
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            SizedBox(
                              width: isDesktop ? 210 : double.infinity,
                              child: _buildDeliveryModeButton(
                                label: "Select Location",
                                icon: Icons.location_on_outlined,
                                isSelected: deliveryMode == "location",
                                onTap: () {
                                  setState(() {
                                    deliveryMode = "location";
                                  });
                                  _saveDeliveryData();
                                },
                              ),
                            ),
                            SizedBox(
                              width: isDesktop ? 210 : double.infinity,
                              child: _buildDeliveryModeButton(
                                label: "Enter Address",
                                icon: Icons.home_outlined,
                                isSelected: deliveryMode == "address",
                                onTap: () {
                                  setState(() {
                                    deliveryMode = "address";
                                  });
                                  _saveDeliveryData();
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (deliveryMode == "location")
                          InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: _pickLocation,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xfffbfdfb),
                                borderRadius: BorderRadius.circular(18),
                                border:
                                    Border.all(color: const Color(0xffd7e8dd)),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 44,
                                    width: 44,
                                    decoration: BoxDecoration(
                                      color: const Color(0xfffff4df),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(
                                      Icons.place_outlined,
                                      color: Colors.orange,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          "Selected Delivery Location",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: _deepGreen,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          selectedLocationAddress,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Color(0xff6b7280),
                                            height: 1.4,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          "Lat: ${selectedLocation.latitude.toStringAsFixed(5)}, Lng: ${selectedLocation.longitude.toStringAsFixed(5)}",
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xff6b7280),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 18,
                                    color: Color(0xff6b7280),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          TextField(
                            controller: addressController,
                            maxLines: 3,
                            onChanged: (_) {
                              _saveDeliveryData();
                            },
                            decoration: InputDecoration(
                              hintText: "Enter your delivery address",
                              prefixIcon: const Padding(
                                padding: EdgeInsets.only(bottom: 48),
                                child: Icon(
                                  Icons.edit_location_alt_outlined,
                                  color: _primaryGreen,
                                ),
                              ),
                              filled: true,
                              fillColor: const Color(0xfffbfdfb),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide:
                                    const BorderSide(color: Color(0xffd7e8dd)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide:
                                    const BorderSide(color: Color(0xffd7e8dd)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(18),
                                borderSide: const BorderSide(
                                  color: _primaryGreen,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildSectionHeader(
                    'Payment Method',
                    'Choose how you want to complete this order.',
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => _showPaymentSimulation(total, walletBalance),
                    child: _buildSectionCard(
                      child: Row(
                        children: [
                          Container(
                            height: 46,
                            width: 46,
                            decoration: BoxDecoration(
                              color: const Color(0xfffbfdfb),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              _paymentMethodIcon(selectedPaymentMethod),
                              color: _paymentMethodColor(selectedPaymentMethod),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  selectedPaymentMethod,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: _deepGreen,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  selectedPaymentMethod == "Wallet Payment"
                                      ? "Balance: \$${walletBalance.toStringAsFixed(0)}"
                                      : "Tap to change or simulate payment",
                                  style: const TextStyle(
                                    color: Color(0xff6b7280),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: _deepGreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isDesktop) ...[
                    const SizedBox(height: 24),
                    _buildSummaryCard(
                      cartItems: cartItems,
                      total: total,
                    ),
                  ],
                ],
              );

              return Column(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                        child: SizedBox(
                          width: contentWidth,
                          child: isDesktop
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(flex: 6, child: mainContent),
                                    const SizedBox(width: 22),
                                    Expanded(
                                      flex: 4,
                                      child: _buildSummaryCard(
                                        cartItems: cartItems,
                                        total: total,
                                      ),
                                    ),
                                  ],
                                )
                              : mainContent,
                        ),
                      ),
                    ),
                  ),
                  _buildBottomCheckoutBar(
                    cartItems: cartItems,
                    total: total,
                    walletBalance: walletBalance,
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCheckoutHero({
    required int itemCount,
    required double total,
    required bool isDesktop,
  }) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 28 : 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xff1d5f47),
            Color(0xff2f8f67),
            Color(0xff6fbea0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: _primaryGreen.withOpacity(0.16),
            blurRadius: 26,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -14,
            right: -18,
            child: Container(
              height: 118,
              width: 118,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          if (isDesktop)
            Row(
              children: [
                Expanded(child: _buildHeroText(itemCount)),
                const SizedBox(width: 20),
                SizedBox(
                  width: 260,
                  child: _buildHeroSummary(itemCount, total),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroText(itemCount),
                const SizedBox(height: 18),
                _buildHeroSummary(itemCount, total),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildHeroText(int itemCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.14),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline_rounded, color: Colors.white, size: 16),
              SizedBox(width: 8),
              Text(
                'Secure order flow',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Finalize your order with confidence',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w800,
            height: 1.08,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '$itemCount item(s) are ready. Confirm your destination, payment method, and order summary before placing the final request.',
          style: TextStyle(
            color: Colors.white.withOpacity(0.84),
            fontSize: 15,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroSummary(int itemCount, double total) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Checkout Summary',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          _heroMetricRow('Items', '$itemCount'),
          const SizedBox(height: 12),
          _heroMetricRow(
            'Delivery',
            itemCount == 0 ? '\$0' : '\$${_deliveryFee.toStringAsFixed(0)}',
          ),
          const SizedBox(height: 12),
          _heroMetricRow('Estimated total', '\$${total.toStringAsFixed(0)}'),
        ],
      ),
    );
  }

  Widget _heroMetricRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.74),
              fontSize: 13,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: _deepGreen,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xff6b7280),
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xffe2efe6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSummaryCard({
    required List<CartItem> cartItems,
    required double total,
  }) {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _deepGreen,
            ),
          ),
          const SizedBox(height: 16),
          if (cartItems.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Your cart is empty',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xff6b7280),
                ),
              ),
            ),
          ...cartItems.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      "${item.name} x ${item.quantity}",
                      style: const TextStyle(
                        fontSize: 15,
                        color: _deepGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "\$${(item.price * item.quantity).toStringAsFixed(0)}",
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _deepGreen,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          _summaryRow(
            'Delivery Fee',
            cartItems.isEmpty ? '\$0' : '\$${_deliveryFee.toStringAsFixed(0)}',
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          _summaryRow(
            'Total',
            '\$${total.toStringAsFixed(0)}',
            isStrong: true,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isStrong = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: isStrong ? _deepGreen : const Color(0xff6b7280),
              fontSize: isStrong ? 17 : 15,
              fontWeight: isStrong ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: _deepGreen,
            fontSize: isStrong ? 20 : 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomCheckoutBar({
    required List<CartItem> cartItems,
    required double total,
    required double walletBalance,
  }) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xffdbe9df)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompactBar = constraints.maxWidth < 520;
            final totalBlock = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Payment',
                  style: TextStyle(
                    color: Color(0xff6b7280),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    children: [
                      const TextSpan(
                        text: '\$',
                        style: TextStyle(
                          color: _accentPink,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      TextSpan(
                        text: total.toStringAsFixed(0),
                        style: const TextStyle(
                          color: _deepGreen,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );

            final actionButton = SizedBox(
              width: isCompactBar ? double.infinity : 210,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _deepGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  elevation: 0,
                ),
                onPressed: cartItems.isEmpty || isProcessingPayment
                    ? null
                    : () => _placeOrder(
                          cartItems: cartItems,
                          total: total,
                          walletBalance: walletBalance,
                        ),
                child: isProcessingPayment
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Pay & Place Order',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            );

            if (isCompactBar) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  totalBlock,
                  const SizedBox(height: 14),
                  actionButton,
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: totalBlock),
                const SizedBox(width: 16),
                actionButton,
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _pickLocation() async {
    final result = await Navigator.push<LocationSelection>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(
          initialLocation: selectedLocation,
          initialAddress: selectedLocationAddress,
        ),
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      selectedLocation = result.location;
      selectedLocationAddress = result.address;
    });

    await _saveDeliveryData();
  }

  Future<bool> _ensureSignedIn() async {
    final isLoggedIn = await DatabaseHelper.instance.getIsLoggedIn();

    if (isLoggedIn) {
      return true;
    }

    if (!mounted) return false;

    final didLogin = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage.forCheckout(),
      ),
    );

    return didLogin == true;
  }

  Widget _buildDeliveryModeButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? _primaryGreen : const Color(0xfffbfdfb),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? _primaryGreen : const Color(0xffd7e8dd),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : _deepGreen,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected ? Colors.white : _deepGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _showPaymentSimulation(double total, double walletBalance) {
    String tempMethod = selectedPaymentMethod;
    final cardHolderController = TextEditingController(text: "DIU Student");
    final cardNumberController =
        TextEditingController(text: "4242 4242 4242 4242");
    final expiryController = TextEditingController(text: "12/28");
    final cvvController = TextEditingController(text: "123");

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        bool localProcessing = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xfff8f8f8),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 48,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        "Payment Simulation",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Complete a demo payment for \$${total.toStringAsFixed(0)}",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _buildPaymentChip(
                            label: "Wallet Payment",
                            icon: Icons.account_balance_wallet_outlined,
                            isSelected: tempMethod == "Wallet Payment",
                            onTap: () {
                              setModalState(() {
                                tempMethod = "Wallet Payment";
                              });
                            },
                          ),
                          _buildPaymentChip(
                            label: "Card Payment",
                            icon: Icons.credit_card,
                            isSelected: tempMethod == "Card Payment",
                            onTap: () {
                              setModalState(() {
                                tempMethod = "Card Payment";
                              });
                            },
                          ),
                          _buildPaymentChip(
                            label: "Cash on Delivery",
                            icon: Icons.payments_outlined,
                            isSelected: tempMethod == "Cash on Delivery",
                            onTap: () {
                              setModalState(() {
                                tempMethod = "Cash on Delivery";
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xff1f2937), Color(0xff111827)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  tempMethod,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Icon(
                                  _paymentMethodIcon(tempMethod),
                                  color: Colors.orange.shade300,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              tempMethod == "Card Payment"
                                  ? cardNumberController.text
                                  : tempMethod == "Wallet Payment"
                                      ? "Current Balance: \$${walletBalance.toStringAsFixed(0)}"
                                      : "Pay with cash at delivery time",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Amount: \$${total.toStringAsFixed(0)}",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (tempMethod == "Card Payment") ...[
                        _buildInputField(
                          controller: cardHolderController,
                          label: "Card Holder",
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 12),
                        _buildInputField(
                          controller: cardNumberController,
                          label: "Card Number",
                          icon: Icons.credit_card,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildInputField(
                                controller: expiryController,
                                label: "Expiry",
                                icon: Icons.date_range_outlined,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildInputField(
                                controller: cvvController,
                                label: "CVV",
                                icon: Icons.lock_outline,
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _paymentMethodIcon(tempMethod),
                                color: _paymentMethodColor(tempMethod),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  tempMethod == "Wallet Payment"
                                      ? "Your wallet balance will be used for this purchase."
                                      : "This is a simulation. Customer will pay on delivery.",
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: localProcessing
                              ? null
                              : () async {
                                  if (tempMethod == "Wallet Payment" &&
                                      walletBalance < total) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            "Not enough wallet balance",
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                    return;
                                  }

                                  setModalState(() {
                                    localProcessing = true;
                                  });

                                  if (mounted) {
                                    setState(() {
                                      isProcessingPayment = true;
                                    });
                                  }

                                  await Future.delayed(
                                    const Duration(seconds: 2),
                                  );

                                  if (!mounted) return;

                                  setState(() {
                                    selectedPaymentMethod = tempMethod;
                                    isProcessingPayment = false;
                                  });

                                  if (context.mounted) {
                                    Navigator.pop(context, true);
                                  }
                                },
                          child: localProcessing
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(
                                  tempMethod == "Cash on Delivery"
                                      ? "Confirm Delivery Payment"
                                      : "Simulate Payment",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPaymentChip({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? Colors.orange : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : Colors.black87,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  IconData _paymentMethodIcon(String method) {
    switch (method) {
      case "Card Payment":
        return Icons.credit_card;
      case "Cash on Delivery":
        return Icons.payments_outlined;
      default:
        return Icons.account_balance_wallet_outlined;
    }
  }

  Color _paymentMethodColor(String method) {
    switch (method) {
      case "Card Payment":
        return Colors.indigo;
      case "Cash on Delivery":
        return Colors.green;
      default:
        return Colors.teal;
    }
  }
}
