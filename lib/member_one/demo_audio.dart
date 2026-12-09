import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:just_audio/just_audio.dart';
import 'demo_catalog.dart';

class DemoAudio {
  final AudioPlayer player = AudioPlayer();
  Directory? _dir;
  bool _disposed = false;

  // Generates original PCM WAV melodies locally, no network or copyrighted tracks.
  Future<void> playClip(DemoSong song, int seconds) async {
    if (_disposed) return;
    await player.stop();
    if (_disposed) return;
    const rate = 16000;
    final samples = rate * seconds;
    final wav = ByteData(44 + samples * 2);
    void tag(int offset, String text) {
      for (var i = 0; i < text.length; i++) {
        wav.setUint8(offset + i, text.codeUnitAt(i));
      }
    }
    tag(0, 'RIFF');
    wav.setUint32(4, 36 + samples * 2, Endian.little);
    tag(8, 'WAVE'); tag(12, 'fmt ');
    wav.setUint32(16, 16, Endian.little);
    wav.setUint16(20, 1, Endian.little);
    wav.setUint16(22, 1, Endian.little);
    wav.setUint32(24, rate, Endian.little);
    wav.setUint32(28, rate * 2, Endian.little);
    wav.setUint16(32, 2, Endian.little);
    wav.setUint16(34, 16, Endian.little);
    tag(36, 'data');
    wav.setUint32(40, samples * 2, Endian.little);
    for (var i = 0; i < samples; i++) {
      final t = i / rate;
      final beat = (t / 0.375).floor();
      final phase = t % 0.375;
      final note = song.notes[beat % song.notes.length];
      final hz = 440 * pow(2, (note - 69) / 12);
      final envelope = min(1.0, phase / .015) *
          min(1.0, (.375 - phase) / .045);
      final value = (sin(2 * pi * hz * phase) +
          .23 * sin(4 * pi * hz * phase)) * envelope * 9500;
      wav.setInt16(44 + i * 2, value.round(), Endian.little);
    }
    final dir = _dir ??= await Directory.systemTemp.createTemp('ayyg_taa_');
    if (_disposed) { if (await dir.exists()) await dir.delete(recursive: true); return; }
    final file = File('${dir.path}/${song.id}_$seconds.wav');
    await file.writeAsBytes(wav.buffer.asUint8List());
    if (_disposed) return;
    await player.setFilePath(file.path);
    if (_disposed) return;
    await player.play();
    if (!_disposed && player.processingState != ProcessingState.completed) {
      throw StateError('Audio playback did not complete');
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    await player.dispose();
    final dir = _dir;
    if (dir != null && await dir.exists()) await dir.delete(recursive: true);
  }
}
