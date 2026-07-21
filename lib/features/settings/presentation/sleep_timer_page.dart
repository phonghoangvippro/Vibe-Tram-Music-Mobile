import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../navigation/main_shell.dart';
import '../../../core/network/vibe_api.dart';

const _orange = Color(0xFFFF7A00);
const _peach = Color(0xFFFFB68B);
const _cyan = Color(0xFF3CD7FF);
const _muted = Color(0xFFE0C0AF);

class SleepTimerPage extends StatefulWidget {
  const SleepTimerPage({super.key});

  @override
  State<SleepTimerPage> createState() => _SleepTimerPageState();
}

class _SleepTimerPageState extends State<SleepTimerPage> {
  int selectedMinutes = 30;
  int remainingSeconds = 30 * 60;
  bool isRunning = false;
  bool finishCurrentSong = false;
  Timer? timer;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void selectDuration(int minutes) {
    if (isRunning) return;
    setState(() {
      selectedMinutes = minutes;
      remainingSeconds = minutes * 60;
      finishCurrentSong = false;
    });
  }

  void toggleTimer() {
    if (isRunning) {
      timer?.cancel();
      setState(() => isRunning = false);
      return;
    }
    setState(() => isRunning = true);
    VibeApi.instance.updateSettings({
      'sleep_timer_minutes': selectedMinutes,
      'finish_current_song': finishCurrentSong,
    }).ignore();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (remainingSeconds <= 1) {
        timer?.cancel();
        setState(() {
          remainingSeconds = 0;
          isRunning = false;
        });
      } else {
        setState(() => remainingSeconds--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalSeconds = math.max(1, selectedMinutes * 60);
    final progress = remainingSeconds / totalSeconds;
    return Scaffold(
      backgroundColor: const Color(0xFF09090B),
      bottomNavigationBar: PersistentBottomControls(
        selectedIndex: 3,
        onSelected: (index) => context.go(
          const ['/home', '/discover', '/library', '/profile'][index],
        ),
      ),
      body: Stack(children: [
        const Positioned.fill(child: _TimerBackground()),
        SafeArea(
          child: Column(children: [
            _SettingsAppBar(
              title: 'Hẹn giờ tắt',
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/profile'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(5, 24, 5, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(children: [
                    SizedBox(
                      width: 270,
                      height: 270,
                      child: Stack(alignment: Alignment.center, children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                            color: _orange,
                            backgroundColor: const Color(0x0DFFFFFF),
                          ),
                        ),
                        Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(_formatDuration(remainingSeconds),
                              style: const TextStyle(
                                  fontSize: 34, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 5),
                          const Text('CÒN LẠI',
                              style: TextStyle(
                                  color: _muted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1)),
                        ]),
                      ]),
                    ),
                    const SizedBox(height: 36),
                    GridView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _durations.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              mainAxisExtent: 112),
                      itemBuilder: (_, index) {
                        final option = _durations[index];
                        final selected =
                            selectedMinutes == option.$1 && !finishCurrentSong;
                        return _TimerOption(
                          minutes: option.$1,
                          label: option.$2,
                          icon: option.$3,
                          selected: selected,
                          onTap: () => selectDuration(option.$1),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    _GlassPanel(
                      child: ListTile(
                        onTap: isRunning
                            ? null
                            : () => setState(
                                () => finishCurrentSong = !finishCurrentSong),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 6),
                        leading: const Icon(Icons.music_note, color: _cyan),
                        title: const Text('Kết thúc bài hát này',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                        trailing: Icon(
                            finishCurrentSong
                                ? Icons.check_circle
                                : Icons.chevron_right,
                            color: finishCurrentSong ? _orange : _muted),
                      ),
                    ),
                    const SizedBox(height: 38),
                    FilledButton.icon(
                      onPressed: toggleTimer,
                      icon: Icon(isRunning
                          ? Icons.stop_rounded
                          : Icons.play_arrow_rounded),
                      label: Text(isRunning ? 'Dừng lại' : 'Bắt đầu'),
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(58),
                          backgroundColor:
                              isRunning ? const Color(0xFF2A2A2C) : _orange,
                          foregroundColor: isRunning
                              ? Colors.white
                              : const Color(0xFF522300),
                          textStyle: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w700),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30))),
                    ),
                    const SizedBox(height: 12),
                    const Text('Nhạc sẽ tự động dừng khi hết thời gian',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted, fontSize: 13)),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _TimerOption extends StatelessWidget {
  const _TimerOption(
      {required this.minutes,
      required this.label,
      required this.icon,
      required this.selected,
      required this.onTap});
  final int minutes;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: _GlassPanel(
          selected: selected,
          padding: const EdgeInsets.all(18),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: selected ? _orange : _peach),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700))
              ]),
        ),
      );
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child, this.padding, this.selected = false});
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
      padding: padding,
      decoration: BoxDecoration(
          color: selected ? const Color(0x14FFFFFF) : const Color(0x0DFFFFFF),
          borderRadius: BorderRadius.circular(24),
          border:
              Border.all(color: selected ? _orange : const Color(0x1AFFFFFF)),
          boxShadow: selected
              ? const [BoxShadow(color: Color(0x33FF7A00), blurRadius: 24)]
              : null),
      child: child);
}

class _TimerBackground extends StatelessWidget {
  const _TimerBackground();

  @override
  Widget build(BuildContext context) => DecoratedBox(
          decoration: BoxDecoration(
              gradient: RadialGradient(colors: [
        const Color(0xFF571BC1).withValues(alpha: .18),
        const Color(0xFF09090B)
      ], radius: 1.1)));
}

class _SettingsAppBar extends StatelessWidget {
  const _SettingsAppBar({required this.title, required this.onBack});
  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => SizedBox(
      height: 62,
      child: Row(children: [
        IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: _muted)),
        Expanded(
            child: Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: _peach, fontSize: 22, fontWeight: FontWeight.w700))),
        IconButton(
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.settings_outlined, color: _muted))
      ]));
}

String _formatDuration(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

const _durations = [
  (15, '15 phút', Icons.timer_outlined),
  (30, '30 phút', Icons.timer_10_outlined),
  (45, '45 phút', Icons.hourglass_bottom),
  (60, '1 giờ', Icons.hourglass_empty),
];
