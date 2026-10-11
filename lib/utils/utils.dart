import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:quran_memorization_helper/models/settings.dart';

String toUrduNumber(int num) {
  final Uint16List numMap = Uint16List.fromList(const <int>[
    0x6F0,
    0x6F0 + 1,
    0x6F0 + 2,
    0x6F0 + 3,
    0x6F0 + 4,
    0x6F0 + 5,
    0x6F0 + 6,
    0x6F0 + 7,
    0x6F0 + 8,
    0x6F0 + 9,
  ]);
  final numStr = num.toString();
  String ret = "";
  for (final c in numStr.codeUnits) {
    ret += String.fromCharCode(numMap[c - 48]);
  }
  return ret;
}

String toArabicNumber(int num) {
  const List<String> arabicNumbers = [
    "٠",
    "١",
    "٢",
    "٣",
    "٤",
    "٥",
    "٦",
    "٧",
    "٨",
    "٩",
  ];
  final numStr = num.toString();
  String ret = "";
  for (final c in numStr.codeUnits) {
    ret += arabicNumbers[c - 48];
  }
  return ret;
}

const String urduKhatma = "\u06D4";

String getQuranFont() {
  return switch (Settings.instance.mushaf) {
    Mushaf.Indopak16Line ||
    Mushaf.Indopak15Line ||
    Mushaf.Indopak13Line => "Al Mushaf",
    Mushaf.Uthmani15Line => "Uthmanic",
  };
}

bool isBigScreen() {
  final view = WidgetsBinding.instance.platformDispatcher.views.firstOrNull;
  if (view != null) {
    final data = MediaQueryData.fromView(view);
    return data.size.shortestSide > 550;
  }
  return false;
}
