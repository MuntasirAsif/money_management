import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../routes/route_const.dart';
import '../theme/theme.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: context.color.primary,
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.account_balance_wallet, color: Colors.white, size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'Finance Tracker',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () {
              context.pop();
              context.push(RouteConst.dashboard);
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Finance Setup'),
            onTap: () {
              context.pop();
              context.push(RouteConst.financeSetup);
            },
          ),
          ListTile(
            leading: const Icon(Icons.track_changes),
            title: const Text('Savings Goal'),
            onTap: () {
              context.pop();
              context.push(RouteConst.savingGoal);
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_shopping_cart),
            title: const Text('Add Expense'),
            onTap: () {
              context.pop();
              context.push(RouteConst.addExpense);
            },
          ),
          const Spacer(),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('Personal Finance Tracker v1.0.0', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ),
        ],
      ),
    );
  }
}
