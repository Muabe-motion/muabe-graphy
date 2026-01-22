mixin SkipFrameMixin {
  double lastFrameTime = 0;
  double _deadline = 35;

  set deadline(double? val) => _deadline = val ?? 35;

  bool shouldSkipFrame(int target, int current) {
    final now = DateTime.now().millisecondsSinceEpoch.toDouble();
    final timeSinceLastFrame = now - lastFrameTime;

    if (timeSinceLastFrame < _deadline && target != current) {
      return true;
    }

    lastFrameTime = now;

    return false;
  }
}
