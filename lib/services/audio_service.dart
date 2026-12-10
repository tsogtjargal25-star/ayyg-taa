import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:firebase_storage/firebase_storage.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();

  bool _loaded = false;
  bool _busy = false;
  Duration _clipDuration = Duration.zero;

  // Тоглуулах төлөв
  Stream<PlayerState> get playerState => _player.playerStateStream;

  // Аудионы явж буй хугацаа
  Stream<Duration> get position => _player.positionStream;

  // Аудио тоглуулах үеийн алдаа
  Stream<PlayerException> get errors => _player.errorStream;

  // Firebase URL-аас дуу ачаалах
  Future<void> loadUrl(
    String audioUrl, {
    int startMs = 0,
    required int seconds,
  }) async {
    _loaded = false;

    await _player.stop();

    if (audioUrl.startsWith('assets/audio/')) {
      await loadAsset(audioUrl, startMs: startMs, seconds: seconds);
      return;
    }
    final uri = Uri.parse(audioUrl);
    final String resolved;
    if (uri.scheme == 'gs') {
      resolved = await FirebaseStorage.instance
          .refFromURL(audioUrl)
          .getDownloadURL();
    } else if (uri.scheme == 'https') {
      resolved = audioUrl;
    } else if (!uri.hasScheme && audioUrl.isNotEmpty) {
      resolved = await FirebaseStorage.instance.ref(audioUrl).getDownloadURL();
    } else {
      throw ArgumentError('HTTPS URL эсвэл Storage зам шаардлагатай.');
    }
    final duration = await _player.setUrl(resolved);

    await _setClip(duration, startMs, seconds);
  }

  // Assets хавтаснаас дуу ачаалах
  Future<void> loadAsset(
    String path, {
    int startMs = 0,
    required int seconds,
  }) async {
    _loaded = false;

    await _player.stop();

    final duration = await _player.setAsset(path);

    await _setClip(duration, startMs, seconds);
  }

  // Дууны тоглуулах хэсгийг тохируулах
  Future<void> _setClip(Duration? duration, int startMs, int seconds) async {
    if (startMs < 0 || seconds <= 0) {
      throw ArgumentError('Буруу хугацаа');
    }

    final start = Duration(milliseconds: startMs);
    final end = start + Duration(seconds: seconds);

    if (duration == null || end > duration) {
      throw StateError('Аудионы хугацаа хүрэлцэхгүй');
    }

    _clipDuration = Duration(seconds: seconds);

    await _player.setClip(start: start, end: end);

    await _player.seek(Duration.zero);

    _loaded = true;
  }

  // Ая тоглуулах
  // Бүрэн дууссан бол true буцаана
  Future<bool> play() async {
    if (!_loaded) {
      throw StateError('Дуу ачаалаагүй байна');
    }

    if (_busy) return false;

    _busy = true;

    final error = Completer<void>();
    final clipFinished = Completer<void>();

    Timer? clipTimer;

    final subscription = _player.errorStream.listen((event) {
      if (!error.isCompleted) {
        error.completeError(event);
      }
    });

    try {
      if (_player.processingState == ProcessingState.completed ||
          _player.position >= _clipDuration) {
        await _player.seek(Duration.zero);
      }

      // Аяны бодит явцыг тогтмол шалгана.
      clipTimer = Timer.periodic(const Duration(milliseconds: 20), (timer) {
        if (_player.position >= _clipDuration) {
          timer.cancel();

          if (!clipFinished.isCompleted) {
            clipFinished.complete();
          }
        }
      });

      await Future.any<void>([
        _player.play(),
        clipFinished.future,
        error.future,
      ]);

      final completed =
          clipFinished.isCompleted ||
          _player.processingState == ProcessingState.completed;

      // Ая дууссан үед заавал зогсооно.
      await _player.pause();

      return completed;
    } catch (_) {
      await _player.stop();
      rethrow;
    } finally {
      clipTimer?.cancel();
      await subscription.cancel();
      _busy = false;
    }
  }

  // Дууг түр зогсоох
  Future<void> pause() async {
    await _player.pause();
  }

  // Дууг зогсоох
  Future<void> stop() async {
    await _player.stop();
  }

  // Сонгосон хэсгийг дахин тоглуулах
  Future<bool> replay() async {
    if (_busy) return false;

    if (!_loaded) {
      throw StateError('Дуу ачаалаагүй байна');
    }

    await _player.seek(Duration.zero);
    return play();
  }

  // Санах ойг чөлөөлөх
  Future<void> dispose() async {
    _loaded = false;
    await _player.dispose();
  }
}
