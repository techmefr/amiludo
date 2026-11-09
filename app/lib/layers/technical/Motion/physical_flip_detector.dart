import 'dart:math' as math;

class GravitySample {
  const GravitySample(this.x, this.y, this.z, this.milliseconds);
  final double x, y, z;
  final int milliseconds;
}

class PhysicalFlipDetector {
  static const settlingMs = 300;
  static const cooldownMs = 1000;
  List<double>? _anchor;
  int? _candidateAt, _lastFlipAt;
  bool add(GravitySample sample) {
    final magnitude = math.sqrt(
      sample.x * sample.x + sample.y * sample.y + sample.z * sample.z,
    );
    if (!magnitude.isFinite || magnitude < 7 || magnitude > 12.5) {
      _candidateAt = null;
      return false;
    }
    final vector = [
      sample.x / magnitude,
      sample.y / magnitude,
      sample.z / magnitude,
    ];
    if (_anchor == null) {
      _anchor = vector;
      return false;
    }
    final dot =
        vector[0] * _anchor![0] +
        vector[1] * _anchor![1] +
        vector[2] * _anchor![2];
    if (dot > -.82 ||
        (_lastFlipAt != null &&
            sample.milliseconds - _lastFlipAt! < cooldownMs)) {
      _candidateAt = null;
      return false;
    }
    _candidateAt ??= sample.milliseconds;
    if (sample.milliseconds - _candidateAt! < settlingMs) return false;
    _anchor = vector;
    _lastFlipAt = sample.milliseconds;
    _candidateAt = null;
    return true;
  }
}
