import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/entities/transaction_item.dart';
import '../../bloc/budget/budget_bloc.dart';
import '../../widgets/compact_wave_app_bar.dart';
import '../../widgets/transaction_details_dialog.dart';
import '../../widgets/hisbatak_loader.dart';
import '../../widgets/payment_method_selector.dart';
import '../../widgets/transaction_list_tile.dart';
import '../../widgets/profile_currency_extension.dart';

/// [AllTransactionsScreen] displays the full transaction history with live search,
/// category filtering, type filtering (Income vs Expense), and financial summary totals.
///
/// SOLID Principles:
/// - Single Responsibility Principle (SRP): Presentation and filtering of historical transactions.
/// - Open/Closed Principle (OCP): New filter criteria can be introduced cleanly.
class AllTransactionsScreen extends StatefulWidget {
  const AllTransactionsScreen({super.key});

  @override
  State<AllTransactionsScreen> createState() => _AllTransactionsScreenState();
}

class _AllTransactionsScreenState extends State<AllTransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedTypeFilter = 'all'; // 'all', 'expense', 'income'
  String _selectedCategoryFilter = 'all'; // 'all' or category name
  String _selectedPaymentFilter = 'all'; // 'all', 'نقداً', 'محافظ'
  bool _showFilter = false;

  static const List<String> _paymentFilters = [
    'الكل',
    ...PaymentMethodSelector.methods,
  ];

  final List<String> _categories = const [
    'الكل',
    'مطاعم وكافيهات',
    'تموين ومقاضي',
    'نقل ومواصلات',
    'فواتير ومسكن',
    'بنزين وطاقة',
    'مياه وكهرباء',
    'الأنترنت والهاتف',
    'تعليم وجامعات',
    'ترفية وتسوق',
    'مصروفات أخرى',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TransactionItem> _filterTransactions(
      List<TransactionItem> transactions) {
    return transactions.where((tx) {
      // 1. Search Query Filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesTitle = tx.title.toLowerCase().contains(query);
        final matchesCat = tx.category.toLowerCase().contains(query);
        final matchesPayment = tx.paymentMethod.toLowerCase().contains(query);
        final matchesAmount = tx.amount.toString().contains(query);
        if (!matchesTitle && !matchesCat && !matchesPayment && !matchesAmount) {
          return false;
        }
      }

      // 2. Type Filter (Expense / Income)
      if (_selectedTypeFilter == 'expense' &&
          tx.type != TransactionType.expense) {
        return false;
      }
      if (_selectedTypeFilter == 'income' &&
          tx.type != TransactionType.income) {
        return false;
      }

      // 3. Category Filter
      if (_selectedCategoryFilter != 'all' &&
          tx.category != _selectedCategoryFilter) {
        return false;
      }

      // 4. Payment Method Filter
      if (_selectedPaymentFilter != 'all' &&
          tx.paymentMethod != _selectedPaymentFilter) {
        return false;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: context.appBackground,
      appBar: CompactWaveAppBar(
        title: AppStrings.allTransactionsTitle,
        icon: Iconsax.receipt_item,
        onBackPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        },
        actions: [
          BlocBuilder<BudgetBloc, BudgetState>(
            builder: (context, state) {
              final count =
                  (state is BudgetLoaded) ? state.allTransactions.length : 0;
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.mintContainer,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<BudgetBloc, BudgetState>(
        builder: (context, state) {
          if (state is BudgetLoading) {
            return const Center(
              child: HisbatakLoader(),
            );
          }

          if (state is BudgetError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.info_circle, size: 48, color: AppColors.expense),
                  const SizedBox(height: 12),
                  Text(state.message,
                      style: TextStyle(color: context.appTextPrimary)),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context
                        .read<BudgetBloc>()
                        .add(LoadBudgetDashboardEvent()),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emerald),
                    child: const Text('إعادة المحاولة',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          }

          final allTx = (state is BudgetLoaded)
              ? state.allTransactions
              : <TransactionItem>[];
          final filteredList = _filterTransactions(allTx);

          // Calculate summary statistics
          double totalExpenses = 0.0;
          double totalIncome = 0.0;
          for (final tx in allTx) {
            if (tx.type == TransactionType.expense) {
              totalExpenses += tx.amount;
            } else {
              totalIncome += tx.amount;
            }
          }
          final netBalance = totalIncome - totalExpenses;
          final activeCurrency = context.watchCurrencySymbol();

          return RefreshIndicator(
            color: AppColors.emerald,
            onRefresh: () async {
              context.read<BudgetBloc>().add(LoadBudgetDashboardEvent());
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              children: [
                // Top Financial Overview Summary Bar
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: context.appCardBackground,
                      borderRadius: BorderRadius.circular(16),
                      //border: Border.all(color: context.appBorder),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        )
                      ]),
                  child: Row(
                    children: [
                      // Total Income
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.totalIncome,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: context.appTextSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '+${Formatters.formatCurrency(totalIncome, currencySymbol: activeCurrency)}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? AppColors.mintContainer
                                    : AppColors.income,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 32, color: context.appBorder),
                      // Total Expenses
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                AppStrings.totalExpenses,
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                    color: context.appTextSecondary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '-${Formatters.formatCurrency(totalExpenses, currencySymbol: activeCurrency)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? const Color(0xFFF87171)
                                      : AppColors.expense,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(width: 1, height: 32, color: context.appBorder),
                      // Net Balance
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              AppStrings.netBalance,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: context.appTextSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              (netBalance >= 0 ? '+' : '') +
                                  Formatters.formatCurrency(netBalance, currencySymbol: activeCurrency),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: netBalance >= 0
                                    ? (isDark
                                        ? AppColors.mintContainer
                                        : AppColors.income)
                                    : (isDark
                                        ? const Color(0xFFF87171)
                                        : AppColors.expense),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Type Filter Tabs (الكل / مصروفات / دخل)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: context.appCardBackground,
                    borderRadius: BorderRadius.circular(12),
                    //border: Border.all(color: context.appBorder),
                    // boxShadow: [
                    //   BoxShadow(
                    //     color: Colors.black.withOpacity(0.1),
                    //     //  blurRadius: ,
                    //     offset: const Offset(0, 2),
                    //   ),
                    // ],
                  ),
                  child: Row(
                    children: [
                      _buildFilterTab(
                        label: AppStrings.all,
                        isSelected: _selectedTypeFilter == 'all',
                        onTap: () =>
                            setState(() => _selectedTypeFilter = 'all'),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterTab(
                        label: AppStrings.expenses,
                        isSelected: _selectedTypeFilter == 'expense',
                        onTap: () =>
                            setState(() => _selectedTypeFilter = 'expense'),
                      ),
                      const SizedBox(width: 8),
                      _buildFilterTab(
                        label: AppStrings.income,
                        isSelected: _selectedTypeFilter == 'income',
                        onTap: () =>
                            setState(() => _selectedTypeFilter = 'income'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: context.appCardBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.appBorder),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) =>
                        setState(() => _searchQuery = val.trim()),
                    style:
                        TextStyle(color: context.appTextPrimary, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: AppStrings.searchTransactionPlaceholder,
                      hintStyle:
                          TextStyle(color: context.appTextMuted, fontSize: 12),
                      prefixIcon: Icon(Iconsax.search_normal,
                          color: context.appTextSecondary, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(Iconsax.close_circle,
                                  color: context.appTextSecondary, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Icon(
                      Iconsax.filter,
                      color: context.appTextSecondary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text('فلترة حسب التصنيف',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: context.appTextPrimary)),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _showFilter = !_showFilter;
                        });
                      },
                      child: Icon(
                        _showFilter
                            ? Icons.arrow_drop_up
                            : Icons.arrow_drop_down,
                        color: context.appTextSecondary,
                        size: 19,
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 3,
                ),

                // Horizontal Category & Payment Method Filter Chips
                if (_showFilter) ...[
                  _buildFilterChipRow(
                    items: _categories,
                    selectedValue: _selectedCategoryFilter,
                    isDark: isDark,
                    onSelected: (val) =>
                        setState(() => _selectedCategoryFilter = val),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Iconsax.wallet_2,
                        color: context.appTextSecondary,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'فلترة حسب طريقة الدفع',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: context.appTextPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _buildFilterChipRow(
                    items: _paymentFilters,
                    selectedValue: _selectedPaymentFilter,
                    isDark: isDark,
                    onSelected: (val) =>
                        setState(() => _selectedPaymentFilter = val),
                  ),
                ],
                const SizedBox(height: 16),

                // Transactions List or Empty State
                if (filteredList.isEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 40),
                    padding: const EdgeInsets.all(32),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Iconsax.receipt_item,
                          size: 56,
                          color: context.appTextMuted.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppStrings.noTransactionsFound,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: context.appTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'جرّب تغيير كلمات البحث أو الفلاتر المحددة',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.appTextMuted,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...filteredList.map((tx) {
                    return TransactionListTile(
                      item: tx,
                      onTap: () => TransactionDetailsDialog.show(context, tx),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterChipRow({
    required List<String> items,
    required String selectedValue,
    required bool isDark,
    required ValueChanged<String> onSelected,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((item) {
          final isSelected = (selectedValue == 'all' && item == 'الكل') ||
              (selectedValue == item);
          return Padding(
            padding: const EdgeInsets.only(left: 8),
            child: FilterChip(
              selected: isSelected,
              showCheckmark: true,
              checkmarkColor: isSelected
                  ? (isDark ? AppColors.mintContainer : AppColors.emerald)
                  : context.appTextSecondary,
              label: Text(
                item,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? (isDark ? AppColors.mintContainer : AppColors.emerald)
                      : context.appTextSecondary,
                ),
              ),
              backgroundColor: context.appCardBackground,
              selectedColor: isDark
                  ? AppColors.emerald.withValues(alpha: 0.25)
                  : AppColors.mintFixed,
              side: BorderSide(
                width: 1.6,
                color: isSelected ? AppColors.emerald : context.appBorder,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              onSelected: (_) => onSelected(item == 'الكل' ? 'all' : item),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFilterTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = context.isDarkMode;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark
                    ? AppColors.emerald.withValues(alpha: 0.25)
                    : AppColors.mintFixed)
                : null,
            borderRadius: BorderRadius.circular(10),
            // border: Border.all(
            //   color: isSelected ? AppColors.emerald : context.appBorder,
            //   width: isSelected ? 1.5 : 1.0,
            // ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? (isDark ? AppColors.mintContainer : AppColors.emerald)
                    : context.appTextPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
