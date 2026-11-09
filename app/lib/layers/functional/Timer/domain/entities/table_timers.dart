import 'package:amiludo/layers/functional/Timer/domain/entities/game_clock.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/duel_clock.dart';
import 'package:amiludo/layers/functional/Timer/domain/entities/stopwatch_clock.dart';

enum TableTimerMode { countdown, hourglass, stopwatch, duel }

class TableTimers {
  const TableTimers({
    this.mode = TableTimerMode.countdown,
    this.hourglass = const GameClock(remainingMs: 0, durationMs: 300000),
    this.stopwatch = const StopwatchClock(),
    this.duel = const DuelClock(),
    this.flips = 0,
    this.smooth = true,
    this.stream = true,
    this.physicalFlip = true,
  });
  final TableTimerMode mode;
  final GameClock hourglass;
  final StopwatchClock stopwatch;
  final DuelClock duel;
  final int flips;
  final bool smooth, stream, physicalFlip;
  bool get isDefault =>
      mode == TableTimerMode.countdown &&
      flips == 0 &&
      smooth &&
      stream &&
      physicalFlip &&
      hourglass.durationMs == 300000 &&
      hourglass.remainingMs == 0 &&
      !hourglass.isRunning &&
      stopwatch.elapsedMs == 0 &&
      !stopwatch.isRunning &&
      stopwatch.laps.isEmpty &&
      duel.durationMs == 300000 &&
      duel.incrementMs == 0 &&
      duel.active == 0 &&
      !duel.isRunning &&
      duel.banks.every((bank) => bank == 300000);
  TableTimers copyWith({
    TableTimerMode? mode,
    GameClock? hourglass,
    StopwatchClock? stopwatch,
    DuelClock? duel,
    int? flips,
    bool? smooth,
    bool? stream,
    bool? physicalFlip,
  }) => TableTimers(
    mode: mode ?? this.mode,
    hourglass: hourglass ?? this.hourglass,
    stopwatch: stopwatch ?? this.stopwatch,
    duel: duel ?? this.duel,
    flips: flips ?? this.flips,
    smooth: smooth ?? this.smooth,
    stream: stream ?? this.stream,
    physicalFlip: physicalFlip ?? this.physicalFlip,
  );
  TableTimers select(TableTimerMode next, int now) => copyWith(
    mode: next,
    hourglass: hourglass.pause(now),
    stopwatch: stopwatch.pause(now),
    duel: duel.pause(now),
  );
  TableTimers flip(int now) {
    final remaining = hourglass.durationMs - hourglass.remainingAt(now);
    final clock = GameClock(
      remainingMs: remaining,
      durationMs: hourglass.durationMs,
    );
    return copyWith(
      hourglass: remaining > 0 ? clock.start(now) : clock,
      flips: flips + 1,
    );
  }

  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'hourglass': hourglass.toJson(),
    'stopwatch': stopwatch.toJson(),
    'duel': duel.toJson(),
    'flips': flips,
    'smooth': smooth,
    'stream': stream,
    'physicalFlip': physicalFlip,
  };
  factory TableTimers.fromJson(Map<String, dynamic> json) {
    final mode = TableTimerMode.values
        .where((mode) => mode.name == json['mode'])
        .firstOrNull;
    final flips = json['flips'] as int;
    final glass = GameClock.fromJson(
      Map<String, dynamic>.from(json['hourglass'] as Map),
    );
    if (mode == null || flips < 0 || glass.remainingMs > glass.durationMs) {
      throw const FormatException('Invalid table timers');
    }
    return TableTimers(
      mode: mode,
      hourglass: glass,
      stopwatch: StopwatchClock.fromJson(
        Map<String, dynamic>.from(json['stopwatch'] as Map),
      ),
      duel: DuelClock.fromJson(Map<String, dynamic>.from(json['duel'] as Map)),
      flips: flips,
      smooth: json['smooth'] as bool,
      stream: json['stream'] as bool,
      physicalFlip: json['physicalFlip'] as bool? ?? true,
    );
  }
}
