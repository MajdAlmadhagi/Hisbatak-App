import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../bloc/locale/locale_bloc.dart';
import '../bloc/locale/locale_event.dart';
import '../bloc/locale/locale_state.dart';

/// Compact language toggle pill used on Onboarding and Login screens
/// to switch between Arabic ('ar') and English ('en') via [LocaleBloc].
class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocBuilder<LocaleBloc, LocaleState>(
      builder: (context, state) {
        final isArabic = state.isArabic;
        final targetLocale =
            isArabic ? const Locale('en') : const Locale('ar');
        final label = isArabic ? 'EN' : 'عربي';

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              context.read<LocaleBloc>().add(ChangeLocaleEvent(targetLocale));
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDark
                    ? context.appSurface
                    : AppColors.emerald.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.emerald.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Iconsax.global,
                    size: 16,
                    color: AppColors.emerald,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.emerald,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
