import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/expense_provider.dart';
import '../model/expense_model.dart';
import 'package:uuid/uuid.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ExpenseListScreen extends ConsumerStatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  ConsumerState<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends ConsumerState<ExpenseListScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(expenseProvider);
    final notifier = ref.read(expenseProvider.notifier);

    // Group expenses by date (day only)
    final Map<String, List<ExpenseModel>> grouped = {};
    for (final expense in state.expenses) {
      final key =
          '${expense.date.year}-${expense.date.month.toString().padLeft(2, '0')}-${expense.date.day.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => []).add(expense);
    }
    // Newest first
    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Expenses'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.tags),
            onPressed: () =>
                _showCategoryManager(context, state.categories, notifier),
          ),
        ],
      ),
      body: state.expenses.isEmpty
          ? _buildEmptyState(context, state.categories, notifier)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: sortedKeys.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final dateKey = sortedKeys[index];
                final dayExpenses = grouped[dateKey]!;
                final dayTotal = dayExpenses.fold(
                  0.0,
                  (sum, e) => sum + e.amount,
                );
                return _DayCard(
                  dateKey: dateKey,
                  expenses: dayExpenses,
                  dayTotal: dayTotal,
                  onEdit: (e) => _showEditExpenseDialog(
                    context,
                    e,
                    state.categories,
                    notifier,
                  ),
                  onDelete: (e) => _showDeleteConfirm(context, e, notifier),
                  getCategoryIcon: _getCategoryIcon,
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            _showAddExpenseDialog(context, state.categories, notifier),
        child: const Icon(LucideIcons.plus),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    List<String> categories,
    ExpenseNotifier notifier,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            LucideIcons.receipt,
            size: 64,
            color: Colors.grey.withValues(alpha: 0.4),
          ).animate().fade().scale(),
          const SizedBox(height: 16),
          const Text(
            'No expenses recorded yet',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ).animate().fade(delay: 200.ms),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () =>
                _showAddExpenseDialog(context, categories, notifier),
            icon: const Icon(LucideIcons.plus),
            label: const Text('Add Your First Expense'),
          ),
        ],
      ),
    );
  }

  // ─── Add Dialog ─────────────────────────────────────────────────────────────

  void _showAddExpenseDialog(
    BuildContext context,
    List<String> categories,
    ExpenseNotifier notifier,
  ) {
    _showExpenseDialog(
      context: context,
      categories: categories,
      onSave: (category, amount, note, date) {
        notifier.addExpense(
          ExpenseModel(
            id: const Uuid().v4(),
            category: category,
            amount: amount,
            note: note,
            date: date,
          ),
        );
      },
    );
  }

  // ─── Edit Dialog ─────────────────────────────────────────────────────────────

  void _showEditExpenseDialog(
    BuildContext context,
    ExpenseModel existing,
    List<String> categories,
    ExpenseNotifier notifier,
  ) {
    _showExpenseDialog(
      context: context,
      categories: categories,
      initialCategory: existing.category,
      initialAmount: existing.amount.toString(),
      initialNote: existing.note ?? '',
      initialDate: existing.date,
      title: 'Edit Expense',
      saveLabel: 'Save',
      onSave: (category, amount, note, date) {
        notifier.updateExpense(
          existing.copyWith(
            category: category,
            amount: amount,
            note: note,
            date: date,
          ),
        );
      },
    );
  }

  // ─── Shared Dialog ────────────────────────────────────────────────────────────

  void _showExpenseDialog({
    required BuildContext context,
    required List<String> categories,
    required void Function(String, double, String, DateTime) onSave,
    String? initialCategory,
    String initialAmount = '',
    String initialNote = '',
    DateTime? initialDate,
    String title = 'Add Expense',
    String saveLabel = 'Add',
  }) {
    final amountController = TextEditingController(text: initialAmount);
    final noteController = TextEditingController(text: initialNote);
    String? selectedCategory =
        initialCategory ?? (categories.isNotEmpty ? categories.first : null);
    DateTime selectedDate = initialDate ?? DateTime.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (categories.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: categories.contains(selectedCategory)
                        ? selectedCategory
                        : categories.first,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) =>
                        setDialogState(() => selectedCategory = val),
                  )
                else
                  const Text(
                    'Please add a category first',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: amountController,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '৳ ',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(labelText: 'Note'),
                  textCapitalization: TextCapitalization.sentences,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Date'),
                  subtitle: Text(selectedDate.toString().split(' ')[0]),
                  trailing: const Icon(LucideIcons.calendar),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (date != null) {
                      setDialogState(() => selectedDate = date);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: categories.isEmpty
                  ? null
                  : () {
                      final amount =
                          double.tryParse(amountController.text) ?? 0;
                      if (amount > 0 && selectedCategory != null) {
                        onSave(
                          selectedCategory!,
                          amount,
                          noteController.text.trim(),
                          selectedDate,
                        );
                        Navigator.pop(context);
                      }
                    },
              child: Text(saveLabel),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Delete Confirm ───────────────────────────────────────────────────────────

  void _showDeleteConfirm(
    BuildContext context,
    ExpenseModel expense,
    ExpenseNotifier notifier,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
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

  // ─── Category Manager ─────────────────────────────────────────────────────────

  void _showCategoryManager(
    BuildContext context,
    List<String> categories,
    ExpenseNotifier notifier,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Manage Categories',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _AddCategoryField(onAdd: notifier.addCategory),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 300),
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
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return LucideIcons.utensils;
      case 'transport':
        return LucideIcons.bus;
      case 'shopping':
        return LucideIcons.shoppingBag;
      case 'bills':
        return LucideIcons.receipt;
      case 'entertainment':
        return LucideIcons.film;
      default:
        return LucideIcons.moreHorizontal;
    }
  }
}

// ─── Day Card ──────────────────────────────────────────────────────────────────

class _DayCard extends StatelessWidget {
  final String dateKey;
  final List<ExpenseModel> expenses;
  final double dayTotal;
  final void Function(ExpenseModel) onEdit;
  final void Function(ExpenseModel) onDelete;
  final IconData Function(String) getCategoryIcon;

  const _DayCard({
    required this.dateKey,
    required this.expenses,
    required this.dayTotal,
    required this.onEdit,
    required this.onDelete,
    required this.getCategoryIcon,
  });

  String _formatDate(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return key;
    final dt = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    if (dt == today) return 'Today, ${_dayStr(dt)}';
    if (dt == yesterday) return 'Yesterday, ${_dayStr(dt)}';
    return _dayStr(dt);
  }

  String _dayStr(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Day header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      LucideIcons.calendarDays,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatDate(dateKey),
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '৳${dayTotal.toStringAsFixed(0)}',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onErrorContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            // Expense rows
            ...expenses.map((expense) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        getCategoryIcon(expense.category),
                        size: 16,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            expense.category,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (expense.note != null && expense.note!.isNotEmpty)
                            Text(
                              expense.note!,
                              style: textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '৳${expense.amount.toStringAsFixed(0)}',
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.error,
                      ),
                    ),
                    // Edit button
                    IconButton(
                      icon: const Icon(
                        LucideIcons.pencil,
                        size: 16,
                        color: Colors.blueGrey,
                      ),
                      onPressed: () => onEdit(expense),
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    // Delete button
                    IconButton(
                      icon: const Icon(
                        LucideIcons.trash2,
                        size: 16,
                        color: Colors.redAccent,
                      ),
                      onPressed: () => onDelete(expense),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ─── Add Category Field ──────────────────────────────────────────────────────

class _AddCategoryField extends StatefulWidget {
  final Function(String) onAdd;
  const _AddCategoryField({required this.onAdd});

  @override
  State<_AddCategoryField> createState() => _AddCategoryFieldState();
}

class _AddCategoryFieldState extends State<_AddCategoryField> {
  final _controller = TextEditingController();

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
