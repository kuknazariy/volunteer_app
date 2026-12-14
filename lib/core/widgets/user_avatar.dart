import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Аватар користувача: фото за HTTPS-посиланням або ініціали.
class UserAvatar extends StatelessWidget {
  final String initials;
  final String? photoUrl;
  final double r;
  const UserAvatar({super.key, required this.initials, this.photoUrl, this.r = 18});
  @override
  Widget build(BuildContext context) {
    final has = photoUrl != null && photoUrl!.isNotEmpty;
    return CircleAvatar(
      radius: r,
      backgroundColor: kTag,
      foregroundImage: has ? NetworkImage(photoUrl!) : null,
      onForegroundImageError: has ? (_, __) {} : null,
      child: Text(initials, style: TextStyle(color: kGreen, fontSize: r * 0.7, fontWeight: FontWeight.w700)),
    );
  }
}
