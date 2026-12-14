import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class GreenButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool loading;
  const GreenButton(this.label, {super.key, this.icon, this.onTap, this.loading = false});
  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: loading ? null : (onTap ?? () {}),
        icon: loading
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : (icon == null ? const SizedBox.shrink() : Icon(icon, size: 18)),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: kGreen,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
}

class OutlineBtn extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  const OutlineBtn(this.label, {super.key, this.icon, this.onTap});
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: onTap ?? () {},
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 18, color: kDark),
        label: Text(label, style: const TextStyle(color: kDark)),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: Colors.white,
          side: const BorderSide(color: kLine),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
}
