import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/vibe_api.dart';
import '../../../core/account/account_controller.dart';

import 'auth_widgets.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool hidePassword = true;
  bool hideConfirm = true;
  bool submitting = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthPageFrame(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconButton.outlined(
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/login'),
            icon: const Icon(Icons.arrow_back, color: authPeach),
          ),
          const SizedBox(height: 20),
          const Text('Tạo tài khoản mới',
              style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text('Bắt đầu hành trình âm nhạc của bạn',
              style: TextStyle(color: authMuted, fontSize: 14)),
          const SizedBox(height: 26),
          AuthGlassCard(
            child: Form(
              key: formKey,
              child: Column(children: [
                AuthTextField(
                    label: 'Họ tên',
                    hint: 'Nhập họ và tên của bạn',
                    icon: Icons.person_outline,
                    controller: name,
                    validator: (value) => (value?.trim().length ?? 0) < 2
                        ? 'Vui lòng nhập họ tên'
                        : null),
                const SizedBox(height: 18),
                AuthTextField(
                    label: 'Email',
                    hint: 'example@vibetram.vn',
                    icon: Icons.email_outlined,
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) => value == null || !value.contains('@')
                        ? 'Email chưa hợp lệ'
                        : null),
                const SizedBox(height: 18),
                AuthTextField(
                    label: 'Mật khẩu',
                    hint: '••••••••',
                    icon: Icons.lock_outline,
                    controller: password,
                    obscureText: hidePassword,
                    onToggleVisibility: () =>
                        setState(() => hidePassword = !hidePassword),
                    validator: (value) => (value?.length ?? 0) < 8
                        ? 'Mật khẩu phải có ít nhất 8 ký tự'
                        : null),
                const SizedBox(height: 18),
                AuthTextField(
                    label: 'Xác nhận mật khẩu',
                    hint: '••••••••',
                    icon: Icons.lock_reset,
                    controller: confirm,
                    obscureText: hideConfirm,
                    onToggleVisibility: () =>
                        setState(() => hideConfirm = !hideConfirm),
                    validator: (value) => value != password.text
                        ? 'Mật khẩu xác nhận chưa khớp'
                        : null),
                const SizedBox(height: 24),
                AuthPrimaryButton(
                    label: submitting ? 'Đang tạo tài khoản...' : 'Đăng ký',
                    icon: Icons.person_add_alt_1,
                    onPressed: submitting ? () {} : _submit),
                const SizedBox(height: 17),
                Text.rich(
                  TextSpan(
                      style: const TextStyle(color: authMuted, fontSize: 11),
                      children: [
                        const TextSpan(
                            text: 'Bằng việc đăng ký, bạn đồng ý với '),
                        TextSpan(
                            text: 'Điều khoản',
                            style: const TextStyle(color: authPeach),
                            recognizer: TapGestureRecognizer()..onTap = () {}),
                        const TextSpan(text: ' & '),
                        TextSpan(
                            text: 'Chính sách',
                            style: const TextStyle(color: authPeach),
                            recognizer: TapGestureRecognizer()..onTap = () {}),
                        const TextSpan(text: ' của chúng tôi.'),
                      ]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 22),
                Row(children: [
                  Expanded(
                      child: SocialAuthButton(
                          label: 'Google',
                          icon: Icons.g_mobiledata,
                          color: const Color(0xFFEA4335),
                          onTap: _socialRegister)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: SocialAuthButton(
                          label: 'Facebook',
                          icon: Icons.facebook,
                          color: const Color(0xFF1877F2),
                          onTap: _socialRegister)),
                ]),
                const SizedBox(height: 18),
                Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('Đã có tài khoản?',
                          style: TextStyle(color: authMuted)),
                      TextButton(
                          onPressed: () => context.go('/login'),
                          child: const Text('Đăng nhập',
                              style: TextStyle(
                                  color: authOrange,
                                  fontWeight: FontWeight.w700))),
                    ]),
              ]),
            ),
          ),
        ]),
      );

  Future<void> _submit() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => submitting = true);
    try {
      await VibeApi.instance
          .register(name.text.trim(), email.text.trim(), password.text);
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

  void _socialRegister() => ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đăng ký này chưa được backend hỗ trợ.')));
}
