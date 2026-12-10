import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ScoreEntry {
  final String id, userId, username, mode;
  final int score, rounds, correctCount, songCount;
  final int? level;
  final DateTime? createdAt;

  const ScoreEntry({
    required this.id,
    required this.userId,
    required this.username,
    required this.mode,
    required this.score,
    required this.rounds,
    required this.correctCount,
    required this.songCount,
    this.level,
    this.createdAt,
  });

  factory ScoreEntry.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    int n(String k) => (m[k] is num) ? (m[k] as num).toInt() : 0;
    return ScoreEntry(
      id: d.id,
      userId: (m['userId'] ?? '').toString(),
      username: (m['username'] ?? 'Тоглогч').toString(),
      mode: (m['mode'] ?? '').toString(),
      score: n('score'),
      rounds: n('rounds'),
      correctCount: n('correctCount'),
      songCount: n('songCount'),
      level: m['level'] is num ? (m['level'] as num).toInt() : null,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  String get roundsLabel => rounds == 0 ? '∞' : '$rounds';

  String get dateLabel {
    final t = createdAt;
    if (t == null) return '';
    String two(int v) => v.toString().padLeft(2, '0');
    return '${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}';
  }
}

class ScoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  /// Шинэ тоглолтын ID (дахин хадгалахад давхардахгүй)
  String newGameId() => _db.collection('scores').doc().id;

  /// gameId-тай баримт аль хэдийн байвал дахин бичихгүй (retry аюулгүй)
  Future<void> save({
    required String gameId,
    required String mode,
    required int score,
    required int rounds,
    int? level,
    required int correctCount,
    required int songCount,
    required List<Map<String, dynamic>> details,
  }) async {
    final user = FirebaseAuth.instance.currentUser!;
    final ref = _db.collection('scores').doc(gameId);
    var name = (user.displayName ?? 'Тоглогч').trim();
    if (name.isEmpty) name = 'Тоглогч';
    if (name.length > 30) name = name.substring(0, 30);
    if ((await ref.get()).exists) return;
    await ref.set({
      'userId': user.uid,
      'username': name,
      'mode': mode,
      'score': score,
      'rounds': rounds,
      'level': level,
      'correctCount': correctCount,
      'songCount': songCount,
      'details': details,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Нөхцөлд тохирсон шилдэг 100 оноо (хэрэглэгч бүрийн давхардлыг дэлгэц дээр цэвэрлэнэ)
  Future<List<ScoreEntry>> top({required String mode, int? rounds}) async {
    Query<Map<String, dynamic>> q = _db.collection('scores').where('mode', isEqualTo: mode);
    if (rounds != null) q = q.where('rounds', isEqualTo: rounds);
    final snap = await q.orderBy('score', descending: true).limit(100).get();
    return snap.docs.map(ScoreEntry.fromDoc).toList();
  }

  Future<List<ScoreEntry>> userScores(String uid) async {
    final snap = await _db
        .collection('scores')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(200)
        .get();
    return snap.docs.map(ScoreEntry.fromDoc).toList();
  }
}
