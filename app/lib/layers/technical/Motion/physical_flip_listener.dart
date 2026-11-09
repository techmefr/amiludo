import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:amiludo/layers/technical/Motion/device_motion.dart';
import 'package:amiludo/layers/technical/Motion/physical_flip_detector.dart';

class PhysicalFlipListener extends StatefulWidget {
  const PhysicalFlipListener({
    super.key,
    required this.enabled,
    required this.onFlip,
    required this.child,
    this.onUnavailable,
    this.samples,
  });
  final bool enabled;
  final VoidCallback onFlip;
  final VoidCallback? onUnavailable;
  final Widget child;
  final Stream<GravitySample>? samples;
  static bool get isSupported => DeviceMotion.isSupported;
  static bool get hasAccess => DeviceMotion.hasAccess;
  static Future<bool> requestPermission() => DeviceMotion.requestPermission();
  @override
  State<PhysicalFlipListener> createState() => _PhysicalFlipListenerState();
}

class _PhysicalFlipListenerState extends State<PhysicalFlipListener>
    with WidgetsBindingObserver {
  StreamSubscription<GravitySample>? subscription;
  bool unavailable = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void didUpdateWidget(PhysicalFlipListener old) {
    super.didUpdateWidget(old);
    if (!old.enabled && widget.enabled) unavailable = false;
    sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => sync();
  void sync() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final visible = ModalRoute.isCurrentOf(context) ?? true;
    final active =
        widget.enabled &&
        visible &&
        !unavailable &&
        (widget.samples != null ||
            (DeviceMotion.isSupported && DeviceMotion.hasAccess)) &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed);
    if (!active) {
      final previous = subscription;
      subscription = null;
      if (previous != null) unawaited(previous.cancel());
      return;
    }
    if (subscription != null) return;
    final detector = PhysicalFlipDetector();
    try {
      final stream = widget.samples ?? DeviceMotion.samples();
      subscription = stream.listen(
        (event) {
          if (mounted && detector.add(event)) widget.onFlip();
        },
        onError: (Object error) => fail(),
        cancelOnError: true,
      );
    } on MissingPluginException {
      fail();
    } on PlatformException {
      fail();
    } on UnsupportedError {
      fail();
    }
  }

  void fail() {
    if (unavailable) return;
    unavailable = true;
    final previous = subscription;
    subscription = null;
    if (previous != null) unawaited(previous.cancel());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onUnavailable?.call();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final previous = subscription;
    if (previous != null) unawaited(previous.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
