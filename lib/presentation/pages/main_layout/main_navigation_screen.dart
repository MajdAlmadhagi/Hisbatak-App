import 'package:flutter/material.dart';
import 'package:hisbatak_app/core/constants/app_colors.dart';
import 'package:hisbatak_app/core/theme/app_theme.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../widgets/custom_bottom_nav_bar.dart';
import '../add_expense/add_expense_bottom_sheet.dart';
import '../add_income/add_income_bottom_sheet.dart';
import '../groups/groups_screen.dart';
import '../home/home_budget_screen.dart';
import '../members/all_members_screen.dart';
import '../settings/settings_screen.dart';

/// [MainNavigationScreen] provides the persistent bottom navigation shell for Hisbatak.
///
/// SOLID Principle: Single Responsibility Principle (SRP)
class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  void didUpdateWidget(covariant MainNavigationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialIndex != widget.initialIndex) {
      setState(() {
        _currentIndex = widget.initialIndex;
      });
    }
  }

  void _showAddExpenseModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AddExpenseBottomSheet(),
    );
  }

  void _showAddIncomeModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const AddIncomeBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appBackground,
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          HomeBudgetScreen(key: ValueKey('tab_home')),
          GroupsScreen(key: ValueKey('tab_groups')),
          AllMembersScreen(key: ValueKey('tab_members')),
          SettingsScreen(key: ValueKey('tab_settings')),
        ],
      ),
      floatingActionButtonLocation:
          Directionality.of(context) == TextDirection.rtl
              ? FloatingActionButtonLocation.startFloat
              : FloatingActionButtonLocation.endFloat,
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.small(
              heroTag: 'quick_add_income_fab',
              onPressed: _showAddIncomeModal,
              backgroundColor: AppColors.income,
              foregroundColor: Colors.white,
              child: Icon(Iconsax.money_add),

              tooltip: "إضافة دخل إضافي سريع",
              // icon: const Icon(Iconsax.money_add, size: 20),
              // label: const Text(
              //   'إضافة دخل',
              //   style: TextStyle(fontWeight: FontWeight.bold),
              // ),
            )
          : null,
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        onAddExpenseTap: _showAddExpenseModal,
      ),
    );
  }
}
