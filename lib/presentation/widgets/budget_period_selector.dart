import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// [BudgetPeriodSelector] renders a two-option segmented card allowing the user
/// to choose between Monthly (`'monthly'`) and Weekly (`'weekly'`) budget cycles.
class BudgetPeriodSelector extends StatelessWidget {
  final String selectedPeriod;
  final ValueChanged<String> onChanged;

  const BudgetPeriodSelector({
    super.key,
    required this.selectedPeriod,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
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
                Iconsax.calendar_tick,
                size: 16,
                color: isDark ? AppColors.mintContainer : AppColors.emerald,
              ),
              const SizedBox(width: 8),
              Text(
                'فترة الميزانية والدخل',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: context.appTextPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _PeriodOptionCard(
                  title: 'ميزانية شهرية',
                  subtitle: 'من بداية الشهر لنهايته',
                  icon: Iconsax.calendar_1,
                  isSelected: selectedPeriod != 'weekly',
                  onTap: () => onChanged('monthly'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PeriodOptionCard(
                  title: 'ميزانية أسبوعية',
                  subtitle: 'من السبت إلى الجمعة',
                  icon: Iconsax.calendar_2,
                  isSelected: selectedPeriod == 'weekly',
                  onTap: () => onChanged('weekly'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PeriodOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final activeBg = isDark
        ? AppColors.emerald.withValues(alpha: 0.18)
        : AppColors.mintSoft;
    final activeBorder = AppColors.emerald;
    final activeFg = isDark ? AppColors.mintContainer : AppColors.emerald;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : context.appSurfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? activeBorder : context.appBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isSelected ? activeFg : context.appTextSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? activeFg : context.appTextPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: isSelected
                    ? activeFg.withValues(alpha: 0.85)
                    : context.appTextMuted,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

