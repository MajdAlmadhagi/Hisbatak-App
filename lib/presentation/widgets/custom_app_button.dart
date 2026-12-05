import 'package:flutter/material.dart';
import 'package:hisbatak_app/core/constants/app_colors.dart';
import 'package:hisbatak_app/core/theme/app_theme.dart';

class CustomAppButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String? text;
  final bool isLoading;
  final String? hintMessage;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? foregroundColor;

  const CustomAppButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.text,
    this.isLoading = false,
    this.hintMessage,
    this.backgroundColor,
    this.borderColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedBg = backgroundColor ?? context.appCardBackground;
    final resolvedBorder = borderColor ?? context.appBorder;
    final resolvedFg = foregroundColor ?? context.appTextPrimary;

    return Material(
      color: Colors.transparent,
      child: Tooltip(
        message: hintMessage ?? '',
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: resolvedBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: resolvedBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppColors.emerald),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 20, color: resolvedFg),
                      if (text != null && text!.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Text(
                          text!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: resolvedFg,
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
