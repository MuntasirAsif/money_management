import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../provider/expense_provider.dart';
import '../model/expense_model.dart';
import 'package:uuid/uuid.dart';
import 'package:lucide_icons/lucide_icons.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String? _selectedCategory;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(expenseProvider);
    final notifier = ref.read(expenseProvider.notifier);

    // Default to the first category if none selected or if selected is no longer in the list
    if (_selectedCategory == null || !state.categories.contains(_selectedCategory)) {
      if (state.categories.isNotEmpty) {
        _selectedCategory = state.categories.first;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Expense'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.tags),
            onPressed: () => _showCategoryManager(context, state.categories, notifier),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    if (state.categories.isNotEmpty)
                      DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: const InputDecoration(labelText: 'Category'),
                        items: state.categories.map((c) {
                          return DropdownMenuItem(value: c, child: Text(c));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedCategory = val);
                        },
                      )
                    else
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        child: Text(
                          'Please add a category first',
                          style: TextStyle(color: Colors.red, fontSize: 12.sp),
                        ),
                      ),
                    TextField(
                      controller: _amountController,
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        prefixText: '৳ ',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    TextField(
                      controller: _noteController,
                      decoration: const InputDecoration(labelText: 'Note (Optional)'),
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    SizedBox(height: 20.h),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: state.categories.isEmpty
                            ? null
                            : () {
                                final amount = double.tryParse(_amountController.text) ?? 0;
                                if (amount > 0 && _selectedCategory != null) {
                                  notifier.addExpense(ExpenseModel(
                                    id: const Uuid().v4(),
                                    category: _selectedCategory!,
                                    amount: amount,
                                    note: _noteController.text.trim(),
                                    date: DateTime.now(),
                                  ));
                                  _amountController.clear();
                                  _noteController.clear();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Expense Added')),
                                  );
                                }
                              },
                        child: const Text('Add Expense'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: state.expenses.length,
              itemBuilder: (context, index) {
                final expense = state.expenses[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: Icon(
                      _getCategoryIcon(expense.category),
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                  title: Text(expense.category),
                  subtitle: Text(expense.note ?? ''),
                  trailing: Text(
                    '৳${expense.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 16.sp,
                    ),
                  ),
                  onLongPress: () => _showDeleteConfirm(context, expense, notifier),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirm(BuildContext context, ExpenseModel expense, ExpenseNotifier notifier) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              notifier.removeExpense(expense.id);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showCategoryManager(BuildContext context, List<String> categories, ExpenseNotifier notifier) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16.w,
          right: 16.w,
          top: 16.w,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Manage Categories', style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 16.h),
            _AddCategoryField(onAdd: notifier.addCategory),
            SizedBox(height: 16.h),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 300.h),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  return ListTile(
                    title: Text(cat),
                    trailing: IconButton(
                      icon: const Icon(LucideIcons.trash2, color: Colors.red),
                      onPressed: () => notifier.removeCategory(cat),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food': return LucideIcons.utensils;
      case 'transport': return LucideIcons.bus;
      case 'shopping': return LucideIcons.shoppingBag;
      case 'bills': return LucideIcons.receipt;
      case 'entertainment': return LucideIcons.film;
      case 'health': return LucideIcons.heartPulse;
      case 'education': return LucideIcons.graduationCap;
      default: return LucideIcons.moreHorizontal;
    }
  }
}

class _AddCategoryField extends StatefulWidget {
  final Function(String) onAdd;
  const _AddCategoryField({required this.onAdd});

  @override
  State<_AddCategoryField> createState() => _AddCategoryFieldState();
}

class _AddCategoryFieldState extends State<_AddCategoryField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: 'New category name',
              isDense: true,
            ),
            textCapitalization: TextCapitalization.words,
          ),
        ),
        IconButton(
          onPressed: () {
            final name = _controller.text.trim();
            if (name.isNotEmpty) {
              widget.onAdd(name);
              _controller.clear();
            }
          },
          icon: const Icon(LucideIcons.plus),
        ),
      ],
    );
  }
}
