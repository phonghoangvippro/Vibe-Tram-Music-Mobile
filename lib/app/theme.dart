import 'package:flutter/material.dart';

abstract final class VibeTheme {
  static const primary = Color(0xFFFF7A00);
  static const background = Color(0xFF09090B);

  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: primary,
          surface: Color(0xFF131315),
        ),
        scaffoldBackgroundColor: background,
        fontFamily: 'Be Vietnam Pro',
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Color(0xF20E0E10),
          indicatorColor: Color(0x33FF7A00),
          height: 72,
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: <TargetPlatform, PageTransitionsBuilder>{
            TargetPlatform.android: _NoPageTransitionsBuilder(),
            TargetPlatform.iOS: _NoPageTransitionsBuilder(),
            TargetPlatform.macOS: _NoPageTransitionsBuilder(),
            TargetPlatform.windows: _NoPageTransitionsBuilder(),
            TargetPlatform.linux: _NoPageTransitionsBuilder(),
            TargetPlatform.fuchsia: _NoPageTransitionsBuilder(),
          },
        ),
        useMaterial3: true,
      );
}

class _NoPageTransitionsBuilder extends PageTransitionsBuilder {
  const _NoPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      child;
}
