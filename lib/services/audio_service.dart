import 'package:firebase_storage/firebase_storage.dart';
import 'package:just_audio/just_audio.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();
  int _generation = 0;
  bool _disposed = false;
  bool _loaded = false;

  Stream<PlayerState> get playerState => _player.playerStateStream;
  Stream<Duration> get position => _player.positionStream;
  Stream<PlayerException> get errors => _player.errorStream;

  Future<void> loadUrl(String url, {int startMs = 0, required int seconds}) =>
      _load((ticket) async {
        final uri = Uri.parse(url);
        final String resolved;
        if (uri.scheme == 'gs') {
          resolved = await FirebaseStorage.instance.refFromURL(url).getDownloadURL();
        } else if (uri.scheme == 'https') {
          resolved = url;
        } else if (!uri.hasScheme && url.isNotEmpty) {
          resolved = await FirebaseStorage.instance.ref(url).getDownloadURL();
        } else {
          throw ArgumentError('Зөв HTTPS URL эсвэл Storage зам шаардлагатай.');
        }
        _check(ticket);
        return _player.setUrl(resolved);
      }, startMs, seconds);

  Future<void> loadAsset(String path, {int startMs = 0, required int seconds}) =>
      _load((ticket) async { _check(ticket); return _player.setAsset(path); }, startMs, seconds);

  void _check(int ticket) {
    if (_disposed || ticket != _generation) throw StateError('Ая ачаалах үйлдэл цуцлагдсан.');
  }

  Future<void> _load(Future<Duration?> Function(int) source, int startMs, int seconds) async {
    if (_disposed) throw StateError('AudioService хаагдсан.');
    if (startMs < 0 || seconds <= 0) throw ArgumentError('Аяны хугацаа буруу.');
    final ticket = ++_generation;
    _loaded = false;
    await _player.stop();
    _check(ticket);
    final duration = await source(ticket);
    _check(ticket);
    final start = Duration(milliseconds: startMs);
    final end = start + Duration(seconds: seconds);
    if (duration != null && duration < end) throw StateError('Аяны хэсэг хэт богино байна.');
    await _player.setClip(start: start, end: end);
    _check(ticket);
    await _player.seek(Duration.zero);
    _check(ticket);
    _loaded = true;
  }

  /// True only when playback reaches the end of the requested clip.
  Future<bool> play() async {
    if (_disposed || !_loaded) throw StateError('Эхлээд ая ачаална уу.');
    final ticket = _generation;
    if (_player.processingState == ProcessingState.completed) {
      await _player.seek(Duration.zero);
      _check(ticket);
    }
    await _player.play();
    final completed = !_disposed && ticket == _generation &&
        _player.processingState == ProcessingState.completed;
    if (completed) await _player.pause();
    return completed && !_disposed && ticket == _generation;
  }

  Future<void> pause() async { if (!_disposed) await _player.pause(); }
  Future<bool> replay() async {
    if (_disposed || !_loaded) return false;
    await _player.pause();
    await _player.seek(Duration.zero);
    return play();
  }
  Future<void> stop() async {
    ++_generation;
    _loaded = false;
    if (!_disposed) await _player.stop();
  }
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    ++_generation;
    await _player.dispose();
  }
}
