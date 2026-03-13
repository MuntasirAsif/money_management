import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../provider/summary_provider.dart';
import '../model/monthly_summary_model.dart';

class MonthlySummaryScreen extends ConsumerWidget {
  const MonthlySummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaries = ref.watch(monthlySummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Summary')),
      body: summaries.isEmpty
          ? _buildEmptyState()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: summaries.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                return _MonthlySummaryCard(summary: summaries[index]);
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.barChart3, size: 64, color: Colors.grey.withAlpha(100)),
          const SizedBox(height: 16),
          const Text('No data recorded yet', style: TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }
}

class _MonthlySummaryCard extends StatelessWidget {
  final MonthlySummaryModel summary;

  const _MonthlySummaryCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final monthName = _getMonthName(summary.month);
    
    // Status colors
    final isPositiveBalance = summary.remainingBalance >= 0;
    final balanceColor = isPositiveBalance ? Colors.green : Colors.red;
    final targetColor = summary.metSavingsTarget ? Colors.green : Colors.orange;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$monthName ${summary.year}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: targetColor.withAlpha(30),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: targetColor.withAlpha(100)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        summary.metSavingsTarget ? LucideIcons.checkCircle2 : LucideIcons.alertCircle,
                        size: 16,
                        color: targetColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        summary.metSavingsTarget ? 'Target Met' : 'Missing Target',
                        style: TextStyle(
                          color: targetColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            
            // Stats Grid
            Row(
              children: [
                Expanded(
                  child: _StatColumn(
                    label: 'Income',
                    amount: summary.totalIncome,
                    icon: LucideIcons.arrowDownLeft,
                    color: Colors.green,
                  ),
                ),
                Expanded(
                  child: _StatColumn(
                    label: 'Expenses',
                    amount: summary.totalExpense,
                    icon: LucideIcons.arrowUpRight,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                 Expanded(
                  child: _StatColumn(
                    label: 'Fixed Costs',
                    amount: summary.totalFixedCosts,
                    icon: LucideIcons.lock,
                    color: Colors.blueGrey,
                  ),
                ),
                Expanded(
                  child: _StatColumn(
                    label: 'Remaining',
                    amount: summary.remainingBalance,
                    icon: LucideIcons.wallet,
                    color: balanceColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Mini Chart representing income vs expense
            _buildMiniBarChart(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniBarChart(BuildContext context) {
    if (summary.totalIncome == 0 && summary.totalExpense == 0) return const SizedBox.shrink();
    
    // Calculate percentages for a stacked bar visualization
    final total = summary.totalIncome > 0 ? summary.totalIncome : 1.0;
    
    // Prevent rendering issues with negative percentages if costs > income
    final expensePct = (summary.totalExpense / total).clamp(0.0, 1.0);
    final fixedPct = (summary.totalFixedCosts / total).clamp(0.0, 1.0 - expensePct);
    final remainingPct = (1.0 - expensePct - fixedPct).clamp(0.0, 1.0);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Income Distribution',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 12,
            width: double.infinity,
            child: Row(
              children: [
                if (expensePct > 0)
                  Expanded(
                    flex: (expensePct * 100).toInt(),
                    child: Container(color: Colors.red),
                  ),
                if (fixedPct > 0)
                  Expanded(
                    flex: (fixedPct * 100).toInt(),
                    child: Container(color: Colors.blueGrey),
                  ),
                if (remainingPct > 0)
                  Expanded(
                    flex: (remainingPct * 100).toInt(),
                    child: Container(color: Colors.green),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    if (month < 1 || month > 12) return '';
    return months[month - 1];
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final double amount;
  final IconData icon;
  final Color color;

  const _StatColumn({
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '৳${amount.toStringAsFixed(0)}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
