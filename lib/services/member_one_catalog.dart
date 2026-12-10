import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/demo_catalog.dart';

/// Read-only adapter for the dataset maintained by Member 2.
class MemberOneCatalog {
  MemberOneCatalog({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;
  final FirebaseFirestore _firestore;
  static const collectionName = 'songs';

  Future<List<DemoSong>> fetch() async {
    final snapshot = await _firestore.collection(collectionName).get();
    final songs = <DemoSong>[];
    final ids = <String>{};

    for (final doc in snapshot.docs) {
      final data = doc.data();
      String str(String key) => (data[key] ?? '').toString().trim();
      int number(String key) =>
          int.tryParse(str(key)) ?? (data[key] is num ? (data[key] as num).toInt() : 0);

      final id = str('songId').isEmpty ? doc.id : str('songId');
      final title = str('title');
      final artist = str('artistName');
      final url = str('audioUrl');

      final rawDurationMs = number('durationMs');
      final rawStartMs = number('clipStartMs');
      final durationSec = number('clipDurationSec');
      final startSec = number('clipStartSec');

      final duration = rawDurationMs > 0 ? rawDurationMs : durationSec * 1000;
      final start = rawStartMs > 0 ? rawStartMs : startSec * 1000;

      if (title.isEmpty ||
          artist.isEmpty ||
          url.isEmpty ||
          start < 0 ||
          duration < start + 16000 ||
          !ids.add(id)) {
        continue;
      }

      final category = str('categoryId');
      final label = str('categoryName');
      songs.add(
        DemoSong(
          id,
          title,
          artist,
          label.isNotEmpty ? label : (category.isNotEmpty ? category : 'Бусад'),
          '',
          audioUrl: url,
          imageUrl: str('imageUrl'),
          clipStartMs: start,
          durationMs: duration,
          artistId: str('artistId'),
          categoryId: category,
        ),
      );
    }

    songs.sort((a, b) => a.title.compareTo(b.title));
    if (snapshot.docs.isNotEmpty && songs.isEmpty) {
      throw StateError('Дууны талбарууд эсвэл 16 секундийн хэсгийн уртыг шалгана уу.');
    }
    return songs;
  }
}