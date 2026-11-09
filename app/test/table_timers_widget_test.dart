import 'package:flutter/services.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amiludo/dependencies.dart';
import 'package:amiludo/main.dart';
import 'package:amiludo/router.dart';
import 'package:amiludo/layers/technical/Storage/store_database.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/game_clock.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/table_timers.dart';
import 'package:amiludo/layers/functional/Timer/presentation/cubit/table_timers_cubit.dart';
import 'package:amiludo/layers/functional/Timer/presentation/table_timer_screen.dart';

class FakeTime extends MonotonicTime {
  int value = 100000;
  @override
  int get now => value;
}

Future<(TableTimersCubit, FakeTime)> launch(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final db = StoreDatabase.forTesting(NativeDatabase.memory());
  configureDependencies(db);
  final time = FakeTime();
  await getIt.unregister<MonotonicTime>();
  getIt.registerSingleton<MonotonicTime>(time);
  addTearDown(getIt.reset);
  addTearDown(db.close);
  await tester.pumpWidget(const AmiludoApp());
  await tester.pumpAndSettle();
  router.go('/tools/timer');
  await tester.pumpAndSettle();
  final controller = tester
      .element(find.byType(TableTimerScreen))
      .read<TableTimersCubit>();
  return (controller, time);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    const method = MethodChannel('dev.fluttercommunity.plus/sensors/method');
    const events = MethodChannel(
      'dev.fluttercommunity.plus/sensors/accelerometer',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(method, (_) async => null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(events, (_) async => null);
  });
  for (final (size, scale) in [
    (const Size(390, 844), 1.0),
    (const Size(844, 390), 1.0),
    (const Size(1280, 720), 1.0),
    (const Size(390, 844), 2.0),
    (const Size(844, 390), 2.0),
  ]) {
    testWidgets('all timer modes fit at $size with scale $scale', (
      tester,
    ) async {
      final (controller, _) = await launch(tester, size: size, scale: scale);
      for (final mode in TableTimerMode.values) {
        await controller.select(mode);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: mode.name);
        expect(find.byType(BackButton), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
  testWidgets(
    'hourglass changes mode, flips by touch and swipe, and applies settings',
    (tester) async {
      final (controller, time) = await launch(tester);
      await tester.tap(find.byType(DropdownButtonFormField<TableTimerMode>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sablier').last);
      await tester.pumpAndSettle();
      expect(controller.state.mode, TableTimerMode.hourglass);
      await tester.tap(find.byKey(const ValueKey('hourglass-touch-area')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(controller.state.flips, 1);
      expect(controller.state.hourglass.isRunning, isTrue);
      time.value += 20000;
      await tester.pump(const Duration(milliseconds: 100));
      await tester.drag(
        find.byKey(const ValueKey('hourglass-touch-area')),
        const Offset(0, 120),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(controller.state.flips, 2);
      expect(controller.state.hourglass.remainingAt(time.now), 20000);
      await controller.toggle();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Réglages du minuteur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1 min'));
      await tester.tap(find.text('Anguleux'));
      await tester.tap(find.text('Remplissage simple'));
      await tester.tap(find.text('Appliquer'));
      await tester.pumpAndSettle();
      expect(controller.state.hourglass.durationMs, 60000);
      expect(controller.state.smooth, isFalse);
      expect(controller.state.stream, isFalse);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('stopwatch records laps, pauses and survives leaving the page', (
    tester,
  ) async {
    final (controller, time) = await launch(tester);
    await controller.select(TableTimerMode.stopwatch);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Démarrer'));
    time.value += 1500;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('00:01.5'), findsOneWidget);
    await tester.tap(find.text('Temps intermédiaire'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(controller.state.stopwatch.laps, [1500]);
    router.go('/tools');
    await tester.pumpAndSettle();
    time.value += 5000;
    router.go('/tools/timer');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('00:06.5'), findsOneWidget);
    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();
    time.value += 5000;
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('00:06.5'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'opposed duel panels hand over only from the active side and stop at zero',
    (tester) async {
      final (controller, time) = await launch(tester);
      await controller.select(TableTimerMode.duel);
      await controller.configure(3, 1, true, true);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<RotatedBox>(
              find.byKey(const ValueKey('duel-orientation-1')),
            )
            .quarterTurns,
        2,
      );
      await tester.tap(find.text('Démarrer'));
      time.value += 2000;
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const ValueKey('duel-side-1')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.state.duel.active, 0);
      await tester.tap(find.byKey(const ValueKey('duel-side-0')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.state.duel.active, 1);
      expect(controller.state.duel.banks[0], 2000);
      time.value += 4000;
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.state.duel.isRunning, isFalse);
      expect(controller.state.duel.banks[1], 0);
      expect(find.text('Temps écoulé'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
