import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/monthly_summary_model.dart';
import '../../expense/provider/expense_provider.dart';
import '../../finance_setup/provider/finance_setup_provider.dart';
import '../../saving_goal/provider/saving_goal_provider.dart';

final monthlySummaryProvider = Provider<List<MonthlySummaryModel>>((ref) {
  final expenseState = ref.watch(expenseProvider);
  final financeState = ref.watch(financeSetupProvider);
  final savingGoalNotifier = ref.watch(savingGoalProvider.notifier);
  
  // Create a map to group data by "YYYY-MM"
  final Map<String, MonthlySummaryModel> summaries = {};

  // 1. Process Expenses
  for (final expense in expenseState.expenses) {
    final year = expense.date.year;
    final month = expense.date.month;
    final key = '$year-$month';
    
    if (!summaries.containsKey(key)) {
      summaries[key] = MonthlySummaryModel(
        year: year,
        month: month,
      );
    }
    
    summaries[key] = summaries[key]!.copyWith(
      totalExpense: summaries[key]!.totalExpense + expense.amount,
    );
  }

  // 2. Add income/costs/goals to existing months 
  final double currentSavingTarget = savingGoalNotifier.totalMonthlySavingRequired;

  final updatedSummaries = summaries.map((key, summary) {
    final income = financeState.getTotalIncomeForMonth(summary.month, summary.year);
    final fixedCosts = financeState.getTotalFixedCostsForMonth(summary.month, summary.year);
    
    return MapEntry(
      key, 
      summary.copyWith(
        totalIncome: income,
        totalFixedCosts: fixedCosts,
        savingsTarget: currentSavingTarget,
      )
    );
  });

  // Convert to list and sort by newest first
  final list = updatedSummaries.values.toList();
  list.sort((a, b) {
    if (a.year != b.year) return b.year.compareTo(a.year);
    return b.month.compareTo(a.month);
  });
  
  return list;
});
