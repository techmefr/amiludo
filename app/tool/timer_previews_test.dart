import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:amiludo/dependencies.dart';
import 'package:amiludo/main.dart';
import 'package:amiludo/router.dart';
import 'package:amiludo/layers/technical/Storage/store_database.dart';
import 'package:amiludo/layers/functional/Workspace/domain/gateways/workspace_gateway.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/game_clock.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/table_timers.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/stopwatch_clock.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/duel_clock.dart';
import 'package:amiludo/layers/functional/Timer/presentation/cubit/table_timers_cubit.dart';
import 'package:amiludo/layers/functional/Timer/presentation/table_timer_screen.dart';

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
  testWidgets('capture timer modes', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (family, files) in [
      (
        'LilGrotesk',
        [
          'assets/fonts/LilGrotesk-Regular.ttf',
          'assets/fonts/LilGrotesk-Bold.ttf',
        ],
      ),
      ('BricolageGrotesque', ['assets/fonts/BricolageGrotesque-Bold.ttf']),
      ('IBMPlexMono', ['assets/fonts/IBMPlexMono.ttf']),
      ('MaterialIcons', ['fonts/MaterialIcons-Regular.otf']),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(rootBundle.load(file));
      }
      await loader.load();
    }
    final db = StoreDatabase.forTesting(NativeDatabase.memory());
    configureDependencies(db);
    addTearDown(getIt.reset);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(key: boundary, child: const AmiludoApp()),
    );
    await tester.pumpAndSettle();
    final workspace = getIt<WorkspaceGateway>();
    await workspace.save(
      workspace.current.copyWith(
        appearance: workspace.current.appearance.copyWith(mode: 'dark'),
      ),
    );
    router.go('/tools/timer');
    await tester.pumpAndSettle();
    final controller = tester
        .element(find.byType(TableTimerScreen))
        .read<TableTimersCubit>();
    final time = controller.time.now;
    final examples = [
      TableTimers(
        mode: TableTimerMode.hourglass,
        hourglass: GameClock(
          remainingMs: 210000,
          durationMs: 300000,
          deadlineMs: time + 210000,
        ),
      ),
      TableTimers(
        mode: TableTimerMode.stopwatch,
        stopwatch: StopwatchClock(
          elapsedMs: 95500,
          startedAtMs: time,
          laps: const [30400, 62100],
        ),
      ),
      TableTimers(
        mode: TableTimerMode.duel,
        duel: DuelClock(
          banks: const [187000, 205000],
          startedAtMs: time,
          incrementMs: 3000,
        ),
      ),
    ];
    for (final state in examples) {
      await controller.save(state);
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      await tester.runAsync(() async {
        final image =
            await (boundary.currentContext!.findRenderObject()
                    as RenderRepaintBoundary)
                .toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('../artifacts/time-modes/${state.mode.name}.png');
        await file.parent.create(recursive: true);
        await file.writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.pumpWidget(const SizedBox());
    await db.close();
  });
}
