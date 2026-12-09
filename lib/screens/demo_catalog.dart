/// Compatibility model for Member 1 and the Six Clues callback.
class DemoSong {
  const DemoSong(this.id, this.title, this.artist, this.genre, this.notes, {
    this.audioUrl = '', this.imageUrl = '', this.clipStartMs = 0,
    this.durationMs = 0, this.artistId = '', this.categoryId = '',
  });

  final String id, title, artist, genre, notes;
  final String audioUrl, imageUrl, artistId, categoryId;
  final int clipStartMs, durationMs;
  String get songId => id;
  String get artistName => artist;
}

// Legacy access for code that imported the demo catalog. Filled after a
// successful Firestore read, never populated with fake production songs.
final List<DemoSong> demoSongs = <DemoSong>[];

const levelNames = ['Анхан шат', 'Хялбар', 'Дунд', 'Хүнд', 'Мэргэжлийн'];
const levelSeconds = [16, 12, 8, 5, 3];
