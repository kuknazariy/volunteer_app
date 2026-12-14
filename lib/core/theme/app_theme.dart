import 'package:flutter/material.dart';

const kGreen = Color(0xFF1F5C45);
const kDark = Color(0xFF173F31);
const kBg = Color(0xFFF7F7F3);
const kTag = Color(0xFFE2EDE3);
const kMuted = Color(0xFF6B7280);
const kLine = Color(0xFFE5E7EB);

bool isWide(BuildContext c) => MediaQuery.sizeOf(c).width >= 900;

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: kGreen, primary: kGreen),
      scaffoldBackgroundColor: kBg,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kLine)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kLine)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kGreen, width: 1.5)),
      ),
    );
