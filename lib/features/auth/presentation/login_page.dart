import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/vibe_api.dart';
import '../../../core/account/account_controller.dart';

import 'auth_widgets.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool hidePassword = true;
  bool submitting = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthPageFrame(
        child: Column(children: [
          const AuthBrand(),
          const SizedBox(height: 28),
          AuthGlassCard(
            child: Form(
              key: formKey,
              child: Column(children: [
                const Text('Chào mừng trở lại',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 23, fontWeight: FontWeight.w700)),
                const SizedBox(height: 5),
                const Text('Đăng nhập để tiếp tục khám phá âm nhạc',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: authMuted, fontSize: 13)),
                const SizedBox(height: 26),
                AuthTextField(
                  label: 'Email',
                  hint: 'ten@email.com',
                  icon: Icons.email_outlined,
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                ),
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Liên kết khôi phục đã được gửi'))),
                    child: const Text('Quên mật khẩu?',
                        style: TextStyle(color: authPeach)),
                  ),
                ),
                AuthTextField(
                  label: 'Mật khẩu',
                  hint: '••••••••',
                  icon: Icons.lock_outline,
                  controller: password,
                  obscureText: hidePassword,
                  onToggleVisibility: () =>
                      setState(() => hidePassword = !hidePassword),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Vui lòng nhập mật khẩu'
                      : null,
                ),
                const SizedBox(height: 26),
                AuthPrimaryButton(
                    label: submitting ? 'Đang đăng nhập...' : 'Đăng nhập',
                    icon: Icons.login,
                    onPressed: submitting ? () {} : _submit),
                const SizedBox(height: 22),
                const Row(children: [
                  Expanded(child: Divider(color: Color(0x22FFFFFF))),
                  Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text('HOẶC',
                          style: TextStyle(color: authMuted, fontSize: 10))),
                  Expanded(child: Divider(color: Color(0x22FFFFFF))),
                ]),
                const SizedBox(height: 18),
                Row(children: [
                  Expanded(
                      child: _SocialIcon(
                          icon: Icons.g_mobiledata,
                          color: Color(0xFFEA4335),
                          onTap: _socialLogin)),
                  const SizedBox(width: 14),
                  Expanded(
                      child: _SocialIcon(
                          icon: Icons.facebook,
                          color: Color(0xFF1877F2),
                          onTap: _socialLogin)),
                  const SizedBox(width: 14),
                  Expanded(
                      child: _SocialIcon(
                          icon: Icons.apple,
                          color: Colors.white,
                          onTap: _socialLogin)),
                ]),
                const SizedBox(height: 22),
                Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('Chưa có tài khoản?',
                          style: TextStyle(color: authMuted)),
                      TextButton(
                          onPressed: () => context.go('/register'),
                          child: const Text('Đăng ký ngay',
                              style: TextStyle(
                                  color: authOrange,
                                  fontWeight: FontWeight.w700))),
                    ]),
              ]),
            ),
          ),
        ]),
      );

  String? _validateEmail(String? value) {
    if (value == null || !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return 'Email chưa hợp lệ';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => submitting = true);
    try {
      await VibeApi.instance.login(email.text.trim(), password.text);
      await AccountController.instance.load(refresh: true);
      if (mounted) context.go('/home');
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  void _socialLogin() => ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đăng nhập này chưa được backend hỗ trợ.')));
}

class _SocialIcon extends StatelessWidget {
  const _SocialIcon(
      {required this.icon, required this.color, required this.onTap});
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => IconButton.outlined(
        onPressed: onTap,
        icon: Icon(icon, color: color, size: 28),
        style: IconButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            side: const BorderSide(color: Color(0x22FFFFFF)),
            backgroundColor: const Color(0x0DFFFFFF)),
      );
}
