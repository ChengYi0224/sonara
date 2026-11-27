import 'package:flutter/material.dart';

/// 以名稱雜湊挑一組柔和配色的字母頭像，有圖片網址時優先顯示圖片。
class Avatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double size;
  final Widget? badge;

  const Avatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 44,
    this.badge,
  });

  static const _palettes = [
    (Color(0xFFECE6FF), Color(0xFF4A31B8)),
    (Color(0xFFFFE4EC), Color(0xFFB0224F)),
    (Color(0xFFDDF3E8), Color(0xFF17704A)),
    (Color(0xFFFFEFD6), Color(0xFF94570A)),
    (Color(0xFFDDEEFF), Color(0xFF1F5FA8)),
    (Color(0xFFF1E4FA), Color(0xFF7A2D9C)),
  ];

  String get _initial {
    final trimmed = name.replaceAll(RegExp(r'^[@._\s]+'), '');
    if (trimmed.isEmpty) return '?';
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final palette = _palettes[name.hashCode.abs() % _palettes.length];
    final bg = dark ? palette.$2.withValues(alpha: 0.35) : palette.$1;
    final fg = dark ? palette.$1 : palette.$2;

    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Text(
        _initial,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.4,
          height: 1,
        ),
      ),
    );

    final circle = imageUrl?.isNotEmpty == true
        ? ClipOval(
            child: Image.network(
              imageUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            ),
          )
        : fallback;

    if (badge == null) return circle;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          circle,
          Positioned(right: -2, bottom: -2, child: badge!),
        ],
      ),
    );
  }
}
