import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../provider/finance_setup_provider.dart';
import '../model/finance_item_model.dart';
import 'package:uuid/uuid.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';

class FinanceSetupScreen extends ConsumerStatefulWidget {
  const FinanceSetupScreen({super.key});

  @override
  ConsumerState<FinanceSetupScreen> createState() => _FinanceSetupScreenState();
}

class _FinanceSetupScreenState extends ConsumerState<FinanceSetupScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeSetupProvider);
    final notifier = ref.read(financeSetupProvider.notifier);

    final filteredIncome = state.incomeSources
        .where((e) => e.date.month == _selectedMonth.month && e.date.year == _selectedMonth.year)
        .toList();
    
    final filteredFixedCosts = state.fixedCosts
        .where((e) => e.date.month == _selectedMonth.month && e.date.year == _selectedMonth.year)
        .toList();

    final totalIncome = state.getTotalIncomeForMonth(_selectedMonth.month, _selectedMonth.year);
    final totalFixedCosts = state.getTotalFixedCostsForMonth(_selectedMonth.month, _selectedMonth.year);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finance Setup'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            _buildMonthPicker(context)
                .animate()
                .fade(duration: 600.ms)
                .slideY(begin: -0.2, end: 0),
            SizedBox(height: 24.h),
            _buildSection(
              context,
              title: 'Income Sources',
              items: filteredIncome,
              onAdd: () => _showAddItemDialog(context, 'Income', (name, amount) {
                notifier.addIncome(FinanceItemModel(
                  id: const Uuid().v4(),
                  name: name,
                  amount: amount,
                  date: _selectedMonth,
                ));
              }),
              onRemove: (id) => notifier.removeIncome(id),
              total: totalIncome,
            ).animate().fade(delay: 200.ms).slideX(begin: 0.1, end: 0),
            SizedBox(height: 24.h),
            _buildSection(
              context,
              title: 'Fixed Costs',
              items: filteredFixedCosts,
              onAdd: () => _showAddItemDialog(context, 'Fixed Cost', (name, amount) {
                notifier.addFixedCost(FinanceItemModel(
                  id: const Uuid().v4(),
                  name: name,
                  amount: amount,
                  date: _selectedMonth,
                ));
              }),
              onRemove: (id) => notifier.removeFixedCost(id),
              total: totalFixedCosts,
            ).animate().fade(delay: 400.ms).slideX(begin: 0.1, end: 0),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthPicker(BuildContext context) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];

    return Card(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(LucideIcons.chevronLeft),
              onPressed: () {
                setState(() {
                  _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
                });
              },
            ),
            Column(
              children: [
                Text(
                  months[_selectedMonth.month - 1],
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  _selectedMonth.year.toString(),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            IconButton(
              icon: const Icon(LucideIcons.chevronRight),
              onPressed: () {
                setState(() {
                  _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<FinanceItemModel> items,
    required VoidCallback onAdd,
    required Function(String) onRemove,
    required double total,
  }) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      'Total: ৳${total.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: onAdd,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
            const Divider(),
            if (items.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 20.h),
                child: Center(
                  child: Text(
                    'No items added yet',
                    style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.name),
                    subtitle: Text('৳${item.amount.toStringAsFixed(2)}'),
                    trailing: IconButton(
                      icon: const Icon(LucideIcons.trash2, size: 20),
                      onPressed: () => onRemove(item.id),
                      color: Colors.red.withAlpha(150),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showAddItemDialog(
    BuildContext context,
    String type,
    Function(String, double) onAdd,
  ) {
    final nameController = TextEditingController();
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add $type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name', hintText: 'e.g. Salary, Rent'),
              textCapitalization: TextCapitalization.words,
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(labelText: 'Amount', prefixText: '৳ '),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              final amount = double.tryParse(amountController.text) ?? 0;
              if (name.isNotEmpty && amount > 0) {
                onAdd(name, amount);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
