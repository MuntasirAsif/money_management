import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_management/core/service/cache/cache_service.dart';
import '../model/saving_goal_model.dart';

class SavingGoalNotifier extends Notifier<List<SavingGoalModel>> {
  @override
  List<SavingGoalModel> build() {
    final cacheService = ref.watch(cacheServiceProvider);
    try {
      final goalJson = cacheService.get<String>(CacheKey.savingGoal);
      if (goalJson != null && goalJson.isNotEmpty) {
        final decoded = jsonDecode(goalJson);
        if (decoded is List) {
          return decoded
              .where((e) => e != null && e is Map<String, dynamic>)
              .map((e) => SavingGoalModel.fromJson(e as Map<String, dynamic>))
              .toList();
        } else if (decoded is Map<String, dynamic>) {
          // One-time migration for legacy single goal data
          final migrated = [SavingGoalModel.fromJson(decoded)];
          _saveGoals(migrated); // Sync back to cache
          return migrated;
        }
      }
    } catch (e) {
      // Log error internally if possible, or just fallback to empty
      debugPrint('Error loading saving goals: $e');
    }
    return [];
  }

  Future<void> addGoal(SavingGoalModel goal) async {
    final updated = [...state, goal];
    state = updated;
    await _saveGoals(updated);
  }

  Future<void> removeGoal(String id) async {
    final updated = state.where((e) => e.id != id).toList();
    state = updated;
    await _saveGoals(updated);
  }

  Future<void> updateGoal(SavingGoalModel goal) async {
    final updated = state.map((item) => item.id == goal.id ? goal : item).toList();
    state = updated;
    await _saveGoals(updated);
  }

  Future<void> _saveGoals(List<SavingGoalModel> goals) async {
    final json = jsonEncode(goals.map((e) => e.toJson()).toList());
    await ref.read(cacheServiceProvider).save<String>(CacheKey.savingGoal, json);
  }

  double get totalMonthlySavingRequired {
    return state.fold(0, (sum, goal) => sum + _calculateMonthlyRequired(goal));
  }

  double _calculateMonthlyRequired(SavingGoalModel goal) {
    final remaining = (goal.targetAmount - goal.currentSavings).clamp(0, double.infinity);
    final months = _remainingMonths(goal.deadline);
    if (months <= 0) return remaining.toDouble();
    return remaining / months;
  }

  int _remainingMonths(DateTime deadline) {
    final now = DateTime.now();
    return ((deadline.year - now.year) * 12) + deadline.month - now.month;
  }
}

final savingGoalProvider = NotifierProvider<SavingGoalNotifier, List<SavingGoalModel>>(SavingGoalNotifier.new);
