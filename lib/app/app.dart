import 'package:flutter/material.dart';
import 'router.dart';
import 'theme.dart';

class VibeTramApp extends StatelessWidget {
  const VibeTramApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Vibe Trạm',
      debugShowCheckedModeBanner: false,
      theme: VibeTheme.dark,
      routerConfig: appRouter,
    );
  }
}
