import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../module/dashboard/view/dashboard_screen.dart';
import '../../module/expense/view/expense_list_screen.dart';
import '../../module/saving_goal/view/saving_goal_screen.dart';
import '../../module/finance_setup/view/finance_setup_screen.dart';
import '../../module/summary/view/monthly_summary_screen.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const ExpenseListScreen(),
    const SavingGoalScreen(),
    const MonthlySummaryScreen(),
    const FinanceSetupScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens
            .map((s) => s.animate().fade(duration: 400.ms).slideX(begin: 0.05, end: 0))
            .toList(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.home),
            activeIcon: Icon(LucideIcons.home),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.listMinus),
            activeIcon: Icon(LucideIcons.listMinus),
            label: 'Expenses',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.target),
            activeIcon: Icon(LucideIcons.target),
            label: 'Saving Goals',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.barChart3),
            activeIcon: Icon(LucideIcons.barChart3),
            label: 'Summary',
          ),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.settings2),
            activeIcon: Icon(LucideIcons.settings2),
            label: 'Setup',
          ),
        ],
      ),
    );
  }
}
