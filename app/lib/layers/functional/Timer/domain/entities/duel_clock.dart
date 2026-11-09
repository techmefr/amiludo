class DuelClock {
  const DuelClock({
    this.durationMs = 300000,
    this.incrementMs = 0,
    this.banks = const [300000, 300000],
    this.active = 0,
    this.startedAtMs,
  });
  final int durationMs, incrementMs, active;
  final List<int> banks;
  final int? startedAtMs;
  bool get isRunning => startedAtMs != null;
  int remainingAt(int side, int now) =>
      (banks[side] -
              (side == active && isRunning
                  ? (now - startedAtMs!).clamp(0, 315360000000)
                  : 0))
          .clamp(0, 315360000000);
  bool expiredAt(int now) =>
      remainingAt(0, now) == 0 || remainingAt(1, now) == 0;
  DuelClock start(int now) => isRunning || expiredAt(now)
      ? this
      : DuelClock(
          durationMs: durationMs,
          incrementMs: incrementMs,
          banks: banks,
          active: active,
          startedAtMs: now,
        );
  DuelClock pause(int now) => DuelClock(
    durationMs: durationMs,
    incrementMs: incrementMs,
    banks: [remainingAt(0, now), remainingAt(1, now)],
    active: active,
  );
  DuelClock handOver(int side, int now) {
    if (!isRunning || side != active) return this;
    if (expiredAt(now)) return pause(now);
    final nextBanks = [remainingAt(0, now), remainingAt(1, now)];
    nextBanks[side] += incrementMs;
    return DuelClock(
      durationMs: durationMs,
      incrementMs: incrementMs,
      banks: nextBanks,
      active: 1 - side,
      startedAtMs: now,
    );
  }

  DuelClock reset() => DuelClock(
    durationMs: durationMs,
    incrementMs: incrementMs,
    banks: [durationMs, durationMs],
  );
  Map<String, Object?> toJson() => {
    'durationMs': durationMs,
    'incrementMs': incrementMs,
    'banks': banks,
    'active': active,
    'startedAtMs': startedAtMs,
  };
  factory DuelClock.fromJson(Map<String, dynamic> json) {
    final duration = json['durationMs'] as int;
    final increment = json['incrementMs'] as int;
    final banks = List<int>.from(json['banks'] as List);
    final active = json['active'] as int;
    if (duration < 1000 ||
        duration > 86400000 ||
        increment < 0 ||
        increment > 600000 ||
        banks.length != 2 ||
        banks.any((bank) => bank < 0 || bank > 315360000000) ||
        active < 0 ||
        active > 1) {
      throw const FormatException('Invalid duel clock');
    }
    return DuelClock(
      durationMs: duration,
      incrementMs: increment,
      banks: banks,
      active: active,
      startedAtMs: json['startedAtMs'] as int?,
    );
  }
}
