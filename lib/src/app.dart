import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/chat_repository.dart';
import 'features/room/room_entry_screen.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

class RumourApp extends StatelessWidget {
  const RumourApp({
    super.key,
    required this.repository,
    required this.firebaseReady,
    required this.themeController,
    required this.fcmToken,
  });

  final ChatRepository repository;
  final bool firebaseReady;
  final ThemeController themeController;
  final String? fcmToken;

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: themeController,
      child: ListenableBuilder(
        listenable: themeController,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Rumour',
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeController.mode,
            builder: (context, child) {
              final brightness = Theme.of(context).brightness;
              final isLight = brightness == Brightness.light;
              final barColor = isLight ? AppColors.white : AppColors.black;

              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: barColor,
                  systemNavigationBarColor: barColor,
                  statusBarIconBrightness: isLight
                      ? Brightness.dark
                      : Brightness.light,
                  systemNavigationBarIconBrightness: isLight
                      ? Brightness.dark
                      : Brightness.light,
                  statusBarBrightness: isLight
                      ? Brightness.light
                      : Brightness.dark,
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: RoomEntryScreen(
              repository: repository,
              firebaseReady: firebaseReady,
              fcmToken: fcmToken,
            ),
          );
        },
      ),
    );
  }
}

class ThemeScope extends InheritedWidget {
  const ThemeScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final ThemeController controller;

  static ThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'ThemeScope is missing from the widget tree.');
    return scope!.controller;
  }

  @override
  bool updateShouldNotify(ThemeScope oldWidget) {
    return controller != oldWidget.controller;
  }
}
