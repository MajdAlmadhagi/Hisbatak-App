import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/entities/transaction_item.dart';
import '../../bloc/budget/budget_bloc.dart';
import '../../bloc/profile/profile_bloc.dart';
import '../../widgets/custom_text_form_field_card.dart';
import '../../widgets/payment_method_selector.dart';

/// [AddIncomeBottomSheet] provides a quick-access modal to record additional
/// income as an income transaction and immediately update the available balance.
class AddIncomeBottomSheet extends StatefulWidget {
  const AddIncomeBottomSheet({super.key});

  /// Builds a standardized [TransactionItem] for additional income entries.
  static TransactionItem buildIncomeTransaction({
    required double amount,
    String? title,
    String paymentMethod = 'نقداً',
  }) {
    final trimmedTitle = title?.trim() ?? '';
    return TransactionItem(
      id: IdGenerator.prefixed('tx'),
      title: trimmedTitle.isEmpty ? 'دخل إضافي' : trimmedTitle,
      amount: amount,
      category: 'دخل إضافي',
      categoryIcon: 'wallet',
      paymentMethod: paymentMethod,
      dateTime: DateTime.now(),
      type: TransactionType.income,
      isSynced: false,
    );
  }

  @override
  State<AddIncomeBottomSheet> createState() => _AddIncomeBottomSheetState();
}

class _AddIncomeBottomSheetState extends State<AddIncomeBottomSheet> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  String _selectedPaymentMethod = PaymentMethodSelector.methods.first;
  String? _errorText;

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    final normalized =
        Validators.normalizeDigits(_amountController.text.trim());
    final amount = double.tryParse(normalized);
    if (amount == null || amount <= 0) {
      setState(() {
        _errorText = 'يرجى إدخال مبلغ دخل إضافي صحيح أكبر من صفر';
      });
      return;
    }

    final transaction = AddIncomeBottomSheet.buildIncomeTransaction(
      amount: amount,
      title: _titleController.text,
      paymentMethod: _selectedPaymentMethod,
    );

    context.read<BudgetBloc>().add(AddPersonalTransactionEvent(transaction));
    context.read<ProfileBloc>().add(LoadProfileEvent());

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تمت إضافة "${transaction.title}" بنجاح ✓'),
        backgroundColor: AppColors.emerald,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final profileState = context.watch<ProfileBloc>().state;
    final currencySymbol =
        profileState is ProfileLoaded ? profileState.profile.currencySymbol : 'ر.ي';
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      decoration: BoxDecoration(
        color: context.appCardBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color:
                      isDark ? AppColors.borderDark : AppColors.borderVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Iconsax.money_add,
                      size: 18,
                      color: AppColors.income,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'إضافة دخل إضافي',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: context.appTextPrimary,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: Icon(
                    Iconsax.close_circle,
                    color: context.appTextSecondary,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CustomTextFormFieldCard(
              controller: _amountController,
              label: 'مبلغ الدخل الإضافي ($currencySymbol)',
              icon: Iconsax.money_add,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.expense,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 12),
            CustomTextFormFieldCard(
              controller: _titleController,
              label: 'مصدر الدخل (اختياري)',
              icon: Iconsax.note_1,
            ),
            const SizedBox(height: 14),
            PaymentMethodSelector(
              selectedMethod: _selectedPaymentMethod,
              onSelected: (method) =>
                  setState(() => _selectedPaymentMethod = method),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _onSubmit,
                icon: const Icon(Iconsax.tick_circle),
                label: const Text(
                  'حفظ الدخل الإضافي',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

