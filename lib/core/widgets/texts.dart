import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class H1 extends StatelessWidget {
  final String text;
  const H1(this.text, {super.key});
  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(fontSize: isWide(context) ? 32 : 28, fontWeight: FontWeight.w800, color: kDark, height: 1.15));
}

class H3 extends StatelessWidget {
  final String text;
  const H3(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: kDark));
}

class Muted extends StatelessWidget {
  final String text;
  const Muted(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(color: kMuted, fontSize: 14));
}
