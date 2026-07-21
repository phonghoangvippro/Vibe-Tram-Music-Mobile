import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../navigation/main_shell.dart';

const settingsOrange = Color(0xFFFF7A00);
const settingsPeach = Color(0xFFFFB68B);
const settingsMuted = Color(0xFFE0C0AF);

class SettingsPageFrame extends StatelessWidget {
  const SettingsPageFrame(
      {required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF09090B),
        bottomNavigationBar: PersistentBottomControls(
          selectedIndex: 3,
          onSelected: (index) => context.go(
            const ['/home', '/discover', '/library', '/profile'][index],
          ),
        ),
        body: Stack(children: [
          const Positioned.fill(child: SettingsBackground()),
          SafeArea(
            child: Column(children: [
              SizedBox(
                height: 64,
                child: Row(children: [
                  IconButton(
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go('/settings'),
                    icon: const Icon(Icons.arrow_back, color: settingsPeach),
                  ),
                  Expanded(
                    child: Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700)),
                  ),
                  IconButton(
                    onPressed: () => context.go('/settings'),
                    icon: const Icon(Icons.settings_outlined,
                        color: settingsPeach),
                  ),
                ]),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(5, 20, 5, 24),
                  child: child,
                ),
              ),
            ]),
          ),
        ]),
      );
}

class SettingsGlassCard extends StatelessWidget {
  const SettingsGlassCard({required this.child, this.padding, super.key});
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: const Color(0x0DFFFFFF),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0x1FFFFFFF)),
        ),
        child: child,
      );
}

class SettingsBackground extends StatelessWidget {
  const SettingsBackground({super.key});
  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(.85, -.85),
            radius: 1.3,
            colors: [Color(0x22571BC1), Color(0xFF09090B)],
          ),
        ),
      );
}
