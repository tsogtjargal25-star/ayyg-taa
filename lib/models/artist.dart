import 'package:cloud_firestore/cloud_firestore.dart';

class Artist {
  final String artistId, name, imageUrl;
  const Artist({required this.artistId, required this.name, this.imageUrl = ''});

  factory Artist.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Artist(
      artistId: (m['artistId'] ?? d.id).toString(),
      name: (m['name'] ?? '').toString(),
      imageUrl: (m['imageUrl'] ?? '').toString(),
    );
  }
}
