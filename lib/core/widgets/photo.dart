import 'package:flutter/material.dart';

/// Фото з хмарного сховища за посиланням; без посилання або при помилці - заглушка.
class Photo extends StatelessWidget {
  final double? w, h;
  final double radius;
  final IconData icon;
  final String? url;
  const Photo({super.key, this.w, this.h, this.radius = 16, this.icon = Icons.park, this.url});

  Widget get _placeholder => Container(
        width: w ?? double.infinity,
        height: h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: const LinearGradient(colors: [Color(0xFF6B9E78), Color(0xFF2F6B4F)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: Icon(icon, color: Colors.white54, size: 40),
      );

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) return _placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(url!, width: w ?? double.infinity, height: h, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholder),
    );
  }
}
