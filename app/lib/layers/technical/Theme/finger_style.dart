import 'package:flutter/material.dart';

abstract final class FingerStyle {
  static const cycle = Duration(seconds: 4);
  static const diameter = 96.0;
  static const winnerDiameter = 128.0;
  static const colors = [
    Color(0xff8A65D8),
    Color(0xffED8D70),
    Color(0xff2E9E6B),
    Color(0xff668FCB),
    Color(0xffCB78A8),
    Color(0xffE0AE42),
  ];

  static Color ringColor(int slot, double phase) {
    final position = slot + phase * colors.length;
    final index = position.floor();
    return Color.lerp(
      colors[index % colors.length],
      colors[(index + 1) % colors.length],
      position - index,
    )!;
  }
}
