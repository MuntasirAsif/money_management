import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../../../core/routes/route_const.dart';
import '../provider/dashboard_provider.dart';
import '../../../core/theme/theme.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(dashboardProvider);

    return Scaffold(
      //appBar: AppBar(title: const Text('Dashboard')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, data),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLimitCards(data)
                      .animate()
                      .fade(delay: 200.ms, duration: 600.ms)
                      .slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 24),
                  _buildSummaryCard(context, data)
                      .animate()
                      .fade(delay: 400.ms, duration: 600.ms)
                      .slideY(begin: 0.2, end: 0),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, DashboardData data) {
    return Stack(
      children: [
        CustomPaint(
          size: Size(double.infinity, 250.h),
          painter: _HeaderPainter(color: Theme.of(context).colorScheme.primary),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back,',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ).animate().fade(duration: 600.ms).slideX(begin: -0.2, end: 0),
                const SizedBox(height: 8),
                const Text(
                      'Your Finance Overview',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                    .animate()
                    .fade(delay: 200.ms, duration: 600.ms)
                    .slideX(begin: -0.2, end: 0),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Balance',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '৳${data.remainingBalance.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        )
                        .animate()
                        .fade(delay: 400.ms, duration: 600.ms)
                        .scale(alignment: Alignment.centerLeft),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        LucideIcons.wallet,
                        color: Colors.white,
                        size: 32,
                      ),
                    ).animate().fade(delay: 600.ms).scale(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLimitCards(DashboardData data) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _LimitCard(
                title: 'Daily Limit',
                current: data.currentDailyExpense,
                limit: data.dailyExpenseLimit,
                color: Colors.blue,
                resetsIn: _getResetText('daily'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _LimitCard(
                title: 'Weekly Limit',
                current: data.currentWeeklyExpense,
                limit: data.weeklyExpenseLimit,
                color: Colors.orange,
                resetsIn: _getResetText('weekly'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _LimitCard(
          title: 'Monthly Limit',
          current: data.currentMonthlyExpense,
          limit: data.monthlyExpenseLimit,
          color: Colors.purple,
          resetsIn: _getResetText('monthly'),
          isFullWidth: true,
        ),
      ],
    );
  }

  Widget _buildSummaryCard(BuildContext context, DashboardData data) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Financial Summary',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _SummaryRow(
              label: 'Total Income',
              value: data.totalMonthlyIncome,
              color: Colors.green,
            ),
            _SummaryRow(
              label: 'Fixed Costs',
              value: data.totalFixedCosts,
              color: Colors.redAccent,
            ),
            _SummaryRow(
              label: 'Current Month Cost',
              value: data.currentMonthlyExpense,
              color: Colors.blue,
            ),
            const Divider(),
            _SummaryRow(
              label: 'Remaining Balance',
              value: data.remainingBalance,
              color: context.color.primary,
              isBold: true,
            ),
            _SummaryRow(
              label: 'Savings Terget',
              value: data.monthlySavingTarget,
              color: Colors.amber,
            ),
            Divider(),
            _SummaryRow(
              label: 'Neet Amount',
              value: (data.remainingBalance - data.monthlySavingTarget),
              color: (data.remainingBalance - data.monthlySavingTarget) > 0
                  ? context.color.success
                  : Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  String _getResetText(String type) {
    final now = DateTime.now();
    late DateTime end;
    if (type == 'daily') {
      end = DateTime(now.year, now.month, now.day + 1);
    } else if (type == 'weekly') {
      end = DateTime(now.year, now.month, now.day + (8 - now.weekday));
    } else {
      end = DateTime(now.year, now.month + 1, 1);
    }
    
    final diff = end.difference(now);
    if (diff.inDays > 0) {
      return 'Resets in ${diff.inDays} ${diff.inDays == 1 ? 'day' : 'days'}';
    }
    if (diff.inHours > 0) {
      return 'Resets in ${diff.inHours} ${diff.inHours == 1 ? 'hr' : 'hrs'}';
    }
    return 'Resets in ${diff.inMinutes} ${diff.inMinutes == 1 ? 'min' : 'mins'}';
  }

  Widget buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              // We'll let the user use the tab bar for now or we could implement a tab switcher
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Expense'),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => context.push(RouteConst.savingGoal),
            icon: const Icon(Icons.track_changes),
            label: const Text('Savings Goal'),
          ),
        ),
      ],
    );
  }
}

class _LimitCard extends StatelessWidget {
  final String title;
  final double current;
  final double limit;
  final Color color;
  final String resetsIn;
  final bool isFullWidth;

  const _LimitCard({
    required this.title,
    required this.current,
    required this.limit,
    required this.color,
    required this.resetsIn,
    this.isFullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = limit > 0 ? (current / limit).clamp(0.0, 1.0) : 0.0;
    final statusColor = _getStatusColor(percentage);

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            SizedBox(
              height: isFullWidth ? 120 : 80,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 0,
                  centerSpaceRadius: isFullWidth ? 40 : 25,
                  sections: [
                    PieChartSectionData(
                      color: statusColor,
                      value: current,
                      title: '',
                      radius: 12,
                    ),
                    PieChartSectionData(
                      color: Colors.grey.withValues(alpha: 0.1),
                      value: (limit - current).clamp(0, double.infinity),
                      title: '',
                      radius: 12,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '৳${current.toStringAsFixed(0)} / ৳${limit.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              resetsIn,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(double percentage) {
    if (percentage >= 1.0) return Colors.red;
    if (percentage >= 0.8) return Colors.orange;
    return Colors.green;
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.color,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(
            '৳${value.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: color,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderPainter extends CustomPainter {
  final Color color;

  _HeaderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height - 40,
    );
    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
