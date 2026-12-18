import 'dart:ui' show lerpDouble;

import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_helpers.dart';
import '../bloc/theme/theme_cubit.dart';
import 'custom_app_button.dart';

/// [SpecialWaveAppBar] renders a dark, rounded-bottom header with flowing wave
/// contour lines, user greeting, bold headline, circular avatar, and quick-action pills.
class SpecialWaveAppBar extends StatelessWidget {
  final String userName;
  final bool isOnlineMode;
  final int pendingSyncCount;
  final VoidCallback onSyncTap;
  final VoidCallback onNotificationsTap;

  const SpecialWaveAppBar({
    super.key,
    required this.userName,
    required this.isOnlineMode,
    required this.pendingSyncCount,
    required this.onSyncTap,
    required this.onNotificationsTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final topInset = MediaQuery.of(context).padding.top;
    final initial = userName.trim().isNotEmpty ? userName.trim()[0] : 'م';

    return WaveAppBarSurface(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, topInset + 14, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Greeting & Bold Headline
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${AppHelpers.greetingMessage()}، $userName🖐',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.74),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'تابع ميزانيتك\nومصاريفك بذكاء!',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),

                // Circular User Avatar with Active Status Dot
                Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                          width: 1.5,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        child: Text(
                          initial,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 2,
                      left: 2,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: isOnlineMode
                              ? AppColors.brandGreen
                              : AppColors.warning,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark
                                ? AppColors.cardDark
                                : AppColors.brandNavy,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Action Buttons Next to Each Other (No Search Bar)
            Row(
              //mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              // crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CustomAppButton(
                  hintMessage: pendingSyncCount > 0
                      ? 'المزامنة ($pendingSyncCount)'
                      : 'المزامنة',
                  icon: Icons.sync_rounded,
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  borderColor: Colors.white.withValues(alpha: 0.22),
                  foregroundColor: Colors.white,
                  onPressed: onSyncTap,
                ),
                const SizedBox(width: 8),
                CustomAppButton(
                  hintMessage: 'الإشعارات',
                  icon: Iconsax.notification,
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  borderColor: Colors.white.withValues(alpha: 0.22),
                  foregroundColor: Colors.white,
                  onPressed: onNotificationsTap,
                ),
                const SizedBox(width: 8),
                BlocBuilder<ThemeCubit, ThemeMode>(
                  builder: (context, themeModeState) {
                    final isDarkActive = themeModeState == ThemeMode.dark ||
                        (themeModeState == ThemeMode.system &&
                            MediaQuery.platformBrightnessOf(context) ==
                                Brightness.dark);

                    return ThemeSwitcher(
                      builder: (switcherContext) {
                        return CustomAppButton(
                          hintMessage: 'تغيير المظهر',
                          icon: isDarkActive ? Iconsax.sun_1 : Iconsax.moon,
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          borderColor: Colors.white.withValues(alpha: 0.22),
                          foregroundColor: Colors.white,
                          onPressed: () {
                            final nextTheme = isDarkActive
                                ? AppTheme.lightTheme
                                : AppTheme.darkTheme;
                            ThemeSwitcher.of(switcherContext).changeTheme(
                              theme: nextTheme,
                              isReversed: isDarkActive,
                            );
                            context
                                .read<ThemeCubit>()
                                .setDarkMode(!isDarkActive);
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared dark/brand gradient + wave contour surface used by [SpecialWaveAppBar],
/// [SliverSpecialWaveAppBar], and [CompactWaveAppBar].
class WaveAppBarSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;

  const WaveAppBarSurface({
    super.key,
    required this.child,
    this.borderRadius =
        const BorderRadius.vertical(bottom: Radius.circular(24)),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: isDark
                ? const [
                    AppColors.primaryDark,
                    AppColors.cardDark,
                    AppColors.brandNavy,
                  ]
                : const [
                    AppColors.brandNavy,
                    AppColors.primary,
                    Color(0xFF044E38),
                  ],
          ),
          borderRadius: borderRadius,
          border: isDark
              ? Border(
                  bottom:
                      BorderSide(color: context.appNavBarBorder, width: 1.3),
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _WaveContourPainter(),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

/// [SliverSpecialWaveAppBar] is a collapsible sliver version of [SpecialWaveAppBar]
/// that shrinks smoothly on scroll into a concise single-row header.
class SliverSpecialWaveAppBar extends StatelessWidget {
  final String userName;
  final bool isOnlineMode;
  final int pendingSyncCount;
  final VoidCallback onSyncTap;
  final VoidCallback onNotificationsTap;

  const SliverSpecialWaveAppBar({
    super.key,
    required this.userName,
    required this.isOnlineMode,
    required this.pendingSyncCount,
    required this.onSyncTap,
    required this.onNotificationsTap,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return SliverPersistentHeader(
      pinned: true,
      delegate: _SpecialWaveSliverDelegate(
        topInset: topInset,
        isDark: context.isDarkMode,
        userName: userName,
        isOnlineMode: isOnlineMode,
        pendingSyncCount: pendingSyncCount,
        onSyncTap: onSyncTap,
        onNotificationsTap: onNotificationsTap,
      ),
    );
  }
}

class _SpecialWaveSliverDelegate extends SliverPersistentHeaderDelegate {
  final double topInset;
  final bool isDark;
  final String userName;
  final bool isOnlineMode;
  final int pendingSyncCount;
  final VoidCallback onSyncTap;
  final VoidCallback onNotificationsTap;

  _SpecialWaveSliverDelegate({
    required this.topInset,
    required this.isDark,
    required this.userName,
    required this.isOnlineMode,
    required this.pendingSyncCount,
    required this.onSyncTap,
    required this.onNotificationsTap,
  });

  @override
  double get minExtent => topInset + 68;

  @override
  double get maxExtent => topInset + 186;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final range = (maxExtent - minExtent).clamp(1.0, double.infinity);
    final t = (shrinkOffset / range).clamp(0.0, 1.0);
    final expandedOpacity = (1.0 - t * 1.9).clamp(0.0, 1.0);
    final collapsedOpacity = ((t - 0.35) / 0.65).clamp(0.0, 1.0);
    final initialAvatarCharacter =
        userName.trim().isNotEmpty ? userName.trim()[0] : 'م';

    Widget buildActionsRow() {
      return Row(
        //mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          CustomAppButton(
            hintMessage: pendingSyncCount > 0
                ? 'المزامنة ($pendingSyncCount)'
                : 'المزامنة',
            icon: Icons.sync_rounded,
            backgroundColor: Colors.white.withValues(alpha: 0.12),
            borderColor: Colors.white.withValues(alpha: 0.22),
            foregroundColor: Colors.white,
            onPressed: onSyncTap,
          ),
          const SizedBox(width: 8),
          CustomAppButton(
            hintMessage: 'الإشعارات',
            icon: Iconsax.notification,
            backgroundColor: Colors.white.withValues(alpha: 0.12),
            borderColor: Colors.white.withValues(alpha: 0.22),
            foregroundColor: Colors.white,
            onPressed: onNotificationsTap,
          ),
          const SizedBox(width: 8),
          BlocBuilder<ThemeCubit, ThemeMode>(
            builder: (context, themeModeState) {
              final isDarkActive = themeModeState == ThemeMode.dark ||
                  (themeModeState == ThemeMode.system &&
                      MediaQuery.platformBrightnessOf(context) ==
                          Brightness.dark);

              return ThemeSwitcher(
                builder: (switcherContext) {
                  return CustomAppButton(
                    hintMessage: 'تغيير المظهر',
                    icon: isDarkActive ? Iconsax.sun_1 : Iconsax.moon,
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    borderColor: Colors.white.withValues(alpha: 0.22),
                    foregroundColor: Colors.white,
                    onPressed: () {
                      final nextTheme = isDarkActive
                          ? AppTheme.lightTheme
                          : AppTheme.darkTheme;
                      ThemeSwitcher.of(switcherContext).changeTheme(
                        theme: nextTheme,
                        isReversed: isDarkActive,
                      );
                      context.read<ThemeCubit>().setDarkMode(!isDarkActive);
                    },
                  );
                },
              );
            },
          ),
        ],
      );
    }

    Widget buildAvatar({required double radius, required double dotSize}) {
      return Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.28),
                width: 1.5,
              ),
            ),
            child: CircleAvatar(
              radius: radius,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              child: Text(
                initialAvatarCharacter,
                style: TextStyle(
                  fontSize: radius * 0.77,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 1,
            left: 1,
            child: Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                color: isOnlineMode ? AppColors.brandGreen : AppColors.warning,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.cardDark : AppColors.brandNavy,
                  width: 1.8,
                ),
              ),
            ),
          ),
        ],
      );
    }

    //  App bar
    return SizedBox.expand(
      child: WaveAppBarSurface(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(lerpDouble(28, 22, t)!),
        ),
        child: Stack(
          children: [
            // Expanded View (Before Scroll)
            Positioned(
              top: topInset + 12,
              left: 20,
              right: 20,
              child: IgnorePointer(
                ignoring: t > 0.45,
                child: Opacity(
                  opacity: expandedOpacity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${AppHelpers.greetingMessage()}، $userName 🖐',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white.withValues(alpha: 0.74),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'تابع ميزانيتك\nومصاريفك بذكاء!',
                                  style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    height: 1.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          buildAvatar(radius: 26, dotSize: 12),
                        ],
                      ),
                      const SizedBox(height: 30),
                      buildActionsRow(),
                    ],
                  ),
                ),
              ),
            ),

            // Collapsed Concise View (When scroll)
            Positioned(
              top: topInset + 8,
              bottom: 10,
              left: 16,
              right: 16,
              child: IgnorePointer(
                ignoring: t < 0.45,
                child: Opacity(
                  opacity: collapsedOpacity,
                  child: Row(
                    children: [
                      buildAvatar(radius: 17, dotSize: 9),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              AppHelpers.greetingMessage(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.72),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      buildActionsRow(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _SpecialWaveSliverDelegate oldDelegate) {
    return oldDelegate.topInset != topInset ||
        oldDelegate.isDark != isDark ||
        oldDelegate.userName != userName ||
        oldDelegate.isOnlineMode != isOnlineMode ||
        oldDelegate.pendingSyncCount != pendingSyncCount;
  }
}

class _WaveContourPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final whiteWave = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.06);

    final emeraldWave = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = AppColors.mintContainer.withValues(alpha: 0.14);

    for (var i = 0; i < 5; i++) {
      final path = Path();
      final yOffset = size.height * (0.18 + i * 0.12);
      final amp = 18.0 + i * 5.0;

      path.moveTo(-20, yOffset);
      path.cubicTo(
        size.width * 0.28,
        yOffset - amp,
        size.width * 0.62,
        yOffset + amp * 1.1,
        size.width + 20,
        yOffset - amp * 0.4,
      );
      canvas.drawPath(path, i.isEven ? whiteWave : emeraldWave);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
