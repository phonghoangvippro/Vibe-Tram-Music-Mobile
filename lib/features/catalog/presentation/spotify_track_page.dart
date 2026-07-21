import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/vibe_api.dart';
import '../../../core/playback/playback_controller.dart';

const _orange = Color(0xFFFF7A00);
const _peach = Color(0xFFFFB68B);
const _muted = Color(0xFFE0C0AF);

class AudiusTrackPage extends StatefulWidget {
  const AudiusTrackPage({required this.spotifyId, super.key});
  final String spotifyId;

  @override
  State<AudiusTrackPage> createState() => _AudiusTrackPageState();
}

class _AudiusTrackPageState extends State<AudiusTrackPage> {
  late final Future<Map<String, dynamic>> track;
  Map<String, dynamic>? initialTrack;
  bool favorite = false;
  bool shuffle = false;
  bool repeat = false;
  String? playbackError;

  AudioPlayer get player => PlaybackController.instance.player;

  @override
  void initState() {
    super.initState();
    final controller = PlaybackController.instance;
    final cached = controller.currentTrack;
    final cachedId = '${cached?['audius_id'] ?? cached?['spotify_id'] ?? ''}';
    final isCurrentTrack = cached != null && cachedId == widget.spotifyId;
    initialTrack = isCurrentTrack ? cached : null;
    track = isCurrentTrack
        ? Future<Map<String, dynamic>>.value(cached)
        : VibeApi.instance.track(widget.spotifyId);
    if (!isCurrentTrack) _startPlayback();
    if (ApiClient.instance.isAuthenticated) {
      VibeApi.instance.addHistory(widget.spotifyId).ignore();
    }
  }

  Future<void> _startPlayback() async {
    try {
      final item = await track;
      await PlaybackController.instance.playTrack(item);
      if (mounted) {
        setState(() => playbackError = null);
      }
    } catch (error) {
      if (mounted) {
        setState(() => playbackError = 'Không thể phát bài hát: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF09090B),
        body: Stack(children: [
          const Positioned.fill(child: _Background()),
          SafeArea(
            child: FutureBuilder<Map<String, dynamic>>(
              future: track,
              initialData: initialTrack,
              builder: (context, snapshot) {
                if (!snapshot.hasData && !snapshot.hasError) {
                  return const Center(
                      child: CircularProgressIndicator(color: _orange));
                }
                if (snapshot.hasError) {
                  return _ErrorState(
                      message: '${snapshot.error}', retry: _startPlayback);
                }
                return _PlayerContent(
                  item: snapshot.data!,
                  player: player,
                  favorite: favorite,
                  shuffle: shuffle,
                  repeat: repeat,
                  error: playbackError,
                  onClose: () =>
                      context.canPop() ? context.pop() : context.go('/home'),
                  onFavorite: _favorite,
                  onToggle: () => PlaybackController.instance.toggle(),
                  onShuffle: () => setState(() => shuffle = !shuffle),
                  onRepeat: _toggleRepeat,
                  onTimer: () => context.push('/sleep-timer'),
                );
              },
            ),
          ),
        ]),
      );

  Future<void> _toggleRepeat() async {
    final next = !repeat;
    await player.setLoopMode(next ? LoopMode.one : LoopMode.off);
    if (mounted) setState(() => repeat = next);
  }

  Future<void> _favorite() async {
    if (!ApiClient.instance.isAuthenticated) {
      if (mounted) context.push('/login');
      return;
    }
    final next = !favorite;
    try {
      await VibeApi.instance.favorite(widget.spotifyId, next);
      if (mounted) setState(() => favorite = next);
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }
}

class _PlayerContent extends StatelessWidget {
  const _PlayerContent({
    required this.item,
    required this.player,
    required this.favorite,
    required this.shuffle,
    required this.repeat,
    required this.onClose,
    required this.onFavorite,
    required this.onToggle,
    required this.onShuffle,
    required this.onRepeat,
    required this.onTimer,
    this.error,
  });

  final Map<String, dynamic> item;
  final AudioPlayer player;
  final bool favorite;
  final bool shuffle;
  final bool repeat;
  final String? error;
  final VoidCallback onClose;
  final VoidCallback onFavorite;
  final VoidCallback onToggle;
  final VoidCallback onShuffle;
  final VoidCallback onRepeat;
  final VoidCallback onTimer;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final artSize = math.min(330.0,
            math.min(constraints.maxWidth - 28, constraints.maxHeight * .41));
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(5, 8, 5, 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
            child: Column(children: [
              _TopBar(onClose: onClose),
              const SizedBox(height: 18),
              _ArtworkCard(size: artSize, url: item['cover_url'] as String?),
              const SizedBox(height: 24),
              Text('${item['title']}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 25, height: 1.25, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('${item['artist']?['name'] ?? ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: _muted,
                      fontSize: 16,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 22),
              _Progress(
                  player: player,
                  fallbackSeconds: item['duration_seconds'] as int? ?? 0),
              const SizedBox(height: 15),
              _Controls(
                player: player,
                shuffle: shuffle,
                repeat: repeat,
                onToggle: onToggle,
                onShuffle: onShuffle,
                onRepeat: onRepeat,
              ),
              const SizedBox(height: 20),
              _Actions(
                  favorite: favorite, onFavorite: onFavorite, onTimer: onTimer),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent)),
              ],
            ]),
          ),
        );
      });
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onClose});
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context) => Row(children: [
        _GlassButton(icon: Icons.keyboard_arrow_down, onPressed: onClose),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(children: [
            Text('ĐANG PHÁT',
                style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1)),
            SizedBox(height: 2),
            Text('Vibe Trạm',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(width: 50),
      ]);
}

class _ArtworkCard extends StatelessWidget {
  const _ArtworkCard({required this.size, required this.url});
  final double size;
  final String? url;
  @override
  Widget build(BuildContext context) => Container(
        width: size + 30,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: const Color(0xB31B171D),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white10),
          boxShadow: const [
            BoxShadow(
                color: Color(0x557B2CFF),
                blurRadius: 58,
                offset: Offset(0, 22)),
            BoxShadow(
                color: Color(0x40FF7A00),
                blurRadius: 38,
                offset: Offset(0, 12)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: SizedBox.square(
            dimension: size,
            child: url == null
                ? const ColoredBox(
                    color: Color(0xFF242426),
                    child: Icon(Icons.music_note, size: 90))
                : Image.network(url!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                        color: Color(0xFF242426),
                        child: Icon(Icons.music_note, size: 90))),
          ),
        ),
      );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.player, required this.fallbackSeconds});
  final AudioPlayer player;
  final int fallbackSeconds;
  @override
  Widget build(BuildContext context) => StreamBuilder<Duration>(
        stream: player.positionStream,
        builder: (context, positionSnapshot) => StreamBuilder<Duration?>(
          stream: player.durationStream,
          builder: (context, durationSnapshot) {
            final duration =
                durationSnapshot.data ?? Duration(seconds: fallbackSeconds);
            final position = positionSnapshot.data ?? Duration.zero;
            final max = math.max(1, duration.inMilliseconds).toDouble();
            final value =
                position.inMilliseconds.clamp(0, max.toInt()).toDouble();
            return Column(children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                    trackHeight: 5,
                    activeTrackColor: _orange,
                    inactiveTrackColor: Colors.white12,
                    thumbColor: _peach,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 6)),
                child: Slider(
                    value: value,
                    max: max,
                    onChanged: (next) =>
                        player.seek(Duration(milliseconds: next.round()))),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_time(position),
                          style: const TextStyle(color: _muted, fontSize: 11)),
                      Text(_time(duration),
                          style: const TextStyle(color: _muted, fontSize: 11)),
                    ]),
              ),
            ]);
          },
        ),
      );
}

class _Controls extends StatelessWidget {
  const _Controls(
      {required this.player,
      required this.shuffle,
      required this.repeat,
      required this.onToggle,
      required this.onShuffle,
      required this.onRepeat});
  final AudioPlayer player;
  final bool shuffle;
  final bool repeat;
  final VoidCallback onToggle;
  final VoidCallback onShuffle;
  final VoidCallback onRepeat;
  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
              onPressed: onShuffle,
              icon: Icon(Icons.shuffle, color: shuffle ? _orange : _muted)),
          IconButton(
              onPressed: () async {
                await PlaybackController.instance.previous();
                final id = PlaybackController.instance.current.value?.spotifyId;
                if (context.mounted && id != null) {
                  context.pushReplacement('/player/$id');
                }
              },
              icon: const Icon(Icons.skip_previous_rounded, size: 37)),
          StreamBuilder<PlayerState>(
            stream: player.playerStateStream,
            builder: (context, snapshot) {
              final state = snapshot.data;
              final busy = state?.processingState == ProcessingState.loading ||
                  state?.processingState == ProcessingState.buffering;
              return Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: _orange,
                    boxShadow: [
                      BoxShadow(color: Color(0x88FF7A00), blurRadius: 24)
                    ]),
                child: IconButton(
                  onPressed: busy ? null : onToggle,
                  color: Colors.black,
                  iconSize: 36,
                  icon: busy
                      ? const Padding(
                          padding: EdgeInsets.all(9),
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.black))
                      : Icon(state?.playing == true
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded),
                ),
              );
            },
          ),
          IconButton(
              onPressed: PlaybackController.instance.hasNext
                  ? () async {
                      await PlaybackController.instance.next();
                      final id =
                          PlaybackController.instance.current.value?.spotifyId;
                      if (context.mounted && id != null) {
                        context.pushReplacement('/player/$id');
                      }
                    }
                  : null,
              icon: const Icon(Icons.skip_next_rounded, size: 37)),
          IconButton(
              onPressed: onRepeat,
              icon: Icon(Icons.repeat_one_rounded,
                  color: repeat ? _orange : _muted)),
        ],
      );
}

class _Actions extends StatelessWidget {
  const _Actions(
      {required this.favorite,
      required this.onFavorite,
      required this.onTimer});
  final bool favorite;
  final VoidCallback onFavorite;
  final VoidCallback onTimer;
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconButton(
            onPressed: onFavorite,
            icon: Icon(favorite ? Icons.favorite : Icons.favorite_border,
                color: favorite ? Colors.pinkAccent : _muted)),
        const SizedBox(width: 54),
        IconButton(
            onPressed: onTimer,
            icon: const Icon(Icons.timer_outlined, color: _muted)),
      ]);
}

// Hidden until a real lyrics field is available from the API.
// ignore: unused_element
class _LyricsCard extends StatelessWidget {
  const _LyricsCard();
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0x701B171D),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white10),
        ),
        child: const Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.lyrics_outlined, color: _muted, size: 17),
            SizedBox(width: 7),
            Text('LỜI BÀI HÁT',
                style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .8)),
          ]),
          SizedBox(height: 18),
          Text('Lời bài hát đang được cập nhật',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0x99E0C0AF), fontSize: 15)),
        ]),
      );
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, required this.onPressed});
  final IconData icon;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white10,
            border: Border.all(color: Colors.white12)),
        child: IconButton(onPressed: onPressed, icon: Icon(icon)),
      );
}

class _Background extends StatelessWidget {
  const _Background();
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
              center: Alignment(-.85, -.85),
              radius: 1.1,
              colors: [Color(0x554C16A6), Color(0x00131315)]),
        ),
        child: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
                center: Alignment(.9, .85),
                radius: 1,
                colors: [Color(0x3DFF7A00), Color(0x0009090B)]),
          ),
        ),
      );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.retry});
  final String message;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Center(
          child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: retry, child: const Text('Thử lại')),
        ]),
      ));
}

String _time(Duration value) =>
    '${value.inMinutes.remainder(60).toString().padLeft(2, '0')}:'
    '${value.inSeconds.remainder(60).toString().padLeft(2, '0')}';
