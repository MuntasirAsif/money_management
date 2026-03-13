import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_management/core/service/cache/cache_service.dart';
import '../model/finance_item_model.dart';

class FinanceSetupState {
  final List<FinanceItemModel> incomeSources;
  final List<FinanceItemModel> fixedCosts;

  FinanceSetupState({
    required this.incomeSources,
    required this.fixedCosts,
  });

  FinanceSetupState copyWith({
    List<FinanceItemModel>? incomeSources,
    List<FinanceItemModel>? fixedCosts,
  }) {
    return FinanceSetupState(
      incomeSources: incomeSources ?? this.incomeSources,
      fixedCosts: fixedCosts ?? this.fixedCosts,
    );
  }

  double getTotalIncomeForMonth(int month, int year) {
    return incomeSources
        .where((e) => e.date.month == month && e.date.year == year)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double getTotalFixedCostsForMonth(int month, int year) {
    return fixedCosts
        .where((e) => e.date.month == month && e.date.year == year)
        .fold(0.0, (sum, item) => sum + item.amount);
  }
  
  // Legacy getters for backward compatibility if needed, using current month
  double get totalMonthlyIncome => getTotalIncomeForMonth(DateTime.now().month, DateTime.now().year);
  double get totalFixedCosts => getTotalFixedCostsForMonth(DateTime.now().month, DateTime.now().year);
}

class FinanceSetupNotifier extends Notifier<FinanceSetupState> {
  @override
  FinanceSetupState build() {
    final cacheService = ref.watch(cacheServiceProvider);
    
    final incomeJson = cacheService.get<String>(CacheKey.incomeSources);
    List<FinanceItemModel> income = [];
    if (incomeJson != null) {
      final List<dynamic> decoded = jsonDecode(incomeJson);
      income = decoded.map((e) => FinanceItemModel.fromJson(e)).toList();
    }

    final costsJson = cacheService.get<String>(CacheKey.fixedCosts);
    List<FinanceItemModel> costs = [];
    if (costsJson != null) {
      final List<dynamic> decoded = jsonDecode(costsJson);
      costs = decoded.map((e) => FinanceItemModel.fromJson(e)).toList();
    }

    return FinanceSetupState(incomeSources: income, fixedCosts: costs);
  }

  Future<void> addIncome(FinanceItemModel item) async {
    final updated = [...state.incomeSources, item];
    state = state.copyWith(incomeSources: updated);
    await _saveItems(CacheKey.incomeSources, updated);
  }

  Future<void> removeIncome(String id) async {
    final updated = state.incomeSources.where((e) => e.id != id).toList();
    state = state.copyWith(incomeSources: updated);
    await _saveItems(CacheKey.incomeSources, updated);
  }

  Future<void> addFixedCost(FinanceItemModel item) async {
    final updated = [...state.fixedCosts, item];
    state = state.copyWith(fixedCosts: updated);
    await _saveItems(CacheKey.fixedCosts, updated);
  }

  Future<void> removeFixedCost(String id) async {
    final updated = state.fixedCosts.where((e) => e.id != id).toList();
    state = state.copyWith(fixedCosts: updated);
    await _saveItems(CacheKey.fixedCosts, updated);
  }

  Future<void> _saveItems(CacheKey key, List<FinanceItemModel> items) async {
    final json = jsonEncode(items.map((e) => e.toJson()).toList());
    await ref.read(cacheServiceProvider).save<String>(key, json);
  }
}

final financeSetupProvider = NotifierProvider<FinanceSetupNotifier, FinanceSetupState>(FinanceSetupNotifier.new);
