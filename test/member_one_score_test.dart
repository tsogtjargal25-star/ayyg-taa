import 'package:flutter_test/flutter_test.dart';
import 'package:ayyg_taa/member_one/quick_score.dart';
void main() {
  test('correct answers lose one point per 10 milliseconds rounded down', () {
    expect(QuickScore.calculate(0, true), 1000);
    expect(QuickScore.calculate(1380, true), 862);
    expect(QuickScore.calculate(2500, true), 750);
    expect(QuickScore.calculate(9990, true), 1);
  });
  test('wrong, timeout and invalid times earn zero', () {
    expect(QuickScore.calculate(0, false), 0);
    expect(QuickScore.calculate(10000, true), 0);
    expect(QuickScore.calculate(-1, true), 0);
  });
}
