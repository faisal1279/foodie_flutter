import 'package:flutter/material.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/core/order_model.dart';
import 'package:foodie/pages/checkout.dart';
import 'package:foodie/pages/edit_profile.dart';
import 'package:foodie/pages/order_history.dart';
import 'package:foodie/pages/order_tracking.dart';
import 'package:foodie/widget/bottom_nav.dart';
import 'package:latlong2/latlong.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color _primaryGreen = Color(0xff2f8f67);
  static const Color _deepGreen = Color(0xff184c3a);
  static const Color _softGreen = Color(0xffeaf6ef);
  static const Color _mist = Color(0xfff7fbf8);
  static const Color _accentPink = Color(0xffe21b70);

  String profileName = 'DIU Student';
  String profileEmail = 'student@email.com';
  String roleLabel = 'Customer';
  int totalOrders = 0;
  int activeOrders = 0;
  int completedOrders = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  bool _isOrderActive(OrderModel order) {
    return order.status != 'delivered' && order.deliveryStatus != 'delivered';
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await DatabaseHelper.instance.getProfileData();
      final currentRoleLabel =
          await DatabaseHelper.instance.getCurrentUserRoleLabel();
      final orders = await DatabaseHelper.instance.getOrders();

      if (!mounted) return;

      final active = orders.where(_isOrderActive).length;

      setState(() {
        profileName = profile['name'] ?? 'DIU Student';
        profileEmail = profile['email'] ?? 'student@email.com';
        roleLabel = currentRoleLabel;
        totalOrders = orders.length;
        activeOrders = active;
        completedOrders = orders.length - active;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        profileName = 'DIU Student';
        profileEmail = 'student@email.com';
        roleLabel = 'Customer';
        totalOrders = 0;
        activeOrders = 0;
        completedOrders = 0;
        isLoading = false;
      });
    }
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to sign out of your account?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentPink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !mounted) return;

    await DatabaseHelper.instance.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const BottomNavPage(),
      ),
      (route) => false,
    );
  }

  Future<void> _openTrackOrder() async {
    final orders = await DatabaseHelper.instance.getOrders();

    if (!mounted) return;

    if (orders.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You do not have any orders to track yet.'),
          backgroundColor: _deepGreen,
        ),
      );
      return;
    }

    OrderModel selectedOrder = orders.first;

    for (final order in orders) {
      if (_isOrderActive(order)) {
        selectedOrder = order;
        break;
      }
    }

    final deliveryData = await DatabaseHelper.instance.getDeliveryData();

    if (!mounted) return;

    final deliveryLocation = LatLng(
      ((deliveryData['latitude'] ?? 23.87736) as num).toDouble(),
      ((deliveryData['longitude'] ?? 90.32051) as num).toDouble(),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderTrackingPage(
          order: selectedOrder,
          deliveryLocation: deliveryLocation,
        ),
      ),
    ).then((_) => _loadProfile());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mist,
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop = constraints.maxWidth >= 1000;
                  final maxWidth = isDesktop ? 1180.0 : 760.0;
                  final contentWidth = constraints.maxWidth < maxWidth
                      ? constraints.maxWidth
                      : maxWidth;

                  return RefreshIndicator(
                    onRefresh: _loadProfile,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                        child: SizedBox(
                          width: contentWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeroSection(isDesktop),
                              const SizedBox(height: 22),
                              if (isDesktop)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: _buildMainContent(isDesktop),
                                    ),
                                    const SizedBox(width: 22),
                                    SizedBox(
                                      width: 320,
                                      child: _buildSidebar(),
                                    ),
                                  ],
                                )
                              else
                                _buildMainContent(isDesktop),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildHeroSection(bool isDesktop) {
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
            color: _primaryGreen.withValues(alpha: 0.16),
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
                color: Colors.white.withValues(alpha: 0.08),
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
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildHeroInfo()),
                const SizedBox(width: 20),
                SizedBox(
                  width: 300,
                  child: _buildProfileSnapshot(),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeroInfo(),
                const SizedBox(height: 18),
                _buildProfileSnapshot(),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildHeroInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_user_outlined,
                color: Colors.white,
                size: 16,
              ),
              SizedBox(width: 8),
              Text(
                'Account Center',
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
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: 34,
                backgroundColor: Colors.white,
                child: Text(
                  profileName.isEmpty ? 'U' : profileName[0].toUpperCase(),
                  style: const TextStyle(
                    color: _deepGreen,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profileName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      height: 1.08,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    profileEmail,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'Manage your profile, review orders, and keep your delivery details ready for a smoother checkout experience.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.84),
            fontSize: 15,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _buildHeroChip(Icons.badge_outlined, roleLabel),
            _buildHeroChip(
              Icons.local_shipping_outlined,
              activeOrders > 0
                  ? '$activeOrders active order(s)'
                  : 'No active orders',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeroChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSnapshot() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profile Snapshot',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          _buildSnapshotRow('Account type', roleLabel),
          const SizedBox(height: 12),
          _buildSnapshotRow('Orders placed', '$totalOrders'),
          const SizedBox(height: 12),
          _buildSnapshotRow(
            'Completion status',
            completedOrders > 0
                ? '$completedOrders completed'
                : 'No completed orders',
          ),
        ],
      ),
    );
  }

  Widget _buildSnapshotRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 13,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMainContent(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'Profile Overview',
          'A polished account dashboard that matches the home and login experience.',
        ),
        const SizedBox(height: 14),
        isDesktop ? _buildDesktopStats() : _buildMobileStats(),
        const SizedBox(height: 24),
        _buildSectionHeader(
          'Account Actions',
          'Update your profile, review order activity, and manage delivery settings.',
        ),
        const SizedBox(height: 14),
        _buildActionCard(
          icon: Icons.person_outline_rounded,
          title: 'Edit Profile',
          subtitle: 'Update your name, email, and personal account details.',
          accentColor: _primaryGreen,
          accentBackground: _softGreen,
          onTap: () async {
            final isUpdated = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => const EditProfilePage(),
              ),
            );

            if (isUpdated == true) {
              _loadProfile();
            }
          },
        ),
        _buildActionCard(
          icon: Icons.location_on_outlined,
          title: 'Delivery Address',
          subtitle:
              'Review or update the saved destination used during checkout.',
          accentColor: Colors.orange,
          accentBackground: const Color(0xfffff4df),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CheckoutPage(),
              ),
            );
            _loadProfile();
          },
        ),
        _buildActionCard(
          icon: Icons.local_shipping_outlined,
          title: 'Track Order',
          subtitle:
              'Follow your latest active order and delivery movement in real time.',
          accentColor: _accentPink,
          accentBackground: const Color(0xffffedf5),
          onTap: _openTrackOrder,
        ),
        _buildActionCard(
          icon: Icons.history_rounded,
          title: 'Order History',
          subtitle: 'Review previous orders, totals, and completed deliveries.',
          accentColor: const Color(0xff2563eb),
          accentBackground: const Color(0xffeaf2ff),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const OrderHistoryPage(),
              ),
            );
            _loadProfile();
          },
        ),
        _buildActionCard(
          icon: Icons.logout_rounded,
          title: 'Logout',
          subtitle: 'Securely sign out from the current account.',
          accentColor: _accentPink,
          accentBackground: const Color(0xffffebee),
          onTap: _confirmLogout,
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

  Widget _buildDesktopStats() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            label: 'Total Orders',
            value: '$totalOrders',
            icon: Icons.receipt_long_outlined,
            iconColor: _primaryGreen,
            iconBackground: _softGreen,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            label: 'Active Orders',
            value: '$activeOrders',
            icon: Icons.delivery_dining_outlined,
            iconColor: Colors.orange,
            iconBackground: const Color(0xfffff4df),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            label: 'Completed',
            value: '$completedOrders',
            icon: Icons.verified_outlined,
            iconColor: const Color(0xff2563eb),
            iconBackground: const Color(0xffeaf2ff),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileStats() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                label: 'Total Orders',
                value: '$totalOrders',
                icon: Icons.receipt_long_outlined,
                iconColor: _primaryGreen,
                iconBackground: _softGreen,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildStatCard(
                label: 'Active Orders',
                value: '$activeOrders',
                icon: Icons.delivery_dining_outlined,
                iconColor: Colors.orange,
                iconBackground: const Color(0xfffff4df),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildStatCard(
          label: 'Completed',
          value: '$completedOrders',
          icon: Icons.verified_outlined,
          iconColor: const Color(0xff2563eb),
          iconBackground: const Color(0xffeaf2ff),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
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
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: _deepGreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xff6b7280),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accentColor,
    required Color accentBackground,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xffe2efe6)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                color: accentBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: accentColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _deepGreen,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xff6b7280),
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: const Color(0xfff5faf7),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: _deepGreen,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Column(
      children: [
        _buildInsightCard(
          title: 'Account Summary',
          icon: Icons.person_outline_rounded,
          rows: [
            _InsightRow('Profile name', profileName),
            _InsightRow('Role', roleLabel),
            _InsightRow('Email', profileEmail),
          ],
        ),
        const SizedBox(height: 18),
        _buildInsightCard(
          title: 'Activity Status',
          icon: Icons.insights_outlined,
          rows: [
            _InsightRow(
              'Latest activity',
              activeOrders > 0 ? 'Order in progress' : 'No active delivery',
            ),
            _InsightRow('Completed orders', '$completedOrders'),
            _InsightRow(
              'Account readiness',
              profileEmail.isNotEmpty ? 'Ready for checkout' : 'Needs update',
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
            color: Colors.black.withValues(alpha: 0.05),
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
}

class _InsightRow {
  final String label;
  final String value;

  const _InsightRow(this.label, this.value);
}
