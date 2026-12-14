import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class Avatar extends StatelessWidget {
  final String initials;
  final double r;
  const Avatar(this.initials, {super.key, this.r = 18});
  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: r,
        backgroundColor: kTag,
        child: Text(initials, style: TextStyle(color: kGreen, fontSize: r * 0.7, fontWeight: FontWeight.w700)),
      );
}
