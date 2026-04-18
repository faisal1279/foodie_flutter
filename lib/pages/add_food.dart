import 'package:flutter/material.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/core/food_data.dart';
import 'package:foodie/core/food_model.dart';

class AddFoodPage extends StatefulWidget {
  final Food? food;

  const AddFoodPage({
    super.key,
    this.food,
  });

  @override
  State<AddFoodPage> createState() => _AddFoodPageState();
}

class _AddFoodPageState extends State<AddFoodPage> {
  static const Color _primaryGreen = Color(0xff2f8f67);
  static const Color _deepGreen = Color(0xff184c3a);
  static const Color _softGreen = Color(0xffeaf6ef);
  static const Color _mist = Color(0xfff7fbf8);
  static const Color _accentPink = Color(0xffe21b70);

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _subtitleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();
  final TextEditingController _ratingController = TextEditingController();

  String selectedCategory = foodCategories.first;
  bool isSaving = false;

  bool get isEditMode => widget.food != null;

  @override
  void initState() {
    super.initState();
    final food = widget.food;

    if (food != null) {
      _nameController.text = food.name;
      _subtitleController.text = food.subtitle;
      _priceController.text = food.price.toStringAsFixed(0);
      _imageController.text = food.image;
      _ratingController.text = food.rating.toStringAsFixed(1);
      selectedCategory = food.category;
    } else {
      _imageController.text = foodImages.first;
      _ratingController.text = '4.5';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subtitleController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  Future<void> _saveFood() async {
    final name = _nameController.text.trim();
    final subtitle = _subtitleController.text.trim();
    final image = _imageController.text.trim();
    final price = double.tryParse(_priceController.text.trim());
    final ratingText = _ratingController.text.trim();
    final rating = ratingText.isEmpty ? 4.5 : double.tryParse(ratingText);

    if (name.isEmpty) {
      _showMessage('Please enter a food name');
      return;
    }

    if (subtitle.isEmpty) {
      _showMessage('Please enter a short description');
      return;
    }

    if (price == null || price <= 0) {
      _showMessage('Please enter a valid price');
      return;
    }

    if (image.isEmpty) {
      _showMessage('Please enter an image path or image URL');
      return;
    }

    if (rating == null || rating < 0 || rating > 5) {
      _showMessage('Please enter a rating between 0 and 5');
      return;
    }

    setState(() {
      isSaving = true;
    });

    final ownerEmail = await DatabaseHelper.instance.getCurrentUserEmail();
    final food = Food(
      id: widget.food?.id,
      name: name,
      subtitle: subtitle,
      image: image,
      price: price,
      category: selectedCategory,
      rating: rating,
      ownerEmail: widget.food?.ownerEmail ?? ownerEmail,
    );

    if (isEditMode) {
      await DatabaseHelper.instance.updateFood(food);
    } else {
      await DatabaseHelper.instance.addFood(food);
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _deepGreen,
      ),
    );
  }

  bool _isNetworkImage(String path) {
    final lower = path.toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }

  Widget _buildPreviewImage(
    String imagePath, {
    double height = 88,
    double width = 88,
    BorderRadius? borderRadius,
  }) {
    final radius = borderRadius ?? BorderRadius.circular(18);
    final placeholder = Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: _softGreen,
        borderRadius: radius,
      ),
      child: const Icon(
        Icons.image_outlined,
        color: _primaryGreen,
        size: 32,
      ),
    );

    if (imagePath.isEmpty) {
      return placeholder;
    }

    if (_isNetworkImage(imagePath)) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.network(
          imagePath,
          height: height,
          width: width,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => placeholder,
        ),
      );
    }

    return ClipRRect(
      borderRadius: radius,
      child: Image.asset(
        imagePath,
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewImage = _imageController.text.trim();

    return Scaffold(
      backgroundColor: _mist,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 980;
            final maxWidth = isDesktop ? 1080.0 : 760.0;

            return Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeroCard(),
                      const SizedBox(height: 22),
                      isDesktop
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: _buildFormCard(),
                                ),
                                const SizedBox(width: 22),
                                Expanded(
                                  flex: 2,
                                  child: _buildPreviewCard(previewImage),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                _buildFormCard(),
                                const SizedBox(height: 18),
                                _buildPreviewCard(previewImage),
                              ],
                            ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.all(24),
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
            color: _primaryGreen.withOpacity(0.18),
            blurRadius: 24,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -12,
            right: -14,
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
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isEditMode
                          ? Icons.edit_outlined
                          : Icons.add_circle_outline,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isEditMode ? 'Update menu item' : 'Create menu item',
                      style: const TextStyle(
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
                isEditMode
                    ? 'Refine your menu presentation'
                    : 'Add a polished new dish',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Complete the details below to keep your menu accurate, premium, and ready for customer browsing.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.84),
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
          const Text(
            'Food Details',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _deepGreen,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isEditMode
                ? 'Update the information below to refresh this menu item.'
                : 'Fill in the fields below to publish a new menu item.',
            style: const TextStyle(
              color: Color(0xff6b7280),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 18),
          _buildInputField(
            controller: _nameController,
            label: 'Food Name',
            icon: Icons.fastfood_outlined,
          ),
          const SizedBox(height: 14),
          _buildInputField(
            controller: _subtitleController,
            label: 'Subtitle / Description',
            icon: Icons.short_text_rounded,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  controller: _priceController,
                  label: 'Price',
                  icon: Icons.attach_money_outlined,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField(
                  controller: _ratingController,
                  label: 'Rating',
                  icon: Icons.star_outline_rounded,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildDropdown<String>(
            value: selectedCategory,
            label: 'Category',
            icon: Icons.category_outlined,
            items: foodCategories,
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                selectedCategory = value;
              });
            },
          ),
          const SizedBox(height: 14),
          _buildInputField(
            controller: _imageController,
            label: 'Image Path or URL',
            icon: Icons.image_outlined,
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: foodImages
                .take(6)
                .map(
                  (image) => ActionChip(
                    backgroundColor: const Color(0xfffbfdfb),
                    side: const BorderSide(color: Color(0xffd7e8dd)),
                    label: Text(
                      image.split('/').last,
                      style: const TextStyle(
                        color: _deepGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        _imageController.text = image;
                      });
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _deepGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 0,
              ),
              onPressed: isSaving ? null : _saveFood,
              child: isSaving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      isEditMode ? 'Update Food' : 'Save Food',
                      style: const TextStyle(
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

  Widget _buildPreviewCard(String previewImage) {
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
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Live Preview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _deepGreen,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Preview how the menu item reads before saving.',
            style: TextStyle(
              color: Color(0xff6b7280),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xfffbfdfb),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPreviewImage(previewImage),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _nameController.text.trim().isEmpty
                            ? 'Food preview'
                            : _nameController.text.trim(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _deepGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _subtitleController.text.trim().isEmpty
                            ? 'Your short description will appear here'
                            : _subtitleController.text.trim(),
                        style: const TextStyle(
                          color: Color(0xff6b7280),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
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
                            child: Text(
                              selectedCategory,
                              style: const TextStyle(
                                color: _primaryGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          RichText(
                            text: TextSpan(
                              children: [
                                const TextSpan(
                                  text: '\$',
                                  style: TextStyle(
                                    color: _accentPink,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                TextSpan(
                                  text: _priceController.text.trim().isEmpty
                                      ? '0'
                                      : _priceController.text.trim(),
                                  style: const TextStyle(
                                    color: _deepGreen,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: _primaryGreen),
        filled: true,
        fillColor: const Color(0xfffbfdfb),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xffd7e8dd)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xffd7e8dd)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _primaryGreen, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required String label,
    required IconData icon,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: _primaryGreen),
        filled: true,
        fillColor: const Color(0xfffbfdfb),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xffd7e8dd)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xffd7e8dd)),
        ),
      ),
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(item.toString()),
            ),
          )
          .toList(),
    );
  }
}
