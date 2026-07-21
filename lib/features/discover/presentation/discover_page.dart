import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/vibe_api.dart';

const _orange = Color(0xFFFF7A00);
const _muted = Color(0xFFE0C0AF);

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});
  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  String genre = 'nhạc Việt';
  late Future<Map<String, dynamic>> data;

  @override
  void initState() {
    super.initState();
    data = VibeApi.instance.discover(genre: genre);
  }

  void _reload() => setState(() {
        data = VibeApi.instance.discover(genre: genre);
      });

  void _selectGenre(String value) {
    if (value == genre) return;
    setState(() {
      genre = value;
      data = VibeApi.instance.discover(genre: value);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF09090B),
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: _orange,
            onRefresh: () async => _reload(),
            child: CustomScrollView(slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(5, 12, 5, 12),
                sliver: SliverList.list(children: [
                  Row(children: [
                    const Expanded(
                        child: Text('Khám phá',
                            style: TextStyle(
                                fontSize: 30, fontWeight: FontWeight.w800))),
                    IconButton(
                        onPressed: () => context.push('/search'),
                        icon: const Icon(Icons.search)),
                  ]),
                  const SizedBox(height: 10),
                  TextField(
                    readOnly: true,
                    onTap: () => context.push('/search'),
                    decoration: InputDecoration(
                      hintText: 'Tìm bài hát, nghệ sĩ...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: const Color(0xFF171719),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _Genres(selected: genre, onSelected: _selectGenre),
                  const SizedBox(height: 22),
                  FutureBuilder<Map<String, dynamic>>(
                    future: data,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SizedBox(
                            height: 300,
                            child: Center(
                                child:
                                    CircularProgressIndicator(color: _orange)));
                      }
                      if (snapshot.hasError) {
                        return _Message(
                            text: '${snapshot.error}', retry: _reload);
                      }
                      final tracks = (snapshot.data?['tracks'] as List? ?? [])
                          .cast<Map<String, dynamic>>();
                      if (tracks.isEmpty) {
                        return _Message(
                            text: 'Không tìm thấy nhạc cho thể loại này.',
                            retry: _reload);
                      }
                      return _Results(tracks: tracks, query: genre);
                    },
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );
}

class _Genres extends StatelessWidget {
  const _Genres({required this.selected, required this.onSelected});
  final String selected;
  final ValueChanged<String> onSelected;
  static const values = [
    'nhạc Việt',
    'pop',
    'electronic',
    'hip-hop',
    'r&b',
    'rock',
    'chill'
  ];
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: ListView.separated(
          clipBehavior: Clip.none,
          scrollDirection: Axis.horizontal,
          itemCount: values.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, index) {
            final value = values[index];
            return Center(
              child: _GenrePill(
                label: value.toUpperCase(),
                selected: selected == value,
                onTap: () => onSelected(value),
              ),
            );
          },
        ),
      );
}

class _GenrePill extends StatelessWidget {
  const _GenrePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const inactive = _muted;
    const active = _orange;
    final color = selected ? active : inactive;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? const Color(0x1AFF7A00) : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color:
                  selected ? const Color(0xFFFF8500) : const Color(0xB3E0C0AF),
              width: selected ? 1.4 : 1.2,
            ),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x4DFF7A00),
                      blurRadius: 12,
                      spreadRadius: 0,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              shadows: selected
                  ? const [Shadow(color: active, blurRadius: 10)]
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.tracks, required this.query});
  final List<Map<String, dynamic>> tracks;
  final String query;
  @override
  Widget build(BuildContext context) {
    final artists = <String, Map<String, dynamic>>{};
    for (final track in tracks) {
      final artist = (track['artist'] as Map?)?.cast<String, dynamic>();
      if (artist != null && artist['id'] != null) {
        artists['${artist['id']}'] = artist;
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _ChartBanner(track: tracks.first, query: query),
      if (artists.isNotEmpty) ...[
        const SizedBox(height: 25),
        const _Title('Nghệ sĩ thịnh hành'),
        const SizedBox(height: 10),
        SizedBox(
          height: 115,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: artists.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final artist = artists.values.elementAt(index);
              return GestureDetector(
                onTap: () => context.push('/artist/${artist['id']}'),
                child: SizedBox(
                  width: 82,
                  child: Column(children: [
                    CircleAvatar(
                      radius: 38,
                      backgroundColor: const Color(0xFF242426),
                      backgroundImage: artist['avatar_url'] == null
                          ? null
                          : NetworkImage('${artist['avatar_url']}'),
                      child: artist['avatar_url'] == null
                          ? const Icon(Icons.person, size: 34)
                          : null,
                    ),
                    const SizedBox(height: 6),
                    Text('${artist['name']}',
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ]),
                ),
              );
            },
          ),
        ),
      ],
      const SizedBox(height: 25),
      _Title('Album mới phát hành',
          onMore: () =>
              context.push(_collectionRoute('Album mới phát hành', query))),
      const SizedBox(height: 10),
      SizedBox(
        height: 205,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: tracks.skip(1).take(10).length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, index) => _TrackCard(track: tracks[index + 1]),
        ),
      ),
      const SizedBox(height: 25),
      const _Title('Tâm trạng & Thể loại'),
      const SizedBox(height: 12),
      const _MoodGrid(),
    ]);
  }
}

class _ChartBanner extends StatelessWidget {
  const _ChartBanner({required this.track, required this.query});
  final Map<String, dynamic> track;
  final String query;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () =>
            context.push(_collectionRoute('Top nhạc Việt thịnh hành', query)),
        child: Container(
          height: 245,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                  colors: [Color(0xFFFF7A00), Color(0xFF571BC1)])),
          child: Stack(fit: StackFit.expand, children: [
            _Artwork(url: track['cover_url'] as String?),
            const DecoratedBox(
                decoration: BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xE6000000)]))),
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const Text('BẢNG XẾP HẠNG',
                          style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      const Text('Top nhạc Việt\nThịnh hành',
                          style: TextStyle(
                              fontSize: 28,
                              height: 1.1,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 5),
                      Text('${track['title']}',
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ])),
                CircleAvatar(
                    radius: 24,
                    backgroundColor: _orange,
                    child: IconButton(
                        onPressed: () => context.push(_collectionRoute(
                            'Top nhạc Việt thịnh hành', query)),
                        icon: const Icon(Icons.arrow_forward,
                            color: Colors.black))),
              ]),
            ),
          ]),
        ),
      );
}

class _MoodGrid extends StatelessWidget {
  const _MoodGrid();
  static const moods = [
    ('Năng lượng', 'electronic', Color(0xFFB14800)),
    ('Thư giãn', 'chill', Color(0xFF087E91)),
    ('Lãng mạn', 'love', Color(0xFF8D315E)),
    ('Tập trung', 'focus', Color(0xFF303C72)),
  ];
  @override
  Widget build(BuildContext context) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: moods.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.8,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10),
        itemBuilder: (context, index) {
          final mood = moods[index];
          return InkWell(
            onTap: () => context.push(_collectionRoute(mood.$1, mood.$2)),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: mood.$3, borderRadius: BorderRadius.circular(24)),
              child: Text(mood.$1,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700)),
            ),
          );
        },
      );
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({required this.track});
  final Map<String, dynamic> track;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () {
          final artist = '${track['artist']?['name'] ?? ''}'.trim();
          context.push(_collectionRoute(
              artist.isEmpty ? '${track['title']}' : artist,
              artist.isEmpty ? '${track['title']}' : artist));
        },
        child: SizedBox(
          width: 150,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox.square(
                  dimension: 150,
                  child: _Artwork(url: track['cover_url'] as String?)),
            ),
            const SizedBox(height: 7),
            Text('${track['title']}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            Text('${track['artist']?['name'] ?? ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _muted, fontSize: 12)),
          ]),
        ),
      );
}

String _collectionRoute(String title, String query) =>
    '/collection?title=${Uri.encodeQueryComponent(title)}&q=${Uri.encodeQueryComponent(query)}';

// ignore: unused_element
class _TrackTile extends StatelessWidget {
  const _TrackTile({required this.track});
  final Map<String, dynamic> track;
  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
        onTap: () => context.push('/player/${track['audius_id']}'),
        leading: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox.square(
                dimension: 58,
                child: _Artwork(url: track['cover_url'] as String?))),
        title: Text('${track['title']}',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${track['artist']?['name'] ?? ''}',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const CircleAvatar(
            backgroundColor: _orange,
            child: Icon(Icons.play_arrow, color: Colors.black)),
      );
}

class _Artwork extends StatelessWidget {
  const _Artwork({required this.url});
  final String? url;
  @override
  Widget build(BuildContext context) => url == null
      ? const ColoredBox(
          color: Color(0xFF242426), child: Icon(Icons.music_note))
      : Image.network(url!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const ColoredBox(
              color: Color(0xFF242426), child: Icon(Icons.music_note)));
}

class _Title extends StatelessWidget {
  const _Title(this.text, {this.onMore});
  final String text;
  final VoidCallback? onMore;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w800))),
        if (onMore != null)
          TextButton(
              onPressed: onMore,
              child: const Text('Xem thêm', style: TextStyle(color: _orange))),
      ]);
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.retry});
  final String text;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 55),
        child: Column(children: [
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: retry, child: const Text('Thử lại')),
        ]),
      );
}
