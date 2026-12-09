
import 'dart:async';
import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import 'demo_catalog.dart';
import 'quick_score.dart';

const bg = Color(0xff0d0d12);
const surface = Color(0xff1b1b23);
const pink = Color(0xffff3678);
const orange = Color(0xffffaa35);
const green = Color(0xff35d39a);

String _asset(DemoSong song) =>
    'assets/audio/demo_${song.id}.wav';

class GradientButton extends StatelessWidget {
  const GradientButton(
    this.label,
    this.onTap, {
    super.key,
  });

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? .45 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [pink, orange],
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: Center(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MemberOneHome extends StatefulWidget {
  const MemberOneHome({
    super.key,
    this.openSixClues,
  });

  final Widget Function(List<DemoSong>)? openSixClues;

  @override
  State<MemberOneHome> createState() =>
      _MemberOneHomeState();
}

class _MemberOneHomeState extends State<MemberOneHome> {
  final selected = <String>{};

  String query = '';
  bool categories = false;

  List<DemoSong> get pool => demoSongs.where((s) {
    return selected.contains(
      categories ? s.genre : s.artist,
    );
  }).toList();

  @override
  Widget build(BuildContext context) {
    final items = demoSongs
        .map((s) => categories ? s.genre : s.artist)
        .toSet()
        .where(
          (s) => s.toLowerCase().contains(
                query.toLowerCase(),
              ),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'АЯЫГ ТАА',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: orange,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [pink, orange],
                      ),
                      borderRadius:
                          BorderRadius.circular(22),
                    ),
                    child: const Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.music_note, size: 36),
                        SizedBox(height: 12),
                        Text(
                          'Сонс. Таа. Оноо ав.',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('Туршилтын дууны сан • 6 ая'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Уран бүтээлч'),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Ангилал'),
                      ),
                    ],
                    selected: {categories},
                    onSelectionChanged: (v) {
                      setState(() {
                        categories = v.first;
                        selected.clear();
                        query = '';
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    key: ValueKey(categories),
                    onChanged: (v) {
                      setState(() => query = v);
                    },
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: categories
                          ? 'Ангилал хайх'
                          : 'Уран бүтээлч хайх',
                      filled: true,
                      fillColor: surface,
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final item in items)
                        FilterChip(
                          avatar: const Icon(Icons.album),
                          label: Text(item),
                          selected: selected.contains(item),
                          onSelected: (v) {
                            setState(() {
                              if (v) {
                                selected.add(item);
                              } else {
                                selected.remove(item);
                              }
                            });
                          },
                        ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Аятай танилцах',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Text(
                    'Демо аялгууны нэрийг сураад тоглоорой.',
                  ),

                  for (final song in demoSongs)
                    ListTile(
                      title: Text(song.title),
                      subtitle: Text(song.artist),
                      trailing: const Icon(
                        Icons.play_circle_outline,
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DemoPreview(song: song),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    '${selected.length} сонгосон • '
                    '${pool.length} дуу',
                  ),
                  const SizedBox(height: 8),
                  GradientButton(
                    'Эхлүүлэх →',
                    pool.isEmpty
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ModeScreen(
                                  pool: pool,
                                  openSixClues:
                                      widget.openSixClues,
                                ),
                              ),
                            );
                          },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Демо аяыг урьдчилан сонсох дэлгэц

class DemoPreview extends StatefulWidget {
  const DemoPreview({
    super.key,
    required this.song,
  });

  final DemoSong song;

  @override
  State<DemoPreview> createState() =>
      _DemoPreviewState();
}

class _DemoPreviewState extends State<DemoPreview> {
  final audio = AudioService();

  bool playing = false;
  String? error;

  Future<void> play() async {
    if (playing) return;

    setState(() {
      playing = true;
      error = null;
    });

    try {
      await audio.loadAsset(
        _asset(widget.song),
        seconds: 8,
      );

      if (!mounted) return;

      await audio.play();
    } catch (e) {
      if (mounted) {
        setState(() {
          error = 'Ая тоглуулахад алдаа гарлаа: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() => playing = false);
      }
    }
  }

  @override
  void dispose() {
    unawaited(audio.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.song.title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.album,
                color: orange,
                size: 100,
              ),
              Text(
                widget.song.title,
                style: const TextStyle(fontSize: 26),
              ),
              Text(widget.song.artist),
              const SizedBox(height: 24),
              GradientButton(
                playing
                    ? 'Тоглож байна…'
                    : '8 секунд сонсох',
                playing ? null : play,
              ),
              if (error != null) Text(error!),
            ],
          ),
        ),
      ),
    );
  }
}

// Тоглох горим сонгох дэлгэц

class ModeScreen extends StatelessWidget {
  const ModeScreen({
    super.key,
    required this.pool,
    this.openSixClues,
  });

  final List<DemoSong> pool;

  final Widget Function(List<DemoSong>)? openSixClues;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Яаж тоглох вэ?'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('${pool.length} дуу сонгосон'),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.bolt,
                color: green,
              ),
              title: const Text('Хурдан хариулт'),
              subtitle: const Text(
                '4 сонголт • 10 секунд',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LevelScreen(
                      pool: pool,
                    ),
                  ),
                );
              },
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.graphic_eq,
                color: orange,
              ),
              title: const Text('Зургаан сэжүүр'),
              subtitle: Text(
                openSixClues == null
                    ? '2-р гишүүний хөгжүүлэлт'
                    : '6 оролдлого',
              ),
              enabled: openSixClues != null,
              onTap: openSixClues == null
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              openSixClues!(pool),
                        ),
                      );
                    },
            ),
          ),
        ],
      ),
    );
  }
}

// Хүндрэлийн түвшин сонгох

class LevelScreen extends StatefulWidget {
  const LevelScreen({
    super.key,
    required this.pool,
  });

  final List<DemoSong> pool;

  @override
  State<LevelScreen> createState() =>
      _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  int level = 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Түвшин сонгох'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Аяны урт түвшнээс хамаарна.',
              style: TextStyle(fontSize: 17),
            ),

            const SizedBox(height: 12),

            for (var i = 0; i < 5; i++)
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(16),
                  side: BorderSide(
                    color: level == i
                        ? orange
                        : Colors.transparent,
                  ),
                ),
                child: ListTile(
                  onTap: () {
                    setState(() => level = i);
                  },
                  leading: CircleAvatar(
                    child: Text('${i + 1}'),
                  ),
                  title: Text(levelNames[i]),
                  subtitle: Text(
                    '${levelSeconds[i]} секунд ая '
                    '• 10 секунд хариулах',
                  ),
                  trailing: Icon(
                    level == i
                        ? Icons.check_circle
                        : Icons.circle_outlined,
                  ),
                ),
              ),

            const SizedBox(height: 24),

            Text(
              'Туршилтын тоглолт: '
              '${widget.pool.length.clamp(0, 5)} дуу',
            ),

            const SizedBox(height: 12),

            GradientButton(
              'Тоглох',
              widget.pool.isEmpty
                  ? null
                  : () {
                      final songs = widget.pool.toList()
                        ..shuffle();

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuickGame(
                            songs: songs.take(5).toList(),
                            level: level,
                          ),
                        ),
                      );
                    },
            ),
          ],
        ),
      ),
    );
  }
}

// Quick Play тоглоомын төлөвүүд

enum Phase {
  ready,
  listening,
  answering,
  feedback,
  failed,
}

// Quick Play үндсэн дэлгэц

class QuickGame extends StatefulWidget {
  const QuickGame({
    super.key,
    required this.songs,
    required this.level,
  });

  final List<DemoSong> songs;
  final int level;

  @override
  State<QuickGame> createState() =>
      _QuickGameState();
}

class _QuickGameState extends State<QuickGame>
    with WidgetsBindingObserver {

  final audio = AudioService();
  final watch = Stopwatch();

  Timer? timer;

  Phase phase = Phase.ready;

  bool _playBusy = false;
  bool _stopping = false;

  int index = 0;
  int total = 0;
  int earned = 0;
  int correctCount = 0;
  int remaining = 10000;

  String? chosen;
  String? audioError;

  List<DemoSong> options = [];

  final results = <int>[];

  DemoSong get song => widget.songs[index];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    prepare();
  }

  // Дараагийн дууг бэлтгэх

  void prepare() {
    timer?.cancel();

    watch
      ..stop()
      ..reset();

    final other = demoSongs
        .where((s) => s.id != song.id)
        .toList()
      ..shuffle();

    options = [
      song,
      ...other.take(3),
    ]..shuffle();

    chosen = null;
    audioError = null;
    earned = 0;
    remaining = 10000;
    phase = Phase.ready;
  }

  // Ая ачаалж тоглуулах

  Future<void> play() async {
    if (_playBusy ||
        _stopping ||
        (phase != Phase.ready &&
            phase != Phase.failed)) {
      return;
    }

    setState(() {
      _playBusy = true;
      phase = Phase.listening;
      audioError = null;
    });

    try {
      // Firebase бэлэн болоход loadUrl ашиглана.

      await audio.loadAsset(
        _asset(song),
        startMs: 0,
        seconds: levelSeconds[widget.level],
      );

      if (!mounted ||
          phase != Phase.listening) {
        return;
      }

      final completed = await audio.play();

      if (!mounted ||
          phase != Phase.listening) {
        return;
      }

      if (completed) {
        startCountdown();
      } else {
        setState(() {
          phase = Phase.failed;
          audioError = 'Ая бүрэн тоглогдсонгүй.';
        });
      }

    } catch (e) {
      if (mounted &&
          phase == Phase.listening) {
        setState(() {
          phase = Phase.failed;
          audioError =
              'Ая тоглуулахад алдаа гарлаа: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _playBusy = false);
      }
    }
  }

  // 10 секундын тоолуур

  void startCountdown() {
    timer?.cancel();

    watch
      ..reset()
      ..start();

    setState(() {
      remaining = 10000;
      phase = Phase.answering;
    });

    timer = Timer.periodic(
      const Duration(milliseconds: 25),
      (_) {
        if (!mounted ||
            phase != Phase.answering) {
          return;
        }

        final left =
            10000 - watch.elapsedMilliseconds;

        if (left <= 0) {
          finish(null);
        } else {
          setState(() {
            remaining = left;
          });
        }
      },
    );
  }

  // Хариултыг шалгаж оноо бодох

  void finish(DemoSong? answer) {
    if (phase != Phase.answering) return;

    final elapsed = watch.elapsedMilliseconds;

    watch.stop();
    timer?.cancel();

    final valid =
        elapsed < 10000 && answer?.id == song.id;

    setState(() {
      chosen = elapsed < 10000
          ? answer?.id
          : null;

      remaining = (10000 - elapsed)
          .clamp(0, 10000)
          .toInt();

      earned = QuickScore.calculate(
        elapsed,
        valid,
      );

      total += earned;

      if (valid) {
        correctCount++;
      }

      results.add(earned);

      phase = Phase.feedback;
    });
  }

  // Тасалдсан аудиог зогсоох

  Future<void> _stopInterruptedAudio() async {
    try {
      await audio.stop();
    } catch (_) {
      // Аудио өмнө нь зогссон байж болно.
    } finally {
      if (mounted) {
        setState(() => _stopping = false);
      }
    }
  }

  // Апп background горимд орох үед

  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  ) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {

      if (phase == Phase.answering) {
        finish(null);

      } else if (phase == Phase.listening) {
        setState(() {
          phase = Phase.failed;
          _stopping = true;
          audioError =
              'Ая тасалдсан. Дахин ачаална уу.';
        });

        unawaited(_stopInterruptedAudio());
      }
    }
  }

  // Дараагийн дуу

  void next() {
    if (index + 1 < widget.songs.length) {
      setState(() {
        index++;
        prepare();
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => QuickResult(
            total: total,
            correct: correctCount,
            scores: List.of(results),
          ),
        ),
      );
    }
  }

  // Санах ой болон аудиог чөлөөлөх

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    timer?.cancel();
    watch.stop();

    unawaited(audio.dispose());

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final answering =
        phase == Phase.answering;

    final feedback =
        phase == Phase.feedback;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Хурдан хариулт • '
          '${index + 1}/${widget.songs.length}',
        ),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            LinearProgressIndicator(
              value:
                  (index + 1) / widget.songs.length,
              color: orange,
            ),

            const SizedBox(height: 16),

            Text(
              '${levelNames[widget.level]} '
              '• Нийт $total оноо',
            ),

            const SizedBox(height: 24),

            // Дугуй хэлбэртэй тоолуур

            Center(
              child: SizedBox(
                width: 180,
                height: 180,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: answering
                            ? remaining / 10000
                            : 1,
                        strokeWidth: 8,
                        color: orange,
                        backgroundColor: surface,
                      ),
                    ),

                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          answering
                              ? (remaining / 1000)
                                  .toStringAsFixed(1)
                              : feedback
                                  ? '$earned'
                                  : '${levelSeconds[widget.level]}',
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          answering
                              ? '${remaining ~/ 10} оноо'
                              : feedback
                                  ? 'оноо'
                                  : 'секунд',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            if (phase == Phase.ready ||
                phase == Phase.failed)

              GradientButton(
                phase == Phase.failed
                    ? 'Ая дахин ачаалах'
                    : 'Ая сонсох',
                _playBusy || _stopping
                    ? null
                    : play,
              ),

            if (phase == Phase.listening)
              const Center(
                child: Text('Ая тоглож байна…'),
              ),

            if (audioError != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  audioError!,
                  style: const TextStyle(
                    color: Colors.redAccent,
                  ),
                ),
              ),

            // Дөрвөн хариултын сонголт

            if (answering || feedback) ...[
              Text(
                feedback
                    ? (chosen == song.id
                        ? 'Зөв хариуллаа!'
                        : 'Буруу эсвэл хугацаа дууссан')
                    : 'Энэ ямар дуу вэ?',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              for (var i = 0; i < options.length; i++)
                Card(
                  color: feedback &&
                          options[i].id == song.id
                      ? const Color(0xff164332)
                      : feedback &&
                              options[i].id == chosen
                          ? const Color(0xff512333)
                          : surface,

                  child: ListTile(
                    enabled: answering,

                    leading: CircleAvatar(
                      child: Text(
                        String.fromCharCode(65 + i),
                      ),
                    ),

                    title: Text(options[i].title),

                    subtitle: Text(options[i].artist),

                    onTap: answering
                        ? () => finish(options[i])
                        : null,
                  ),
                ),

              if (feedback) ...[
                Text(
                  'Зөв хариулт: ${song.title}',
                ),

                const SizedBox(height: 12),

                GradientButton(
                  'Дараах →',
                  next,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

// Тоглолтын нийт үр дүн

class QuickResult extends StatelessWidget {
  const QuickResult({
    super.key,
    required this.total,
    required this.correct,
    required this.scores,
  });

  final int total;
  final int correct;
  final List<int> scores;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Үр дүн'),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(
              Icons.emoji_events,
              color: orange,
              size: 80,
            ),

            const Center(
              child: Text(
                'Тоглоом дууслаа!',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Center(
              child: Text(
                '$total',
                style: const TextStyle(
                  fontSize: 56,
                  color: orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Center(
              child: Text(
                '${scores.length * 1000} '
                'боломжит онооноос '
                '• $correct/${scores.length} зөв',
              ),
            ),

            const SizedBox(height: 20),

            for (var i = 0; i < scores.length; i++)
              ListTile(
                title: Text('Дуу ${i + 1}'),
                trailing: Text('+${scores[i]}'),
              ),

            GradientButton(
              'Нүүр хуудас',
              () {
                Navigator.popUntil(
                  context,
                  (r) => r.isFirst,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
