class QuickScore {
  static int calculate(int elapsedMs, bool correct) {
    if (!correct || elapsedMs < 0 || elapsedMs >= 10000) return 0;
    return (10000 - elapsedMs) ~/ 10;
  }
}
