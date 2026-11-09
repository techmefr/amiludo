@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;
import 'package:amiludo/l10n/app_localizations.dart';
import 'package:amiludo/layers/technical/Motion/device_motion_web.dart';
import 'package:amiludo/layers/technical/Motion/physical_flip_detector.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/table_timers.dart';
import 'package:amiludo/layers/functional/Timer/presentation/hourglass_view.dart';

void emit(double y, {double z = 0}) => web.window.dispatchEvent(
  web.DeviceMotionEvent(
    'devicemotion',
    web.DeviceMotionEventInit(
      accelerationIncludingGravity: web.DeviceMotionEventAccelerationInit(
        x: 0,
        y: y,
        z: z,
      ),
    ),
  ),
);

void main() {
  late JSObject constructor;
  JSAny? originalPermission;
  setUp(() {
    constructor = globalContext.getProperty<JSObject>('DeviceMotionEvent'.toJS);
    originalPermission = constructor.getProperty<JSAny?>(
      'requestPermission'.toJS,
    );
    constructor.setProperty('requestPermission'.toJS, null);
  });
  tearDown(
    () => constructor.setProperty('requestPermission'.toJS, originalPermission),
  );

  test(
    'permission is requested immediately and granting enables motion',
    () async {
      var requests = 0;
      constructor.setProperty(
        'requestPermission'.toJS,
        (() {
          requests++;
          return Future<JSString>.value('granted'.toJS).toJS;
        }).toJS,
      );
      expect(DeviceMotion.requiresPermission, isTrue);
      final pending = DeviceMotion.requestPermission();
      expect(requests, 1);
      expect(await pending, isTrue);
      expect(DeviceMotion.hasAccess, isTrue);
    },
  );
  test('denial and rejection do not silently grant motion access', () async {
    constructor.setProperty(
      'requestPermission'.toJS,
      (() => Future<JSString>.value('denied'.toJS).toJS).toJS,
    );
    expect(await DeviceMotion.requestPermission(), isFalse);
    expect(DeviceMotion.hasAccess, isFalse);
    constructor.setProperty(
      'requestPermission'.toJS,
      (() => Future<JSString>.error(StateError('Blocked')).toJS).toJS,
    );
    expect(await DeviceMotion.requestPermission(), isFalse);
    expect(DeviceMotion.hasAccess, isFalse);
  });
  test(
    'browser gravity events feed the flip detector once per physical turn',
    () async {
      expect(DeviceMotion.isSupported, isTrue);
      final detector = PhysicalFlipDetector();
      var flips = 0;
      final subscription = DeviceMotion.samples().listen((event) {
        if (detector.add(event)) flips++;
      });
      emit(9.81);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      emit(-9.81);
      await Future<void>.delayed(const Duration(milliseconds: 350));
      emit(-9.81);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(flips, 1);
      emit(-9.81);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(flips, 1);
      await subscription.cancel();
    },
  );
  test(
    'cancelled streams detach and a new subscription can read again',
    () async {
      final samples = <GravitySample>[];
      final first = DeviceMotion.samples().listen(samples.add);
      emit(9.81);
      await Future<void>.delayed(Duration.zero);
      expect(samples.length, 1);
      await first.cancel();
      emit(-9.81);
      await Future<void>.delayed(Duration.zero);
      expect(samples.length, 1);
      final second = DeviceMotion.samples().listen(samples.add);
      emit(-9.81);
      await Future<void>.delayed(Duration.zero);
      expect(samples.length, 2);
      expect(samples.last.y, -9.81);
      await second.cancel();
    },
  );
  test(
    'a browser without usable sensor readings reports unavailability',
    () async {
      final failure = Completer<Object>();
      final subscription = DeviceMotion.samples().listen(
        (_) {},
        onError: failure.complete,
        cancelOnError: true,
      );
      web.window.dispatchEvent(web.DeviceMotionEvent('devicemotion'));
      emit(0);
      expect(
        await failure.future.timeout(const Duration(seconds: 6)),
        isA<UnsupportedError>(),
      );
      await subscription.cancel();
    },
  );
  testWidgets(
    'hourglass asks for browser permission from its activation button',
    (tester) async {
      constructor.setProperty(
        'requestPermission'.toJS,
        (() => Future<JSString>.value('denied'.toJS).toJS).toJS,
      );
      await tester.runAsync(() => DeviceMotion.requestPermission());
      var requests = 0;
      constructor.setProperty(
        'requestPermission'.toJS,
        (() {
          requests++;
          return Future<JSString>.value('granted'.toJS).toJS;
        }).toJS,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: HourglassView(
              state: const TableTimers(),
              now: 0,
              onFlip: () {},
              onToggle: () {},
              onReset: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Activer les mouvements'), findsOneWidget);
      await tester.tap(find.text('Activer les mouvements'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
      expect(requests, 1);
      expect(DeviceMotion.hasAccess, isTrue);
      expect(find.text('Activer les mouvements'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
