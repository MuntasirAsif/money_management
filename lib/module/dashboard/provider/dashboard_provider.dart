import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../finance_setup/provider/finance_setup_provider.dart';
import '../../saving_goal/provider/saving_goal_provider.dart';
import '../../expense/provider/expense_provider.dart';

class DashboardData {
  final double totalMonthlyIncome;
  final double totalFixedCosts;
  final double monthlySavingTarget;
  final double monthlyExpenseLimit;
  final double weeklyExpenseLimit;
  final double dailyExpenseLimit;
  final double currentMonthlyExpense;
  final double currentWeeklyExpense;
  final double currentDailyExpense;
  final double remainingBalance;

  DashboardData({
    required this.totalMonthlyIncome,
    required this.totalFixedCosts,
    required this.monthlySavingTarget,
    required this.monthlyExpenseLimit,
    required this.weeklyExpenseLimit,
    required this.dailyExpenseLimit,
    required this.currentMonthlyExpense,
    required this.currentWeeklyExpense,
    required this.currentDailyExpense,
    required this.remainingBalance,
  });
}

final dashboardProvider = Provider<DashboardData>((ref) {
  ref.watch(financeSetupProvider);
  ref.watch(savingGoalProvider);
  ref.watch(expenseProvider);
  
  final financeSetup = ref.read(financeSetupProvider);
  final expenseNotifier = ref.read(expenseProvider.notifier);
  final savingGoalNotifier = ref.read(savingGoalProvider.notifier);

  final totalMonthlyIncome = financeSetup.totalMonthlyIncome;
  final totalFixedCosts = financeSetup.totalFixedCosts;
  final monthlySavingTarget = savingGoalNotifier.totalMonthlySavingRequired;

  final currentMonthlyExpense = expenseNotifier.monthlyExpense;
  final currentWeeklyExpense = expenseNotifier.weeklyExpense;
  final currentDailyExpense = expenseNotifier.dailyExpense;

  // Monthly Expense Limit = Total Income - Total Fixed Costs - Monthly Saving Target
  final monthlyExpenseLimit = totalMonthlyIncome - totalFixedCosts - monthlySavingTarget;
  
  final monthlyAvailableLimit = monthlyExpenseLimit - currentMonthlyExpense;
  final weeklyExpenseLimit = monthlyAvailableLimit > 0 ? monthlyAvailableLimit / 4 : 0.0;
  
  final weeklyAvailableLimit = weeklyExpenseLimit - currentWeeklyExpense;
  final dailyExpenseLimit = weeklyAvailableLimit > 0 ? weeklyAvailableLimit / 7 : 0.0;

  final remainingBalance = totalMonthlyIncome - currentMonthlyExpense - totalFixedCosts;

  return DashboardData(
    totalMonthlyIncome: totalMonthlyIncome,
    totalFixedCosts: totalFixedCosts,
    monthlySavingTarget: monthlySavingTarget,
    monthlyExpenseLimit: monthlyExpenseLimit,
    weeklyExpenseLimit: weeklyExpenseLimit,
    dailyExpenseLimit: dailyExpenseLimit,
    currentMonthlyExpense: currentMonthlyExpense,
    currentWeeklyExpense: currentWeeklyExpense,
    currentDailyExpense: currentDailyExpense,
    remainingBalance: remainingBalance,
  );
});
