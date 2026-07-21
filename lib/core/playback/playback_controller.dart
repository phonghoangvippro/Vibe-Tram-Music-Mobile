import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

class PlaybackItem {
  const PlaybackItem(
      {required this.spotifyId,
      required this.title,
      required this.artist,
      this.coverUrl,
      this.audioUrl});
  final String spotifyId;
  final String title;
  final String artist;
  final String? coverUrl;
  final String? audioUrl;
}

class PlaybackController {
  PlaybackController._();
  static final instance = PlaybackController._();
  final current = ValueNotifier<PlaybackItem?>(null);
  final player = AudioPlayer();
  final queueVersion = ValueNotifier<int>(0);
  Map<String, dynamic>? currentTrack;
  List<Map<String, dynamic>> _queue = const [];
  int _queueIndex = -1;

  bool get hasPrevious => _queueIndex > 0;
  bool get hasNext => _queueIndex >= 0 && _queueIndex < _queue.length - 1;

  void select(Map<String, dynamic> track) {
    currentTrack = Map<String, dynamic>.from(track);
    current.value = PlaybackItem(
      spotifyId: '${track['spotify_id']}',
      title: '${track['title'] ?? ''}',
      artist: '${track['artist']?['name'] ?? ''}',
      coverUrl: track['cover_url'] as String?,
      audioUrl: track['audio_url'] as String?,
    );
  }

  Future<void> playTrack(Map<String, dynamic> track) async {
    select(track);
    final url = current.value?.audioUrl;
    if (url == null || url.isEmpty) {
      throw StateError('Bài hát này chưa có luồng âm thanh.');
    }
    await player.setUrl(url);
    player.play();
  }

  Future<void> playQueue(List<Map<String, dynamic>> tracks,
      {int startIndex = 0}) async {
    if (tracks.isEmpty) return;
    _queue = List<Map<String, dynamic>>.from(tracks);
    _queueIndex = startIndex.clamp(0, _queue.length - 1);
    queueVersion.value++;
    await playTrack(_queue[_queueIndex]);
  }

  Future<void> previous() async {
    if (!hasPrevious) {
      await player.seek(Duration.zero);
      return;
    }
    _queueIndex--;
    queueVersion.value++;
    await playTrack(_queue[_queueIndex]);
  }

  Future<void> next() async {
    if (!hasNext) return;
    _queueIndex++;
    queueVersion.value++;
    await playTrack(_queue[_queueIndex]);
  }

  Future<void> toggle() async {
    if (player.playing) {
      await player.pause();
    } else {
      player.play();
    }
  }
}
