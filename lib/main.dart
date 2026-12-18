import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection_container.dart' as di;
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'presentation/bloc/budget/budget_bloc.dart';
import 'presentation/bloc/groups/groups_bloc.dart';
import 'presentation/bloc/locale/locale_bloc.dart';
import 'presentation/bloc/locale/locale_event.dart';
import 'presentation/bloc/locale/locale_state.dart';
import 'presentation/bloc/profile/profile_bloc.dart';
import 'presentation/bloc/theme/theme_cubit.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/auth/auth_event.dart';
import 'presentation/routes/app_router.dart';

void main() async {
  // Ensure all of await function done before run app
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Dependency Injection Container (SOLID: Dependency Inversion Principle)
  await di.initDependencyInjection();

  final themeCubit = di.sl<ThemeCubit>();
  await themeCubit.loadSavedTheme();

  // Restore saved app language ('ar' or 'en') before first frame renders.
  final localeBloc = di.sl<LocaleBloc>()..add(const LoadLocaleEvent());

  runApp(HisbatakApp(themeCubit: themeCubit, localeBloc: localeBloc));
}

/// [HisbatakApp] is the root widget configuring Clean Architecture BLoCs,
/// theme switching, RTL/LTR localization, and GoRouter navigation.
///
/// SOLID Principles:
/// - Single Responsibility Principle (SRP): App bootstrapping and root configuration.
/// - Open/Closed Principle (OCP): New global providers can be attached without changing app logic.
class HisbatakApp extends StatelessWidget {
  final ThemeCubit? themeCubit;
  final LocaleBloc? localeBloc;

  const HisbatakApp({super.key, this.themeCubit, this.localeBloc});

  static ThemeData resolveTheme(ThemeMode mode, Brightness platformBrightness) {
    final isDark = mode == ThemeMode.dark ||
        (mode == ThemeMode.system && platformBrightness == Brightness.dark);
    return isDark ? AppTheme.darkTheme : AppTheme.lightTheme;
  }

  @override
  Widget build(BuildContext context) {
    final initialCubit = themeCubit ?? di.sl<ThemeCubit>();
    final initialTheme = resolveTheme(
      initialCubit.state,
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => di.sl<AuthBloc>()..add(CheckAuthStatusEvent()),
        ),
        BlocProvider<ProfileBloc>(
          create: (_) => di.sl<ProfileBloc>()..add(LoadProfileEvent()),
        ),
        BlocProvider<BudgetBloc>(
          create: (_) => di.sl<BudgetBloc>()..add(LoadBudgetDashboardEvent()),
        ),
        BlocProvider<GroupsBloc>(
          create: (_) => di.sl<GroupsBloc>()..add(LoadGroupsEvent()),
        ),
        BlocProvider<ThemeCubit>(
          create: (_) => initialCubit,
        ),
        // Global LocaleBloc driving MaterialApp.router's active Locale & text direction
        BlocProvider<LocaleBloc>(
          create: (_) =>
              localeBloc ?? (di.sl<LocaleBloc>()..add(const LoadLocaleEvent())),
        ),
      ],
      child: ThemeProvider(
        // Smooth theme animation during theme changes
        initTheme: initialTheme,
        builder: (context, currentTheme) {
          return ThemeSwitcher(
            builder: (switcherContext) {
              return _ThemeSyncListener(
                currentTheme: currentTheme,
                child: BlocBuilder<LocaleBloc, LocaleState>(
                  builder: (context, localeState) {
                    return MaterialApp.router(
                      title: 'Hisbatak - حِسبَتك',
                      debugShowCheckedModeBanner: false,
                      theme: currentTheme,
                      routerConfig: AppRouter.router,
                      // Dynamic Arabic (RTL) / English (LTR) Localization driven by LocaleBloc
                      locale: localeState.locale,
                      supportedLocales: AppLocalizations.supportedLocales,
                      localizationsDelegates:
                          AppLocalizations.localizationsDelegates,
                      builder: (context, child) {
                        return ThemeSwitchingArea(
                          child: child ?? const SizedBox.shrink(),
                        );
                      },
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Keeps [ThemeProvider] synchronized with [ThemeCubit] and OS platform brightness
/// changes when [ThemeMode.system] is active.
class _ThemeSyncListener extends StatefulWidget {
  final ThemeData currentTheme;
  final Widget child;

  const _ThemeSyncListener({
    required this.currentTheme,
    required this.child,
  });

  @override
  State<_ThemeSyncListener> createState() => _ThemeSyncListenerState();
}

class _ThemeSyncListenerState extends State<_ThemeSyncListener>
    with WidgetsBindingObserver {
  bool _syncScheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _syncIfNeeded(context.read<ThemeCubit>().state);
  }

  @override
  void didUpdateWidget(covariant _ThemeSyncListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncIfNeeded(context.read<ThemeCubit>().state);
  }

  @override
  void didChangePlatformBrightness() {
    super.didChangePlatformBrightness();
    if (!mounted) return;
    _syncIfNeeded(context.read<ThemeCubit>().state);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _syncIfNeeded(ThemeMode mode) {
    final platformBrightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    final targetTheme = HisbatakApp.resolveTheme(mode, platformBrightness);
    if (targetTheme.brightness == widget.currentTheme.brightness ||
        _syncScheduled) {
      return;
    }

    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (!mounted) return;
      final latestMode = context.read<ThemeCubit>().state;
      final latestTarget = HisbatakApp.resolveTheme(
        latestMode,
        WidgetsBinding.instance.platformDispatcher.platformBrightness,
      );
      if (latestTarget.brightness !=
          ThemeModelInheritedNotifier.of(context).theme.brightness) {
        ThemeSwitcher.of(context).changeTheme(
          theme: latestTarget,
          offset: Offset.zero,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ThemeCubit, ThemeMode>(
      listener: (context, mode) => _syncIfNeeded(mode),
      child: widget.child,
    );
  }
}
