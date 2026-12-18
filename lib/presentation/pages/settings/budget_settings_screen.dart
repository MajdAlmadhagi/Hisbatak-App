import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/di/injection_container.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../data/datasources/local_datasources.dart';
import '../../../domain/usecases/budget/budget_usecases.dart';
import '../../bloc/budget/budget_bloc.dart';
import '../../bloc/profile/profile_bloc.dart';
import '../../widgets/budget_period_selector.dart';
import '../../widgets/compact_wave_app_bar.dart';
import '../../widgets/custom_text_form_field_card.dart';
import '../add_income/add_income_bottom_sheet.dart';

/// [BudgetSettingsScreen] lets the user configure their income/budget period
/// (Monthly or Weekly) and limit, previewing the realistic DB balance impact.
class BudgetSettingsScreen extends StatefulWidget {
  const BudgetSettingsScreen({super.key});

  @override
  State<BudgetSettingsScreen> createState() => _BudgetSettingsScreenState();
}

class _BudgetSettingsScreenState extends State<BudgetSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _additionalIncomeController =
      TextEditingController();

  String _selectedPeriod = 'monthly';
  String _currencySymbol = 'ر.ي';
  double _periodSpent = 0.0;
  double _periodIncome = 0.0;
  bool _loadingPreview = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _initFromProfile();
  }

  void _initFromProfile() {
    final profileState = context.read<ProfileBloc>().state;
    if (profileState is ProfileLoaded) {
      final p = profileState.profile;
      _selectedPeriod = p.budgetPeriod;
      _currencySymbol = p.currencySymbol;
      if (p.monthlyBudgetLimit > 0) {
        _amountController.text = p.monthlyBudgetLimit.toStringAsFixed(0);
      }
    }
    _amountController.addListener(_onAmountChanged);
    _additionalIncomeController.addListener(_onAmountChanged);
    _loadPeriodTotals(_selectedPeriod);
  }

  void _onAmountChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadPeriodTotals(String period) async {
    setState(() => _loadingPreview = true);
    try {
      final ds = sl<IBudgetLocalDataSource>();
      final now = DateTime.now();
      final spent =
          await ds.getMonthlyExpensesTotal(month: now, period: period);
      final income = await ds.getMonthlyIncomeTotal(month: now, period: period);
      if (!mounted) return;
      setState(() {
        _periodSpent = spent;
        _periodIncome = income;
        _loadingPreview = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingPreview = false);
    }
  }

  @override
  void dispose() {
    _amountController.removeListener(_onAmountChanged);
    _additionalIncomeController.removeListener(_onAmountChanged);
    _amountController.dispose();
    _additionalIncomeController.dispose();
    super.dispose();
  }

  double? get _parsedAmount {
    final normalized =
        Validators.normalizeDigits(_amountController.text.trim());
    return double.tryParse(normalized);
  }

  double? get _parsedAdditionalIncome {
    final raw = _additionalIncomeController.text.trim();
    if (raw.isEmpty) return null;
    final normalized = Validators.normalizeDigits(raw);
    return double.tryParse(normalized);
  }

  Future<void> _onSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = _parsedAmount;
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال مبلغ ميزانية صحيح أكبر من صفر'),
          backgroundColor: AppColors.expense,
        ),
      );
      return;
    }

    final additionalIncomeRaw = _additionalIncomeController.text.trim();
    final additionalIncome = _parsedAdditionalIncome;
    if (additionalIncomeRaw.isNotEmpty &&
        (additionalIncome == null || additionalIncome <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال مبلغ دخل إضافي صحيح أكبر من صفر'),
          backgroundColor: AppColors.expense,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    if (additionalIncome != null && additionalIncome > 0) {
      final incomeTx = AddIncomeBottomSheet.buildIncomeTransaction(
        amount: additionalIncome,
      );
      await sl<AddTransactionUseCase>()(incomeTx);
      if (!mounted) return;
    }

    context.read<ProfileBloc>().add(
          UpdateBudgetSettingsEvent(
            budgetLimit: amount,
            budgetPeriod: _selectedPeriod,
          ),
        );

    // Wait briefly for ProfileBloc to persist, then refresh BudgetBloc.
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;
    context.read<BudgetBloc>().add(LoadBudgetDashboardEvent());

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _selectedPeriod == 'weekly'
              ? 'تم تحديث الميزانية الأسبوعية والرصيد المتاح بنجاح ✓'
              : 'تم تحديث الميزانية الشهرية والرصيد المتاح بنجاح ✓',
        ),
        backgroundColor: AppColors.emerald,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final enteredBudget = _parsedAmount ?? 0.0;
    final parsedExtra = _parsedAdditionalIncome;
    final enteredAdditionalIncome =
        (parsedExtra != null && parsedExtra > 0) ? parsedExtra : 0.0;
    final totalPreviewIncome = _periodIncome + enteredAdditionalIncome;
    final previewAvailable = enteredBudget - _periodSpent + totalPreviewIncome;
    final periodLabel = _selectedPeriod == 'weekly' ? 'الأسبوعية' : 'الشهرية';
    final periodShort =
        _selectedPeriod == 'weekly' ? 'هذا الأسبوع' : 'هذا الشهر';

    return Scaffold(
      backgroundColor: context.appBackground,
      appBar: const CompactWaveAppBar(
        title: 'الميزانية والدخل',
        // icon: Iconsax.wallet_money,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Two-option Monthly / Weekly selector
                BudgetPeriodSelector(
                  selectedPeriod: _selectedPeriod,
                  onChanged: (period) {
                    if (period == _selectedPeriod) return;
                    setState(() => _selectedPeriod = period);
                    _loadPeriodTotals(period);
                  },
                ),
                const SizedBox(height: 14),

                // 2. Budget / Income Amount Input
                CustomTextFormFieldCard(
                  controller: _amountController,
                  label:
                      'حد الميزانية / الدخل ($periodLabel - $_currencySymbol)',
                  icon: Iconsax.wallet_money,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 14),

                // 2b. Optional Additional Income Input
                CustomTextFormFieldCard(
                  
                  controller: _additionalIncomeController,
                  label: 'دخل إضافي اختياري ($_currencySymbol)',
                  icon: Iconsax.money_add,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 14),

                // 3. Realistic DB Balance Preview Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.appCardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: context.appBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Iconsax.chart_2,
                            size: 16,
                            color: isDark
                                ? AppColors.mintContainer
                                : AppColors.emerald,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'معاينة الرصيد المتاح ($periodShort)',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: context.appTextPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_loadingPreview)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      else ...[
                        _PreviewRow(
                          label: 'الميزانية $periodLabel',
                          value: Formatters.formatCurrency(
                            enteredBudget,
                            currencySymbol: _currencySymbol,
                          ),
                          valueColor: context.appTextPrimary,
                        ),
                        const SizedBox(height: 6),
                        _PreviewRow(
                          label: 'المصروفات ($periodShort)',
                          value:
                              '- ${Formatters.formatCurrency(_periodSpent, currencySymbol: _currencySymbol)}',
                          valueColor: AppColors.expense,
                        ),
                        const SizedBox(height: 6),
                        _PreviewRow(
                          label: 'الدخل الإضافي ($periodShort)',
                          value:
                              '+ ${Formatters.formatCurrency(totalPreviewIncome, currencySymbol: _currencySymbol)}',
                          valueColor: AppColors.income,
                        ),
                        Divider(
                          color: context.appBorder.withValues(alpha: 0.7),
                          height: 20,
                        ),
                        _PreviewRow(
                          label: 'الرصيد المتاح الجديد',
                          value: Formatters.formatCurrency(
                            previewAvailable,
                            currencySymbol: _currencySymbol,
                          ),
                          valueColor: previewAvailable < 0
                              ? AppColors.expense
                              : AppColors.emerald,
                          isBold: true,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 4. Save Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _saving ? null : _onSave,
                    icon: const Icon(Iconsax.tick_circle),
                    label: Text(
                      _saving ? 'جاري الحفظ...' : 'حفظ الميزانية',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool isBold;

  const _PreviewRow({
    required this.label,
    required this.value,
    required this.valueColor,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 13 : 12,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: isBold ? context.appTextPrimary : context.appTextSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 14 : 12,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
