import 'package:flutter/material.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/core/food_model.dart';
import 'package:foodie/core/order_model.dart';
import 'package:foodie/pages/add_food.dart';
import 'package:foodie/pages/earnings_summary.dart';
import 'package:foodie/pages/login.dart';
import 'package:foodie/pages/manage_food.dart';
import 'package:foodie/pages/owner_orders.dart';

class OwnerDashboardPage extends StatelessWidget {
  static const Color _primaryGreen = Color(0xff2f8f67);
  static const Color _deepGreen = Color(0xff184c3a);
  static const Color _softGreen = Color(0xffeaf6ef);
  static const Color _mist = Color(0xfff7fbf8);
  static const Color _accentPink = Color(0xffe21b70);
  static const Color _mutedText = Color(0xff6b7280);

  const OwnerDashboardPage({super.key});

  Future<void> _logout(BuildContext context) async {
    await DatabaseHelper.instance.logout();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: Future.wait<dynamic>([
        DatabaseHelper.instance.getProfileData(),
        DatabaseHelper.instance.getCurrentUserRoleLabel(),
        DatabaseHelper.instance.getAllFoods(),
        DatabaseHelper.instance.getAllOrders(),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data = snapshot.data ?? [];
        final profile = data.isNotEmpty
            ? data[0] as Map<String, String>
            : const {
                'name': 'Restaurant Owner',
                'email': 'owner@foodie.app',
              };
        final roleLabel =
            data.length > 1 ? data[1] as String : 'Restaurant Owner';
        final foods = data.length > 2 ? data[2] as List<Food> : <Food>[];
        final orders =
            data.length > 3 ? data[3] as List<OrderModel> : <OrderModel>[];

        final pendingOrders =
            orders.where((order) => order.status != 'delivered').length;
        final readyForPickup =
            orders.where((order) => order.status == 'ready for pickup').length;
        final completedOrders =
            orders.where((order) => order.status == 'delivered').length;
        final preparingOrders =
            orders.where((order) => order.status == 'preparing').length;

        return Scaffold(
          backgroundColor: _mist,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= 1040;
                final maxWidth = isDesktop ? 1180.0 : 760.0;

                return Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _OwnerHeroCard(
                            name: profile['name'] ?? 'Restaurant Owner',
                            email: profile['email'] ?? '',
                            roleLabel: roleLabel,
                            pendingOrders: pendingOrders,
                            readyForPickup: readyForPickup,
                          ),
                          const SizedBox(height: 22),
                          if (isDesktop)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: _buildMainContent(
                                    context,
                                    foods: foods,
                                    pendingOrders: pendingOrders,
                                    readyForPickup: readyForPickup,
                                    completedOrders: completedOrders,
                                    preparingOrders: preparingOrders,
                                  ),
                                ),
                                const SizedBox(width: 22),
                                SizedBox(
                                  width: 320,
                                  child: _buildSidebar(
                                    menuCount: foods.length,
                                    pendingOrders: pendingOrders,
                                    readyForPickup: readyForPickup,
                                    completedOrders: completedOrders,
                                    email: profile['email'] ?? '',
                                  ),
                                ),
                              ],
                            )
                          else
                            _buildMainContent(
                              context,
                              foods: foods,
                              pendingOrders: pendingOrders,
                              readyForPickup: readyForPickup,
                              completedOrders: completedOrders,
                              preparingOrders: preparingOrders,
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
      },
    );
  }

  Widget _buildMainContent(
    BuildContext context, {
    required List<Food> foods,
    required int pendingOrders,
    required int readyForPickup,
    required int completedOrders,
    required int preparingOrders,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'Kitchen Overview',
          'Track menu performance and keep operations moving without friction.',
        ),
        const SizedBox(height: 14),
        _buildStatsGrid(
          foods: foods,
          pendingOrders: pendingOrders,
          readyForPickup: readyForPickup,
          completedOrders: completedOrders,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(
          'Operations',
          'Jump into the most important owner tasks from one polished workspace.',
        ),
        const SizedBox(height: 14),
        _OwnerActionTile(
          icon: Icons.restaurant_menu_rounded,
          title: 'Manage Food',
          subtitle:
              'Update menu pricing, refine item details, and keep listings consistent.',
          accent: _softGreen,
          iconColor: _primaryGreen,
          badgeLabel: '${foods.length} items',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ManageFoodPage(),
              ),
            );
          },
        ),
        _OwnerActionTile(
          icon: Icons.add_circle_outline_rounded,
          title: 'Add Food',
          subtitle:
              'Publish a new dish with a strong title, clear subtitle, and polished presentation.',
          accent: const Color(0xffedf8f1),
          iconColor: _deepGreen,
          badgeLabel: 'Create',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddFoodPage(),
              ),
            );
          },
        ),
        _OwnerActionTile(
          icon: Icons.receipt_long_outlined,
          title: 'View Orders',
          subtitle:
              'Monitor active customer orders and update statuses as the kitchen progresses.',
          accent: const Color(0xfff3e8ff),
          iconColor: const Color(0xff7c3aed),
          badgeLabel: '$pendingOrders active',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const OwnerOrdersPage(),
              ),
            );
          },
        ),
        _OwnerActionTile(
          icon: Icons.bar_chart_rounded,
          title: 'Earnings Summary',
          subtitle:
              'Review revenue, order trends, and completed service performance.',
          accent: const Color(0xffffedf5),
          iconColor: _accentPink,
          badgeLabel: '$completedOrders done',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const EarningsSummaryPage(),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        _OwnerActionTile(
          icon: Icons.logout_rounded,
          title: 'Logout',
          subtitle: 'Sign out from the owner workspace securely.',
          accent: const Color(0xffffedf5),
          iconColor: _accentPink,
          badgeLabel: 'Exit',
          onTap: () => _logout(context),
        ),
        const SizedBox(height: 18),
        _buildSectionHeader(
          'Kitchen Status',
          'A quick pulse on what needs attention right now.',
        ),
        const SizedBox(height: 12),
        _buildKitchenFocusCard(
          pendingOrders: pendingOrders,
          readyForPickup: readyForPickup,
          preparingOrders: preparingOrders,
        ),
      ],
    );
  }

  Widget _buildSidebar({
    required int menuCount,
    required int pendingOrders,
    required int readyForPickup,
    required int completedOrders,
    required String email,
  }) {
    return Column(
      children: [
        _OwnerInsightCard(
          title: 'Business Summary',
          icon: Icons.storefront_outlined,
          rows: [
            _InsightRow('Business email', email.isEmpty ? 'Not set' : email),
            _InsightRow('Menu items', '$menuCount'),
            _InsightRow('Pending workload', '$pendingOrders'),
          ],
        ),
        const SizedBox(height: 18),
        _OwnerInsightCard(
          title: 'Pickup Status',
          icon: Icons.delivery_dining_rounded,
          rows: [
            _InsightRow('Ready for pickup', '$readyForPickup'),
            _InsightRow('Completed orders', '$completedOrders'),
            _InsightRow(
              'Kitchen note',
              pendingOrders > 0 ? 'Orders need attention' : 'All clear',
            ),
          ],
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
            color: _mutedText,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid({
    required List<Food> foods,
    required int pendingOrders,
    required int readyForPickup,
    required int completedOrders,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _OwnerStatCard(
                label: 'Menu Items',
                value: '${foods.length}',
                icon: Icons.restaurant_menu_rounded,
                iconColor: const Color(0xffd9480f),
                tint: const Color(0xffffedd5),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _OwnerStatCard(
                label: 'Pending',
                value: '$pendingOrders',
                icon: Icons.receipt_long_rounded,
                iconColor: const Color(0xff7c3aed),
                tint: const Color(0xfff3e8ff),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _OwnerStatCard(
                label: 'Ready Pickup',
                value: '$readyForPickup',
                icon: Icons.delivery_dining_rounded,
                iconColor: const Color(0xff15803d),
                tint: const Color(0xffdcfce7),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _OwnerStatCard(
                label: 'Completed',
                value: '$completedOrders',
                icon: Icons.verified_rounded,
                iconColor: const Color(0xff0f766e),
                tint: const Color(0xffccfbf1),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKitchenFocusCard({
    required int pendingOrders,
    required int readyForPickup,
    required int preparingOrders,
  }) {
    final focusLabel = pendingOrders == 0
        ? 'The kitchen is running smoothly right now.'
        : '$pendingOrders active order(s) still need kitchen attention.';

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
            blurRadius: 20,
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
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: _softGreen,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: _primaryGreen,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Kitchen Focus',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _deepGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            focusLabel,
            style: const TextStyle(
              color: _mutedText,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildMiniChip('Preparing: $preparingOrders'),
              _buildMiniChip('Ready: $readyForPickup'),
              _buildMiniChip(
                pendingOrders == 0 ? 'No delays' : 'Action needed',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xffedf8f1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: _primaryGreen,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _OwnerHeroCard extends StatelessWidget {
  final String name;
  final String email;
  final String roleLabel;
  final int pendingOrders;
  final int readyForPickup;

  const _OwnerHeroCard({
    required this.name,
    required this.email,
    required this.roleLabel,
    required this.pendingOrders,
    required this.readyForPickup,
  });

  @override
  Widget build(BuildContext context) {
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
            color: OwnerDashboardPage._primaryGreen.withOpacity(0.18),
            blurRadius: 26,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -8,
            child: Container(
              height: 118,
              width: 118,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 30,
            bottom: -18,
            child: Container(
              height: 78,
              width: 78,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.24),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.storefront_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Role: $roleLabel',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Restaurant Operations Hub',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                email,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.14),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _HeroMetric(
                        label: 'Pending',
                        value: '$pendingOrders',
                      ),
                    ),
                    Container(
                      height: 42,
                      width: 1,
                      color: Colors.white.withOpacity(0.16),
                    ),
                    Expanded(
                      child: _HeroMetric(
                        label: 'Ready Pickup',
                        value: '$readyForPickup',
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
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;

  const _HeroMetric({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _OwnerActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final Color iconColor;
  final String badgeLabel;
  final VoidCallback? onTap;

  const _OwnerActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.iconColor,
    required this.badgeLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 58,
              width: 58,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: OwnerDashboardPage._deepGreen,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xfffbfdfb),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badgeLabel,
                          style: const TextStyle(
                            color: OwnerDashboardPage._primaryGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: OwnerDashboardPage._mutedText,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (onTap != null)
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: const Color(0xfff5faf7),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 20,
                  color: OwnerDashboardPage._deepGreen,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OwnerStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color tint;

  const _OwnerStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xffe2efe6)),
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
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(height: 18),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: OwnerDashboardPage._deepGreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: OwnerDashboardPage._mutedText,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _OwnerInsightCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_InsightRow> rows;

  const _OwnerInsightCard({
    required this.title,
    required this.icon,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xffe2efe6)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xfff97316).withOpacity(0.08),
            blurRadius: 20,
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
                  color: const Color(0xffffedd5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: const Color(0xffea580c)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: OwnerDashboardPage._deepGreen,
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
                        color: OwnerDashboardPage._mutedText,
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
                        color: OwnerDashboardPage._deepGreen,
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
