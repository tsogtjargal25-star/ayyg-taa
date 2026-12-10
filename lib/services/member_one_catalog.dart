import 'package:cloud_firestore/cloud_firestore.dart';
import '../member_one/demo_catalog.dart';

class MemberOneCatalog {
  MemberOneCatalog({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  Future<List<DemoSong>> fetch() async {
    final data = await Future.wait([
      _db.collection('songs').get(),
      _db.collection('artists').get(),
      _db.collection('categories').get(),
    ]);
    final artists = <String, Map<String, dynamic>>{};
    final categories = <String, Map<String, dynamic>>{};
    String str(Map<String, dynamic> m, String key) =>
        (m[key] ?? '').toString().trim();
    int? number(Map<String, dynamic> m, String key) =>
        m[key] is num ? (m[key] as num).toInt() : int.tryParse(str(m, key));
    for (final d in data[1].docs) {
      final m = d.data();
      artists[d.id] = m;
      final id = str(m, 'artistId');
      if (id.isNotEmpty) artists[id] = m;
    }
    for (final d in data[2].docs) {
      final m = d.data();
      categories[d.id] = m;
      final id = str(m, 'categoryId');
      if (id.isNotEmpty) categories[id] = m;
    }
    final result = <DemoSong>[];
    final seen = <String>{};
    for (final d in data[0].docs) {
      final m = d.data();
      final id = str(m, 'songId').isEmpty ? d.id : str(m, 'songId');
      final artistId = str(m, 'artistId');
      final categoryId = str(m, 'categoryId');
      final artist = artists[artistId] ?? <String, dynamic>{};
      final category = categories[categoryId] ?? <String, dynamic>{};
      final title = str(m, 'title');
      final name = str(m, 'artistName').isNotEmpty ? str(m, 'artistName') : str(artist, 'name');
      final url = str(m, 'audioUrl');
      final start = number(m, 'clipStartMs') ?? ((number(m, 'clipStartSec') ?? 0) * 1000);
      final duration = number(m, 'durationMs') ?? ((number(m, 'clipDurationSec') ?? 0) * 1000);
      if (title.isEmpty || name.isEmpty || url.isEmpty || start < 0 ||
          duration < start + 16000 || !seen.add(id)) {
        continue;
      }
      final genre = [str(category, 'name'), str(m, 'categoryName'), categoryId, 'Бусад']
          .firstWhere((v) => v.isNotEmpty);
      result.add(DemoSong(id, title, name, genre, const [],
        audioUrl: url, imageUrl: str(m, 'imageUrl'),
        artistImageUrl: str(artist, 'imageUrl'), artistId: artistId,
        categoryId: categoryId, clipStartMs: start, durationMs: duration));
    }
    result.sort((a, b) => a.title.compareTo(b.title));
    if (data[0].docs.isNotEmpty && result.isEmpty) {
      throw StateError('Дууны талбар, audioUrl болон 16 секундын уртыг шалгана уу.');
    }
    return result;
  }
}
