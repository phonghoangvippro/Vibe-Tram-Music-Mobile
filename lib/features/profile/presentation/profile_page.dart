import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/vibe_api.dart';
import '../../../core/network/api_client.dart';
import '../../../core/account/account_controller.dart';
import '../../../core/account/account_avatar.dart';

const _orange = Color(0xFFFF7A00);
const _peach = Color(0xFFFFB68B);
const _cyan = Color(0xFF3CD7FF);
const _muted = Color(0xFFE0C0AF);
const _error = Color(0xFFFFB4AB);

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<Map<String, dynamic>>? library;

  @override
  void initState() {
    super.initState();
    if (ApiClient.instance.isAuthenticated) {
      AccountController.instance.load();
      library = VibeApi.instance.library();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09090B),
      body: SafeArea(
        bottom: false,
        child: Stack(children: [
          const Positioned.fill(child: _AuroraBackground()),
          CustomScrollView(slivers: [
            const SliverToBoxAdapter(child: _ProfileHeader()),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                  5, 20, 5, MediaQuery.paddingOf(context).bottom + 8),
              sliver: SliverList.list(children: [
                ValueListenableBuilder<Map<String, dynamic>?>(
                  valueListenable: AccountController.instance.user,
                  builder: (context, account, _) {
                    return _ProfileIdentity(
                      name: account?['name'] as String? ?? 'Khách',
                      email: account?['email'] as String? ?? 'Chưa đăng nhập',
                      avatarUrl: account?['avatar_url'] as String?,
                      premium: (account?['subscriptions'] as List? ?? [])
                          .any((item) => item['status'] == 'active'),
                    );
                  },
                ),
                const SizedBox(height: 26),
                FutureBuilder<Map<String, dynamic>>(
                  future: library,
                  builder: (context, snapshot) =>
                      _DynamicListeningInsights(data: snapshot.data),
                ),
                const SizedBox(height: 34),
                const _SettingsSection(),
                const SizedBox(height: 32),
                ApiClient.instance.isAuthenticated
                    ? const _LogoutButton()
                    : FilledButton.icon(
                        onPressed: () => context.push('/login'),
                        icon: const Icon(Icons.login),
                        label: const Text('Đăng nhập')),
              ]),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _DynamicListeningInsights extends StatelessWidget {
  const _DynamicListeningInsights({this.data});
  final Map<String, dynamic>? data;

  @override
  Widget build(BuildContext context) {
    if (data == null) return const SizedBox.shrink();
    final favorites = data?['favorite_songs'] as List? ?? const [];
    final playlists = data?['playlists'] as List? ?? const [];
    final history = data?['recently_played'] as List? ?? const [];
    if (favorites.isEmpty && playlists.isEmpty && history.isEmpty) {
      return const SizedBox.shrink();
    }
    final minutes = history.fold<int>(0, (sum, raw) {
          final row = raw as Map?;
          final song = row?['song'] as Map?;
          return sum + ((song?['duration_seconds'] as num?)?.toInt() ?? 0);
        }) ~/
        60;
    String artist = 'Chưa có dữ liệu';
    if (history.isNotEmpty) {
      final row = history.first as Map?;
      final song = row?['song'] as Map?;
      final value = song?['artist'] as Map?;
      artist = '${value?['name'] ?? artist}';
    }
    return MediaQuery.withNoTextScaling(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Hành trình âm nhạc',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(
            child: _DynamicInsightCard(
                icon: Icons.schedule,
                color: _orange,
                value: '$minutes',
                label: 'Phút đã nghe')),
        const SizedBox(width: 10),
        Expanded(
            child: _DynamicInsightCard(
                icon: Icons.graphic_eq,
                color: _cyan,
                value: artist,
                label: 'Nghệ sĩ yêu thích')),
      ]),
      const SizedBox(height: 12),
      Container(
        height: 220,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: const Color(0xCC171719),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(
                child: Text('Hoạt động tuần này',
                    style: TextStyle(fontWeight: FontWeight.w700))),
            Text('${history.length} lượt nghe',
                style: const TextStyle(color: _muted, fontSize: 11)),
          ]),
          const Spacer(),
          Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (index) {
                final height = 24.0 + ((history.length + index * 9) % 42);
                return Column(children: [
                  Container(
                      width: 25,
                      height: height,
                      decoration: BoxDecoration(
                          color: index == 4 ? _orange : Colors.white12,
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(5)))),
                  const SizedBox(height: 6),
                  Text(['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'][index],
                      style: const TextStyle(color: _muted, fontSize: 9)),
                ]);
              })),
        ]),
      ),
      const SizedBox(height: 10),
      Text('${favorites.length} bài yêu thích • ${playlists.length} playlist',
          style: const TextStyle(color: _muted, fontSize: 12)),
    ]));
  }
}

class _DynamicInsightCard extends StatelessWidget {
  const _DynamicInsightCard(
      {required this.icon,
      required this.color,
      required this.value,
      required this.label});
  final IconData icon;
  final Color color;
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        height: 180,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: const Color(0xCC171719),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color),
          const SizedBox(height: 18),
          Text(value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: _muted, fontSize: 11)),
        ]),
      );
}

class _AuroraBackground extends StatelessWidget {
  const _AuroraBackground();

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
              gradient: RadialGradient(
                  center: const Alignment(-.9, -.8),
                  radius: 1,
                  colors: [_orange.withValues(alpha: .1), Colors.transparent])),
          child: DecoratedBox(
              decoration: BoxDecoration(
                  gradient: RadialGradient(
                      center: const Alignment(.9, .9),
                      radius: .9,
                      colors: [
                _cyan.withValues(alpha: .06),
                Colors.transparent
              ]))),
        ),
      );
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(5, 8, 5, 8),
        child: ValueListenableBuilder<Map<String, dynamic>?>(
          valueListenable: AccountController.instance.user,
          builder: (context, account, _) => Row(children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration:
                  const BoxDecoration(shape: BoxShape.circle, color: _orange),
              child: AccountAvatar(
                  radius: 19, url: account?['avatar_url'] as String?),
            ),
            const SizedBox(width: 14),
            const Expanded(
                child: Text('Cá nhân',
                    style: TextStyle(
                        color: _peach,
                        fontSize: 24,
                        fontWeight: FontWeight.w700))),
            IconButton(
                onPressed: () => context.go('/discover'),
                icon: const Icon(Icons.search, color: _muted)),
          ]),
        ),
      );
}

class _ProfileIdentity extends StatelessWidget {
  const _ProfileIdentity(
      {required this.name,
      required this.email,
      this.avatarUrl,
      required this.premium});
  final String name;
  final String email;
  final String? avatarUrl;
  final bool premium;

  @override
  Widget build(BuildContext context) => Column(children: [
        Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _orange.withValues(alpha: .13),
                  boxShadow: const [
                    BoxShadow(color: Color(0x40FF7A00), blurRadius: 40)
                  ])),
          Container(
              padding: const EdgeInsets.all(5),
              decoration:
                  const BoxDecoration(shape: BoxShape.circle, color: _orange),
              child: AccountAvatar(radius: 60, url: avatarUrl)),
          if (premium)
            Positioned(
              bottom: -9,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                decoration: BoxDecoration(
                    color: _orange,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(color: Color(0x55000000), blurRadius: 12)
                    ]),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.verified, size: 16, color: Color(0xFF5C2800)),
                  SizedBox(width: 5),
                  Text('PREMIUM',
                      style: TextStyle(
                          color: Color(0xFF5C2800),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .5))
                ]),
              ),
            ),
        ]),
        const SizedBox(height: 27),
        Text(name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 31,
                height: 1.25,
                fontWeight: FontWeight.w800,
                letterSpacing: -.5)),
        const SizedBox(height: 4),
        Text(email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 14)),
      ]);
}

// Legacy presentation sample; no longer rendered with account data.
// ignore: unused_element
class _ListeningInsights extends StatelessWidget {
  const _ListeningInsights();

  @override
  Widget build(BuildContext context) => Column(children: [
        Row(children: [
          const Expanded(
              child: Text('Hành trình âm nhạc',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
          TextButton(
              onPressed: () => context.push('/library'),
              child: const Text('Chi tiết'))
        ]),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, constraints) {
          final scaler = MediaQuery.textScalerOf(context);
          final itemWidth = (constraints.maxWidth - 16) / 2;
          final textHeight = scaler.scale(18) * 3.3 + scaler.scale(14) * 3.3;
          final cardHeight = math.max(itemWidth, 32 + 25 + 18 + textHeight);
          return GridView(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisExtent: cardHeight),
            children: const [
              _InsightCard(
                  icon: Icons.schedule,
                  iconColor: _orange,
                  value: '12.450',
                  label: 'Phút đã nghe'),
              _InsightCard(
                  icon: Icons.mic_external_on,
                  iconColor: _cyan,
                  value: 'Sơn Tùng M-TP',
                  label: 'Nghệ sĩ yêu thích nhất'),
            ],
          );
        }),
        const SizedBox(height: 16),
        const _ActivityChart(),
      ]);
}

class _InsightCard extends StatelessWidget {
  const _InsightCard(
      {required this.icon,
      required this.iconColor,
      required this.value,
      required this.label});
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => _GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: iconColor, size: 25),
          const Spacer(),
          Text(value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: value == '12.450' ? 29 : 17,
                  height: 1.25,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(color: _muted, fontSize: 13, height: 1.35)),
        ]),
      );
}

class _ActivityChart extends StatelessWidget {
  const _ActivityChart();
  static const values = [.4, .6, .9, .7, 1.0, .5, .3];
  static const days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  @override
  Widget build(BuildContext context) => _GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          const Row(children: [
            Expanded(
                child: Text('Hoạt động tuần này',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w500))),
            SizedBox(width: 10),
            Flexible(
                child: Text('+12% vs tuần trước',
                    maxLines: 2,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                        color: _muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700)))
          ]),
          const SizedBox(height: 22),
          SizedBox(
            height: 82,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(
                values.length,
                (index) => Expanded(
                  child: FractionallySizedBox(
                    heightFactor: values[index],
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: index == 4 ? _orange : const Color(0x1AFFFFFF),
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(5)),
                        boxShadow: index == 4
                            ? const [
                                BoxShadow(
                                    color: Color(0x66FF7A00), blurRadius: 12)
                              ]
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: days
                .map((day) => Expanded(
                      child: Text(day,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: _muted,
                              fontSize: 9,
                              fontWeight: FontWeight.w700)),
                    ))
                .toList(),
          ),
        ]),
      );
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection();

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Cài đặt & Quản lý',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        _SettingsTile(
            icon: Icons.manage_accounts_outlined,
            title: 'Thiết lập tài khoản',
            onTap: () => context.push('/settings')),
        const SizedBox(height: 9),
        _SettingsTile(
            icon: Icons.graphic_eq,
            title: 'Chất lượng âm thanh',
            subtitle: 'Hi-Res Lossless',
            onTap: () => context.push('/settings/audio-quality')),
        const SizedBox(height: 9),
        _SettingsTile(
            icon: Icons.timer_outlined,
            title: 'Hẹn giờ tắt',
            trailingText: 'Tắt',
            onTap: () => context.push('/sleep-timer')),
        const SizedBox(height: 9),
        _SettingsTile(
            icon: Icons.card_membership_outlined,
            title: 'Gói đăng ký',
            trailingText: 'Gia đình',
            onTap: () => context.push('/subscription')),
      ]);
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile(
      {required this.icon,
      required this.title,
      required this.onTap,
      this.subtitle,
      this.trailingText});
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _GlassCard(
        child: ListTile(
          onTap: onTap,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 17, vertical: 5),
          leading: Icon(icon, color: _muted),
          title: Text(title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          subtitle: subtitle == null
              ? null
              : Text(subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _orange, fontSize: 11)),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            if (trailingText != null)
              ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 75),
                  child: Text(trailingText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _muted, fontSize: 12))),
            if (trailingText == null || title == 'Gói đăng ký')
              const Icon(Icons.chevron_right, color: _muted)
          ]),
        ),
      );
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton();

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: () async {
          await VibeApi.instance.logout();
          AccountController.instance.clear();
          if (context.mounted) context.go('/login');
        },
        icon: const Icon(Icons.logout),
        label: const Text('Đăng xuất'),
        style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            foregroundColor: _error,
            backgroundColor: const Color(0x1993000A),
            side: const BorderSide(color: Color(0x33FFB4AB)),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28))),
      );
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child, this.padding});
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
      padding: padding,
      decoration: BoxDecoration(
          color: const Color(0x0DFFFFFF),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0x1AFFFFFF))),
      child: child);
}
