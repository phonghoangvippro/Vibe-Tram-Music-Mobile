import 'package:flutter/material.dart';

class AccountAvatar extends StatelessWidget {
  const AccountAvatar({required this.radius, this.url, super.key});

  final double radius;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final value = url?.trim();
    return ClipOval(
      child: SizedBox.square(
        dimension: radius * 2,
        child: value == null || value.isEmpty
            ? _DefaultAvatar(iconSize: radius * 1.05)
            : Image.network(
                value,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _DefaultAvatar(iconSize: radius * 1.05),
              ),
      ),
    );
  }
}

class _DefaultAvatar extends StatelessWidget {
  const _DefaultAvatar({required this.iconSize});
  final double iconSize;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF30252A), Color(0xFF171719)],
          ),
        ),
        child: Center(
          child: Icon(Icons.person_rounded,
              size: iconSize, color: Color(0xFFFFB68B)),
        ),
      );
}
