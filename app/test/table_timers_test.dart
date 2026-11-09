import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/game_clock.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/duel_clock.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/stopwatch_clock.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/table_timers.dart';
import 'package:amiludo/layers/functional/Workspace/domain/entities/workspace.dart';

void main() {
  test(
    'hourglass conserves the sand when flipped midway or after emptying',
    () {
      const initial = TableTimers(
        hourglass: GameClock(remainingMs: 0, durationMs: 60000),
      );
      final started = initial.flip(1000);
      expect(started.hourglass.remainingAt(21000), 40000);
      final reversed = started.flip(21000);
      expect(reversed.hourglass.remainingAt(21000), 20000);
      expect(reversed.hourglass.remainingAt(26000), 15000);
      expect(reversed.flip(26000).hourglass.remainingAt(26000), 45000);
      expect(reversed.flip(100000).hourglass.remainingAt(100000), 60000);
      expect(reversed.flips, 2);
    },
  );
  test('pausing an hourglass preserves the amount of sand', () {
    final state = const TableTimers().flip(1000);
    final paused = state.copyWith(hourglass: state.hourglass.pause(31000));
    expect(paused.hourglass.remainingAt(100000), 270000);
    expect(paused.flip(100000).hourglass.remainingAt(100000), 30000);
  });
  test('stopwatch pause resume and cumulative laps use elapsed time', () {
    final first = const StopwatchClock().toggle(1000).lap(2500);
    final paused = first.toggle(4000);
    expect(paused.elapsedAt(10000), 3000);
    final resumed = paused.toggle(20000).lap(22000);
    expect(resumed.laps, [1500, 5000]);
    expect(resumed.elapsedAt(23000), 6000);
    expect(elapsedText(3661500), '01:01:01.5');
  });
  test('only one duel clock runs and increment is added once per move', () {
    final clock = const DuelClock(incrementMs: 2000).start(1000);
    expect(clock.remainingAt(0, 4000), 297000);
    expect(clock.remainingAt(1, 4000), 300000);
    expect(clock.handOver(1, 4000), same(clock));
    final next = clock.handOver(0, 4000);
    expect(next.banks, [299000, 300000]);
    expect(next.remainingAt(0, 6000), 299000);
    expect(next.remainingAt(1, 6000), 298000);
    expect(next.handOver(0, 6000), same(next));
    expect(next.pause(6000).remainingAt(1, 50000), 298000);
  });
  test('an expired duel clock cannot be revived by a tap or increment', () {
    final expired = const DuelClock(
      durationMs: 1000,
      banks: [1000, 1000],
      incrementMs: 10000,
    ).start(1000);
    final passed = expired.handOver(0, 3000);
    expect(passed.banks, [0, 1000]);
    expect(passed.isRunning, isFalse);
    expect(passed.start(4000).isRunning, isFalse);
  });
  test('switching modes pauses each running timer', () {
    final state = TableTimers(
      mode: TableTimerMode.stopwatch,
      stopwatch: const StopwatchClock().toggle(1000),
    );
    final next = state.select(TableTimerMode.duel, 3500);
    expect(next.stopwatch.elapsedAt(10000), 2500);
    expect(next.stopwatch.isRunning, isFalse);
  });
  test(
    'timer modes round trip through workspace storage and keep deadlines',
    () {
      final state = const TableTimers()
          .flip(1000)
          .copyWith(
            mode: TableTimerMode.hourglass,
            smooth: false,
            stream: false,
            stopwatch: const StopwatchClock().toggle(1000).lap(4000),
            duel: const DuelClock(incrementMs: 3000)
                .start(1000)
                .handOver(0, 4000),
          );
      final workspace = Workspace(tableTimers: state);
      final restored = Workspace.fromJson(
        jsonDecode(workspace.export()) as Map<String, dynamic>,
      );
      expect(restored.tableTimers.toJson(), state.toJson());
      expect(restored.tableTimers.hourglass.remainingAt(61000), 240000);
      final old = workspace.toJson()..remove('tableTimers');
      expect(
        Workspace.fromJson(old).tableTimers.mode,
        TableTimerMode.countdown,
      );
    },
  );
  test('invalid persisted clock values are rejected', () {
    final bad = const TableTimers().toJson()..['mode'] = 'unknown';
    expect(() => TableTimers.fromJson(bad), throwsFormatException);
    final badDuel = const DuelClock().toJson()..['banks'] = [1];
    expect(() => DuelClock.fromJson(badDuel), throwsFormatException);
    final badLaps = const StopwatchClock().toJson()..['laps'] = [1000, 500];
    expect(() => StopwatchClock.fromJson(badLaps), throwsFormatException);
  });
}
