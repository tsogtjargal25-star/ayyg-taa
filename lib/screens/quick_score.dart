class QuickScore {
  static int calculate(int elapsedMs, bool correct) {
    if (!correct) return 0;
    return ((10000 - elapsedMs) ~/ 10).clamp(0, 1000).toInt();
  }
}
