import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preference_service.dart';

final cacheServiceProvider = Provider<CacheService>((ref) {
  throw UnimplementedError(
    'Initialize sharedPreferencesServiceProvider in main.dart',
  );
});

enum CacheKey {
  accessToken,
  refreshToken,
  isOnBoardingCompleted,
  isLoggedIn,
  rememberMe,
  language,
  themeMode,
  incomeSources,
  fixedCosts,
  savingGoal,
  expenses,
  expenseCategories,
}

abstract class CacheService {
  Future<void> save<T>(CacheKey key, T value);

  T? get<T>(CacheKey key);

  Future<void> remove(List<CacheKey> keys);

  Future<void> clear();
}
