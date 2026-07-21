import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/vibe_api.dart';

class SearchResultsPage extends StatefulWidget {
  const SearchResultsPage({required this.initialQuery, super.key});
  final String initialQuery;

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  static const pageSize = 20;
  late final TextEditingController query;
  final scroll = ScrollController();
  final tracks = <Map<String, dynamic>>[];
  final artists = <String, Map<String, dynamic>>{};
  bool loading = false;
  bool hasMore = true;
  String? error;
  int generation = 0;

  @override
  void initState() {
    super.initState();
    query = TextEditingController(text: widget.initialQuery);
    scroll.addListener(_onScroll);
    if (query.text.trim().isNotEmpty) _newSearch();
  }

  @override
  void dispose() {
    query.dispose();
    scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (scroll.position.extentAfter < 500) _loadNext();
  }

  Future<void> _newSearch() async {
    final text = query.text.trim();
    if (text.isEmpty) return;
    generation++;
    tracks.clear();
    artists.clear();
    hasMore = true;
    error = null;
    if (mounted) setState(() {});
    await _loadNext(requestGeneration: generation);
  }

  Future<void> _loadNext({int? requestGeneration}) async {
    if (loading || !hasMore || query.text.trim().isEmpty) return;
    final currentGeneration = requestGeneration ?? generation;
    setState(() => loading = true);
    try {
      final data = await VibeApi.instance
          .search(query.text.trim(), offset: tracks.length, limit: pageSize);
      if (!mounted || currentGeneration != generation) return;
      final page = (data['tracks'] as List? ?? []).cast<Map<String, dynamic>>();
      for (final item in page) {
        if (!tracks.any((old) => old['audius_id'] == item['audius_id'])) {
          tracks.add(item);
        }
      }
      for (final raw in (data['artists'] as List? ?? [])) {
        final artist = (raw as Map).cast<String, dynamic>();
        if (artist['id'] != null) artists['${artist['id']}'] = artist;
      }
      hasMore = page.length == pageSize;
      error = null;
    } catch (exception) {
      if (mounted && currentGeneration == generation) error = '$exception';
    } finally {
      if (mounted && currentGeneration == generation) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF09090B),
        appBar: AppBar(
            backgroundColor: Colors.transparent, title: const Text('Tìm kiếm')),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Column(children: [
            TextField(
              controller: query,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _newSearch(),
              decoration: InputDecoration(
                hintText: 'Bài hát hoặc nghệ sĩ...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                    onPressed: _newSearch,
                    icon: const Icon(Icons.arrow_forward)),
                filled: true,
                fillColor: const Color(0xFF171719),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(child: _body()),
          ]),
        ),
      );

  Widget _body() {
    if (query.text.trim().isEmpty && tracks.isEmpty) {
      return const Center(
          child: Text('Nhập từ khóa để tìm bài hát hoặc nghệ sĩ'));
    }
    if (tracks.isEmpty && loading) {
      return const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF7A00)));
    }
    if (tracks.isEmpty && error != null) {
      return _Status(text: error!, action: _loadNext);
    }
    if (tracks.isEmpty) {
      return const Center(
          child: Text(
              'Không tìm thấy kết quả.\nHãy thử tên bài hát hoặc nghệ sĩ cụ thể.',
              textAlign: TextAlign.center));
    }

    return ListView.builder(
      controller: scroll,
      itemCount: tracks.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(5, 12, 5, 8),
            child: Text('${tracks.length} bài hát đã tải',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          );
        }
        if (index == tracks.length + 1) {
          if (loading) {
            return const Padding(
                padding: EdgeInsets.all(22),
                child: Center(
                    child:
                        CircularProgressIndicator(color: Color(0xFFFF7A00))));
          }
          if (error != null) return _Status(text: error!, action: _loadNext);
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
                child: Text(hasMore
                    ? 'Cuộn để tải thêm'
                    : 'Đã hiển thị toàn bộ kết quả')),
          );
        }
        final track = tracks[index - 1];
        return ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          leading: _Image(url: track['cover_url'] as String?),
          title: Text('${track['title'] ?? ''}',
              maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('${track['artist']?['name'] ?? ''}',
              maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: const CircleAvatar(
              backgroundColor: Color(0xFFFF7A00),
              child: Icon(Icons.play_arrow, color: Colors.black)),
          onTap: () => context.push('/player/${track['audius_id']}'),
        );
      },
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.text, required this.action});
  final String text;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: action, child: const Text('Thử lại')),
        ]),
      );
}

class _Image extends StatelessWidget {
  const _Image({required this.url});
  final String? url;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox.square(
          dimension: 54,
          child: url == null
              ? const ColoredBox(
                  color: Color(0xFF242426), child: Icon(Icons.music_note))
              : Image.network(url!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                      color: Color(0xFF242426), child: Icon(Icons.music_note))),
        ),
      );
}
