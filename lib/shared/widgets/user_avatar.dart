import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Circular avatar for a person.
///
/// People are never represented by stock photos of real humans. Until a user
/// uploads their own picture we draw a deterministic initials avatar locally —
/// no network request, no third-party avatar service.
class UserAvatar extends StatelessWidget {
  /// The user's uploaded picture, if they have one.
  final String? url;

  /// Drives the initials and the colour of the generated avatar.
  final String name;

  final double radius;

  /// Optional ring drawn around the avatar.
  final Color? borderColor;
  final double borderWidth;

  /// Set to render a rounded square instead of a circle.
  final double? borderRadius;

  const UserAvatar({
    super.key,
    this.url,
    this.name = '',
    this.radius = 20,
    this.borderColor,
    this.borderWidth = 2,
    this.borderRadius,
  });

  /// Stock-photo and placeholder-service sources we must never show as a person.
  static final RegExp _stockPhoto = RegExp(
    r'images\.unsplash\.com|i\.pravatar\.cc|randomuser\.me|picsum\.photos|api\.dicebear\.com|ui-avatars\.com',
    caseSensitive: false,
  );

  static bool _isUploaded(String? url) {
    final clean = url?.trim() ?? '';
    return clean.isNotEmpty && !_stockPhoto.hasMatch(clean);
  }

  /// "Chidi Okafor" -> "CO", "adaeze" -> "AD", "" -> "?"
  static String initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final letters = parts.length == 1
        ? parts.first.substring(0, parts.first.length >= 2 ? 2 : 1)
        : '${parts.first[0]}${parts.last[0]}';
    return letters.toUpperCase();
  }

  static const List<List<Color>> _palette = [
    [Color(0xFF1F6FEB), Color(0xFF0B3C91)],
    [Color(0xFF0E9F6E), Color(0xFF046C4E)],
    [Color(0xFFD97706), Color(0xFF92400E)],
    [Color(0xFF7C3AED), Color(0xFF4C1D95)],
    [Color(0xFFDB2777), Color(0xFF831843)],
    [Color(0xFF0891B2), Color(0xFF0E4F63)],
    [Color(0xFFDC2626), Color(0xFF7F1D1D)],
    [Color(0xFF4F46E5), Color(0xFF312E81)],
  ];

  /// Stable hash so the same person always gets the same colour.
  static List<Color> _colorsFor(String seed) {
    final key = seed.isEmpty ? 'brgprime' : seed;
    var h = 0;
    for (final unit in key.codeUnits) {
      h = (h * 31 + unit) & 0x7fffffff;
    }
    return _palette[h % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    final avatar = _isUploaded(url)
        ? CachedNetworkImage(
            imageUrl: url!.trim(),
            width: size,
            height: size,
            fit: BoxFit.cover,
            placeholder: (_, _) => _initials(),
            // A broken upload falls back to initials, never a broken-image icon.
            errorWidget: (_, _, _) => _initials(),
          )
        : _initials();

    final rounded = borderRadius != null
        ? BorderRadius.circular(borderRadius!)
        : null;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: rounded != null ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: rounded,
        border: borderColor != null
            ? Border.all(color: borderColor!, width: borderWidth)
            : null,
      ),
      child: ClipRRect(
        borderRadius: rounded ?? BorderRadius.circular(size),
        child: avatar,
      ),
    );
  }

  Widget _initials() {
    final colors = _colorsFor(name);
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initialsOf(name),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: radius * 0.8,
          height: 1,
        ),
      ),
    );
  }
}
