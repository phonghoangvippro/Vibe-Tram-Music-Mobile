import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/vibe_api.dart';
import '../../../core/playback/playback_controller.dart';
import '../../navigation/main_shell.dart';

const _orange = Color(0xFFFF7A00);
const _pink = Color(0xFFFF168B);
const _muted = Color(0xFFE0C0AF);

class CollectionPage extends StatefulWidget {
  const CollectionPage({required this.title, required this.query, super.key});
  final String title;
  final String query;

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  static const pageSize = 20;
  final scroll = ScrollController();
  final tracks = <Map<String, dynamic>>[];
  bool loading = false;
  bool hasMore = true;
  String? error;

  @override
  void initState() {
    super.initState();
    scroll.addListener(() {
      if (scroll.position.extentAfter < 450) _loadNext();
    });
    _loadNext();
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<void> _loadNext() async {
    if (loading || !hasMore) return;
    setState(() => loading = true);
    try {
      final response = await VibeApi.instance
          .search(widget.query, offset: tracks.length, limit: pageSize);
      final page =
          (response['tracks'] as List? ?? []).cast<Map<String, dynamic>>();
      for (final track in page) {
        if (!tracks.any((item) => item['audius_id'] == track['audius_id'])) {
          tracks.add(track);
        }
      }
      hasMore = page.length == pageSize;
      error = null;
    } catch (exception) {
      error = '$exception';
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _play(Map<String, dynamic> track) async {
    final index =
        tracks.indexWhere((item) => item['audius_id'] == track['audius_id']);
    await PlaybackController.instance
        .playQueue(tracks, startIndex: index < 0 ? 0 : index);
    if (mounted) context.push('/player/${track['audius_id']}');
  }

  Future<void> _shuffle() async {
    if (tracks.isEmpty) return;
    final shuffled = [...tracks]..shuffle();
    await PlaybackController.instance.playQueue(shuffled);
    if (mounted) context.push('/player/${shuffled.first['audius_id']}');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF09090B),
        bottomNavigationBar: PersistentBottomControls(
          selectedIndex: 1,
          onSelected: (index) => context
              .go(const ['/home', '/discover', '/library', '/profile'][index]),
        ),
        body: SafeArea(
          bottom: false,
          child: CustomScrollView(controller: scroll, slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: const Color(0xEE09090B),
              leading: IconButton(
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go('/discover'),
                  icon: const Icon(Icons.arrow_back)),
              title: const Text('Vibe Trạm',
                  style: TextStyle(
                      color: _orange,
                      fontSize: 17,
                      fontWeight: FontWeight.w800)),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(5, 8, 5, 22),
              sliver: SliverList.list(children: [
                if (tracks.isNotEmpty) _Hero(track: tracks.first),
                const SizedBox(height: 14),
                const Text('TUYỂN TẬP ÂM NHẠC',
                    style: TextStyle(
                        color: Color(0xFF3CD7FF),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1)),
                const SizedBox(height: 6),
                Text(widget.title,
                    style: const TextStyle(
                        fontSize: 27,
                        height: 1.15,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Text(
                    tracks.isEmpty
                        ? 'Đang tải danh sách...'
                        : '${tracks.length} bài hát đã tải',
                    style: const TextStyle(color: _muted, fontSize: 12)),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed:
                          tracks.isEmpty ? null : () => _play(tracks.first),
                      style: FilledButton.styleFrom(
                        backgroundColor: _pink,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Phát tất cả'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: tracks.isEmpty ? null : _shuffle,
                      style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15)),
                      icon: const Icon(Icons.shuffle),
                      label: const Text('Trộn bài'),
                    ),
                  ),
                ]),
                const SizedBox(height: 24),
                if (tracks.isNotEmpty)
                  const Text('DANH SÁCH BÀI HÁT',
                      style: TextStyle(
                          color: _muted,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .8)),
              ]),
            ),
            if (tracks.isNotEmpty)
              SliverList.builder(
                itemCount: tracks.length,
                itemBuilder: (context, index) => _TrackRow(
                    index: index + 1,
                    track: tracks[index],
                    onTap: () => _play(tracks[index])),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Center(
                  child: loading
                      ? const CircularProgressIndicator(color: _orange)
                      : error != null
                          ? OutlinedButton(
                              onPressed: _loadNext,
                              child: const Text('Thử lại'))
                          : Text(
                              hasMore
                                  ? 'Cuộn để tải thêm'
                                  : 'Đã tải toàn bộ danh sách',
                              style: const TextStyle(color: _muted)),
                ),
              ),
            ),
          ]),
        ),
      );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.track});
  final Map<String, dynamic> track;
  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
              color: const Color(0xCC171719),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white12),
              boxShadow: const [
                BoxShadow(color: Color(0x553E0F60), blurRadius: 45),
                BoxShadow(color: Color(0x33FF7A00), blurRadius: 30),
              ]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 1,
              child: track['cover_url'] == null
                  ? const ColoredBox(
                      color: Color(0xFF242426),
                      child: Icon(Icons.music_note, size: 80))
                  : Image.network('${track['cover_url']}', fit: BoxFit.cover),
            ),
          ),
        ),
      );
}

class _TrackRow extends StatelessWidget {
  const _TrackRow(
      {required this.index, required this.track, required this.onTap});
  final int index;
  final Map<String, dynamic> track;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
        onTap: onTap,
        leading: SizedBox(
          width: 66,
          child: Row(children: [
            SizedBox(
                width: 22,
                child: Text('$index',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _muted, fontSize: 12))),
            const SizedBox(width: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: SizedBox.square(
                dimension: 39,
                child: track['cover_url'] == null
                    ? const ColoredBox(
                        color: Color(0xFF242426),
                        child: Icon(Icons.music_note, size: 18))
                    : Image.network('${track['cover_url']}', fit: BoxFit.cover),
              ),
            ),
          ]),
        ),
        title: Text('${track['title']}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        subtitle: Text('${track['artist']?['name'] ?? ''}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: _muted, fontSize: 11)),
        trailing: Text(_duration(track['duration_seconds']),
            style: const TextStyle(color: _muted, fontSize: 11)),
      );
}

String _duration(dynamic raw) {
  final seconds = (raw as num?)?.toInt() ?? 0;
  return '${(seconds ~/ 60).toString().padLeft(2, '0')}:'
      '${(seconds % 60).toString().padLeft(2, '0')}';
}
