import 'package:flutter/material.dart';
import 'package:foodie/core/cart_model.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/pages/checkout.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  static const Color _primaryGreen = Color(0xff2f8f67);
  static const Color _deepGreen = Color(0xff184c3a);
  static const Color _softGreen = Color(0xffeaf6ef);
  static const Color _mist = Color(0xfff7fbf8);
  static const Color _accentPink = Color(0xffe21b70);

  late Future<List<CartItem>> _cartItemsFuture;

  @override
  void initState() {
    super.initState();
    _loadCartItems();
  }

  void _loadCartItems() {
    _cartItemsFuture = DatabaseHelper.instance.getCartItems();
  }

  bool _isNetworkImage(String path) {
    final lower = path.toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }

  Widget _buildCartImage(String imagePath, {double size = 108}) {
    final placeholder = Container(
      height: size,
      width: size,
      color: const Color(0xfffff1f7),
      child: const Icon(
        Icons.image_outlined,
        color: _accentPink,
        size: 30,
      ),
    );

    if (_isNetworkImage(imagePath)) {
      return Image.network(
        imagePath,
        height: size,
        width: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }

    return Image.asset(
      imagePath,
      height: size,
      width: size,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }

  Future<void> _removeCartItem(CartItem item) async {
    if (item.id == null) return;

    await DatabaseHelper.instance.deleteCartItem(item.id!);

    if (!mounted) return;

    setState(() {
      _loadCartItems();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item.name} removed from cart'),
        backgroundColor: _deepGreen,
      ),
    );
  }

  Future<void> _changeQuantity(CartItem item, int newQuantity) async {
    if (item.id == null) return;

    if (newQuantity <= 0) {
      await _removeCartItem(item);
      return;
    }

    final updatedItem = CartItem(
      id: item.id,
      name: item.name,
      image: item.image,
      price: item.price,
      quantity: newQuantity,
    );

    await DatabaseHelper.instance.updateCartItem(updatedItem);

    if (!mounted) return;

    setState(() {
      _loadCartItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mist,
      appBar: AppBar(
        backgroundColor: _mist,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Food Cart',
          style: TextStyle(
            color: _deepGreen,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: _deepGreen),
      ),
      body: FutureBuilder<List<CartItem>>(
        future: _cartItemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final cartItems = snapshot.data ?? [];
          final subtotal = cartItems.fold<double>(
            0,
            (sum, item) => sum + (item.price * item.quantity),
          );

          if (cartItems.isEmpty) {
            return _buildEmptyState();
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 1000;
              final maxWidth = isDesktop ? 1180.0 : 760.0;

              return Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeroCard(cartItems.length, subtotal),
                        const SizedBox(height: 22),
                        if (isDesktop)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 6,
                                child: _buildCartList(cartItems, isDesktop),
                              ),
                              const SizedBox(width: 22),
                              Expanded(
                                flex: 4,
                                child: _buildSummaryCard(
                                  subtotal: subtotal,
                                  itemCount: cartItems.length,
                                ),
                              ),
                            ],
                          )
                        else ...[
                          _buildCartList(cartItems, isDesktop),
                          const SizedBox(height: 18),
                          _buildSummaryCard(
                            subtotal: subtotal,
                            itemCount: cartItems.length,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHeroCard(int itemCount, double subtotal) {
    return Container(
      padding: const EdgeInsets.all(22),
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
            top: -16,
            right: -10,
            child: Container(
              height: 110,
              width: 110,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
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
                    Icon(
                      Icons.shopping_bag_outlined,
                      color: Colors.white,
                      size: 16,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Cart Overview',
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
                'Your selected meals are ready',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '$itemCount item(s) are in your cart. Review quantities and continue to checkout when ready.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.84),
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _heroMetric('Items', '$itemCount'),
                    ),
                    Container(
                      height: 40,
                      width: 1,
                      color: Colors.white.withOpacity(0.18),
                    ),
                    Expanded(
                      child: _heroMetric(
                        'Subtotal',
                        '\$${subtotal.toStringAsFixed(0)}',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroMetric(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.74),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildCartList(List<CartItem> cartItems, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cart Items',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: _deepGreen,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Adjust portions or remove dishes before checkout.',
          style: TextStyle(
            color: Color(0xff6b7280),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 14),
        ...cartItems.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildCartItem(item, isDesktop: isDesktop),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required double subtotal,
    required int itemCount,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payment Summary',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _deepGreen,
            ),
          ),
          const SizedBox(height: 16),
          _summaryRow('Items', '$itemCount'),
          const SizedBox(height: 12),
          _summaryRow('Subtotal', '\$${subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 12),
          const _SummaryNote(),
          const Divider(height: 28),
          _summaryRow(
            'Estimated total',
            '\$${subtotal.toStringAsFixed(0)}',
            isStrong: true,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _deepGreen,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CheckoutPage(),
                  ),
                );
              },
              child: const Text(
                'Proceed to Checkout',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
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
              fontSize: 14,
              fontWeight: isStrong ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: _deepGreen,
            fontSize: isStrong ? 19 : 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildCartItem(CartItem item, {required bool isDesktop}) {
    final itemTotal = item.price * item.quantity;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xffe2efe6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: isDesktop
          ? Row(
              children: [
                _buildCartImagePanel(item.image),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: _buildCartItemContent(item, itemTotal),
                  ),
                ),
              ],
            )
          : Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: _buildCartImage(item.image, size: 94),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildCartItemContent(item, itemTotal),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildCartImagePanel(String imagePath) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.horizontal(left: Radius.circular(24)),
          child: _buildCartImage(imagePath, size: 148),
        ),
        Positioned(
          top: 10,
          left: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'IN CART',
              style: TextStyle(
                color: _accentPink,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCartItemContent(CartItem item, double itemTotal) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _deepGreen,
                  height: 1.15,
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              onPressed: () => _removeCartItem(item),
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: _accentPink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '\$${item.price.toStringAsFixed(0)} each',
          style: const TextStyle(
            color: Color(0xff6b7280),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xfffbfdfb),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xffd7e8dd)),
              ),
              child: Row(
                children: [
                  _buildQtyIcon(
                    icon: Icons.remove,
                    onTap: () => _changeQuantity(item, item.quantity - 1),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      item.quantity.toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: _deepGreen,
                      ),
                    ),
                  ),
                  _buildQtyIcon(
                    icon: Icons.add,
                    onTap: () => _changeQuantity(item, item.quantity + 1),
                    isActive: true,
                  ),
                ],
              ),
            ),
            const Spacer(),
            RichText(
              text: TextSpan(
                children: [
                  const TextSpan(
                    text: '\$',
                    style: TextStyle(
                      color: _accentPink,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(
                    text: itemTotal.toStringAsFixed(0),
                    style: const TextStyle(
                      color: _deepGreen,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xffe2efe6)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 62,
                color: _primaryGreen,
              ),
              SizedBox(height: 14),
              Text(
                'Your cart is empty',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: _deepGreen,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Add a few delicious items and they will appear here with quantity controls and checkout summary.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xff6b7280),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQtyIcon({
    required IconData icon,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        height: 34,
        width: 34,
        decoration: BoxDecoration(
          color: isActive ? _deepGreen : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? _deepGreen : const Color(0xffd7e8dd),
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isActive ? Colors.white : _deepGreen,
        ),
      ),
    );
  }
}

class _SummaryNote extends StatelessWidget {
  const _SummaryNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xfffbfdfb),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.local_shipping_outlined,
            size: 18,
            color: _CartPageState._primaryGreen,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Delivery fee and payment options will be confirmed on the checkout screen.',
              style: TextStyle(
                color: Color(0xff6b7280),
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
