import 'package:cloud_firestore/cloud_firestore.dart';

class Category {
  final String categoryId, name, imageUrl;
  const Category({required this.categoryId, required this.name, this.imageUrl = ''});

  factory Category.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Category(
      categoryId: (m['categoryId'] ?? d.id).toString(),
      name: (m['name'] ?? '').toString(),
      imageUrl: (m['imageUrl'] ?? '').toString(),
    );
  }
}
