import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amiludo/layers/technical/Motion/physical_flip_detector.dart';
import 'package:amiludo/layers/technical/Motion/physical_flip_listener.dart';

void main() {
  test(
    'a stable reversal triggers once, then rearms for the next reversal',
    () {
      final detector = PhysicalFlipDetector();
      bool sample(double y, int time) =>
          detector.add(GravitySample(0, y, 0, time));
      expect(sample(9.81, 0), isFalse);
      expect(sample(-9.81, 500), isFalse);
      expect(sample(-9.81, 900), isTrue);
      expect(sample(-9.81, 1400), isFalse);
      expect(sample(9.81, 1500), isFalse);
      expect(sample(9.81, 2100), isFalse);
      expect(sample(9.81, 2500), isTrue);
    },
  );
  test(
    'shaking, free fall, ninety-degree turns and short reversals are ignored',
    () {
      final detector = PhysicalFlipDetector();
      expect(detector.add(const GravitySample(0, 9.81, 0, 0)), isFalse);
      for (final sample in [
        const GravitySample(0, -25, 0, 500),
        const GravitySample(0, -25, 0, 1000),
        const GravitySample(0, 0, 0, 1500),
        const GravitySample(9.81, 0, 0, 2000),
        const GravitySample(0, -9.81, 0, 2500),
        const GravitySample(0, 9.81, 0, 2600),
        const GravitySample(double.nan, 0, 0, 3000),
      ]) {
        expect(detector.add(sample), isFalse);
      }
    },
  );
  test('a face-up to face-down reversal works independently of portrait orientation', () {
    final detector = PhysicalFlipDetector();
    expect(detector.add(const GravitySample(0, 0, 9.81, 0)), isFalse);
    expect(detector.add(const GravitySample(0, 0, -9.81, 500)), isFalse);
    expect(detector.add(const GravitySample(0, 0, -9.81, 900)), isTrue);
  });
  testWidgets(
    'motion stops off route and in background, then calibrates again',
    (tester) async {
      final samples = StreamController<GravitySample>.broadcast();
      final navigator = GlobalKey<NavigatorState>();
      var flips = 0;
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          routes: {'/other': (_) => const Scaffold(body: Text('Other'))},
          home: Scaffold(
            body: PhysicalFlipListener(
              enabled: true,
              samples: samples.stream,
              onFlip: () => flips++,
              child: const Text('Hourglass'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(samples.hasListener, isTrue);
      for (final time in [0, 500, 900]) {
        samples.add(GravitySample(0, time == 0 ? 9.81 : -9.81, 0, time));
        await tester.pump();
      }
      expect(flips, 1);
      navigator.currentState!.pushNamed('/other');
      await tester.pumpAndSettle();
      expect(samples.hasListener, isFalse);
      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(samples.hasListener, isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(samples.hasListener, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(samples.hasListener, isTrue);
      samples.add(const GravitySample(0, -9.81, 0, 5000));
      await tester.pump();
      expect(flips, 1);
      await tester.pumpWidget(const SizedBox());
      expect(samples.hasListener, isFalse);
      await samples.close();
    },
  );
  testWidgets(
    'disabling motion releases the stream and missing sensors keep touch working',
    (tester) async {
      final samples = StreamController<GravitySample>.broadcast();
      var unavailable = 0, taps = 0;
      Widget host(bool enabled) => MaterialApp(
        home: PhysicalFlipListener(
          enabled: enabled,
          samples: samples.stream,
          onFlip: () {},
          onUnavailable: () => unavailable++,
          child: TextButton(onPressed: () => taps++, child: const Text('Flip')),
        ),
      );
      await tester.pumpWidget(host(true));
      await tester.pumpAndSettle();
      expect(samples.hasListener, isTrue);
      await tester.pumpWidget(host(false));
      await tester.pumpAndSettle();
      expect(samples.hasListener, isFalse);
      await tester.pumpWidget(host(true));
      await tester.pumpAndSettle();
      samples.addError(UnsupportedError('No accelerometer'));
      await tester.pump();
      await tester.pump();
      expect(unavailable, 1);
      expect(samples.hasListener, isFalse);
      await tester.tap(find.text('Flip'));
      expect(taps, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await samples.close();
    },
  );
}
