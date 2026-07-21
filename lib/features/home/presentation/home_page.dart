import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/vibe_api.dart';
import '../../../core/account/account_controller.dart';
import '../../../core/account/account_avatar.dart';

const _orange = Color(0xFFFF7A00);
const _muted = Color(0xFFE0C0AF);

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<Map<String, dynamic>> data;

  @override
  void initState() {
    super.initState();
    data = VibeApi.instance.home();
  }

  void _reload() => setState(() => data = VibeApi.instance.home());

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF09090B),
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: _orange,
            onRefresh: () async => _reload(),
            child: CustomScrollView(slivers: [
              const SliverToBoxAdapter(child: _Header()),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(5, 8, 5, 12),
                sliver: SliverList.list(children: [
                  const _Search(),
                  const SizedBox(height: 16),
                  FutureBuilder<Map<String, dynamic>>(
                    future: data,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SizedBox(
                            height: 260,
                            child: Center(
                                child:
                                    CircularProgressIndicator(color: _orange)));
                      }
                      if (snapshot.hasError) {
                        return _ErrorState(
                            error: '${snapshot.error}', retry: _reload);
                      }
                      final tracks =
                          (snapshot.data?['trending_tracks'] as List? ?? [])
                              .cast<Map<String, dynamic>>();
                      if (tracks.isEmpty) {
                        return _ErrorState(
                            error: 'Chưa tải được dữ liệu âm nhạc.',
                            retry: _reload);
                      }
                      return _HomeContent(tracks: tracks);
                    },
                  ),
                ]),
              ),
            ]),
          ),
        ),
      );
}

class _Header extends StatefulWidget {
  const _Header();
  @override
  State<_Header> createState() => _HeaderState();
}

class _HeaderState extends State<_Header> {
  @override
  void initState() {
    super.initState();
    AccountController.instance.load();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(5, 8, 5, 8),
        child: ValueListenableBuilder<Map<String, dynamic>?>(
          valueListenable: AccountController.instance.user,
          builder: (context, account, _) {
            final name = '${account?['name'] ?? 'Khách'}';
            final avatar = account?['avatar_url'] as String?;
            return Row(children: [
              GestureDetector(
                onTap: () => context.go('/profile'),
                child: AccountAvatar(radius: 21, url: avatar),
              ),
              const SizedBox(width: 10),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text('Chào bạn,',
                        style: TextStyle(color: _muted, fontSize: 13)),
                    Text(name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: _orange,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                  ])),
              IconButton(
                  onPressed: () => context.push('/settings'),
                  icon: const Icon(Icons.settings_outlined)),
            ]);
          },
        ),
      );
}

class _Search extends StatelessWidget {
  const _Search();
  @override
  Widget build(BuildContext context) => TextField(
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
      );
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.tracks});
  final List<Map<String, dynamic>> tracks;

  @override
  Widget build(BuildContext context) {
    final hero = tracks.first;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _HeroTrack(track: hero),
      const SizedBox(height: 25),
      _Title('Nghe gần đây',
          onMore: () =>
              context.push(_collectionRoute('Nghe gần đây', 'nhạc Việt'))),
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
      const SizedBox(height: 24),
      _Title('Thịnh hành ngay bây giờ',
          onMore: () => context.push(
              _collectionRoute('Thịnh hành ngay bây giờ', 'Vietnamese music'))),
      const SizedBox(height: 10),
      ...tracks.take(5).map((track) => _TrackTile(track: track)),
      const SizedBox(height: 24),
      const _Title('Khám phá thể loại'),
      const SizedBox(height: 12),
      const _Genres(),
    ]);
  }
}

class _HeroTrack extends StatelessWidget {
  const _HeroTrack({required this.track});
  final Map<String, dynamic> track;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => context.push('/player/${track['audius_id']}'),
        child: Container(
          height: 285,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient:
                  const LinearGradient(colors: [_orange, Color(0xFF9C174D)])),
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
                      const Text('NỔI BẬT',
                          style: TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 5),
                      Text('${track['title']}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 27, fontWeight: FontWeight.w800)),
                      Text('${track['artist']?['name'] ?? ''}',
                          style: const TextStyle(color: _muted)),
                    ])),
                const CircleAvatar(
                    radius: 25,
                    backgroundColor: _orange,
                    child:
                        Icon(Icons.play_arrow, color: Colors.black, size: 31)),
              ]),
            ),
          ]),
        ),
      );
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({required this.track});
  final Map<String, dynamic> track;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => context.push('/player/${track['audius_id']}'),
        child: SizedBox(
          width: 150,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: SizedBox.square(
                    dimension: 150,
                    child: _Artwork(url: track['cover_url'] as String?))),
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

class _TrackTile extends StatelessWidget {
  const _TrackTile({required this.track});
  final Map<String, dynamic> track;
  @override
  Widget build(BuildContext context) => Card(
        color: const Color(0xFF171719),
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
        ),
      );
}

class _Genres extends StatelessWidget {
  const _Genres();
  static const genres = [
    ('Pop', Color(0xFF7C2FD3), Icons.mic_external_on),
    ('Electronic', Color(0xFFE84A0C), Icons.bolt),
    ('Hip-Hop/Rap', Color(0xFF009DD8), Icons.graphic_eq),
    ('R&B/Soul', Color(0xFF159574), Icons.auto_awesome),
  ];
  @override
  Widget build(BuildContext context) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: genres.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.65,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10),
        itemBuilder: (context, index) {
          final item = genres[index];
          return InkWell(
            onTap: () => context.push(_collectionRoute(item.$1, item.$1)),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: item.$2, borderRadius: BorderRadius.circular(24)),
              child: Stack(children: [
                Text(item.$1,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700)),
                Positioned(
                    right: 0,
                    bottom: 0,
                    child: Icon(item.$3, size: 47, color: Colors.white30)),
              ]),
            ),
          );
        },
      );
}

String _collectionRoute(String title, String query) =>
    '/collection?title=${Uri.encodeQueryComponent(title)}&q=${Uri.encodeQueryComponent(query)}';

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

class _Artwork extends StatelessWidget {
  const _Artwork({required this.url});
  final String? url;
  @override
  Widget build(BuildContext context) => url == null
      ? const ColoredBox(
          color: Color(0xFF242426), child: Icon(Icons.music_note, size: 50))
      : Image.network(url!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const ColoredBox(
              color: Color(0xFF242426),
              child: Icon(Icons.music_note, size: 50)));
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error, required this.retry});
  final String error;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 50),
        child: Column(children: [
          const Icon(Icons.cloud_off, size: 54, color: _muted),
          const SizedBox(height: 12),
          Text(error, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: retry, child: const Text('Thử lại')),
        ]),
      );
}
