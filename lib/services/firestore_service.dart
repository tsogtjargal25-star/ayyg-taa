import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/artist.dart';
import '../models/category.dart';

/// artists, categories-ийг унших (дуунуудыг 1-р гишүүний MemberOneCatalog уншдаг).
class FirestoreService {
  final _db = FirebaseFirestore.instance;

  Future<List<Artist>> artists() async {
    final s = await _db.collection('artists').get();
    return s.docs.map(Artist.fromDoc).where((a) => a.name.isNotEmpty).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<List<Category>> categories() async {
    final s = await _db.collection('categories').get();
    return s.docs.map(Category.fromDoc).where((c) => c.name.isNotEmpty).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }
}
