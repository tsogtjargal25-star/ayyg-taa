
class DemoSong {
  const DemoSong(
    this.id,
    this.title,
    this.artist,
    this.genre,
    this.notes, {
    this.audioUrl = '',
    this.imageUrl = '',
    this.artistImageUrl = '',
    this.artistId = '',
    this.categoryId = '',
    this.clipStartMs = 0,
    this.durationMs = 0,
  });

  final String id;
  final String title;
  final String artist;
  final String genre;
  final List<int> notes;
  final String audioUrl, imageUrl, artistImageUrl, artistId, categoryId;
  final int clipStartMs, durationMs;
  String get songId => id;
  String get artistName => artist;
}

const demoSongs = [
  DemoSong(
    '1',
    'Нарны туяа',
    '290',
    'Хип хоп',
    [60, 64, 67, 72, 67, 64, 62, 65],
  ),
  DemoSong(
    '2',
    'Хотын хэмнэл',
    'Cili',
    'Хип хоп',
    [48, 48, 55, 50, 53, 48, 57, 55],
  ),
  DemoSong(
    '3',
    'Оддын аялгуу',
    'Ginjin',
    'Хип хоп',
    [72, 71, 67, 69, 64, 67, 65, 62],
  ),
  DemoSong(
    '4',
    'Салхины чимээ',
    'B.Tamir',
    'Хип хоп',
    [55, 62, 65, 67, 65, 62, 58, 55],
  ),
  DemoSong(
    '5',
    'Шөнийн гэрэл',
    '290',
    'Хип хоп',
    [52, 55, 52, 59, 57, 55, 50, 52],
  ),
  DemoSong(
    '6',
    'Шинэ өдөр',
    'Ginjin',
    'Хип хоп',
    [57, 60, 64, 69, 67, 64, 60, 57],
  ),
];

const levelNames = [
  'Анхан шат',
  'Хялбар',
  'Дунд',
  'Хүнд',
  'Мэргэжлийн',
];

const levelSeconds = [16, 12, 8, 5, 3];

