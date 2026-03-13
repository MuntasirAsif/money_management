part of 'part_of.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RouteConst.splash,
    routes: <RouteBase>[
      GoRoute(
        name: RouteConst.splash,
        path: RouteConst.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        name: RouteConst.home,
        path: RouteConst.home,
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        name: RouteConst.dashboard,
        path: RouteConst.dashboard,
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        name: RouteConst.financeSetup,
        path: RouteConst.financeSetup,
        builder: (context, state) => const FinanceSetupScreen(),
      ),
      GoRoute(
        name: RouteConst.savingGoal,
        path: RouteConst.savingGoal,
        builder: (context, state) => const SavingGoalScreen(),
      ),
      GoRoute(
        name: RouteConst.addExpense,
        path: RouteConst.addExpense,
        builder: (context, state) => const ExpenseListScreen(),
      ),
    ],
  );
});
