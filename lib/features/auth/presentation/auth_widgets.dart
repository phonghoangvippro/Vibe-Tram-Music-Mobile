import 'package:flutter/material.dart';

const authOrange = Color(0xFFFF7A00);
const authPeach = Color(0xFFFFB68B);
const authMuted = Color(0xFFE0C0AF);

class AuthPageFrame extends StatelessWidget {
  const AuthPageFrame({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF09090B),
        body: Stack(children: [
          const Positioned.fill(child: _AuthBackground()),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(5, 24, 5, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: child,
                ),
              ),
            ),
          ),
        ]),
      );
}

class AuthGlassCard extends StatelessWidget {
  const AuthGlassCard({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0x0DFFFFFF),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0x1FFFFFFF)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x66000000),
                blurRadius: 30,
                offset: Offset(0, 14)),
          ],
        ),
        child: child,
      );
}

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.onToggleVisibility,
    this.validator,
    super.key,
  });
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final VoidCallback? onToggleVisibility;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Text(label.toUpperCase(),
                style: const TextStyle(
                    color: authMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .8)),
          ),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: authPeach),
              suffixIcon: onToggleVisibility == null
                  ? null
                  : IconButton(
                      onPressed: onToggleVisibility,
                      icon: Icon(
                          obscureText ? Icons.visibility_off : Icons.visibility,
                          color: authMuted),
                    ),
              filled: true,
              fillColor: const Color(0x0DFFFFFF),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: const BorderSide(color: Color(0x1FFFFFFF))),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: const BorderSide(color: Color(0x1FFFFFFF))),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: const BorderSide(color: authOrange)),
            ),
          ),
        ],
      );
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton(
      {required this.label, required this.onPressed, this.icon, super.key});
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon ?? Icons.arrow_forward),
        label: Text(label),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: authOrange,
          foregroundColor: const Color(0xFF522300),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          shadowColor: authOrange,
          elevation: 8,
        ),
      );
}

class AuthBrand extends StatelessWidget {
  const AuthBrand({super.key});
  @override
  Widget build(BuildContext context) => Column(children: [
        Transform.rotate(
          angle: .12,
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: authOrange,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(color: Color(0x77FF7A00), blurRadius: 28)
              ],
            ),
            child: const Icon(Icons.graphic_eq, color: Colors.white, size: 45),
          ),
        ),
        const SizedBox(height: 18),
        const Text('Vibe Trạm',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: authPeach, fontSize: 30, fontWeight: FontWeight.w800)),
      ]);
}

class SocialAuthButton extends StatelessWidget {
  const SocialAuthButton(
      {required this.label,
      required this.icon,
      required this.color,
      required this.onTap,
      super.key});
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: color),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: Colors.white,
          side: const BorderSide(color: Color(0x22FFFFFF)),
          backgroundColor: const Color(0x0DFFFFFF),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      );
}

class _AuthBackground extends StatelessWidget {
  const _AuthBackground();
  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(.8, -.7),
            radius: 1.35,
            colors: [Color(0x33571BC1), Color(0x2200AFD3), Color(0xFF09090B)],
            stops: [0, .45, 1],
          ),
        ),
      );
}
