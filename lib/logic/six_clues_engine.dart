import 'dart:math';

/// Дүрмийн хүснэгт: сэжүүр бүрийн аяны урт (сек) ба зөв таавал авах оноо
const List<int> clueSeconds = [1, 3, 5, 8, 12, 16];
const List<int> cluePoints = [1000, 800, 600, 400, 200, 100];

/// Round сонголт. 0 = «бүх дуу»
const List<int> roundOptions = [3, 5, 7, 10, 15, 20, 0];

/// Сан хүрэлцэхгүй сонголт идэвхгүй болно. «Бүх дуу» нь дор хаяж 1 дуутай бол идэвхтэй.
bool roundEnabled(int rounds, int poolSize) => rounds == 0 ? poolSize > 0 : rounds <= poolSize;

/// Анхны сонголт: хамгийн их идэвхтэй (5-аас ихгүй) утга
int defaultRounds(int poolSize) {
  for (final r in const [5, 3]) {
    if (roundEnabled(r, poolSize)) return r;
  }
  return 0;
}

/// Том/жижиг үсэг, зай, тэмдэгтийг үл тооцож харьцуулна
String normalize(String s) {
  final lower = s.toLowerCase().trim();
  final cleaned = lower.replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), '');
  return cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Нэг тоглолтын дууг сонгоно: ID давхцахгүй, санамсаргүй дараалал.
/// rounds <= 0 эсвэл сангаас их бол бүх дууг буцаана.
List<T> buildRound<T>(List<T> pool, int rounds, String Function(T) idOf, {Random? random}) {
  final seen = <String>{};
  final unique = <T>[for (final s in pool) if (seen.add(idOf(s))) s];
  unique.shuffle(random);
  if (rounds <= 0 || rounds >= unique.length) return unique;
  return unique.sublist(0, rounds);
}

class SongRef {
  final String id, title, artist;
  const SongRef(this.id, this.title, this.artist);
}

class SongResult {
  final String songId, title, artist;
  final bool solved;
  final int attempts; // ашигласан сэжүүр (1..6)
  final int score;

  const SongResult({
    required this.songId,
    required this.title,
    required this.artist,
    required this.solved,
    required this.attempts,
    required this.score,
  });

  Map<String, dynamic> toMap() => {
        'songId': songId,
        'solved': solved,
        'attempts': attempts,
        'score': score,
      };
}

enum GuessOutcome { correct, wrongNextClue, failed, ignored }

/// Six Clues-ийн цэвэр логик (UI, аудио, Firebase-гүй) — шууд unit test хийнэ.
class SixCluesSession {
  SixCluesSession(List<SongRef> songs)
      : assert(songs.isNotEmpty),
        songs = List.unmodifiable(songs);

  final List<SongRef> songs;
  final List<SongResult> results = [];
  int index = 0;
  int clue = 0; // 0..5
  bool songDone = false;

  SongRef get current => songs[index];
  int get seconds => clueSeconds[clue];
  int get possiblePoints => cluePoints[clue];
  bool get canMore => !songDone && clue < 5;
  bool get isLastSong => index == songs.length - 1;
  bool get finished => songDone && isLastSong;
  SongResult? get lastResult => results.isEmpty ? null : results.last;

  int get totalScore => results.fold(0, (s, r) => s + r.score);
  int get correctCount => results.where((r) => r.solved).length;

  /// Нэг хариулт баталгаажуулна. Хариулсан дуунд зөвхөн нэг удаа оноо өгнө.
  GuessOutcome guess(bool correct) {
    if (songDone) return GuessOutcome.ignored;
    if (correct) {
      _record(true, cluePoints[clue]);
      return GuessOutcome.correct;
    }
    if (clue >= 5) {
      _record(false, 0);
      return GuessOutcome.failed;
    }
    clue++;
    return GuessOutcome.wrongNextClue;
  }

  /// «Илүү сонсох»: нэг оролдлого ашиглан дараагийн сэжүүрийг нээнэ.
  bool more() {
    if (!canMore) return false;
    clue++;
    return true;
  }

  /// Дараагийн дуу руу. Дуу дууссан үед л шилжинэ.
  bool next() {
    if (!songDone || isLastSong) return false;
    index++;
    clue = 0;
    songDone = false;
    return true;
  }

  void _record(bool solved, int score) {
    results.add(SongResult(
      songId: current.id,
      title: current.title,
      artist: current.artist,
      solved: solved,
      attempts: clue + 1,
      score: score,
    ));
    songDone = true;
  }
}
