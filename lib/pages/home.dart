import 'package:flutter/material.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/core/food_model.dart';
import 'package:foodie/pages/details.dart';
import 'package:foodie/widget/food_card.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  static const Color _primaryGreen = Color(0xff2f8f67);
  static const Color _deepGreen = Color(0xff184c3a);
  static const Color _softGreen = Color(0xffeaf6ef);
  static const Color _mist = Color(0xfff7fbf8);
  static const Color _accentPink = Color(0xffe21b70);

  static const List<Map<String, String>> _categories = [
    {
      'label': 'Ice Cream',
      'value': 'icecream',
      'image': 'images/ice-cream.png',
      'emoji': 'Ice Cream',
    },
    {
      'label': 'Pizza',
      'value': 'pizza',
      'image': 'images/pizza.png',
      'emoji': 'Pizza',
    },
    {
      'label': 'Salad',
      'value': 'salad',
      'image': 'images/salad.png',
      'emoji': 'Salad',
    },
    {
      'label': 'Burger',
      'value': 'burger',
      'image': 'images/burger.png',
      'emoji': 'Burger',
    },
  ];

  String selectedCategory = 'salad';
  String searchQuery = '';
  late Future<List<Food>> _foodsFuture;

  @override
  void initState() {
    super.initState();
    _foodsFuture = DatabaseHelper.instance.getAllFoods();
  }

  List<Food> _filterFoods(List<Food> foods) {
    return foods.where((food) {
      final query = searchQuery.trim().toLowerCase();

      if (query.isEmpty) {
        return food.category == selectedCategory;
      }

      return food.name.toLowerCase().contains(query) ||
          food.subtitle.toLowerCase().contains(query) ||
          food.category.toLowerCase().contains(query);
    }).toList();
  }

  bool _isNetworkImage(String path) {
    final lower = path.toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }

  Widget _buildFoodImage(String imagePath, {double size = 92}) {
    final placeholder = Container(
      height: size,
      width: size,
      color: _softGreen,
      child: const Icon(
        Icons.image_outlined,
        color: _primaryGreen,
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

  Future<void> _refreshFoods() async {
    final foods = await DatabaseHelper.instance.getAllFoods();
    if (!mounted) return;
    setState(() {
      _foodsFuture = Future.value(foods);
    });
  }

  Future<void> _openDetails(Food food) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailsPage(food: food),
      ),
    );

    if (!mounted) return;
    setState(() {
      _foodsFuture = DatabaseHelper.instance.getAllFoods();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mist,
      body: SafeArea(
        child: FutureBuilder<List<Food>>(
          future: _foodsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            final allFoods = snapshot.data ?? [];
            final items = _filterFoods(allFoods);

            return LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 1000;
                final maxWidth = isDesktop ? 1180.0 : 760.0;

                return RefreshIndicator(
                  onRefresh: _refreshFoods,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxWidth),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeroSection(items.length, isDesktop),
                            const SizedBox(height: 22),
                            if (isDesktop)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: _buildMainContent(items, isDesktop),
                                  ),
                                  const SizedBox(width: 22),
                                  SizedBox(
                                    width: 300,
                                    child: _buildSidebar(allFoods, items),
                                  ),
                                ],
                              )
                            else
                              _buildMainContent(items, isDesktop),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeroSection(int visibleCount, bool isDesktop) {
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
          Positioned(
            bottom: -18,
            right: 40,
            child: Container(
              height: 78,
              width: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          if (isDesktop)
            Row(
              children: [
                Expanded(child: _buildHeroText(visibleCount, isDesktop)),
                const SizedBox(width: 20),
                SizedBox(
                  width: 260,
                  child: _buildHeroStats(visibleCount),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroText(visibleCount, isDesktop),
                const SizedBox(height: 18),
                _buildHeroStats(visibleCount),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildHeroText(int visibleCount, bool isDesktop) {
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
              Icon(
                Icons.eco_rounded,
                color: Colors.white,
                size: 16,
              ),
              SizedBox(width: 8),
              Text(
                'Fresh campus menu',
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
        Text(
          'Find your next favorite meal',
          style: TextStyle(
            color: Colors.white,
            fontSize: isDesktop ? 38 : 31,
            fontWeight: FontWeight.w800,
            height: 1.08,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Search by category, explore the menu, and keep the screen clean and presentation-ready on every device.',
          style: TextStyle(
            color: Colors.white.withOpacity(0.84),
            fontSize: 15,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroStats(int visibleCount) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Today\'s overview',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          _buildHeroStatRow('Category', _categoryLabel(selectedCategory)),
          const SizedBox(height: 12),
          _buildHeroStatRow('Visible items', '$visibleCount'),
          const SizedBox(height: 12),
          _buildHeroStatRow(
            'Search mode',
            searchQuery.trim().isEmpty ? 'Category filter' : 'Keyword filter',
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStatRow(String label, String value) {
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

  Widget _buildMainContent(List<Food> items, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSearchCard(),
        const SizedBox(height: 18),
        _buildCategorySection(),
        const SizedBox(height: 24),
        if (items.isEmpty)
          _buildNoFoodFound()
        else ...[
          _buildSectionHeader(
            'Featured Picks',
            '${items.length} item(s) ready to explore',
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 290,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final food = items[index];
                return FoodCard(
                  food: food,
                  onTap: () => _openDetails(food),
                );
              },
            ),
          ),
          const SizedBox(height: 26),
          _buildSectionHeader(
            'Full Menu',
            isDesktop
                ? 'A cleaner desktop layout with easier scanning'
                : 'Browse all matching dishes below',
          ),
          const SizedBox(height: 14),
          isDesktop
              ? _buildDesktopGrid(items)
              : _buildMobileList(items),
        ],
      ],
    );
  }

  Widget _buildSearchCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xffe2efe6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Search the menu',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _deepGreen,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Search by food name, subtitle, or category.',
            style: TextStyle(
              color: Color(0xff6b7280),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search food, subtitle, or category',
              prefixIcon: const Icon(Icons.search_rounded, color: _primaryGreen),
              filled: true,
              fillColor: const Color(0xfffbfdfb),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: Color(0xffd7e8dd)),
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
    );
  }

  Widget _buildCategorySection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xffe2efe6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Browse by category',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _deepGreen,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Switch categories to update the menu instantly.',
            style: TextStyle(
              color: Color(0xff6b7280),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _categories.map((category) {
              final value = category['value']!;
              final isSelected = selectedCategory == value;

              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  setState(() {
                    selectedCategory = value;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 148,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelected ? _primaryGreen : const Color(0xfffbfdfb),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? _primaryGreen
                          : const Color(0xffd7e8dd),
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: _primaryGreen.withOpacity(0.16),
                              blurRadius: 16,
                              offset: const Offset(0, 10),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 54,
                        width: 54,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withOpacity(0.18)
                              : _softGreen,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Image.asset(
                          category['image']!,
                          fit: BoxFit.contain,
                          color: value == 'salad'
                              ? null
                              : (isSelected ? Colors.white : _deepGreen),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        category['label']!,
                        style: TextStyle(
                          color: isSelected ? Colors.white : _deepGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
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

  Widget _buildDesktopGrid(List<Food> items) {
    return GridView.builder(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2.05,
      ),
      itemBuilder: (context, index) {
        final food = items[index];
        return _buildFoodListCard(food);
      },
    );
  }

  Widget _buildMobileList(List<Food> items) {
    return ListView.builder(
      itemCount: items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final food = items[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 15),
          child: _buildFoodListCard(food),
        );
      },
    );
  }

  Widget _buildFoodListCard(Food food) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => _openDetails(food),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xffe2efe6)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(22),
                  ),
                  child: _buildFoodImage(food.image, size: 132),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _categoryLabel(food.category).toUpperCase(),
                      style: const TextStyle(
                        color: _accentPink,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _softGreen,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Colors.orange,
                                size: 15,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                food.rating.toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: _deepGreen,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Container(
                          height: 34,
                          width: 34,
                          decoration: BoxDecoration(
                            color: const Color(0xffffedf5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            color: _accentPink,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      food.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _deepGreen,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      food.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xff6b7280),
                        fontSize: 13,
                        height: 1.35,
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
                            text: food.price.toString(),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: _deepGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(List<Food> allFoods, List<Food> items) {
    return Column(
      children: [
        _buildInsightCard(
          title: 'Menu Summary',
          icon: Icons.restaurant_menu_rounded,
          rows: [
            _InsightRow('Total foods', '${allFoods.length}'),
            _InsightRow('Visible now', '${items.length}'),
            _InsightRow('Selected', _categoryLabel(selectedCategory)),
          ],
        ),
        const SizedBox(height: 18),
        _buildInsightCard(
          title: 'Search Status',
          icon: Icons.tune_rounded,
          rows: [
            _InsightRow(
              'Query',
              searchQuery.trim().isEmpty ? 'Not applied' : searchQuery.trim(),
            ),
            _InsightRow(
              'Mode',
              searchQuery.trim().isEmpty ? 'Category only' : 'Keyword search',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInsightCard({
    required String title,
    required IconData icon,
    required List<_InsightRow> rows,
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
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: _softGreen,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: _primaryGreen),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _deepGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...rows.map((row) {
            final isLast = identical(row, rows.last);
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      row.label,
                      style: const TextStyle(
                        color: Color(0xff6b7280),
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      row.value,
                      textAlign: TextAlign.right,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _deepGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNoFoodFound() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 36),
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
      child: const Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 58,
            color: _primaryGreen,
          ),
          SizedBox(height: 12),
          Text(
            'No food found',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: _deepGreen,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try a different category or search keyword to continue browsing the menu.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xff6b7280),
              fontSize: 15,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  String _categoryLabel(String category) {
    for (final item in _categories) {
      if (item['value'] == category) {
        return item['label']!;
      }
    }
    return category;
  }
}

class _InsightRow {
  final String label;
  final String value;

  const _InsightRow(this.label, this.value);
}
