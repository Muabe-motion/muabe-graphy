import 'dart:math';

class SoundEvent {
  late double _decibel;
  late double _maxDecibel;

  SoundEvent(List<double> volumes, [double? value]) {
    if (value != null) {
      _decibel = _maxDecibel = value;
      return;
    }

    // sort volumes such that the last element is max amplitude
    volumes.sort();

    // compute average peak-amplitude using the min and max amplitude
    final double min = volumes.first;
    final double max = volumes.last;
    final double mean = 0.5 * (min.abs() + max.abs());

    // max amplitude is 2^15
    final double maxAmp = pow(2, 15) + 0.0;

    _maxDecibel = 20 * log(maxAmp * max) * log10e;
    _decibel = 20 * log(maxAmp * mean) * log10e;
  }

  /// Maximum measured decibel reading.
  double get max => _maxDecibel;

  /// Mean decibel across readings.
  double get decibel => _decibel;
}
