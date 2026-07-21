import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../library/presentation/library_page.dart';
import '../../core/playback/playback_controller.dart';

class MainShell extends StatelessWidget {
  const MainShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: PersistentBottomControls(
        selectedIndex: navigationShell.currentIndex,
        onSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}

class PersistentBottomControls extends StatefulWidget {
  const PersistentBottomControls({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<PersistentBottomControls> createState() =>
      _PersistentBottomControlsState();
}

class _PersistentBottomControlsState extends State<PersistentBottomControls> {
  @override
  Widget build(BuildContext context) {
    final scaledLabelSize = MediaQuery.textScalerOf(context).scale(12);
    final navigationHeight =
        66 + ((scaledLabelSize - 12).clamp(0, 24) * 3).toDouble();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ValueListenableBuilder<PlaybackItem?>(
          valueListenable: PlaybackController.instance.current,
          builder: (context, current, _) => current == null
              ? const SizedBox.shrink()
              : StreamBuilder<bool>(
                  stream: PlaybackController.instance.player.playingStream,
                  initialData: PlaybackController.instance.player.playing,
                  builder: (context, state) => Padding(
                    padding: const EdgeInsets.fromLTRB(5, 4, 5, 5),
                    child: LibraryMiniPlayer(
                      isPlaying: state.data ?? false,
                      onToggle: PlaybackController.instance.toggle,
                    ),
                  ),
                ),
        ),
        _VibeBottomNavigation(
          height: navigationHeight,
          selectedIndex: widget.selectedIndex,
          onSelected: widget.onSelected,
        ),
      ],
    );
  }
}

class _VibeBottomNavigation extends StatelessWidget {
  const _VibeBottomNavigation({
    required this.height,
    required this.selectedIndex,
    required this.onSelected,
  });

  final double height;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const items = [
    (Icons.home_outlined, Icons.home, 'Trang chủ'),
    (Icons.explore_outlined, Icons.explore, 'Khám phá'),
    (Icons.library_music_outlined, Icons.library_music, 'Thư viện'),
    (Icons.person_outline, Icons.person, 'Cá nhân'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF101012),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(top: BorderSide(color: Color(0x1FFFFFFF))),
        boxShadow: [
          BoxShadow(
            color: Color(0xB3000000),
            blurRadius: 30,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: height,
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              return Expanded(
                child: _NavigationItem(
                  icon: selectedIndex == index ? item.$2 : item.$1,
                  label: item.$3,
                  selected: selectedIndex == index,
                  onTap: () => onSelected(index),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const inactive = Color(0xFFE0C0AF);
    const active = Color(0xFFFF8500);
    final color = selected ? active : inactive;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 7),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: selected
                      ? const [
                          BoxShadow(
                            color: Color(0x99FF7A00),
                            blurRadius: 16,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 27,
                  shadows: selected
                      ? const [Shadow(color: active, blurRadius: 12)]
                      : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .1,
                  shadows: selected
                      ? const [Shadow(color: active, blurRadius: 10)]
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
