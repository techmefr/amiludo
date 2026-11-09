import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/table_timers.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/game_clock.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/duel_clock.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/stopwatch_clock.dart';
import 'package:amiludo/layers/functional/Timer/domain/use_cases/save_table_timers_use_case.dart';
import 'package:amiludo/layers/functional/Workspace/domain/use_cases/read_workspace_use_case.dart';
import 'package:amiludo/layers/functional/Workspace/domain/use_cases/watch_workspace_use_case.dart';

class TableTimersCubit extends Cubit<TableTimers> {
  TableTimersCubit(
    ReadWorkspaceUseCase read,
    WatchWorkspaceUseCase watch,
    this._save,
    this.time,
  ) : super(read().tableTimers) {
    _subscription = watch()
        .map((workspace) => workspace.tableTimers)
        .listen(emit);
  }
  final SaveTableTimersUseCase _save;
  final MonotonicTime time;
  late final StreamSubscription<TableTimers> _subscription;
  Future<void> save(TableTimers state) => _save(state);
  Future<void> select(TableTimerMode mode) =>
      save(state.select(mode, time.now));
  Future<void> flip() => save(state.flip(time.now));
  Future<void> lap() =>
      save(state.copyWith(stopwatch: state.stopwatch.lap(time.now)));
  Future<void> handOver(int side) =>
      save(state.copyWith(duel: state.duel.handOver(side, time.now)));
  Future<void> toggle() {
    final now = time.now;
    return switch (state.mode) {
      TableTimerMode.hourglass =>
        state.hourglass.remainingAt(now) == 0
            ? flip()
            : save(
                state.copyWith(
                  hourglass: state.hourglass.isRunning
                      ? state.hourglass.pause(now)
                      : state.hourglass.start(now),
                ),
              ),
      TableTimerMode.stopwatch => save(
        state.copyWith(stopwatch: state.stopwatch.toggle(now)),
      ),
      TableTimerMode.duel => save(
        state.copyWith(
          duel: state.duel.isRunning
              ? state.duel.pause(now)
              : state.duel.start(now),
        ),
      ),
      TableTimerMode.countdown => Future.value(),
    };
  }

  Future<void> reset() => save(switch (state.mode) {
    TableTimerMode.hourglass => state.copyWith(
      hourglass: GameClock(
        remainingMs: 0,
        durationMs: state.hourglass.durationMs,
      ),
      flips: 0,
    ),
    TableTimerMode.stopwatch => state.copyWith(
      stopwatch: const StopwatchClock(),
    ),
    TableTimerMode.duel => state.copyWith(duel: state.duel.reset()),
    TableTimerMode.countdown => state,
  });
  Future<void> configure(
    int seconds,
    int increment,
    bool smooth,
    bool stream, {
    bool? physicalFlip,
  }) => save(
    state.mode == TableTimerMode.hourglass
        ? state.copyWith(
            hourglass: GameClock(remainingMs: 0, durationMs: seconds * 1000),
            flips: 0,
            smooth: smooth,
            stream: stream,
            physicalFlip: physicalFlip,
          )
        : state.copyWith(
            duel: DuelClock(
              durationMs: seconds * 1000,
              incrementMs: increment * 1000,
              banks: [seconds * 1000, seconds * 1000],
            ),
          ),
  );
  Future<bool> settleExpiry() async {
    final now = time.now;
    if (state.mode == TableTimerMode.hourglass &&
        state.hourglass.isRunning &&
        state.hourglass.remainingAt(now) == 0) {
      await save(state.copyWith(hourglass: state.hourglass.pause(now)));
      return true;
    }
    if (state.mode == TableTimerMode.duel &&
        state.duel.isRunning &&
        state.duel.expiredAt(now)) {
      await save(state.copyWith(duel: state.duel.pause(now)));
      return true;
    }
    return false;
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
