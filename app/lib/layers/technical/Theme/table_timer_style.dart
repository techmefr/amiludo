import 'package:flutter/material.dart';

abstract final class TableTimerStyle {
  static TextStyle? readout(BuildContext context) => Theme.of(context)
      .textTheme
      .displayLarge
      ?.copyWith(
        fontFamily: 'IBMPlexMono',
        fontSize: 88,
        fontWeight: FontWeight.w700,
        height: 1.1,
      );
  static const tick = Duration(milliseconds: 100);
  static const flipDistance = 48.0;
  static const flipVelocity = 180.0;
}
