import 'package:flutter/material.dart';

import 'settings_page_frame.dart';

class SocialLinksPage extends StatefulWidget {
  const SocialLinksPage({super.key});

  @override
  State<SocialLinksPage> createState() => _SocialLinksPageState();
}

class _SocialLinksPageState extends State<SocialLinksPage> {
  final linked = <String, bool>{
    'Google': true,
    'Facebook': false,
    'Apple': false,
  };

  @override
  Widget build(BuildContext context) => SettingsPageFrame(
        title: 'Liên kết mạng xã hội',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Center(
            child: Icon(Icons.hub_outlined, size: 68, color: settingsOrange),
          ),
          const SizedBox(height: 14),
          const Text('Tài khoản kết nối',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          const Text(
            'Kết nối các dịch vụ để đăng nhập nhanh và đồng bộ trải nghiệm âm nhạc.',
            style: TextStyle(color: settingsMuted, fontSize: 13),
          ),
          const SizedBox(height: 22),
          _SocialCard(
              name: 'Google',
              detail: linked['Google']! ? 'user@gmail.com' : 'Chưa liên kết',
              icon: Icons.g_mobiledata,
              color: const Color(0xFFEA4335),
              linked: linked['Google']!,
              onTap: () => _toggle('Google')),
          _SocialCard(
              name: 'Facebook',
              detail: linked['Facebook']! ? 'Đã liên kết' : 'Chưa liên kết',
              icon: Icons.facebook,
              color: const Color(0xFF1877F2),
              linked: linked['Facebook']!,
              onTap: () => _toggle('Facebook')),
          _SocialCard(
              name: 'Apple',
              detail: linked['Apple']! ? 'Đã liên kết' : 'Chưa liên kết',
              icon: Icons.apple,
              color: Colors.white,
              linked: linked['Apple']!,
              onTap: () => _toggle('Apple')),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.shield_outlined, color: settingsMuted, size: 18),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Vibe Trạm chỉ sử dụng thông tin cần thiết để xác thực và đồng bộ tài khoản.',
                  style: TextStyle(color: settingsMuted, fontSize: 11),
                ),
              ),
            ]),
          ),
        ]),
      );

  void _toggle(String name) {
    setState(() => linked[name] = !linked[name]!);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(linked[name]! ? 'Đã liên kết $name' : 'Đã hủy liên kết $name'),
    ));
  }
}

class _SocialCard extends StatelessWidget {
  const _SocialCard(
      {required this.name,
      required this.detail,
      required this.icon,
      required this.color,
      required this.linked,
      required this.onTap});
  final String name;
  final String detail;
  final IconData icon;
  final Color color;
  final bool linked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 13),
        child: SettingsGlassCard(
          padding: const EdgeInsets.all(14),
          child: LayoutBuilder(builder: (context, constraints) {
            final compact = constraints.maxWidth < 340 ||
                MediaQuery.textScalerOf(context).scale(14) > 18;
            final identity = Row(children: [
              Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: .12)),
                  child: Icon(icon, color: color, size: 27)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      Flexible(
                          child: Text(name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700))),
                    ]),
                    Text(detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: settingsMuted, fontSize: 12)),
                  ])),
            ]);
            final button = OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: linked ? settingsPeach : settingsOrange,
                side: BorderSide(
                    color: linked
                        ? const Color(0x33FFFFFF)
                        : const Color(0x66FF7A00)),
                visualDensity: VisualDensity.compact,
              ),
              child: Text(linked ? 'HỦY LIÊN KẾT' : 'LIÊN KẾT',
                  style: const TextStyle(
                      fontSize: 9, fontWeight: FontWeight.w800)),
            );
            if (compact) {
              return Column(children: [
                identity,
                const SizedBox(height: 10),
                Align(alignment: Alignment.centerRight, child: button)
              ]);
            }
            return Row(children: [
              Expanded(child: identity),
              const SizedBox(width: 10),
              button
            ]);
          }),
        ),
      );
}
