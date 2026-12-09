class DemoSong {
  const DemoSong(this.id, this.title, this.artist, this.genre, this.notes);
  final String id, title, artist, genre;
  final List<int> notes;
}

// Original synthetic demo melodies; replace with licensed clips from Firestore.
const demoSongs = [
  DemoSong('1', 'Нарны туяа', 'Demo A', 'Поп', [60,64,67,72,67,64,62,65]),
  DemoSong('2', 'Хотын хэмнэл', 'Demo B', 'Хип хоп', [48,48,55,50,53,48,57,55]),
  DemoSong('3', 'Оддын аялгуу', 'Demo A', 'Поп', [72,71,67,69,64,67,65,62]),
  DemoSong('4', 'Салхины чимээ', 'Demo C', 'Рок', [55,62,65,67,65,62,58,55]),
  DemoSong('5', 'Шөнийн гэрэл', 'Demo B', 'Хип хоп', [52,55,52,59,57,55,50,52]),
  DemoSong('6', 'Шинэ өдөр', 'Demo C', 'Рок', [57,60,64,69,67,64,60,57]),
];
const levelNames = ['Анхан шат', 'Хялбар', 'Дунд', 'Хүнд', 'Мэргэжлийн'];
const levelSeconds = [16, 12, 8, 5, 3];
