import 'package:flutter/material.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/core/order_model.dart';
import 'package:foodie/pages/assigned_deliveries.dart';
import 'package:foodie/pages/available_orders.dart';
import 'package:foodie/pages/login.dart';

class RiderDashboardPage extends StatelessWidget {
  static const Color _primaryGreen = Color(0xff2f8f67);
  static const Color _deepGreen = Color(0xff184c3a);
  static const Color _softGreen = Color(0xffeaf6ef);
  static const Color _mist = Color(0xfff7fbf8);
  static const Color _accentPink = Color(0xffe21b70);
  static const Color _mutedText = Color(0xff6b7280);
  static const double _earningPerDelivery =
      DatabaseHelper.deliveryChargePerOrder;

  const RiderDashboardPage({super.key});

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
                'name': 'Delivery Partner',
                'email': 'rider@foodie.app',
              };
        final roleLabel =
            data.length > 1 ? data[1] as String : 'Delivery Person';
        final orders =
            data.length > 2 ? data[2] as List<OrderModel> : <OrderModel>[];

        final availableOrders = orders
            .where(
              (order) =>
                  order.status == 'ready for pickup' &&
                  order.deliveryStatus == 'not assigned',
            )
            .toList();
        final assignedOrders = orders
            .where(
              (order) =>
                  order.deliveryStatus != 'not assigned' &&
                  order.deliveryStatus != 'delivered',
            )
            .toList();
        final deliveryHistory = orders
            .where((order) => order.deliveryStatus == 'delivered')
            .toList();
        final mockEarnings = deliveryHistory.length * _earningPerDelivery;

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
                          _RiderHeroCard(
                            name: profile['name'] ?? 'Delivery Partner',
                            email: profile['email'] ?? '',
                            roleLabel: roleLabel,
                            availableCount: availableOrders.length,
                            assignedCount: assignedOrders.length,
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
                                    availableOrders: availableOrders.length,
                                    assignedOrders: assignedOrders.length,
                                    deliveryHistory: deliveryHistory.length,
                                    mockEarnings: mockEarnings,
                                  ),
                                ),
                                const SizedBox(width: 22),
                                SizedBox(
                                  width: 320,
                                  child: _buildSidebar(
                                    email: profile['email'] ?? '',
                                    availableOrders: availableOrders.length,
                                    assignedOrders: assignedOrders.length,
                                    deliveryHistory: deliveryHistory.length,
                                    mockEarnings: mockEarnings,
                                  ),
                                ),
                              ],
                            )
                          else ...[
                            _buildMainContent(
                              context,
                              availableOrders: availableOrders.length,
                              assignedOrders: assignedOrders.length,
                              deliveryHistory: deliveryHistory.length,
                              mockEarnings: mockEarnings,
                            ),
                            const SizedBox(height: 18),
                            _buildSidebar(
                              email: profile['email'] ?? '',
                              availableOrders: availableOrders.length,
                              assignedOrders: assignedOrders.length,
                              deliveryHistory: deliveryHistory.length,
                              mockEarnings: mockEarnings,
                            ),
                          ],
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
    required int availableOrders,
    required int assignedOrders,
    required int deliveryHistory,
    required double mockEarnings,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'Delivery Overview',
          'Track pickup-ready orders, active routes, and completed trips in one place.',
        ),
        const SizedBox(height: 14),
        _buildStatsGrid(
          availableOrders: availableOrders,
          assignedOrders: assignedOrders,
          deliveryHistory: deliveryHistory,
          mockEarnings: mockEarnings,
        ),
        const SizedBox(height: 24),
        _buildSectionHeader(
          'Delivery Workspace',
          'Move between available orders and active deliveries with the same polished flow as the owner view.',
        ),
        const SizedBox(height: 14),
        _RiderActionTile(
          icon: Icons.assignment_outlined,
          title: 'Available Orders',
          subtitle: availableOrders == 0
              ? 'No pickup-ready orders are waiting right now.'
              : '$availableOrders order(s) are ready for pickup and can be accepted now.',
          accent: _softGreen,
          iconColor: _primaryGreen,
          badgeLabel: '$availableOrders ready',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AvailableOrdersPage(),
              ),
            );
          },
        ),
        _RiderActionTile(
          icon: Icons.delivery_dining_rounded,
          title: 'Assigned Deliveries',
          subtitle: assignedOrders == 0
              ? 'You do not have any active delivery route yet.'
              : '$assignedOrders delivery(s) are currently active and need rider updates.',
          accent: const Color(0xffedf8f1),
          iconColor: _deepGreen,
          badgeLabel: '$assignedOrders active',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AssignedDeliveriesPage(),
              ),
            );
          },
        ),
        _RiderActionTile(
          icon: Icons.route_rounded,
          title: 'Delivery History',
          subtitle: deliveryHistory == 0
              ? 'Completed trips will appear after your first successful delivery.'
              : '$deliveryHistory delivery(s) have already been completed successfully.',
          accent: const Color(0xfff3e8ff),
          iconColor: const Color(0xff7c3aed),
          badgeLabel: '$deliveryHistory done',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AssignedDeliveriesPage(),
              ),
            );
          },
        ),
        _RiderActionTile(
          icon: Icons.logout_rounded,
          title: 'Logout',
          subtitle: 'Sign out from the rider workspace securely.',
          accent: const Color(0xffffedf5),
          iconColor: _accentPink,
          badgeLabel: 'Exit',
          onTap: () => _logout(context),
        ),
        const SizedBox(height: 18),
        _buildSectionHeader(
          'Route Focus',
          'A quick pulse on what needs your attention right now.',
        ),
        const SizedBox(height: 12),
        _buildRouteFocusCard(
          availableOrders: availableOrders,
          assignedOrders: assignedOrders,
          deliveryHistory: deliveryHistory,
        ),
      ],
    );
  }

  Widget _buildSidebar({
    required String email,
    required int availableOrders,
    required int assignedOrders,
    required int deliveryHistory,
    required double mockEarnings,
  }) {
    return Column(
      children: [
        _RiderInsightCard(
          title: 'Rider Summary',
          icon: Icons.two_wheeler_rounded,
          rows: [
            _InsightRow('Rider email', email.isEmpty ? 'Not set' : email),
            _InsightRow('Available orders', '$availableOrders'),
            _InsightRow('Active route load', '$assignedOrders'),
          ],
        ),
        const SizedBox(height: 18),
        _RiderInsightCard(
          title: 'Trip Status',
          icon: Icons.local_shipping_outlined,
          rows: [
            _InsightRow('Completed trips', '$deliveryHistory'),
            _InsightRow(
                'Estimated earnings', '\$${mockEarnings.toStringAsFixed(0)}'),
            _InsightRow(
              'Delivery note',
              assignedOrders > 0
                  ? 'Active deliveries in progress'
                  : availableOrders > 0
                      ? 'New pickups are available'
                      : 'No urgent rider task',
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
    required int availableOrders,
    required int assignedOrders,
    required int deliveryHistory,
    required double mockEarnings,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _RiderStatCard(
                label: 'Available',
                value: '$availableOrders',
                icon: Icons.assignment_turned_in_outlined,
                iconColor: const Color(0xffd9480f),
                tint: const Color(0xffffedd5),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _RiderStatCard(
                label: 'Assigned',
                value: '$assignedOrders',
                icon: Icons.local_shipping_outlined,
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
              child: _RiderStatCard(
                label: 'History',
                value: '$deliveryHistory',
                icon: Icons.history_rounded,
                iconColor: const Color(0xff15803d),
                tint: const Color(0xffdcfce7),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _RiderStatCard(
                label: 'Earnings',
                value: '\$${mockEarnings.toStringAsFixed(0)}',
                icon: Icons.payments_outlined,
                iconColor: const Color(0xff0f766e),
                tint: const Color(0xffccfbf1),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRouteFocusCard({
    required int availableOrders,
    required int assignedOrders,
    required int deliveryHistory,
  }) {
    final focusLabel = assignedOrders > 0
        ? '$assignedOrders active delivery task(s) are currently on your route.'
        : availableOrders > 0
            ? '$availableOrders order(s) are ready for pickup and waiting for a rider.'
            : 'There are no urgent delivery tasks right now.';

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
                  Icons.navigation_rounded,
                  color: _primaryGreen,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Route Focus',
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
              _buildMiniChip('Available: $availableOrders'),
              _buildMiniChip('Active: $assignedOrders'),
              _buildMiniChip('Completed: $deliveryHistory'),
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

class _RiderHeroCard extends StatelessWidget {
  final String name;
  final String email;
  final String roleLabel;
  final int availableCount;
  final int assignedCount;

  const _RiderHeroCard({
    required this.name,
    required this.email,
    required this.roleLabel,
    required this.availableCount,
    required this.assignedCount,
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
            color: RiderDashboardPage._primaryGreen.withOpacity(0.18),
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
                      Icons.two_wheeler_rounded,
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
                'Delivery Operations Hub',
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
                        label: 'Available',
                        value: '$availableCount',
                      ),
                    ),
                    Container(
                      height: 42,
                      width: 1,
                      color: Colors.white.withOpacity(0.16),
                    ),
                    Expanded(
                      child: _HeroMetric(
                        label: 'Active Route',
                        value: '$assignedCount',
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

class _RiderActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final Color iconColor;
  final String badgeLabel;
  final VoidCallback? onTap;

  const _RiderActionTile({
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
                          color: RiderDashboardPage._deepGreen,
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
                            color: RiderDashboardPage._primaryGreen,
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
                      color: RiderDashboardPage._mutedText,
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
                  color: RiderDashboardPage._deepGreen,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RiderStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color tint;

  const _RiderStatCard({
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
              color: RiderDashboardPage._deepGreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: RiderDashboardPage._mutedText,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _RiderInsightCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_InsightRow> rows;

  const _RiderInsightCard({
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
                    color: RiderDashboardPage._deepGreen,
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
                        color: RiderDashboardPage._mutedText,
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
                        color: RiderDashboardPage._deepGreen,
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
