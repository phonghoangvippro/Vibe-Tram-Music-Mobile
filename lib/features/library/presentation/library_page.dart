import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/vibe_api.dart';
import '../../../core/playback/playback_controller.dart';
import '../../../core/account/account_controller.dart';
import '../../../core/account/account_avatar.dart';

const orange = Color(0xFFFF7A00);
const peach = Color(0xFFFFB68B);
const cyan = Color(0xFF3CD7FF);
const purple = Color(0xFFD0BCFF);
const textColor = Color(0xFFE5E1E4);
const muted = Color(0xFFE0C0AF);

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  @override
  void initState() {
    super.initState();
    AccountController.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09090B),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            const Positioned.fill(child: AuroraBackground()),
            CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: LibraryHeader()),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(5, 8, 5, 8),
                  sliver: SliverList.list(
                    children: [
                      const Text(
                        'Thư viện của bạn',
                        style: TextStyle(
                          fontSize: 32,
                          height: 1.25,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.6,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const SyncedLibrary(),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SyncedLibrary extends StatefulWidget {
  const SyncedLibrary({super.key});
  @override
  State<SyncedLibrary> createState() => _SyncedLibraryState();
}

class _SyncedLibraryState extends State<SyncedLibrary> {
  Future<Map<String, dynamic>>? data;
  @override
  void initState() {
    super.initState();
    if (ApiClient.instance.isAuthenticated) data = VibeApi.instance.library();
  }

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return OutlinedButton.icon(
        onPressed: () => context.push('/login'),
        icon: const Icon(Icons.login),
        label: const Text('Đăng nhập để đồng bộ thư viện'),
      );
    }
    return FutureBuilder<Map<String, dynamic>>(
      future: data,
      builder: (context, snapshot) {
        if (!snapshot.hasData && !snapshot.hasError) {
          return const LinearProgressIndicator(color: orange);
        }
        if (snapshot.hasError) {
          return Row(
            children: [
              const Expanded(child: Text('Không tải được thư viện')),
              IconButton(
                onPressed: () =>
                    setState(() => data = VibeApi.instance.library()),
                icon: const Icon(Icons.refresh),
              ),
            ],
          );
        }
        final library = snapshot.data!;
        final favorites = (library['favorite_songs'] as List? ?? []);
        final playlists = (library['playlists'] as List? ?? []);
        final history = (library['recently_played'] as List? ?? []);
        final followed = (library['followed_artists'] as List? ?? []);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = (constraints.maxWidth - 10) / 2;
                final cardHeight = cardWidth / 1.25;

                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      height: cardHeight,
                      child: _DynamicQuickCard(
                        icon: Icons.favorite,
                        color: Colors.pinkAccent,
                        title: 'Bài hát đã thích',
                        value: '${favorites.length} bài hát',
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      height: cardHeight,
                      child: _DynamicQuickCard(
                        icon: Icons.history,
                        color: peach,
                        title: 'Lịch sử',
                        value: '${history.length} gần đây',
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      height: cardHeight,
                      child: _DynamicQuickCard(
                        icon: Icons.library_music,
                        color: purple,
                        title: 'Playlist',
                        value: '${playlists.length} danh sách',
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            _JourneyCard(
              saved: favorites.length,
              playlists: playlists.length,
              history: history.length,
            ),
            if (playlists.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Playlist của tôi',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              ...playlists.cast<Map<String, dynamic>>().map(
                    (playlist) => ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 5),
                      leading: const Icon(Icons.queue_music, color: orange),
                      title: Text('${playlist['name']}'),
                      subtitle: Text('${playlist['songs_count'] ?? 0} bài hát'),
                      onTap: () => context.push('/playlist/${playlist['id']}'),
                    ),
                  ),
            ],
            if (followed.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Album & Nghệ sĩ theo dõi',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 130,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: followed.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final artist =
                        (followed[index] as Map).cast<String, dynamic>();
                    return SizedBox(
                      width: 92,
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: const Color(0xFF242426),
                            backgroundImage: artist['avatar_url'] == null
                                ? null
                                : NetworkImage('${artist['avatar_url']}'),
                            child: artist['avatar_url'] == null
                                ? const Icon(Icons.person, size: 36)
                                : null,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${artist['name']}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
            if (favorites.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Bài hát đã thích',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              ...favorites.cast<Map<String, dynamic>>().map(
                    (song) => _ApiSongTile(song: song),
                  ),
            ],
            if (history.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Nghe gần đây',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              ...history.cast<Map<String, dynamic>>().map(
                    (row) => _ApiSongTile(
                        song: (row['song'] as Map<String, dynamic>)),
                  ),
            ],
            if (favorites.isEmpty && playlists.isEmpty && history.isEmpty)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Center(
                  child: Text(
                    'Thư viện chưa có dữ liệu.',
                    style: TextStyle(color: muted),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DynamicQuickCard extends StatelessWidget {
  const _DynamicQuickCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) => GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: .18),
              child: Icon(icon, color: color),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Text(value, style: const TextStyle(color: muted, fontSize: 12)),
              ],
            ),
          ],
        ),
      );
}

class _JourneyCard extends StatelessWidget {
  const _JourneyCard({
    required this.saved,
    required this.playlists,
    required this.history,
  });
  final int saved;
  final int playlists;
  final int history;
  @override
  Widget build(BuildContext context) => GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'THỐNG KÊ CÁ NHÂN',
              style: TextStyle(
                color: peach,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Hành trình âm nhạc',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Stat(
                    value: '$saved',
                    label: 'Bài hát lưu trữ',
                    color: peach,
                  ),
                ),
                Expanded(
                  child: Stat(
                    value: '$playlists',
                    label: 'Playlist tạo',
                    color: purple,
                  ),
                ),
                Expanded(
                  child:
                      Stat(value: '$history', label: 'Lượt nghe', color: cyan),
                ),
              ],
            ),
          ],
        ),
      );
}

class _ApiSongTile extends StatelessWidget {
  const _ApiSongTile({required this.song});
  final Map<String, dynamic> song;
  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 5),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 46,
            height: 46,
            child: song['cover_url'] == null
                ? const Icon(Icons.music_note)
                : Image.network(song['cover_url'], fit: BoxFit.cover),
          ),
        ),
        title: Text(
          '${song['title']}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('${song['artist']?['name'] ?? ''}'),
        trailing: const Icon(Icons.play_arrow),
        onTap: () => context.push('/player/${song['spotify_id']}'),
      );
}

class AuroraBackground extends StatelessWidget {
  const AuroraBackground({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-.8, -.45),
              radius: .9,
              colors: [orange.withValues(alpha: .12), Colors.transparent],
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(.8, .65),
                radius: .85,
                colors: [
                  const Color(0xFF5B21B6).withValues(alpha: .13),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      );
}

class LibraryHeader extends StatelessWidget {
  const LibraryHeader({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(5, 8, 5, 8),
        child: ValueListenableBuilder<Map<String, dynamic>?>(
          valueListenable: AccountController.instance.user,
          builder: (context, account, _) => Row(
            children: [
              GestureDetector(
                onTap: () => context.go('/profile'),
                child: AccountAvatar(
                  radius: 20,
                  url: account?['avatar_url'] as String?,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Vibe Trạm',
                  style: TextStyle(
                    color: orange,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => context.go('/discover'),
                icon: const Icon(Icons.search, color: peach),
              ),
              IconButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => SafeArea(
                    child: ListTile(
                      leading: const Icon(Icons.refresh),
                      title: const Text('Làm mới thư viện'),
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                ),
                icon: const Icon(Icons.more_vert, color: muted),
              ),
            ],
          ),
        ),
      );
}

class LibraryTabs extends StatelessWidget {
  const LibraryTabs({
    required this.selected,
    required this.onChanged,
    super.key,
  });
  final int selected;
  final ValueChanged<int> onChanged;
  static const tabs = ['Bài hát', 'Album', 'Nghệ sĩ', 'Podcast'];

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MediaQuery.textScalerOf(context).scale(17) * 1.4 + 12,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: tabs.length,
          separatorBuilder: (_, __) => const SizedBox(width: 28),
          itemBuilder: (_, index) => InkWell(
            onTap: () => onChanged(index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  tabs[index],
                  style: TextStyle(
                    color: selected == index ? orange : muted,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 3,
                  width: selected == index ? 44 : 0,
                  decoration: BoxDecoration(
                    color: orange,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: selected == index
                        ? const [
                            BoxShadow(color: Color(0x99FF7A00), blurRadius: 10),
                          ]
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class QuickAccess extends StatelessWidget {
  const QuickAccess({super.key});
  static const items = [
    ('Bài hát đã thích', '428 bài hát', Icons.favorite, Color(0xFFEC4899)),
    ('Đã tải xuống', '156 bài hát', Icons.download_for_offline, cyan),
    ('Lịch sử', 'Gần đây', Icons.history, peach),
    ('Playlist', '90 danh sách', Icons.library_music, purple),
  ];

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final cardHeight =
        32 + 40 + textScaler.scale(16) * 1.8 + textScaler.scale(13) * 1.8 + 16;
    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: cardHeight,
      ),
      itemBuilder: (_, index) {
        final item = items[index];
        return InkWell(
          onTap: () => context.push('/playlist/library-${index + 1}'),
          borderRadius: BorderRadius.circular(28),
          child: GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item.$4.withValues(alpha: .18),
                  ),
                  child: Icon(item.$3, color: item.$4, size: 22),
                ),
                const Spacer(),
                Text(
                  item.$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  item.$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class StatisticsCard extends StatelessWidget {
  const StatisticsCard({super.key});

  @override
  Widget build(BuildContext context) => const GlassCard(
        padding: EdgeInsets.all(24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'THỐNG KÊ CÁ NHÂN',
                    style: TextStyle(
                      color: peach,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Hành trình âm nhạc',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Stat(
                          value: '1.2k',
                          label: 'Bài hát lưu trữ',
                          color: peach,
                        ),
                      ),
                      Expanded(
                        child: Stat(
                          value: '90',
                          label: 'Playlist tạo',
                          color: purple,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Equalizer(),
          ],
        ),
      );
}

class Stat extends StatelessWidget {
  const Stat({
    required this.value,
    required this.label,
    required this.color,
    super.key,
  });
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(label, style: const TextStyle(color: muted, fontSize: 11)),
        ],
      );
}

class Equalizer extends StatelessWidget {
  const Equalizer({super.key});

  @override
  Widget build(BuildContext context) {
    const bars = [
      (30.0, peach),
      (52.0, cyan),
      (40.0, purple),
      (66.0, peach),
      (36.0, cyan),
    ];
    return SizedBox(
      height: 70,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: bars
            .map(
              (bar) => Container(
                width: 6,
                height: bar.$1,
                margin: const EdgeInsets.only(left: 4),
                decoration: BoxDecoration(
                  color: bar.$2,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class FollowedGrid extends StatelessWidget {
  const FollowedGrid({super.key});
  static const items = [
    (
      'Vũ.',
      'Nghệ sĩ',
      true,
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBSO0bbRM35EJp56llofR8PMLt1bCZQX8f0_L_5cRSwIS12kRBsIx3EMqV7n8CWw5BQihkADFlaOsopNX1g-lND4gOxhu9KcyjtgCGojLqLHe0x8khCKoG7qqujaOh0Ih0JzWgAfR0tQhRKC4RuETbhhLkCx5ltC-f73W6KbFxL1TOC6O921YCmmug7PNs_NTex41_iNSWxz2LhcGXXgoSjYh_8n1XYaBkWu8qYSssXaM0w0oieSyMYZu1J7y4hChlPZs77Aa55Zkc',
    ),
    (
      'Một vạn năm',
      'Album • Vũ.',
      false,
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCYzPdjquT-OHGUr6yQGa1crGE5NHr7OvS3GHhhmreURQMmoKNvXuenJAyrpVB6ehKCpvwIQ3KoeyVCO-rSDek4bMnJxGE0PUTZNkEJ8nnStNB2vnxqNmwqnU0MmfD-46VfvXQxTowixq47vu3tS0l3LeyVjpZfLSuIU-mY3007CDvVofLkHZQzQiqfpnGEixiSgD5OGieAY65SUiPogQXenVSD4Pv9GTRxpkkOJAoGKYU6DklqPCPNNxqTpZS6u4dKGCIrSwQvk_Q',
    ),
    (
      'Tlinh',
      'Nghệ sĩ',
      true,
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBVS0AVO5nX85bAjMRIngtAuv25EuMPFQNTLfIVhFHwgVF8rzUDkEd_kr05okADpeUxC3nCRi_awtc3McLgDexwqIJILY2RpHYtFmBCeZBzMXSS0K0rz8CiD5i7DvnsmXRAoC0CVHRl5SLu4iGcVzGGWwMLJ63I2Cbrp2Ek6uxWpaiNxAP6---veuGwVc4wJPmwpawMs2w2xlQqrrRYHvuRxIyG5WhNTS0Y550rWWuQdwJAxGq4ej0eihUc8s2ch4CvLzAAnHAQZ3s',
    ),
    (
      'Ái',
      'Album • tlinh',
      false,
      'https://lh3.googleusercontent.com/aida-public/AB6AXuB0RpbcsHJ3bWyfxET8meW0avKP-OXSaNwwGTa1UpZM-jm3dGE3tN-zJSJx_F2Qs__zFJtUy2wrQwVUZn_hsfuM6ESy5lDQiKKOAQRf3xxO9lZZv4yTxAtwstYM6erHUKDokQ_6yv5QdkdTX7EqijlByIZF_7518da8zX8khq7t6IMnRYLPozXOoWxS3r-vO94GJukDv0xKwzgC_Kxb1eT0srJIcg7GV7BrSFk2FSn9gm4rj2_aGS0g0wxAK4tumcVGBDeTNxlb4zg',
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Album & Nghệ sĩ theo dõi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: () => context.push('/search'),
                child: const Text('Xem tất cả'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = (constraints.maxWidth - 24) / 2;
              final textScaler = MediaQuery.textScalerOf(context);
              final itemHeight = itemWidth +
                  12 +
                  textScaler.scale(16) * 1.4 +
                  textScaler.scale(13) * 1.4;
              return GridView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length + 1,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 24,
                  mainAxisSpacing: 24,
                  mainAxisExtent: itemHeight,
                ),
                itemBuilder: (_, index) {
                  if (index == items.length) return AddCard(size: itemWidth);
                  final item = items[index];
                  return GestureDetector(
                    onTap: () => context.push(
                      item.$3
                          ? '/artist/${index + 1}'
                          : '/playlist/${index + 30}',
                    ),
                    child: Column(
                      crossAxisAlignment: item.$3
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.start,
                      children: [
                        Artwork(
                          url: item.$4,
                          size: itemWidth,
                          radius: item.$3 ? itemWidth / 2 : 28,
                        ),
                        const SizedBox(height: 9),
                        Text(
                          item.$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          item.$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: muted, fontSize: 13),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      );
}

class AddCard extends StatelessWidget {
  const AddCard({required this.size, super.key});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0x0DFFFFFF),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0x33FFFFFF), width: 2),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: muted, size: 38),
            SizedBox(height: 5),
            Text(
              'THÊM MỚI',
              style: TextStyle(
                color: muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
}

class RecentTracks extends StatelessWidget {
  const RecentTracks({super.key});
  static const tracks = [
    (
      'Chúng Ta Của Hiện Tại',
      'Sơn Tùng M-TP',
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDHmE-hRBVBWxVKXrPx5OBMOUMf7T0asdJTYmaQQUyEc1emszWeLtvCmnUKhTPUvVI7ycUUwy9moyf_qW1fX7ZqhQeEHxTsscUYNESVAtYnwzJFeJGQwq16KtN-GumKRjMFTUNSKlbaOBfJefYIzJSnagULQXzZnM67P92Obk11sujF_7YANxKZskV1Aqr6PD1gwoBGHMTf0WyXagCPJ-NaOoPr8ohk6d1Zv8ZW7PgLGbLQQQWRRGjYf_5sYfgnoKMEX1yra6pM-RY',
    ),
    (
      'Lạ Lùng',
      'Vũ.',
      'https://lh3.googleusercontent.com/aida-public/AB6AXuC94HveIg4F8KUohWiPY3fPpRrbCEIsK0vBwly7upkJ1Z33yY1O_n0fr3_4MODhMV_901VMoI8w3fYRlgX7l-OYhoK-BtVT_I1B78rdiat4P0dNjddszj3asSWpCAjW1KEqFXCPgAoBPLsRNFofdWLrwFUzclSkMysHPQg3LBjIeKrbFn30OCcJ0qTr98PK_aHtxH7c7BNTDXCusNC4hvtqlnJUJ03fzTnHxLwTPJw79Nui82reQPMZf1k9qeePKWpA0E4dIZ3q3jo',
    ),
    (
      'Nàng Thơ',
      'Hoàng Dũng',
      'https://lh3.googleusercontent.com/aida-public/AB6AXuB6EKYA51CVlcQJlzSmzxJwotw5fyPtLYVZw2F6BY7F8VQQ3w7S7lRupRzfLdzYqswKONcGZE0EtLV1z3UT4Cp6zy1t-mRTmoZybeeVwb3Jjip5z6MWL61tZx5pLhuXZ7KQ7V0HsWmkRYOgss2_J5uC458TIyoD7Km2rGsYww00ysKqqi3vt7QPOG-uVXzN_XfGxxzxHYbxPH5xaYy6HpfbDKXEu3o13LbyTkrw8su75yqXAkZDsspFUqArT977-dYlmXTEKVNEi-M',
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nghe gần đây',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...List.generate(tracks.length, (index) {
            final track = tracks[index];
            return InkWell(
              onTap: () => context.push('/player/${index + 40}'),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Artwork(url: track.$3, size: 48, radius: 10),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            track.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            track.$2,
                            style: const TextStyle(color: muted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      index == 1 ? Icons.favorite : Icons.favorite_border,
                      color: index == 1 ? const Color(0xFFEC4899) : muted,
                      size: 21,
                    ),
                    IconButton(
                      onPressed: () =>
                          ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Mở bài hát để xem thêm tùy chọn.'),
                        ),
                      ),
                      icon: const Icon(Icons.more_vert, color: muted, size: 21),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      );
}

class LibraryMiniPlayer extends StatelessWidget {
  const LibraryMiniPlayer({
    required this.isPlaying,
    required this.onToggle,
    super.key,
  });
  final bool isPlaying;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<PlaybackItem?>(
        valueListenable: PlaybackController.instance.current,
        builder: (context, current, _) => Container(
          height: 66,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xF5161618),
            borderRadius: BorderRadius.circular(33),
            border: Border.all(color: const Color(0x2EFFFFFF)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => current == null
                  ? context.push('/search')
                  : context.push('/player/${current.spotifyId}'),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(9, 7, 8, 7),
                    child: Row(
                      children: [
                        _RotatingArtwork(
                          url: current?.coverUrl ??
                              'https://lh3.googleusercontent.com/aida-public/AB6AXuAw4p-gM-Ef5XtsRYSf-8Zg_PdTZTkSff642WF0ctvvEwDhVeb7kxwHkMmRbW8GBoG3R7ZFThJj9MTspYPuBOv8vBY42KejX47au_GVCo033cts579k-AGupRuaAujbcODCpsuCsiXEc8osVjwHaeY_0UwbPSWPuG2wwXAvWvotmsbSOkVrR0bPXrAO97qmbjQjLJGVPEk6ufVV3lVcJOekUfUIUnvNE0TmvVy-wwVHQcHSki-h2fHU9FiopI4iw79hx1rKF5dLtO0',
                          isPlaying: isPlaying,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                current?.title ?? 'Chọn bài hát để phát',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                current == null
                                    ? 'CHƯA CÓ BÀI HÁT'
                                    : (isPlaying ? 'ĐANG PHÁT' : 'TẠM DỪNG'),
                                maxLines: 1,
                                style: TextStyle(
                                  color: orange,
                                  fontSize: 8,
                                  height: 1.1,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: .4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _CompactPlayerButton(
                          icon: Icons.skip_previous_rounded,
                          onPressed: () => _queueMessage(context),
                        ),
                        const SizedBox(width: 4),
                        SizedBox(
                          width: 42,
                          height: 42,
                          child: IconButton.filled(
                            padding: EdgeInsets.zero,
                            onPressed: onToggle,
                            iconSize: 25,
                            icon: Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            style: IconButton.styleFrom(
                              backgroundColor: orange,
                              foregroundColor: const Color(0xFF522300),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        _CompactPlayerButton(
                          icon: Icons.skip_next_rounded,
                          onPressed: () => _queueMessage(context),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 64,
                    right: 46,
                    bottom: 3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: const _MiniPlayerProgress(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  void _queueMessage(BuildContext context) =>
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hàng đợi hiện chỉ có một bài hát.')),
      );
}

class _CompactPlayerButton extends StatelessWidget {
  const _CompactPlayerButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 30,
        height: 42,
        child: IconButton(
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          onPressed: onPressed,
          icon: Icon(icon, color: muted, size: 22),
        ),
      );
}

class _RotatingArtwork extends StatefulWidget {
  const _RotatingArtwork({required this.url, required this.isPlaying});

  final String url;
  final bool isPlaying;

  @override
  State<_RotatingArtwork> createState() => _RotatingArtworkState();
}

class _RotatingArtworkState extends State<_RotatingArtwork>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );

  @override
  void initState() {
    super.initState();
    if (widget.isPlaying) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant _RotatingArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying == oldWidget.isPlaying) return;
    widget.isPlaying ? _controller.repeat() : _controller.stop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
        turns: _controller,
        child: Artwork(url: widget.url, size: 44, radius: 22),
      );
}

class _MiniPlayerProgress extends StatelessWidget {
  const _MiniPlayerProgress();

  @override
  Widget build(BuildContext context) {
    final player = PlaybackController.instance.player;

    return StreamBuilder<Duration?>(
      stream: player.durationStream,
      initialData: player.duration,
      builder: (context, durationSnapshot) => StreamBuilder<Duration>(
        stream: player.positionStream,
        initialData: player.position,
        builder: (context, positionSnapshot) {
          final duration = durationSnapshot.data?.inMilliseconds ?? 0;
          final position = positionSnapshot.data?.inMilliseconds ?? 0;
          final progress = duration <= 0
              ? 0.0
              : (position / duration).clamp(0.0, 1.0).toDouble();

          return LinearProgressIndicator(
            value: progress,
            minHeight: 2,
            color: orange,
            backgroundColor: const Color(0x1FFFFFFF),
          );
        },
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    required this.child,
    this.padding,
    this.radius = 28,
    this.color = const Color(0x0DFFFFFF),
    super.key,
  });
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: const Color(0x1AFFFFFF)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: child,
      );
}

class Artwork extends StatelessWidget {
  const Artwork({
    required this.url,
    required this.size,
    this.radius = 0,
    super.key,
  });
  final String url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            width: size,
            height: size,
            color: const Color(0xFF2A2A2C),
            child: const Icon(Icons.music_note, color: orange),
          ),
        ),
      );
}
