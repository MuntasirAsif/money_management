import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/saving_goal_provider.dart';
import '../model/saving_goal_model.dart';
import 'package:uuid/uuid.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SavingGoalScreen extends ConsumerWidget {
  const SavingGoalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(savingGoalProvider);
    final notifier = ref.read(savingGoalProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yearly Saving Targets'),
      ),
      body: Column(
        children: [
          Expanded(
            child: state.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.target, size: 64.0, color: Colors.grey.withValues(alpha: 0.5))
                            .animate()
                            .fade()
                            .scale(),
                        const SizedBox(height: 16.0),
                        const Text('No savings goals yet', style: TextStyle(color: Colors.grey, fontSize: 16.0))
                            .animate()
                            .fade(delay: 200.ms),
                        const SizedBox(height: 24.0),
                        ElevatedButton.icon(
                          onPressed: () => _showAddGoalDialog(context, notifier),
                          icon: const Icon(LucideIcons.plus),
                          label: const Text('Add Your First Goal'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: state.length,
                    itemBuilder: (context, index) {
                      if (index < 0 || index >= state.length) return const SizedBox.shrink();
                      final goal = state[index];
                      return _GoalCard(goal: goal, notifier: notifier)
                          .animate()
                          .fade(duration: 500.ms)
                          .slideY(begin: 0.1, end: 0, delay: (index * 100).ms);
                    },
                  ),
          ),
          if (state.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showAddGoalDialog(context, notifier),
                  icon: const Icon(LucideIcons.plus),
                  label: const Text('Add New Goal'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showAddGoalDialog(BuildContext context, SavingGoalNotifier notifier) {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    DateTime selectedDate = DateTime(DateTime.now().year, 12, 31);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add New Goal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Goal Name', hintText: 'e.g. New Car'),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 16.0),
                TextField(
                  controller: amountController,
                  decoration: const InputDecoration(labelText: 'Target Amount', prefixText: '৳ '),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 16.0),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Target Date'),
                  subtitle: Text(selectedDate.toString().split(' ')[0]),
                  trailing: const Icon(LucideIcons.calendar),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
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
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final amount = double.tryParse(amountController.text) ?? 0;
                if (name.isNotEmpty && amount > 0) {
                  notifier.addGoal(SavingGoalModel(
                    id: const Uuid().v4(),
                    targetName: name,
                    targetAmount: amount,
                    deadline: selectedDate,
                    currentSavings: 0,
                  ));
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final SavingGoalModel goal;
  final SavingGoalNotifier notifier;

  const _GoalCard({required this.goal, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    final double amount = goal.targetAmount;
    final double savings = goal.currentSavings;
    final progress = amount > 0 ? (savings / amount).clamp(0.0, 1.0) : 0.0;
    final remaining = (amount - savings).clamp(0.0, double.infinity);
    
    final now = DateTime.now();
    final months = ((goal.deadline.year - now.year) * 12) + goal.deadline.month - now.month;
    final monthlyRequired = months > 0 ? remaining / months : remaining;

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    goal.targetName,
                    style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold) ?? 
                           const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
                IconButton(
                  icon: const Icon(LucideIcons.trash2, color: Colors.red),
                  onPressed: () => notifier.removeGoal(goal.id),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Target: ৳${amount.toStringAsFixed(0)}'),
                Text('Saved: ৳${savings.toStringAsFixed(0)}'),
              ],
            ),
            const SizedBox(height: 12.0),
            LinearProgressIndicator(
              value: progress,
              minHeight: 8.0,
              borderRadius: BorderRadius.circular(4.0),
              backgroundColor: Colors.grey.withValues(alpha: 0.2),
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                const Icon(LucideIcons.calendarDays, size: 16),
                const SizedBox(width: 4.0),
                Text(
                  'Deadline: ${goal.deadline.toIso8601String().split('T')[0]}',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Monthly Target', style: textTheme.bodySmall),
                    Text(
                      '৳${monthlyRequired.toStringAsFixed(2)}',
                      style: textTheme.titleMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ) ?? 
                          TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () => _showUpdateSavingsDialog(context, goal, notifier),
                  child: const Text('Update Savings'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdateSavingsDialog(BuildContext context, SavingGoalModel goal, SavingGoalNotifier notifier) {
    final controller = TextEditingController(text: goal.currentSavings.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update Savings for ${goal.targetName}'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Current Total Savings', prefixText: '৳ '),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text) ?? 0.0;
              notifier.updateGoal(goal.copyWith(currentSavings: val));
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
