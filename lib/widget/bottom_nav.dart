import 'package:flutter/material.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/pages/cart.dart';
import 'package:foodie/pages/home.dart';
import 'package:foodie/pages/login.dart';
import 'package:foodie/pages/profile.dart';
import 'package:foodie/pages/wallet.dart';

class BottomNavPage extends StatefulWidget {
  const BottomNavPage({super.key});

  @override
  State<BottomNavPage> createState() => _BottomNavPageState();
}

class _BottomNavPageState extends State<BottomNavPage> {
  static const Color _primaryGreen = Color(0xff2f8f67);
  static const Color _deepGreen = Color(0xff184c3a);
  static const Color _softGreen = Color(0xffeaf6ef);
  static const Color _mist = Color(0xfff7fbf8);
  static const Color _accentPink = Color(0xffe21b70);

  int currentIndex = 0;

  final List<Widget> pages = const [
    Home(),
    CartPage(),
    WalletPage(),
    ProfilePage(),
  ];

  Future<bool> _ensureCustomerSignedIn() async {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mist,
      body: pages[currentIndex],
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
          child: Row(
            children: [
              _buildNavItem(
                index: 0,
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Home',
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.shopping_cart_outlined,
                activeIcon: Icons.shopping_cart_rounded,
                label: 'Cart',
              ),
              _buildNavItem(
                index: 2,
                icon: Icons.account_balance_wallet_outlined,
                activeIcon: Icons.account_balance_wallet_rounded,
                label: 'Wallet',
              ),
              _buildNavItem(
                index: 3,
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isSelected = currentIndex == index;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _handleNavigation(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? _softGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: isSelected ? _deepGreen : const Color(0xfff5faf7),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isSelected ? activeIcon : icon,
                  color: isSelected ? Colors.white : _primaryGreen,
                  size: 20,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? _deepGreen : const Color(0xff6b7280),
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 4,
                width: isSelected ? 22 : 6,
                decoration: BoxDecoration(
                  color: isSelected ? _accentPink : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleNavigation(int index) async {
    if (index == 0) {
      setState(() {
        currentIndex = index;
      });
      return;
    }

    final isLoggedIn = await DatabaseHelper.instance.getIsLoggedIn();

    if (!isLoggedIn) {
      if (!mounted) return;

      if (index == 3) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const LoginPage(),
          ),
        );
        return;
      }

      final isSignedIn = await _ensureCustomerSignedIn();

      if (!isSignedIn || !mounted) return;
    }

    setState(() {
      currentIndex = index;
    });
  }
}
