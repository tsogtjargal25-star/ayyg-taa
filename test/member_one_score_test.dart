import 'package:flutter_test/flutter_test.dart';
import 'package:ayyg_taa/screens/quick_score.dart';

void main() {
  test('Quick Play scoring', () {
    expect(QuickScore.calculate(0, true), 1000);
    expect(QuickScore.calculate(1600, true), 840);
    expect(QuickScore.calculate(7500, true), 250);
    expect(QuickScore.calculate(9999, true), 0);
    expect(QuickScore.calculate(10000, true), 0);
    expect(QuickScore.calculate(11000, true), 0);
    expect(QuickScore.calculate(3000, false), 0);
  });
}
