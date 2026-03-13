import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_management/core/service/cache/cache_service.dart';
import '../model/expense_model.dart';

class ExpenseState {
  final List<ExpenseModel> expenses;
  final List<String> categories;

  ExpenseState({
    required this.expenses,
    required this.categories,
  });

  ExpenseState copyWith({
    List<ExpenseModel>? expenses,
    List<String>? categories,
  }) {
    return ExpenseState(
      expenses: expenses ?? this.expenses,
      categories: categories ?? this.categories,
    );
  }
}

class ExpenseNotifier extends Notifier<ExpenseState> {
  static const List<String> defaultCategories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Entertainment',
    'Others',
  ];

  @override
  ExpenseState build() {
    final cacheService = ref.watch(cacheServiceProvider);
    
    final expensesJson = cacheService.get<String>(CacheKey.expenses);
    List<ExpenseModel> expenses = [];
    if (expensesJson != null) {
      final List<dynamic> decoded = jsonDecode(expensesJson);
      expenses = decoded.map((e) => ExpenseModel.fromJson(e)).toList();
    }

    final categoriesJson = cacheService.get<String>(CacheKey.expenseCategories);
    List<String> categories = defaultCategories;
    if (categoriesJson != null) {
      final List<dynamic> decoded = jsonDecode(categoriesJson);
      categories = decoded.map((e) => e.toString()).toList();
    }

    return ExpenseState(expenses: expenses, categories: categories);
  }

  Future<void> addExpense(ExpenseModel expense) async {
    final updatedExpenses = [expense, ...state.expenses];
    state = state.copyWith(expenses: updatedExpenses);
    await _saveExpenses(updatedExpenses);
  }

  Future<void> removeExpense(String id) async {
    final updatedExpenses = state.expenses.where((e) => e.id != id).toList();
    state = state.copyWith(expenses: updatedExpenses);
    await _saveExpenses(updatedExpenses);
  }

  Future<void> updateExpense(ExpenseModel updated) async {
    final updatedExpenses = state.expenses
        .map((e) => e.id == updated.id ? updated : e)
        .toList();
    state = state.copyWith(expenses: updatedExpenses);
    await _saveExpenses(updatedExpenses);
  }

  Future<void> _saveExpenses(List<ExpenseModel> expenses) async {
    final json = jsonEncode(expenses.map((e) => e.toJson()).toList());
    await ref.read(cacheServiceProvider).save<String>(CacheKey.expenses, json);
  }

  Future<void> addCategory(String category) async {
    if (state.categories.contains(category)) return;
    final updated = [...state.categories, category];
    state = state.copyWith(categories: updated);
    await _saveCategories(updated);
  }

  Future<void> removeCategory(String category) async {
    final updated = state.categories.where((e) => e != category).toList();
    state = state.copyWith(categories: updated);
    await _saveCategories(updated);
  }

  Future<void> _saveCategories(List<String> categories) async {
    final json = jsonEncode(categories);
    await ref.read(cacheServiceProvider).save<String>(CacheKey.expenseCategories, json);
  }

  double getTotalExpenseForDateRange(DateTime start, DateTime end) {
    return state.expenses
        .where((e) => e.date.isAfter(start) && e.date.isBefore(end))
        .fold(0, (sum, e) => sum + e.amount);
  }

  double get monthlyExpense {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    return getTotalExpenseForDateRange(start, end);
  }

  double get weeklyExpense {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: now.weekday - 1));
    final end = start.add(const Duration(days: 7));
    return getTotalExpenseForDateRange(start, end);
  }

  double get dailyExpense {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));
    return getTotalExpenseForDateRange(start, end);
  }
}

final expenseProvider = NotifierProvider<ExpenseNotifier, ExpenseState>(ExpenseNotifier.new);
