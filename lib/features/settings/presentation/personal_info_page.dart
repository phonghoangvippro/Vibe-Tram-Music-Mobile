import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'settings_page_frame.dart';
import '../../../core/account/account_controller.dart';
import '../../../core/account/account_avatar.dart';
import '../../../core/network/api_client.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final birthday = TextEditingController();
  String gender = 'Nam';
  String? avatarUrl;
  bool uploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!ApiClient.instance.isAuthenticated) return;
    try {
      final user = await AccountController.instance.load(refresh: true);
      if (!mounted) return;
      name.text = '${user['name'] ?? ''}';
      email.text = '${user['email'] ?? ''}';
      phone.text = '${user['phone'] ?? ''}';
      avatarUrl = user['avatar_url'] as String?;
      final date = '${user['birthday'] ?? ''}'.split('T').first;
      if (date.isNotEmpty) {
        birthday.text = date.split('-').reversed.join('/');
      }
      gender = {
            'male': 'Nam',
            'female': 'Nữ',
            'other': 'Khác'
          }[user['gender']] ??
          'Nam';
      setState(() {});
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    birthday.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SettingsPageFrame(
        title: 'Thông tin cá nhân',
        child: Column(children: [
          Stack(clipBehavior: Clip.none, children: [
            Container(
              width: 120,
              height: 120,
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient:
                    LinearGradient(colors: [settingsOrange, Color(0xFF571BC1)]),
              ),
              child: AccountAvatar(radius: 56, url: avatarUrl),
            ),
            Positioned(
              right: -3,
              bottom: 0,
              child: Material(
                color: settingsOrange,
                shape: const CircleBorder(),
                child: IconButton(
                  onPressed: uploadingAvatar ? null : _pickAvatar,
                  icon: uploadingAvatar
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
          const SizedBox(height: 17),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: name,
            builder: (_, value, __) => Text(
                value.text.isEmpty ? 'Thông tin cá nhân' : value.text,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 26),
          SettingsGlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              _InfoField(
                  label: 'Họ và tên',
                  icon: Icons.person_outline,
                  controller: name),
              _InfoField(
                  label: 'Email',
                  icon: Icons.email_outlined,
                  controller: email,
                  keyboardType: TextInputType.emailAddress),
              _InfoField(
                  label: 'Số điện thoại',
                  icon: Icons.phone_outlined,
                  controller: phone,
                  keyboardType: TextInputType.phone),
              _InfoField(
                  label: 'Ngày sinh',
                  icon: Icons.calendar_month_outlined,
                  controller: birthday,
                  keyboardType: TextInputType.datetime),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: DropdownButtonFormField<String>(
                  initialValue: gender,
                  dropdownColor: const Color(0xFF201F22),
                  decoration: const InputDecoration(
                    labelText: 'Giới tính',
                    prefixIcon: Icon(Icons.wc, color: settingsPeach),
                    border: UnderlineInputBorder(),
                  ),
                  items: const ['Nam', 'Nữ', 'Khác']
                      .map((value) =>
                          DropdownMenuItem(value: value, child: Text(value)))
                      .toList(),
                  onChanged: (value) =>
                      setState(() => gender = value ?? gender),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Lưu thay đổi'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              backgroundColor: settingsOrange,
              foregroundColor: const Color(0xFF522300),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              textStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ]),
      );

  Future<void> _save() async {
    try {
      await AccountController.instance.update({
        'name': name.text.trim(),
        'email': email.text.trim(),
        'phone': phone.text.trim(),
        'birthday': birthday.text.split('/').reversed.join('-'),
        'gender': {'Nam': 'male', 'Nữ': 'female', 'Khác': 'other'}[gender],
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã lưu thông tin cá nhân')));
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _pickAvatar() async {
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
      final user = await AccountController.instance.uploadAvatar(image.path);
      if (!mounted) return;
      setState(() => avatarUrl = user['avatar_url'] as String?);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã cập nhật ảnh đại diện')));
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => uploadingAvatar = false);
    }
  }
}

class _InfoField extends StatelessWidget {
  const _InfoField(
      {required this.label,
      required this.icon,
      required this.controller,
      this.keyboardType});
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, color: settingsPeach),
            border: const UnderlineInputBorder(),
          ),
        ),
      );
}
