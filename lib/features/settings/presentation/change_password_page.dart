import 'package:flutter/material.dart';

import 'settings_page_frame.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/vibe_api.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final formKey = GlobalKey<FormState>();
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();
  final hidden = [true, true, true];

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SettingsPageFrame(
        title: 'Đổi mật khẩu',
        child: Form(
          key: formKey,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Center(
              child: Icon(Icons.lock_reset, size: 70, color: settingsOrange),
            ),
            const SizedBox(height: 12),
            const Center(
              child: Text('Bảo vệ tài khoản của bạn',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Mật khẩu mới nên có ít nhất 8 ký tự, gồm chữ hoa, chữ thường và số.',
                textAlign: TextAlign.center,
                style: TextStyle(color: settingsMuted, fontSize: 13),
              ),
            ),
            const SizedBox(height: 28),
            _PasswordField(
              label: 'Mật khẩu hiện tại',
              hint: 'Nhập mật khẩu cũ',
              controller: currentController,
              obscure: hidden[0],
              onToggle: () => setState(() => hidden[0] = !hidden[0]),
              validator: (value) => value == null || value.isEmpty
                  ? 'Vui lòng nhập mật khẩu hiện tại'
                  : null,
            ),
            const SizedBox(height: 20),
            _PasswordField(
              label: 'Mật khẩu mới',
              hint: 'Tối thiểu 8 ký tự',
              controller: newController,
              obscure: hidden[1],
              onChanged: (_) => setState(() {}),
              onToggle: () => setState(() => hidden[1] = !hidden[1]),
              validator: (value) => (value?.length ?? 0) < 8
                  ? 'Mật khẩu phải có ít nhất 8 ký tự'
                  : null,
            ),
            const SizedBox(height: 10),
            _StrengthIndicator(length: newController.text.length),
            const SizedBox(height: 20),
            _PasswordField(
              label: 'Xác nhận mật khẩu mới',
              hint: 'Nhập lại mật khẩu mới',
              controller: confirmController,
              obscure: hidden[2],
              onToggle: () => setState(() => hidden[2] = !hidden[2]),
              validator: (value) => value != newController.text
                  ? 'Mật khẩu xác nhận chưa khớp'
                  : null,
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.update),
              label: const Text('Cập nhật mật khẩu'),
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
        ),
      );

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    try {
      await VibeApi.instance
          .changePassword(currentController.text, newController.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đổi mật khẩu thành công')));
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.obscure,
    required this.onToggle,
    required this.validator,
    this.onChanged,
  });
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;
  final FormFieldValidator<String> validator;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Text(label,
                style: const TextStyle(
                    color: settingsPeach,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .6)),
          ),
          TextFormField(
            controller: controller,
            obscureText: obscure,
            onChanged: onChanged,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: const Icon(Icons.lock_outline, color: settingsMuted),
              suffixIcon: IconButton(
                onPressed: onToggle,
                icon: Icon(obscure ? Icons.visibility_off : Icons.visibility,
                    color: settingsMuted),
              ),
              filled: true,
              fillColor: const Color(0x0DFFFFFF),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: const BorderSide(color: Color(0x1FFFFFFF))),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: const BorderSide(color: Color(0x1FFFFFFF))),
            ),
          ),
        ],
      );
}

class _StrengthIndicator extends StatelessWidget {
  const _StrengthIndicator({required this.length});
  final int length;
  @override
  Widget build(BuildContext context) {
    final strength = length == 0 ? 0 : (length < 8 ? 1 : (length < 12 ? 2 : 3));
    final color = [
      settingsMuted,
      Colors.redAccent,
      Colors.orange,
      Colors.green
    ][strength];
    final label = ['Chưa nhập', 'Yếu', 'Trung bình', 'Mạnh'][strength];
    return Row(children: [
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: strength / 3,
            minHeight: 5,
            backgroundColor: const Color(0x1FFFFFFF),
            color: color,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Text(label, style: TextStyle(color: color, fontSize: 11)),
    ]);
  }
}
