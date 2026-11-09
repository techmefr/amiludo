class StopwatchClock {
  const StopwatchClock({
    this.elapsedMs = 0,
    this.startedAtMs,
    this.laps = const [],
  });
  final int elapsedMs;
  final int? startedAtMs;
  final List<int> laps;
  bool get isRunning => startedAtMs != null;
  int elapsedAt(int now) =>
      elapsedMs +
      (startedAtMs == null ? 0 : (now - startedAtMs!).clamp(0, 315360000000));
  StopwatchClock toggle(int now) => isRunning
      ? StopwatchClock(elapsedMs: elapsedAt(now), laps: laps)
      : StopwatchClock(elapsedMs: elapsedMs, startedAtMs: now, laps: laps);
  StopwatchClock pause(int now) => isRunning ? toggle(now) : this;
  StopwatchClock lap(int now) => !isRunning
      ? this
      : StopwatchClock(
          elapsedMs: elapsedMs,
          startedAtMs: startedAtMs,
          laps: [...laps, elapsedAt(now)],
        );
  Map<String, Object?> toJson() => {
    'elapsedMs': elapsedMs,
    'startedAtMs': startedAtMs,
    'laps': laps,
  };
  factory StopwatchClock.fromJson(Map<String, dynamic> json) {
    final elapsed = json['elapsedMs'] as int;
    final laps = List<int>.from(json['laps'] as List);
    if (elapsed < 0 ||
        laps.any((lap) => lap < 0) ||
        laps.length > 10000 ||
        [for (var i = 1; i < laps.length; i++) laps[i] < laps[i - 1]]
            .contains(true)) {
      throw const FormatException('Invalid stopwatch');
    }
    return StopwatchClock(
      elapsedMs: elapsed,
      startedAtMs: json['startedAtMs'] as int?,
      laps: laps,
    );
  }
}

String elapsedText(int milliseconds) {
  final tenths = milliseconds ~/ 100;
  final seconds = tenths ~/ 10;
  final minutes = seconds ~/ 60;
  final prefix = minutes >= 60
      ? '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      : '';
  return '$prefix${(minutes % 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}.${tenths % 10}';
}
