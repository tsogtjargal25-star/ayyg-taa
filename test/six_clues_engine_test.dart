import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:ayyg_taa/logic/six_clues_engine.dart';

SixCluesSession make([int n = 3]) =>
    SixCluesSession([for (var i = 0; i < n; i++) SongRef('s$i', 'Дуу $i', 'Уран $i')]);

void main() {
  test('сэжүүрийн урт болон оноо', () {
    expect(clueSeconds, [1, 3, 5, 8, 12, 16]);
    expect(cluePoints, [1000, 800, 600, 400, 200, 100]);
  });

  test('буруу хариулт дараагийн сэжүүрийг нээнэ', () {
    final s = make();
    expect(s.guess(false), GuessOutcome.wrongNextClue);
    expect(s.clue, 1);
    expect(s.possiblePoints, 800);
    expect(s.results, isEmpty);
  });

  test('Илүү сонсох дараагийн сэжүүрийг нээнэ, 6-д зогсоно', () {
    final s = make();
    for (var i = 0; i < 5; i++) {
      expect(s.more(), isTrue);
    }
    expect(s.clue, 5);
    expect(s.more(), isFalse);
    expect(s.canMore, isFalse);
  });

  test('зөв хариултаар оноо нэг удаа нэмэгдэнэ', () {
    final s = make();
    s.guess(false); // 2-р сэжүүр
    expect(s.guess(true), GuessOutcome.correct);
    expect(s.totalScore, 800);
    expect(s.guess(true), GuessOutcome.ignored);
    expect(s.totalScore, 800);
    expect(s.results.length, 1);
  });

  test('1-р сэжүүрээр зөв = 1000, 6-р = 100', () {
    final a = make()..guess(true);
    expect(a.totalScore, 1000);
    final b = make();
    for (var i = 0; i < 5; i++) {
      b.more();
    }
    b.guess(true);
    expect(b.totalScore, 100);
  });

  test('6 оролдлого амжилтгүй бол 0 оноо', () {
    final s = make();
    for (var i = 0; i < 5; i++) {
      expect(s.guess(false), GuessOutcome.wrongNextClue);
    }
    expect(s.guess(false), GuessOutcome.failed);
    expect(s.totalScore, 0);
    expect(s.lastResult!.solved, isFalse);
    expect(s.lastResult!.attempts, 6);
  });

  test('дуу дуусаагүй байхад next ажиллахгүй', () {
    final s = make();
    expect(s.next(), isFalse);
    s.guess(true);
    expect(s.next(), isTrue);
    expect(s.index, 1);
    expect(s.clue, 0);
  });

  test('нийт оноо, зөв тоо, finished', () {
    final s = make(2);
    s.guess(true); // 1000
    s.next();
    s.more();
    s.more(); // 3-р сэжүүр
    s.guess(true); // 600
    expect(s.totalScore, 1600);
    expect(s.correctCount, 2);
    expect(s.finished, isTrue);
  });

  test('buildRound: тоо зөв, ID давтагдахгүй', () {
    final pool = [for (var i = 0; i < 30; i++) 'id${i % 25}']; // давхардалтай
    final r = buildRound<String>(pool, 7, (e) => e, random: Random(1));
    expect(r.length, 7);
    expect(r.toSet().length, 7);
    final all = buildRound<String>(pool, 0, (e) => e, random: Random(2));
    expect(all.length, 25);
    expect(all.toSet().length, 25);
  });

  test('roundEnabled: сан хүрэлцэхгүй сонголт идэвхгүй', () {
    expect(roundEnabled(5, 4), isFalse);
    expect(roundEnabled(3, 4), isTrue);
    expect(roundEnabled(0, 4), isTrue);
    expect(roundEnabled(0, 0), isFalse);
    expect(defaultRounds(4), 3);
    expect(defaultRounds(2), 0);
  });

  test('normalize', () {
    expect(normalize('  Хар   ЦАГААН! '), 'хар цагаан');
  });
}
