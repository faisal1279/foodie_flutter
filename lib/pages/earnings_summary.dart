import 'package:flutter/material.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/core/order_model.dart';

class EarningsSummaryPage extends StatelessWidget {
  static const Color _primaryGreen = Color(0xff2f8f67);
  static const Color _deepGreen = Color(0xff184c3a);
  static const Color _softGreen = Color(0xffeaf6ef);
  static const Color _mist = Color(0xfff7fbf8);
  static const Color _accentPink = Color(0xffe21b70);

  const EarningsSummaryPage({super.key});

  bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  DateTime _startOfWeek(DateTime date) {
    final weekday = date.weekday;
    return DateTime(date.year, date.month, date.day)
        .subtract(Duration(days: weekday - 1));
  }

  bool _isThisWeek(DateTime date, DateTime now) {
    final start = _startOfWeek(now);
    final end = start.add(const Duration(days: 7));
    return !date.isBefore(start) && date.isBefore(end);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mist,
      body: SafeArea(
        child: FutureBuilder<List<OrderModel>>(
          future: DatabaseHelper.instance.getAllOrders(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }

            final now = DateTime.now();
            final allOrders = snapshot.data ?? [];
            final completedOrders = allOrders
                .where((order) => order.status == 'delivered')
                .toList();

            final totalEarnings = completedOrders.fold<double>(
              0,
              (sum, order) => sum + order.subtotal,
            );
            final todayEarnings = completedOrders
                .where((order) => _isSameDay(order.orderedAt, now))
                .fold<double>(0, (sum, order) => sum + order.subtotal);
            final weekEarnings = completedOrders
                .where((order) => _isThisWeek(order.orderedAt, now))
                .fold<double>(0, (sum, order) => sum + order.subtotal);

            return LayoutBuilder(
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
                          _buildHeroCard(
                            totalEarnings: totalEarnings,
                            deliveredCount: completedOrders.length,
                          ),
                          const SizedBox(height: 22),
                          _buildSectionHeader(
                            'Revenue Overview',
                            'Track recent earnings and delivery completion performance.',
                          ),
                          const SizedBox(height: 14),
                          _buildStatsGrid(
                            todayEarnings: todayEarnings,
                            weekEarnings: weekEarnings,
                            totalOrders: allOrders.length,
                            deliveredOrders: completedOrders.length,
                          ),
                          const SizedBox(height: 24),
                          _buildSectionHeader(
                            'Recent Paid Orders',
                            'Delivered orders contribute directly to your local revenue summary.',
                          ),
                          const SizedBox(height: 14),
                          if (completedOrders.isEmpty)
                            _buildEmptyState()
                          else
                            ...completedOrders.take(8).map(
                                  (order) => Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: _buildOrderCard(order),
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
        ),
      ),
    );
  }

  Widget _buildHeroCard({
    required double totalEarnings,
    required int deliveredCount,
  }) {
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
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.payments_rounded, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Completed orders revenue',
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
                'Revenue performance at a glance',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '$deliveredCount delivered order(s) are contributing to the earnings summary right now.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.84),
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(
                      text: '\$',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextSpan(
                      text: totalEarnings.toStringAsFixed(0),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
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

  Widget _buildStatsGrid({
    required double todayEarnings,
    required double weekEarnings,
    required int totalOrders,
    required int deliveredOrders,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                label: 'Today',
                value: '\$${todayEarnings.toStringAsFixed(0)}',
                icon: Icons.today_rounded,
                tint: _softGreen,
                iconColor: _primaryGreen,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                label: 'This Week',
                value: '\$${weekEarnings.toStringAsFixed(0)}',
                icon: Icons.date_range_rounded,
                tint: const Color(0xffeef4ff),
                iconColor: const Color(0xff2563eb),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                label: 'Total Orders',
                value: '$totalOrders',
                icon: Icons.receipt_long_rounded,
                tint: const Color(0xfffff4df),
                iconColor: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                label: 'Delivered',
                value: '$deliveredOrders',
                icon: Icons.verified_rounded,
                tint: const Color(0xffffedf5),
                iconColor: _accentPink,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
      child: const Column(
        children: [
          Icon(
            Icons.payments_outlined,
            size: 52,
            color: _primaryGreen,
          ),
          SizedBox(height: 14),
          Text(
            'No delivered orders yet',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _deepGreen,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Earnings will appear here once customer orders are delivered successfully.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xff6b7280),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: _softGreen,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.payments_outlined,
              color: _primaryGreen,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order #${order.id ?? '-'}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: _deepGreen,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${order.items.length} item(s) | ${_formatDate(order.orderedAt)}',
                  style: const TextStyle(
                    color: Color(0xff6b7280),
                    fontSize: 13,
                  ),
                ),
              ],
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
                  text: order.subtotal.toStringAsFixed(0),
                  style: const TextStyle(
                    color: _deepGreen,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final year = dateTime.year;
    return '$day/$month/$year';
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color tint;
  final Color iconColor;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.tint,
    required this.iconColor,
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
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44,
            width: 44,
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
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: EarningsSummaryPage._deepGreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xff6b7280),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
