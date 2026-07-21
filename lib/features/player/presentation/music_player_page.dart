import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const _orange = Color(0xFFFF7A00);
const _peach = Color(0xFFFFB68B);
const _muted = Color(0xFFE0C0AF);

class MusicPlayerPage extends StatefulWidget {
  const MusicPlayerPage({required this.songId, super.key});

  final String songId;

  @override
  State<MusicPlayerPage> createState() => _MusicPlayerPageState();
}

class _MusicPlayerPageState extends State<MusicPlayerPage> {
  bool isPlaying = true;
  bool shuffleEnabled = false;
  bool repeatEnabled = true;
  double progress = .45;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09090B),
      body: Stack(
        children: [
          const Positioned.fill(child: _PlayerBackground()),
          SafeArea(
            child: LayoutBuilder(builder: (context, constraints) {
              final artSize = math.min(
                340.0,
                math.min(
                    constraints.maxWidth - 56, constraints.maxHeight * .39),
              );
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(5, 12, 5, 28),
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(minHeight: constraints.maxHeight - 40),
                  child: Column(children: [
                    _PlayerTopBar(onClose: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/home');
                      }
                    }),
                    const SizedBox(height: 24),
                    _AlbumArtwork(size: artSize),
                    const SizedBox(height: 26),
                    const _TrackInformation(),
                    const SizedBox(height: 24),
                    _ProgressSection(
                        progress: progress,
                        onChanged: (value) => setState(() => progress = value)),
                    const SizedBox(height: 18),
                    _PlaybackControls(
                      isPlaying: isPlaying,
                      shuffleEnabled: shuffleEnabled,
                      repeatEnabled: repeatEnabled,
                      onPlayPause: () => setState(() => isPlaying = !isPlaying),
                      onShuffle: () =>
                          setState(() => shuffleEnabled = !shuffleEnabled),
                      onRepeat: () =>
                          setState(() => repeatEnabled = !repeatEnabled),
                    ),
                    const SizedBox(height: 27),
                    const _LyricsCard(),
                  ]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _PlayerBackground extends StatelessWidget {
  const _PlayerBackground();

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
                center: const Alignment(-.8, -.85),
                radius: 1.05,
                colors: [
                  const Color(0xFF571BC1).withValues(alpha: .3),
                  Colors.transparent
                ]),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                  center: const Alignment(.9, .85),
                  radius: 1,
                  colors: [_orange.withValues(alpha: .2), Colors.transparent]),
            ),
          ),
        ),
      );
}

class _PlayerTopBar extends StatelessWidget {
  const _PlayerTopBar({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Row(children: [
        _GlassIconButton(icon: Icons.expand_more, onPressed: onClose),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(children: [
            Text('ĐANG PHÁT TỪ PLAYLIST',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1)),
            SizedBox(height: 2),
            Text('Giai Điệu Gây Nghiện',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          ]),
        ),
        const SizedBox(width: 12),
        _GlassIconButton(icon: Icons.more_vert, onPressed: () {}),
      ]);
}

class _AlbumArtwork extends StatelessWidget {
  const _AlbumArtwork({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(
                color: Color(0x667B5CFF),
                blurRadius: 60,
                offset: Offset(0, 20)),
            BoxShadow(
                color: Color(0x4DFF7A00),
                blurRadius: 40,
                offset: Offset(0, 10)),
          ],
        ),
        child: const _Artwork(url: _albumUrl, radius: 28),
      );
}

class _TrackInformation extends StatelessWidget {
  const _TrackInformation();

  @override
  Widget build(BuildContext context) => const Column(children: [
        Text('Vũ Trụ Song Song',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 24,
                height: 1.3,
                fontWeight: FontWeight.w700,
                letterSpacing: -.3)),
        SizedBox(height: 5),
        Text('Ngọt ft. Chillies',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: _muted, fontSize: 16, fontWeight: FontWeight.w500)),
      ]);
}

class _ProgressSection extends StatelessWidget {
  const _ProgressSection({required this.progress, required this.onChanged});
  final double progress;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              activeTrackColor: _orange,
              inactiveTrackColor: const Color(0x1AFFFFFF),
              thumbColor: _peach,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 15),
              overlayColor: _orange.withValues(alpha: .15),
            ),
            child: Slider(value: progress, onChanged: onChanged),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatTime((234 * progress).round()),
                      style: const TextStyle(
                          color: _muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                  const Text('03:54',
                      style: TextStyle(
                          color: _muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600))
                ]),
          ),
        ]),
      );
}

class _PlaybackControls extends StatelessWidget {
  const _PlaybackControls(
      {required this.isPlaying,
      required this.shuffleEnabled,
      required this.repeatEnabled,
      required this.onPlayPause,
      required this.onShuffle,
      required this.onRepeat});
  final bool isPlaying;
  final bool shuffleEnabled;
  final bool repeatEnabled;
  final VoidCallback onPlayPause;
  final VoidCallback onShuffle;
  final VoidCallback onRepeat;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _ToggleControl(
              icon: Icons.shuffle,
              enabled: shuffleEnabled,
              onPressed: onShuffle),
          IconButton(
              onPressed: () {},
              iconSize: 38,
              color: Colors.white,
              icon: const Icon(Icons.skip_previous_rounded)),
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_orange, Color(0xFFFF4D00)]),
                boxShadow: [
                  BoxShadow(
                      color: Color(0x80FF7A00),
                      blurRadius: 30,
                      offset: Offset(0, 10))
                ]),
            child: IconButton(
                onPressed: onPlayPause,
                iconSize: 43,
                color: const Color(0xFF522300),
                icon: Icon(isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded)),
          ),
          IconButton(
              onPressed: () {},
              iconSize: 38,
              color: Colors.white,
              icon: const Icon(Icons.skip_next_rounded)),
          _ToggleControl(
              icon: Icons.repeat, enabled: repeatEnabled, onPressed: onRepeat),
        ]),
      );
}

class _ToggleControl extends StatelessWidget {
  const _ToggleControl(
      {required this.icon, required this.enabled, required this.onPressed});
  final IconData icon;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) =>
      Stack(alignment: Alignment.bottomCenter, children: [
        IconButton(
            onPressed: onPressed,
            icon: Icon(icon, color: enabled ? _peach : _muted)),
        if (enabled)
          const Positioned(
              bottom: 3,
              child: CircleAvatar(radius: 2, backgroundColor: _peach)),
      ]);
}

class _LyricsCard extends StatelessWidget {
  const _LyricsCard();

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 160),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
        decoration: BoxDecoration(
            color: const Color(0x0DFFFFFF),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0x1AFFFFFF))),
        child: const Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.lyrics_outlined, color: _muted, size: 16),
            SizedBox(width: 7),
            Text('LỜI BÀI HÁT',
                style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .7))
          ]),
          SizedBox(height: 15),
          Text('Tìm một thế giới khác nơi ta chưa từng...',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0x66E0C0AF), fontSize: 14)),
          SizedBox(height: 14),
          Text('Nơi những giấc mơ không còn dang dở',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: _peach,
                  fontSize: 21,
                  height: 1.35,
                  fontWeight: FontWeight.w700)),
          SizedBox(height: 14),
          Text('Và những lời hứa chẳng bao giờ phai...',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0x66E0C0AF), fontSize: 14)),
        ]),
      );
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({required this.icon, required this.onPressed});
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0x0DFFFFFF),
            border: Border.all(color: const Color(0x1AFFFFFF))),
        child: IconButton(
            onPressed: onPressed,
            padding: EdgeInsets.zero,
            icon: Icon(icon, size: 23)),
      );
}

class _Artwork extends StatelessWidget {
  const _Artwork({required this.url, this.radius = 0});
  final String url;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.network(url,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const ColoredBox(
                color: Color(0xFF2A2A2C),
                child: Center(
                    child: Icon(Icons.music_note, size: 52, color: _orange)))),
      );
}

String _formatTime(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

const _albumUrl =
    'https://lh3.googleusercontent.com/aida-public/AB6AXuBDc3VZVFDyLMmSsrWwFDH_yie3oar_JgqxYku9oilw6W-CXZ3SnOicHQ_X_r8B1-CDA5egPYgNtDhd0EHcEa5RxktlizC4Mm_Da9KA_0fvp9Zq0deuRB6pGlZxZFy52iHeLTcBi0Fd3__JZo6W_cOjgfiVOGJW8VM0Yu1o1tA3Te7Bp8lo-HNwJZqcyJ_2sDlDBocuTOCDGMYRZyOvIsQaePHReBN80AVvRwCrenYmAtjZLU2pMangSNjBsr2R5GmdqG-NiEQeeuA';
