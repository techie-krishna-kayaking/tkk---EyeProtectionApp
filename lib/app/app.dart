import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:window_manager/window_manager.dart';

import '../core/constants/app_config.dart';
import '../core/utils/platform_info.dart';
import '../features/settings/domain/entities/app_settings.dart';
import '../features/settings/presentation/controllers/settings_controller.dart';
import 'di/app_coordinator.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class _ZoomInIntent extends Intent {
  const _ZoomInIntent();
}

class _ZoomOutIntent extends Intent {
  const _ZoomOutIntent();
}

class _ZoomResetIntent extends Intent {
  const _ZoomResetIntent();
}

/// Root widget. Owns the [GoRouter], applies the themed [MaterialApp] and
/// bridges coordinator "reminder due" events into navigation.
class EyeGuardApp extends ConsumerStatefulWidget {
  const EyeGuardApp({super.key});

  @override
  ConsumerState<EyeGuardApp> createState() => _EyeGuardAppState();
}

class _EyeGuardAppState extends ConsumerState<EyeGuardApp> {
  late final GoRouter _router = AppRouter.build();
  StreamSubscription<void>? _dueSub;

  // Start slightly smaller for a denser desktop layout.
  static const double _defaultScale = 0.92;
  static const double _minScale = 0.75;
  static const double _maxScale = 1.35;
  static const double _step = 0.05;

  double _uiScale = _defaultScale;

  @override
  void initState() {
    super.initState();
    // When a reminder becomes due, show the window modally and navigate to exercise.
    _dueSub = ref.read(appCoordinatorProvider).onReminderDue.listen((_) async {
      if (!mounted) return;
      // Force the window to front and focus it for the modal exercise experience.
      if (PlatformInfo.isDesktop) {
        try {
          await windowManager.show();
          await windowManager.focus();
          await windowManager.setAlwaysOnTop(true);
          await Future.delayed(const Duration(milliseconds: 200));
          await windowManager.setAlwaysOnTop(false);
        } catch (_) {}
      }
      if (mounted) _router.push(AppRouter.exercise);
    });
  }

  @override
  void dispose() {
    _dueSub?.cancel();
    super.dispose();
  }

  void _setScale(double value) {
    setState(() {
      _uiScale = value.clamp(_minScale, _maxScale);
    });
  }

  void _zoomIn() => _setScale(_uiScale + _step);
  void _zoomOut() => _setScale(_uiScale - _step);
  void _zoomReset() => _setScale(_defaultScale);

  @override
  Widget build(BuildContext context) {
    final AppThemeMode mode =
        ref.watch(settingsControllerProvider.select((s) => s.themeMode));

    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _toMaterial(mode),
      routerConfig: _router,
      builder: (BuildContext context, Widget? child) {
        final Widget appChild = child ?? const SizedBox.shrink();
        return Focus(
          autofocus: true,
          child: Shortcuts(
            shortcuts: <ShortcutActivator, Intent>{
              const SingleActivator(LogicalKeyboardKey.equal, meta: true):
                  const _ZoomInIntent(),
              const SingleActivator(
                LogicalKeyboardKey.equal,
                meta: true,
                shift: true,
              ): const _ZoomInIntent(),
              const SingleActivator(LogicalKeyboardKey.numpadAdd, meta: true):
                  const _ZoomInIntent(),
              const SingleActivator(LogicalKeyboardKey.minus, meta: true):
                  const _ZoomOutIntent(),
              const SingleActivator(
                LogicalKeyboardKey.numpadSubtract,
                meta: true,
              ): const _ZoomOutIntent(),
              const SingleActivator(LogicalKeyboardKey.digit0, meta: true):
                  const _ZoomResetIntent(),
            },
            child: Actions(
              actions: <Type, Action<Intent>>{
                _ZoomInIntent: CallbackAction<_ZoomInIntent>(
                  onInvoke: (_ZoomInIntent intent) {
                    _zoomIn();
                    return null;
                  },
                ),
                _ZoomOutIntent: CallbackAction<_ZoomOutIntent>(
                  onInvoke: (_ZoomOutIntent intent) {
                    _zoomOut();
                    return null;
                  },
                ),
                _ZoomResetIntent: CallbackAction<_ZoomResetIntent>(
                  onInvoke: (_ZoomResetIntent intent) {
                    _zoomReset();
                    return null;
                  },
                ),
              },
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(_uiScale),
                ),
                child: Transform.scale(
                  scale: _uiScale,
                  alignment: Alignment.topCenter,
                  child: appChild,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  ThemeMode _toMaterial(AppThemeMode mode) => switch (mode) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      };
}
