import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../navigation/main_shell.dart';
import '../../../core/account/account_controller.dart';
import '../../../core/account/account_avatar.dart';

const _orange = Color(0xFFFF7A00);
const _peach = Color(0xFFFFB68B);
const _muted = Color(0xFFE0C0AF);

class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  bool twoFactorEnabled = false;
  bool uploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    AccountController.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09090B),
      bottomNavigationBar: PersistentBottomControls(
        selectedIndex: 3,
        onSelected: (index) => context.go(
          const ['/home', '/discover', '/library', '/profile'][index],
        ),
      ),
      body: Stack(children: [
        const Positioned.fill(child: _AccountBackground()),
        SafeArea(
          child: Column(children: [
            _SettingsHeader(
              title: 'Thiết lập tài khoản',
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/profile'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(5, 20, 5, 24),
                child: Column(children: [
                  ValueListenableBuilder<Map<String, dynamic>?>(
                    valueListenable: AccountController.instance.user,
                    builder: (context, account, _) => _ProfileSummary(
                      name: account?['name'] as String? ?? 'Khách',
                      email: account?['email'] as String? ?? 'Chưa đăng nhập',
                      avatarUrl: account?['avatar_url'] as String?,
                      uploading: uploadingAvatar,
                      onChangeAvatar: _changeAvatar,
                    ),
                  ),
                  const SizedBox(height: 30),
                  _SettingsGroup(
                    label: 'THÔNG TIN CƠ BẢN',
                    children: [
                      _SettingsTile(
                        icon: Icons.person_outline,
                        title: 'Thông tin cá nhân',
                        subtitle: 'Tên hiển thị, tiểu sử, vị trí',
                        onTap: () => context.push('/settings/profile'),
                      ),
                      _SettingsTile(
                        icon: Icons.lock_outline,
                        title: 'Đổi mật khẩu',
                        subtitle: 'Cập nhật mật khẩu định kỳ',
                        onTap: () => context.push('/settings/password'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _SettingsGroup(
                    label: 'BẢO MẬT & QUYỀN RIÊNG TƯ',
                    children: [
                      _SettingsTile(
                        icon: Icons.verified_user_outlined,
                        title: 'Bảo mật 2 lớp',
                        subtitle: twoFactorEnabled
                            ? 'Đang bật - Bảo vệ tối ưu'
                            : 'Đang tắt - Khuyên dùng',
                        trailing: Switch.adaptive(
                          value: twoFactorEnabled,
                          activeThumbColor: _orange,
                          activeTrackColor: const Color(0x99FF7A00),
                          onChanged: (value) =>
                              setState(() => twoFactorEnabled = value),
                        ),
                        onTap: () => setState(
                            () => twoFactorEnabled = !twoFactorEnabled),
                      ),
                      _SettingsTile(
                        icon: Icons.link,
                        title: 'Liên kết mạng xã hội',
                        subtitle: 'Facebook, Google, Apple',
                        onTap: () => context.push('/settings/social'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  OutlinedButton.icon(
                    onPressed: () => _showDeleteDialog(context),
                    icon: const Icon(Icons.delete_forever_outlined),
                    label: const Text('Xóa tài khoản'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      foregroundColor: const Color(0xFFFFB4AB),
                      side: const BorderSide(color: Color(0x55FFB4AB)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24)),
                      textStyle: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(18, 10, 18, 0),
                    child: Text(
                      'Hành động này không thể hoàn tác. Toàn bộ danh sách phát và dữ liệu sẽ bị xóa vĩnh viễn.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Future<void> _showDeleteDialog(BuildContext context) => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF201F22),
          title: const Text('Xóa tài khoản?'),
          content: const Text('Thao tác này không thể hoàn tác.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Hủy')),
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Xóa',
                    style: TextStyle(color: Color(0xFFFFB4AB)))),
          ],
        ),
      );

  Future<void> _changeAvatar() async {
    XFile? image;
    try {
      image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 86,
        maxWidth: 1400,
        maxHeight: 1400,
      );
    } on PlatformException catch (error) {
      if (mounted) {
        final needsRestart = error.code == 'channel-error';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(needsRestart
                ? 'Hãy tắt hẳn và chạy lại app để kích hoạt chọn ảnh.'
                : 'Không thể mở thư viện ảnh: ${error.message ?? error.code}')));
      }
      return;
    }
    if (image == null || !mounted) return;
    setState(() => uploadingAvatar = true);
    try {
      await AccountController.instance.uploadAvatar(image.path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã cập nhật ảnh đại diện')));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) setState(() => uploadingAvatar = false);
    }
  }
}

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary(
      {required this.name,
      required this.email,
      required this.uploading,
      required this.onChangeAvatar,
      this.avatarUrl});
  final String name;
  final String email;
  final String? avatarUrl;
  final bool uploading;
  final VoidCallback onChangeAvatar;

  @override
  Widget build(BuildContext context) => Column(children: [
        Stack(clipBehavior: Clip.none, children: [
          Container(
            width: 124,
            height: 124,
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [_orange, Color(0xFF571BC1)]),
              boxShadow: [BoxShadow(color: Color(0x55FF7A00), blurRadius: 25)],
            ),
            child: AccountAvatar(radius: 58, url: avatarUrl),
          ),
          Positioned(
            right: -2,
            bottom: 2,
            child: Material(
              color: _orange,
              shape: const CircleBorder(),
              child: IconButton(
                tooltip: 'Đổi ảnh đại diện',
                onPressed: uploading ? null : onChangeAvatar,
                icon: uploading
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Color(0xFF522300)))
                    : const Icon(Icons.photo_camera_outlined,
                        size: 20, color: Color(0xFF522300)),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 18),
        Text(name,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(email,
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 14)),
      ]);
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.label, required this.children});
  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5, bottom: 10),
            child: Text(label,
                style: const TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1)),
          ),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0x0DFFFFFF),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0x1AFFFFFF)),
            ),
            child: Column(
              children: List.generate(
                  children.length * 2 - 1,
                  (index) => index.isOdd
                      ? const Divider(height: 1, color: Color(0x12FFFFFF))
                      : children[index ~/ 2]),
            ),
          ),
        ],
      );
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          child: Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: Color(0x0FFFFFFF)),
              child: Icon(icon, color: _peach, size: 22),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      style: const TextStyle(color: _muted, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ?? const Icon(Icons.chevron_right, color: _muted),
          ]),
        ),
      );
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader({required this.title, required this.onBack});
  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 64,
        child: Row(children: [
          IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back, color: _peach)),
          Expanded(
            child: Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          ),
          IconButton(
              onPressed: () => context.go('/settings'),
              icon: const Icon(Icons.settings_outlined, color: _peach)),
        ]),
      );
}

class _AccountBackground extends StatelessWidget {
  const _AccountBackground();
  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(1, -1),
            radius: 1.3,
            colors: [Color(0x22571BC1), Color(0xFF09090B)],
          ),
        ),
      );
}
