import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;
import 'package:amiludo/layers/technical/Motion/physical_flip_detector.dart';

abstract final class DeviceMotion {
  static bool _authorized = false;
  static JSObject? get _constructor =>
      globalContext.getProperty<JSObject?>('DeviceMotionEvent'.toJS);
  static bool get isSupported =>
      web.window.isSecureContext && _constructor != null;
  static bool get requiresPermission {
    final method = _constructor?.getProperty<JSAny?>('requestPermission'.toJS);
    return method != null && method.typeofEquals('function');
  }

  static bool get hasAccess =>
      isSupported && (!requiresPermission || _authorized);
  static Future<bool> requestPermission() async {
    if (!isSupported) return false;
    if (!requiresPermission) return true;
    try {
      final result = await _constructor!
          .callMethod<JSPromise<JSString>>('requestPermission'.toJS)
          .toDart;
      _authorized = result.toDart == 'granted';
      return _authorized;
    } catch (_) {
      _authorized = false;
      return false;
    }
  }

  static Stream<GravitySample> samples() {
    if (!hasAccess) {
      return Stream.error(UnsupportedError('Motion access not granted'));
    }
    late StreamController<GravitySample> controller;
    late JSFunction listener;
    Timer? timeout;
    controller = StreamController<GravitySample>(
      onListen: () {
        listener = ((web.DeviceMotionEvent event) {
          final gravity = event.accelerationIncludingGravity;
          final x = gravity?.x, y = gravity?.y, z = gravity?.z;
          if (x == null ||
              y == null ||
              z == null ||
              !x.isFinite ||
              !y.isFinite ||
              !z.isFinite ||
              x * x + y * y + z * z < 1) {
            return;
          }
          timeout?.cancel();
          controller.add(GravitySample(x, y, z, event.timeStamp.round()));
        }).toJS;
        web.window.addEventListener('devicemotion', listener);
        timeout = Timer(const Duration(seconds: 4), () {
          if (!controller.isClosed) {
            controller.addError(
              UnsupportedError('No motion readings available'),
            );
          }
        });
      },
      onCancel: () {
        timeout?.cancel();
        web.window.removeEventListener('devicemotion', listener);
      },
    );
    return controller.stream;
  }
}
