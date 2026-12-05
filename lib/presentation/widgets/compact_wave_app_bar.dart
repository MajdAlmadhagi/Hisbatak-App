import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'custom_app_button.dart';
import 'special_wave_app_bar.dart';

/// [CompactWaveAppBar] is a reusable, smaller AppBar inspired by
/// [SpecialWaveAppBar] for secondary screens. Displays a back button,
/// an optional icon, a title, and optional trailing actions.
class CompactWaveAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;

  const CompactWaveAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.showBackButton = true,
    this.onBackPressed,
    this.actions,
  });

  @override
  Size get preferredSize => Size.fromHeight(subtitle != null ? 78 : 72);

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return WaveAppBarSurface(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, topInset + 10, 16, 14),
        child: Row(
          children: [
            if (showBackButton) ...[
              CustomAppButton(
                hintMessage: 'رجوع',
                icon: Icons.arrow_back_rounded,
                backgroundColor: Colors.white.withValues(alpha: 0.12),
                borderColor: Colors.white.withValues(alpha: 0.22),
                foregroundColor: Colors.white,
                onPressed:
                    onBackPressed ?? () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: 12),
            ],
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: AppColors.mintContainer,
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (actions != null && actions!.isNotEmpty) ...[
              const SizedBox(width: 8),
              ...actions!,
            ],
          ],
        ),
      ),
    );
  }
}
