import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:amiludo/layers/technical/Motion/physical_flip_detector.dart';

abstract final class DeviceMotion {
  static bool get isSupported => [
    TargetPlatform.android,
    TargetPlatform.iOS,
  ].contains(defaultTargetPlatform);
  static bool get requiresPermission => false;
  static bool get hasAccess => isSupported;
  static Future<bool> requestPermission() async => isSupported;
  static Stream<GravitySample> samples() =>
      accelerometerEventStream(samplingPeriod: const Duration(milliseconds: 80))
          .map(
            (event) => GravitySample(
              event.x,
              event.y,
              event.z,
              event.timestamp.millisecondsSinceEpoch,
            ),
          );
}
