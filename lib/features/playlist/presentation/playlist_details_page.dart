import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../navigation/main_shell.dart';

const _orange = Color(0xFFFF7A00);
const _peach = Color(0xFFFFB68B);
const _pink = Color(0xFFFF00D4);
const _cyan = Color(0xFF3CD7FF);
const _muted = Color(0xFFE0C0AF);

class PlaylistDetailsPage extends StatefulWidget {
  const PlaylistDetailsPage({required this.playlistId, super.key});

  final String playlistId;

  @override
  State<PlaylistDetailsPage> createState() => _PlaylistDetailsPageState();
}

class _PlaylistDetailsPageState extends State<PlaylistDetailsPage> {
  int currentTrack = 2;
  bool isFavorite = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF09090B),
      bottomNavigationBar: PersistentBottomControls(
        selectedIndex: 2,
        onSelected: (index) => context.go(
          const ['/home', '/discover', '/library', '/profile'][index],
        ),
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: _Atmosphere()),
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: _TopBar()),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                      5, 24, 5, MediaQuery.paddingOf(context).bottom + 8),
                  sliver: SliverList.list(children: [
                    _PlaylistHero(
                      isFavorite: isFavorite,
                      onFavorite: () =>
                          setState(() => isFavorite = !isFavorite),
                      onPlay: () =>
                          context.push('/player/playlist-${widget.playlistId}'),
                    ),
                    const SizedBox(height: 28),
                    const _TrackListHeader(),
                    const SizedBox(height: 5),
                    ...List.generate(
                        _tracks.length,
                        (index) => _TrackRow(
                              index: index,
                              track: _tracks[index],
                              active: currentTrack == index,
                              onTap: () {
                                setState(() {
                                  currentTrack = index;
                                });
                                context.push('/player/${index + 1}');
                              },
                            )),
                  ]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Atmosphere extends StatelessWidget {
  const _Atmosphere();

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
              gradient: RadialGradient(
                  center: const Alignment(-.85, -.75),
                  radius: 1,
                  colors: [_orange.withValues(alpha: .2), Colors.transparent])),
          child: DecoratedBox(
              decoration: BoxDecoration(
                  gradient: RadialGradient(
                      center: const Alignment(.9, -.1),
                      radius: .9,
                      colors: [
                const Color(0xFF7B5CFF).withValues(alpha: .14),
                Colors.transparent
              ]))),
        ),
      );
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) => Padding(
        padding:
            EdgeInsets.fromLTRB(5, MediaQuery.paddingOf(context).top + 6, 5, 6),
        child: Row(children: [
          IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back)),
          const Expanded(
              child: Text('Vibe Trạm',
                  style: TextStyle(
                      color: _peach, fontSize: 23, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis)),
          IconButton(
              onPressed: () => context.go('/discover'),
              icon: const Icon(Icons.search, color: _peach)),
          GestureDetector(
              onTap: () => context.go('/profile'),
              child: const _Artwork(url: _avatarUrl, size: 32, radius: 16)),
        ]),
      );
}

class _PlaylistHero extends StatelessWidget {
  const _PlaylistHero(
      {required this.isFavorite,
      required this.onFavorite,
      required this.onPlay});
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final artSize = math.min(constraints.maxWidth, 310.0);
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(
            child: GestureDetector(
              onTap: onPlay,
              child: Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x55000000),
                          blurRadius: 35,
                          offset: Offset(0, 18))
                    ]),
                child: _Artwork(url: _coverUrl, size: artSize, radius: 32),
              ),
            ),
          ),
          const SizedBox(height: 25),
          const Text('PLAYLIST ĐỘC QUYỀN',
              style: TextStyle(
                  color: _cyan,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2)),
          const SizedBox(height: 7),
          const Text('Nhạc Trẻ Gây Nghiện',
              style: TextStyle(
                  fontSize: 32,
                  height: 1.16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.6)),
          const SizedBox(height: 11),
          const Wrap(
              spacing: 7,
              runSpacing: 5,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CircleAvatar(
                    radius: 12,
                    backgroundColor: _orange,
                    child: Text('V',
                        style: TextStyle(
                            color: Color(0xFF522300),
                            fontSize: 10,
                            fontWeight: FontWeight.w800))),
                Text('Vibe Trạm Mix',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Text('•', style: TextStyle(color: _muted)),
                Text('1,245,670 người theo dõi',
                    style: TextStyle(color: _muted, fontSize: 13)),
                Text('•', style: TextStyle(color: _muted)),
                Text('24 bài hát, 1 giờ 15 phút',
                    style: TextStyle(color: _muted, fontSize: 13)),
              ]),
          const SizedBox(height: 23),
          Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [_orange, _pink]),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(color: Color(0x59FF7A00), blurRadius: 30)
                      ]),
                  child: FilledButton.icon(
                      onPressed: onPlay,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Phát tất cả'),
                      style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: const Color(0xFF522300),
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 14))),
                ),
                OutlinedButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Đã bật chế độ phát ngẫu nhiên.'))),
                    icon: const Icon(Icons.shuffle),
                    label: const Text('Trộn bài'),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0x22FFFFFF)),
                        backgroundColor: const Color(0x0DFFFFFF),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 17, vertical: 14))),
                IconButton.outlined(
                    onPressed: onFavorite,
                    icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border),
                    style: IconButton.styleFrom(
                        foregroundColor: isFavorite ? _pink : _muted,
                        side: const BorderSide(color: Color(0x22FFFFFF)))),
                IconButton.outlined(
                    onPressed: () => showModalBottomSheet<void>(
                        context: context,
                        builder: (_) => const SafeArea(
                            child: ListTile(
                                leading: Icon(Icons.info_outline),
                                title: Text('Thông tin playlist')))),
                    icon: const Icon(Icons.more_horiz),
                    style: IconButton.styleFrom(
                        foregroundColor: _muted,
                        side: const BorderSide(color: Color(0x22FFFFFF)))),
              ]),
        ]);
      });
}

class _TrackListHeader extends StatelessWidget {
  const _TrackListHeader();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Expanded(
              child: Text('DANH SÁCH BÀI HÁT',
                  style: TextStyle(
                      color: _muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .7))),
          Icon(Icons.schedule, color: _muted, size: 17)
        ]),
      );
}

class _TrackRow extends StatelessWidget {
  const _TrackRow(
      {required this.index,
      required this.track,
      required this.active,
      required this.onTap});
  final int index;
  final _Track track;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 3),
          child: Row(children: [
            SizedBox(
                width: 25,
                child: active
                    ? const Icon(Icons.graphic_eq, color: _orange, size: 20)
                    : Text('${index + 1}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _muted, fontSize: 13))),
            const SizedBox(width: 10),
            _Artwork(url: track.cover, size: 48, radius: 10),
            const SizedBox(width: 13),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: active ? _orange : Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w500)),
                  Text(track.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 13))
                ])),
            if (active)
              const Icon(Icons.favorite, color: _pink, size: 19)
            else
              const Icon(Icons.favorite_border, color: _muted, size: 19),
            const SizedBox(width: 10),
            SizedBox(
                width: 37,
                child: Text(track.duration,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                        color: active ? _orange : _muted, fontSize: 12))),
          ]),
        ),
      );
}

// Legacy implementation kept temporarily while playlist playback data is mocked.
// ignore: unused_element
class _NowPlayingBar extends StatelessWidget {
  const _NowPlayingBar(
      {required this.track,
      required this.isPlaying,
      required this.onToggle,
      required this.onPrevious,
      required this.onNext});
  final _Track track;
  final bool isPlaying;
  final VoidCallback onToggle;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => context.push('/player/current'),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 9, 8, 8),
          decoration: BoxDecoration(
              color: const Color(0xF21C1B1D),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0x33FFFFFF)),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x55000000),
                    blurRadius: 25,
                    offset: Offset(0, 12))
              ]),
          child: Column(children: [
            Row(children: [
              _Artwork(url: track.cover, size: 46, radius: 13),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    Text(track.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _muted, fontSize: 12))
                  ])),
              IconButton(
                  onPressed: onPrevious,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.skip_previous, size: 27)),
              DecoratedBox(
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [_orange, _pink])),
                  child: IconButton(
                      onPressed: onToggle,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                          isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: const Color(0xFF522300)))),
              IconButton(
                  onPressed: onNext,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.skip_next, size: 27)),
            ]),
            const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: LinearProgressIndicator(
                    value: .45,
                    minHeight: 2,
                    color: _peach,
                    backgroundColor: Color(0x1AFFFFFF))),
          ]),
        ),
      );
}

// ignore: unused_element
class _PlaylistBottomNavigation extends StatelessWidget {
  const _PlaylistBottomNavigation();

  @override
  Widget build(BuildContext context) => Container(
        height: 76 + MediaQuery.paddingOf(context).bottom,
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        decoration: const BoxDecoration(
            color: Color(0xF20E0E10),
            border: Border(top: BorderSide(color: Color(0x1AFFFFFF))),
            boxShadow: [
              BoxShadow(
                  color: Color(0x88000000),
                  blurRadius: 28,
                  offset: Offset(0, -8))
            ]),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _NavItem(
              label: 'Trang chủ',
              icon: Icons.home_outlined,
              onTap: () => context.go('/home')),
          _NavItem(
              label: 'Khám phá',
              icon: Icons.explore_outlined,
              onTap: () => context.go('/discover')),
          _NavItem(
              label: 'Thư viện',
              icon: Icons.library_music_outlined,
              active: true,
              onTap: () => context.go('/library')),
          _NavItem(
              label: 'Cá nhân',
              icon: Icons.person_outline,
              onTap: () => context.go('/profile')),
        ]),
      );
}

class _NavItem extends StatelessWidget {
  const _NavItem(
      {required this.label,
      required this.icon,
      required this.onTap,
      this.active = false});
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) => InkWell(
      onTap: onTap,
      child: SizedBox(
          width: 78,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: active ? _orange : _muted),
            const SizedBox(height: 3),
            Text(label,
                style: TextStyle(
                    color: active ? _orange : _muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700))
          ])));
}

class _Artwork extends StatelessWidget {
  const _Artwork({required this.url, required this.size, this.radius = 0});
  final String url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
              width: size,
              height: size,
              color: const Color(0xFF2A2A2C),
              child: const Icon(Icons.music_note, color: _orange))));
}

class _Track {
  const _Track(this.title, this.artist, this.duration, this.cover);
  final String title;
  final String artist;
  final String duration;
  final String cover;
}

const _avatarUrl =
    'https://lh3.googleusercontent.com/aida-public/AB6AXuAW2VnG-2ZsAvl10isRMUmaQPxO7zemECj1qMyKB9FulW36TUSXhf5i8QVhkJ-bUd71inySIjiZfoARzthC4sYXD1nZzy72Jkp8rTriwsT3dwfzaCTZ3IhGgzXAAg3dEkEYlTGey-iZ1T4h8IOGm3LaONyu8LxWfh_Qa7WFySAMrXlSxW1j6UcF8JU5cEPDgp882Fy079sDZtCYLx52vxYDcw0YdPRewkgQV3KWMcKVfWkXBAQJFkUE-tlC-TsCQeCjv9CNTbaXWvY';
const _coverUrl =
    'https://lh3.googleusercontent.com/aida-public/AB6AXuCWIB70hpnml6tr2E423cLMylXmaIXiBFFY9SLqzJRIQ_yOTk_Y6sCqPb_iHi9Ol7xQXwLCtOJaMQNw9s5xgGsr2F2MIfT3Uxcf4Dz3FMKIYsMTPs4IbRV0-ry7USfpEPZXb-L4F7lPFA49o7NNXm2vAFcS9YeBZkTjbp1yUW8LDQDktp55zIniyn9F0K-LKDa9FkWPsqEsduRjvRL7nU94cKK4FIuBD31nhdUrdUe3hNkL83hZIAkmvf7vlVHm7LGaUyRJJtScBBU';
const _tracks = [
  _Track('Đừng Làm Trái Tim Anh Đau', 'Sơn Tùng M-TP', '03:45',
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDR6qOTRYmcb3p_1rTKg_5ARnG3B8pfjSMWD_vAiyx2bPRz4KiVxBEH8U6t4c-Bn54xg3GEuOVHaEAspK0hSVxnopqqMWUly3FuRF4AugatUTHGgaPDhyAJncI-KwKVfeHePVd_ue25CnNahVojMnn9EIPfTL3nN-10tlcBQ8iBlTslLnPeWe1dTetmUphyLPsCu7R0jVxVwbDGeFH2QHZ0s4dFiJ5Aib7-qZmmygop-9dZztlb-tUbvJjae5o9__AhZMPhANgnSfU'),
  _Track('Ngày Mai Người Ta Lấy Chồng', 'Anh Tú', '04:12',
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCyzBEG_ioarir0-JIq-UUUKiX9PmglddTf-fElURtLWLRD3Ar7gqwC9j5ySgjUBNn0vgBrft5neOVcYO14yrZlmKbTSVLAwLJSQnMxSln3ueQT_Gkev52iAFr60TsZnc7SMcykhpt-TkaX7fwn3dY69B1BPT16yZn92DFWlqjoBE-TfQmzOzIHMOeH56-rzQf0UK93bifs1TuRkRDbq5YLA4Y5fotWjEVIQJknZNKLp096yd99a1Nw6RkK6Btu3ULkTuOoXaPMvqU'),
  _Track('Thủy Triều', 'Quang Hùng MasterD', '03:22',
      'https://lh3.googleusercontent.com/aida-public/AB6AXuD9Pgsob8ShaSfUToUXpV3Z6cCWH6xRig12NmgDC8XauJ39regEGEDj74RkV8NvQTCETk140q3FToDkiCtkIYpEiqVikvXMevgfAWmCTMvEzf_ebzjftjVmk6g2_mr2GciUTyjuOwbs8Ze47TT6nZFW_ruDsR5ChhN_U71DW35OM3WBJ_bC1AOzeiU3aThEw7H-owZYOq5P4RdaxA3m9CLLogR7nu4bSGmWUUYm_mbCCTlB-OZzT-cq4AWRBJLJKG7k1CM8mll6FuA'),
  _Track('Từng Quen', 'Wren Evans', '02:58',
      'https://lh3.googleusercontent.com/aida-public/AB6AXuDyNT1dDfweYT_JQ_t7tHaTMERf-CiXMiSPePnAkP0_y5c21KW3k6jNT9rK_CnCmRQo5s6iHOTqdrStQVqmLs12MQtnJKeVv5splHRbs8ygv5EQMmEYcwgXhYy9AO7lr-5O2q60oeoN3OTauUBUAyCygtf7lZr-Ova1OqeWf1Es5SytqA2qq-HnmMJHL2Q3EAyl2fNUog_KWNj31udFfkt5hYRNZXUPGYYi_plc5uYq0R1LowDjM_rlY4e_Vn6NCmc1qpttLi6eeCQ'),
  _Track('Lệ Lưu Ly', 'Vũ Phụng Tiên, DT Taprap', '03:51',
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBIFtPN5DMZPGjh0z9ZoNLLWzRq4CZpL6ZDd_bpjwWA7g7lLRzhDure4YBZWoKWm9qmhNLpmEFUzGUnqC9KhxWrwDienbbCQkMBqJvWpc4DmWralu8DEArBjAeDQeba8xUf6DhQRfdQcXZyX9HGEBov9hqsidZlfa49v-PZtBk010fROipEzDANDeGbDh8weL5ouMOQsF69XDKkLUFHj7mHhYaZAfKK75cxeuXh_gD1RgjZSh1wby9pI99ChVTDfx-jeJWQVpfv6VI'),
];
