import 'package:flutter/material.dart';
import 'package:foodie/core/cart_model.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/core/food_model.dart';
import 'package:foodie/pages/cart.dart';
import 'package:foodie/pages/login.dart';

class DetailsPage extends StatefulWidget {
  final Food food;

  const DetailsPage({super.key, required this.food});

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  static const Color _primaryGreen = Color(0xff2f8f67);
  static const Color _deepGreen = Color(0xff184c3a);
  static const Color _softGreen = Color(0xffeaf6ef);
  static const Color _mist = Color(0xfff7fbf8);
  static const Color _accentPink = Color(0xffe21b70);

  int quantity = 1;

  final List<Map<String, String>> reviews = const [
    {
      'name': 'Ariana',
      'review':
          'Fresh, colorful, and surprisingly filling. I would absolutely order this again.',
      'time': '2 days ago',
    },
    {
      'name': 'Rafi',
      'review':
          'Loved the balance of texture and flavor. It feels healthy without being boring.',
      'time': '5 days ago',
    },
    {
      'name': 'Nadia',
      'review':
          'The presentation looks premium and the taste feels very clean and light.',
      'time': '1 week ago',
    },
  ];

  void increase() {
    setState(() {
      quantity++;
    });
  }

  void decrease() {
    if (quantity > 1) {
      setState(() {
        quantity--;
      });
    }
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

  bool _isNetworkImage(String path) {
    final lower = path.toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }

  Widget _buildFoodImage({
    required double height,
    required double width,
    required BorderRadius borderRadius,
  }) {
    final placeholder = Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: const Color(0xfffff1f7),
        borderRadius: borderRadius,
      ),
      child: const Icon(
        Icons.image_outlined,
        color: _accentPink,
        size: 36,
      ),
    );

    if (_isNetworkImage(widget.food.image)) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: Image.network(
          widget.food.image,
          height: height,
          width: width,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => placeholder,
        ),
      );
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.asset(
        widget.food.image,
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      ),
    );
  }

  Future<void> _addToCart() async {
    final isSignedIn = await _ensureSignedIn();

    if (!isSignedIn || !mounted) return;

    final item = CartItem(
      name: widget.food.name,
      image: widget.food.image,
      price: widget.food.price,
      quantity: quantity,
    );

    await DatabaseHelper.instance.insertCartItem(item);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const CartPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPrice = widget.food.price * quantity;
    final highlights = [
      widget.food.subtitle,
      'Chef Selected',
      'Ready in 20 min',
      '${widget.food.rating} rating',
    ];

    return Scaffold(
      backgroundColor: _mist,
      appBar: AppBar(
        backgroundColor: _mist,
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 72,
        title: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Item Details',
              style: TextStyle(
                color: _deepGreen,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Review and customize your order',
              style: TextStyle(
                color: Color(0xff6b7280),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: _deepGreen),
      ),
      bottomNavigationBar: SafeArea(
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

              final priceBlock = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Price',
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
                          text: totalPrice.toStringAsFixed(0),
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
                width: isCompactBar ? double.infinity : 190,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _deepGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _addToCart,
                  child: const Text(
                    'Add to Cart',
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
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    priceBlock,
                    const SizedBox(height: 14),
                    actionButton,
                  ],
                );
              }

              return Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: priceBlock),
                  const SizedBox(width: 16),
                  actionButton,
                ],
              );
            },
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 1000;
          final maxWidth = isDesktop ? 1180.0 : 760.0;
          final contentWidth =
              constraints.maxWidth < maxWidth ? constraints.maxWidth : maxWidth;

          return Align(
            alignment: Alignment.topCenter,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 140),
              child: SizedBox(
                width: contentWidth,
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: _buildMainContent(highlights, isDesktop),
                          ),
                          const SizedBox(width: 22),
                          Expanded(
                            flex: 4,
                            child: _buildSidePanel(totalPrice),
                          ),
                        ],
                      )
                    : _buildMainContent(highlights, isDesktop),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainContent(List<String> highlights, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeroCard(isDesktop),
        const SizedBox(height: 22),
        Text(
          widget.food.name,
          style: TextStyle(
            fontSize: isDesktop ? 38 : 32,
            fontWeight: FontWeight.w800,
            color: _deepGreen,
            height: 1.06,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.food.subtitle,
          style: const TextStyle(
            color: Color(0xff6b7280),
            fontSize: 17,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children:
              highlights.map((item) => _buildHighlightChip(item)).toList(),
        ),
        const SizedBox(height: 22),
        _buildQuantityCard(),
        const SizedBox(height: 18),
        _buildSectionCard(
          title: 'About This Dish',
          child: Text(
            '${widget.food.name} is a standout ${widget.food.category} option designed for a cleaner, more premium food ordering experience. It combines balanced flavor, visual appeal, and satisfying texture in a way that feels perfect for a polished app demo.',
            style: const TextStyle(
              color: Color(0xff4b5563),
              fontSize: 15,
              height: 1.65,
            ),
          ),
        ),
        const SizedBox(height: 18),
        _buildSectionCard(
          title: 'Why People Love It',
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const [
              _MiniTag(label: 'Fresh Ingredients'),
              _MiniTag(label: 'Balanced Flavor'),
              _MiniTag(label: 'Fast Delivery'),
              _MiniTag(label: 'Customer Favorite'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _buildSectionCard(
          title: 'Customer Reviews',
          trailing: '${reviews.length} reviews',
          child: Column(
            children: reviews
                .map(
                  (review) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildReviewCard(review),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard(bool isDesktop) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 22 : 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xfffff3f8),
            Color(0xfff4fbf7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xffe7eef0)),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -12,
            right: -18,
            child: Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _accentPink.withOpacity(0.08),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: _buildFoodImage(
                  height: isDesktop ? 380 : 260,
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildInfoChip(
                    icon: Icons.star_rounded,
                    label: widget.food.rating.toString(),
                    color: Colors.orange,
                  ),
                  _buildInfoChip(
                    icon: Icons.local_fire_department_outlined,
                    label: 'Popular',
                    color: _accentPink,
                  ),
                  _buildInfoChip(
                    icon: Icons.timer_outlined,
                    label: '20 min',
                    color: _primaryGreen,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: RichText(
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
                            text: widget.food.price.toStringAsFixed(0),
                            style: const TextStyle(
                              color: _deepGreen,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSidePanel(double totalPrice) {
    return Column(
      children: [
        _buildSummaryCard(totalPrice),
        const SizedBox(height: 18),
        _buildSectionCard(
          title: 'Quick Notes',
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BulletText('Smooth desktop layout for presentation'),
              SizedBox(height: 10),
              _BulletText('Quantity updates reflect price instantly'),
              SizedBox(height: 10),
              _BulletText('Users must log in before adding items to cart'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(double totalPrice) {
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
            'Order Summary',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _deepGreen,
            ),
          ),
          const SizedBox(height: 16),
          _summaryRow(
              'Base price', '\$${widget.food.price.toStringAsFixed(0)}'),
          const SizedBox(height: 12),
          _summaryRow('Quantity', quantity.toString()),
          const SizedBox(height: 12),
          _summaryRow('Category', widget.food.category),
          const Divider(height: 28),
          _summaryRow(
            'Total',
            '\$${totalPrice.toStringAsFixed(0)}',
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
              fontSize: 14,
              fontWeight: isStrong ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: _deepGreen,
            fontWeight: FontWeight.w800,
            fontSize: isStrong ? 18 : 14,
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightChip(String item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xffe2efe6)),
      ),
      child: Text(
        item,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: _deepGreen,
        ),
      ),
    );
  }

  Widget _buildQuantityCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 420;
        final quantityControl = Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xfffbfdfb),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xffd7e8dd)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildQtyButton(
                icon: Icons.remove,
                onTap: decrease,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  quantity.toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _deepGreen,
                  ),
                ),
              ),
              _buildQtyButton(
                icon: Icons.add,
                onTap: increase,
                isActive: true,
              ),
            ],
          ),
        );

        return Container(
          padding: const EdgeInsets.all(18),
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
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Customize Portion',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _deepGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Adjust the quantity before adding this dish to your cart.',
                      style: TextStyle(
                        color: Color(0xff6b7280),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: quantityControl,
                    ),
                  ],
                )
              : Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Customize Portion',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _deepGreen,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Adjust the quantity before adding this dish to your cart.',
                            style: TextStyle(
                              color: Color(0xff6b7280),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    quantityControl,
                  ],
                ),
        );
      },
    );
  }

  Widget _buildReviewCard(Map<String, String> review) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xfffbfdfb),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffeef3f0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: _softGreen,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                review['name']!.substring(0, 1),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: _primaryGreen,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      review['name']!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: _deepGreen,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      review['time']!,
                      style: const TextStyle(
                        color: Color(0xff6b7280),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Row(
                  children: [
                    Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                    Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                    Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                    Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                    Icon(Icons.star_half_rounded,
                        color: Colors.orange, size: 16),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  review['review']!,
                  style: const TextStyle(
                    color: Color(0xff4b5563),
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: _deepGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQtyButton({
    required IconData icon,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        height: 38,
        width: 38,
        decoration: BoxDecoration(
          color: isActive ? _deepGreen : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? _deepGreen : const Color(0xffd7e8dd),
          ),
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.white : _deepGreen,
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
    String? trailing,
  }) {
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
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: _deepGreen,
                ),
              ),
              if (trailing != null)
                Text(
                  trailing,
                  style: const TextStyle(
                    color: Color(0xff6b7280),
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final String label;

  const _MiniTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xffffedf5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: _DetailsPageState._accentPink,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _BulletText extends StatelessWidget {
  final String text;

  const _BulletText(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 6),
          height: 8,
          width: 8,
          decoration: const BoxDecoration(
            color: _DetailsPageState._primaryGreen,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xff4b5563),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
