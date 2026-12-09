import 'package:flutter_test/flutter_test.dart';
import 'package:ayyg_taa/member_one/quick_score.dart';
import 'package:ayyg_taa/member_one/demo_catalog.dart';

void main() {
  group('Quick Play онооны систем', () {
    test('Шууд зөв хариулбал 1000 оноо', () {
      expect(QuickScore.calculate(0, true), 1000);
    });

    test('1 секундэд 100 оноо хасагдана', () {
      expect(QuickScore.calculate(1000, true), 900);
    });

    test('2.5 секундэд 750 оноо', () {
      expect(QuickScore.calculate(2500, true), 750);
    });

    test('5 секундэд 500 оноо', () {
      expect(QuickScore.calculate(5000, true), 500);
    });

    test('9 секундэд 100 оноо', () {
      expect(QuickScore.calculate(9000, true), 100);
    });

    test('9990 миллисекундэд 1 оноо', () {
      expect(QuickScore.calculate(9990, true), 1);
    });

    test('9999 миллисекундэд 0 оноо', () {
      expect(QuickScore.calculate(9999, true), 0);
    });

    test('10 секунд дуусвал 0 оноо', () {
      expect(QuickScore.calculate(10000, true), 0);
    });

    test('Хугацаа хэтэрвэл 0 оноо', () {
      expect(QuickScore.calculate(15000, true), 0);
    });

    test('Буруу хариулбал 0 оноо', () {
      expect(QuickScore.calculate(0, false), 0);
      expect(QuickScore.calculate(5000, false), 0);
    });

    test('Сөрөг хугацаа зөвшөөрөхгүй', () {
      expect(QuickScore.calculate(-1, true), 0);
    });

    test('Оноог доош бүхэлчилнэ', () {
      expect(QuickScore.calculate(1, true), 999);
      expect(QuickScore.calculate(1381, true), 861);
    });

    test('Бүх хугацаанд оноо зөв буурна', () {
      for (var ms = 0; ms <= 10000; ms++) {
        final score = QuickScore.calculate(ms, true);

        expect(score, inInclusiveRange(0, 1000));
        expect(score, (10000 - ms) ~/ 10);

        if (ms > 0) {
          expect(score, lessThanOrEqualTo(QuickScore.calculate(ms - 1, true)));
        }
      }
    });

    test('Гурван round-ийн нийт оноо', () {
      final scores = [
        QuickScore.calculate(1000, true),
        QuickScore.calculate(2000, false),
        QuickScore.calculate(3000, true),
      ];

      final total = scores.reduce((a, b) => a + b);

      expect(total, 1600);
    });
  });

  group('Хүндрэлийн түвшин ба дууны сан', () {
    test('5 түвшний хугацаа зөв байна', () {
      expect(levelNames.length, 5);
      expect(levelSeconds, [16, 12, 8, 5, 3]);
    });

    test('Дууны ID давхцахгүй', () {
      final ids = demoSongs.map((s) => s.id).toSet();
      expect(ids.length, demoSongs.length);
    });

    test('Дөрвөн хариулт үүсгэхэд дуу хүрэлцэнэ', () {
      expect(demoSongs.length, greaterThanOrEqualTo(4));
    });
  });
}
