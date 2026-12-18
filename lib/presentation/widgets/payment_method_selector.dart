import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';

/// [PaymentMethodSelector] provides a compact two-option selector
/// for choosing between cash ('نقداً') and wallets ('محافظ').
class PaymentMethodSelector extends StatelessWidget {
  static const List<String> methods = ['نقداً', 'محافظ'];

  final String selectedMethod;
  final ValueChanged<String> onSelected;

  const PaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.paymentMethodLabel,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: context.appTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: methods.map((method) {
            final isSelected = selectedMethod == method;
            final isCash = method == 'نقداً';
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  left: isCash ? 6 : 0,
                  right: isCash ? 0 : 6,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onSelected(method),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.emerald.withValues(alpha: 0.14)
                          : context.appCardBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.emerald
                            : context.appBorder,
                        width: isSelected ? 1.4 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isCash ? Iconsax.money_2 : Iconsax.wallet_2,
                          size: 18,
                          color: isSelected
                              ? (isDark
                                  ? AppColors.mintContainer
                                  : AppColors.emerald)
                              : context.appTextSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          method,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected
                                ? (isDark
                                    ? AppColors.mintContainer
                                    : AppColors.emerald)
                                : context.appTextPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

