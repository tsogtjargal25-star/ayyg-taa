import 'dart:async';

import 'package:flutter/material.dart';

import '../services/audio_service.dart';
import '../services/score_service.dart';
import '../widgets/artist_card.dart';
import 'demo_catalog.dart';
import 'quick_score.dart';

const bg = Color(0xff0d0d12);
const surface = Color(0xff1b1b23);
const pink = Color(0xffff3678);
const orange = Color(0xffffaa35);
const green = Color(0xff35d39a);

Future<void> _loadSong(AudioService audio, DemoSong song, int seconds) {
  if (song.audioUrl.isNotEmpty) {
    return audio.loadUrl(song.audioUrl, startMs: song.clipStartMs, seconds: seconds);
  }
  return audio.loadAsset('assets/audio/demo_${song.id}.wav', startMs: 0, seconds: seconds);
}

String _answerKey(DemoSong s) => '${s.title.trim().toLowerCase()}|${s.artist.trim().toLowerCase()}';

class GradientButton extends StatelessWidget {
  const GradientButton(this.label, this.onTap, {super.key});
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onTap == null ? .45 : 1,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [pink, orange]),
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

class MemberOneHome extends StatefulWidget {
  const MemberOneHome({super.key, this.openSixClues, this.loadCatalog});
  final Future<List<DemoSong>> Function()? loadCatalog;
  final Widget Function(List<DemoSong>, List<DemoSong>)? openSixClues;
  @override
  State<MemberOneHome> createState() => _MemberOneHomeState();
}

class _MemberOneHomeState extends State<MemberOneHome> {
  final selected = <String>{};
  final Map<String, String> artistImages = {
  '290': 'assets/images/290.jpg',
  'cili': 'assets/images/cili.jpg',
  'ginjin': 'assets/images/ginjin.jpg',
  'btamir': 'assets/images/tamir.jpg',
  'tamir': 'assets/images/tamir.jpg',
  'ratabuzz': 'assets/images/rattabuz.jpg',
  'ratabuz': 'assets/images/rattabuz.jpg',
  'rattabuzz': 'assets/images/rattabuz.jpg',
  'rattabuz': 'assets/images/rattabuz.jpg',
};
  String query = '';
  bool categories = false;
  List<DemoSong> catalog = List.of(demoSongs);
  bool loading = false;
  String? loadError;

  @override
  void initState() {
    super.initState();
    if (widget.loadCatalog != null) {
      catalog = [];
      unawaited(refresh());
    }
  }

  Future<void> refresh() async {
    if (widget.loadCatalog == null) return;
    setState(() { loading = true; loadError = null; });
    try {
      final songs = await widget.loadCatalog!();
      if (!mounted) return;
      setState(() { catalog = songs; selected.clear(); loading = false; });
    } catch (e) {
      if (mounted) setState(() { loadError = '$e'; loading = false; });
    }
  }

 String imageFor(String artist) {
  final key = artist
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[\s._-]+'), '');

  if (artistImages.containsKey(key)) {
    return artistImages[key]!;
  }

  for (final s in catalog) {
    if (s.artist == artist &&
        s.artistImageUrl.isNotEmpty) {
      return s.artistImageUrl;
    }
  }

  return '';
}
  List<DemoSong> get pool => catalog
      .where((s) => selected.contains(categories ? s.genre : s.artist))
      .toList();
  @override
  Widget build(BuildContext context) {
    if (loading || loadError != null || catalog.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('АЯЫГ ТАА')),
        body: Center(child: Padding(padding: const EdgeInsets.all(24),
          child: loading ? const CircularProgressIndicator() : Column(
            mainAxisSize: MainAxisSize.min, children: [
              Text(loadError ?? 'Дууны сан одоогоор хоосон байна.'),
              const SizedBox(height: 16),
              GradientButton('Дахин унших', refresh),
            ],
          ),
        )),
      );
    }
    final items = catalog
        .map((s) => categories ? s.genre : s.artist)
        .toSet()
        .where((s) => s.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'АЯЫГ ТАА',
          style: TextStyle(fontWeight: FontWeight.w900, color: orange),
        ),
        actions: [if (widget.loadCatalog != null) IconButton(onPressed: refresh, icon: const Icon(Icons.refresh))],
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
                      gradient: const LinearGradient(colors: [pink, orange]),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.music_note, size: 36),
                        const SizedBox(height: 12),
                        const Text(
                          'Сонс. Таа. Оноо ав.',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('Дууны сан • ${catalog.length} ая'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SizedBox(height: 16),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Уран бүтээлч')),
                      ButtonSegment(value: true, label: Text('Ангилал')),
                    ],
                    selected: {categories},
                    onSelectionChanged: (v) => setState(() {
                      categories = v.first;
                      selected.clear();
                      query = '';
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: ValueKey(categories),
                    onChanged: (v) => setState(() => query = v),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: categories
                          ? 'Ангилал хайх'
                          : 'Уран бүтээлч хайх',
                      filled: true,
                      fillColor: surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          categories ? 'Ангиллууд' : 'Уран бүтээлчид',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      TextButton(
                        onPressed: items.isEmpty
                            ? null
                            : () {
                                setState(() {
                                  final allSelected = items.every(
                                    selected.contains,
                                  );

                                  if (allSelected) {
                                    selected.removeAll(items);
                                  } else {
                                    selected.addAll(items);
                                  }
                                });
                              },
                        child: Text(
                          items.isNotEmpty && items.every(selected.contains)
                              ? 'Цуцлах'
                              : 'Бүгдийг сонгох',
                          style: const TextStyle(color: orange),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  if (items.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Хайлтын үр дүн олдсонгүй'),
                      ),
                    ),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,

                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 150,
                          mainAxisExtent: 175,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),

                    itemBuilder: (context, index) {
                      final item = items[index];

                      final songCount = catalog.where((song) {
                        return categories
                            ? song.genre == item
                            : song.artist == item;
                      }).length;

                      return ArtistCard(
                        name: item,

                        songCount: songCount,

                        imageUrl: categories ? '' : imageFor(item),

                        isSelected: selected.contains(item),

                        onTap: () {
                          setState(() {
                            if (selected.contains(item)) {
                              selected.remove(item);
                            } else {
                              selected.add(item);
                            }
                          });
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${selected.length} сонгосон',
                          style: const TextStyle(color: Colors.white54),
                        ),
                      ),

                      TextButton(
                        onPressed: selected.isEmpty
                            ? null
                            : () {
                                setState(() {
                                  selected.clear();
                                });
                              },
                        child: const Text(
                          'Цэвэрлэх',
                          style: TextStyle(color: orange),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    'Аятай танилцах',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Text('Дууны нэртэй танилцаад тоглоорой.'),
                  for (final song in catalog)
                    ListTile(
                      title: Text(song.title),
                      subtitle: Text(song.artist),
                      trailing: const Icon(Icons.play_circle_outline),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DemoPreview(song: song),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('${selected.length} сонгосон • ${pool.length} дуу'),
                  const SizedBox(height: 8),
                  GradientButton(
                    'Эхлүүлэх →',
                    pool.isEmpty
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ModeScreen(
                                pool: pool,
                                openSixClues: widget.openSixClues,
                                catalog: List.of(catalog),
                                saveOnline: widget.loadCatalog != null,
                              ),
                            ),
                          ),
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

class DemoPreview extends StatefulWidget {
  const DemoPreview({super.key, required this.song});
  final DemoSong song;
  @override
  State<DemoPreview> createState() => _DemoPreviewState();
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
      await _loadSong(audio, widget.song, 8);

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
        setState(() {
          playing = false;
        });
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
      appBar: AppBar(title: Text(widget.song.title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.album, color: orange, size: 100),
              Text(widget.song.title, style: const TextStyle(fontSize: 26)),
              Text(widget.song.artist),
              const SizedBox(height: 24),
              GradientButton(
                playing ? 'Тоглож байна…' : '8 секунд сонсох',
                playing ? null : play,
              ),
              if (error != null)
                Text(error!, style: const TextStyle(color: Colors.redAccent)),
            ],
          ),
        ),
      ),
    );
  }
}

class ModeScreen extends StatelessWidget {
  const ModeScreen({super.key, required this.pool, this.openSixClues, this.catalog, this.saveOnline = false});
  final List<DemoSong>? catalog;
  final bool saveOnline;
  final List<DemoSong> pool;
  final Widget Function(List<DemoSong>, List<DemoSong>)? openSixClues;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Яаж тоглох вэ?')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('${pool.length} дуу сонгосон'),
        Card(
          child: ListTile(
            leading: const Icon(Icons.bolt, color: green),
            title: const Text('Хурдан хариулт'),
            subtitle: Text((catalog ?? demoSongs).map(_answerKey).toSet().length < 4 ? 'Дор хаяж 4 өөр дуу шаардлагатай' : '4 сонголт • 10 секунд'),
            trailing: const Icon(Icons.chevron_right),
            onTap: (catalog ?? demoSongs).map(_answerKey).toSet().length < 4 ? null : () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => LevelScreen(pool: pool, catalog: catalog, saveOnline: saveOnline)),
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.graphic_eq, color: orange),
            title: const Text('Зургаан сэжүүр'),
            subtitle: Text(
              openSixClues == null ? '2-р гишүүний хөгжүүлэлт' : '6 оролдлого',
            ),
            enabled: openSixClues != null,
            onTap: openSixClues == null
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => openSixClues!(pool, catalog ?? demoSongs)),
                  ),
          ),
        ),
      ],
    ),
  );
}

class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key, required this.pool, this.catalog, this.saveOnline = false});
  final List<DemoSong>? catalog;
  final bool saveOnline;
  final List<DemoSong> pool;
  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  int level = 2;

  // null бол бүх дууг тоглоно.
  int? roundCount;

  final List<int> roundOptions = [3, 5, 7, 10, 15, 20];

  @override
  void initState() {
    super.initState();

    roundCount = widget.pool.length >= 5 ? 5 : null;
  }

  int get selectedCount => roundCount ?? widget.pool.length;

  int get maxScore => selectedCount * 1000;

  void startGame() {
    if (selectedCount <= 0 || selectedCount > widget.pool.length) {
      return;
    }

    final songs = widget.pool.toList()..shuffle();

    final selectedSongs = songs.take(selectedCount).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuickGame(songs: selectedSongs, level: level,
          catalog: widget.catalog, saveOnline: widget.saveOnline, rounds: roundCount ?? 0),
      ),
    );
  }

  Widget roundCard(int count) {
    final available = count <= widget.pool.length;
    final isSelected = roundCount == count;

    return Opacity(
      opacity: available ? 1 : 0.35,
      child: InkWell(
        onTap: available
            ? () => setState(() {
                roundCount = count;
              })
            : null,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected ? orange.withAlpha(35) : surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? orange : Colors.white12,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? orange : Colors.white,
                ),
              ),
              const Text('Дуу', style: TextStyle(color: Colors.white54)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Хурдан хариулт')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'Сонгосон дууны сан: '
                    '${widget.pool.length} дуу',
                    style: const TextStyle(color: Colors.white54),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Хүндрэлийн түвшин',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  for (var i = 0; i < levelNames.length; i++)
                    Card(
                      color: surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: level == i ? orange : Colors.transparent,
                        ),
                      ),
                      child: ListTile(
                        onTap: () => setState(() {
                          level = i;
                        }),
                        leading: CircleAvatar(child: Text('${i + 1}')),
                        title: Text(levelNames[i]),
                        subtitle: Text(
                          '${levelSeconds[i]} секунд ая'
                          ' • 10 секунд хариулах',
                        ),
                        trailing: Icon(
                          level == i
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color: level == i ? orange : Colors.white54,
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),

                  const Text(
                    'Тоглох дууны тоо',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Нэг дууны дээд оноо 1000',
                    style: TextStyle(color: Colors.white54),
                  ),

                  const SizedBox(height: 16),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: roundOptions.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 90,
                        ),
                    itemBuilder: (context, index) {
                      return roundCard(roundOptions[index]);
                    },
                  ),

                  const SizedBox(height: 12),

                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() {
                      roundCount = null;
                    }),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: roundCount == null
                            ? orange.withAlpha(35)
                            : surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: roundCount == null ? orange : Colors.white12,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.library_music, color: orange),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Бүх дуу '
                              '(${widget.pool.length})',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Icon(
                            roundCount == null
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            color: roundCount == null ? orange : Colors.white54,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Боломжит дууны тооноос '
                    'хэтэрсэн сонголт идэвхгүй байна.',
                    style: TextStyle(fontSize: 12, color: Colors.white54),
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: bg,
                border: Border(top: BorderSide(color: Colors.white12)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Тоглох дуу',
                            style: TextStyle(color: Colors.white54),
                          ),
                          Text(
                            '$selectedCount дуу',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Дээд оноо',
                            style: TextStyle(color: Colors.white54),
                          ),
                          Text(
                            '$maxScore',
                            style: const TextStyle(
                              fontSize: 22,
                              color: orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  GradientButton(
                    'Тоглох →',
                    selectedCount > 0 ? startGame : null,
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

enum Phase { ready, listening, answering, feedback, failed }

class QuickGame extends StatefulWidget {
  const QuickGame({
    super.key,
    required this.songs,
    required this.level,
    this.audioService,
    this.elapsedMilliseconds,
    this.catalog,
    this.saveOnline = false,
    this.rounds,
  });

  final List<DemoSong> songs;
  final int level;

  final AudioService? audioService;
  final int Function()? elapsedMilliseconds;
  final List<DemoSong>? catalog;
  final bool saveOnline;
  final int? rounds;

  @override
  State<QuickGame> createState() => _QuickGameState();
}

class _QuickGameState extends State<QuickGame> with WidgetsBindingObserver {
  late final audio = widget.audioService ?? AudioService();

  final watch = Stopwatch();

  int get elapsedMs =>
      widget.elapsedMilliseconds?.call() ?? watch.elapsedMilliseconds;
  Timer? timer;
  Phase phase = Phase.ready;
  int index = 0, total = 0, earned = 0, correctCount = 0;
  int remaining = 10000;
  String? chosen;
  List<DemoSong> options = [];
  final results = <int>[];
  final details = <Map<String, dynamic>>[];
  String? gameId;
  bool navigating = false;
  DemoSong get song => widget.songs[index];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.saveOnline) gameId = ScoreService().newGameId();
    prepare();
  }

  void prepare() {
    timer?.cancel();
    watch.reset();
    final seen = <String>{_answerKey(song)};
    final other = (widget.catalog ?? demoSongs)
        .where((s) => s.id != song.id && seen.add(_answerKey(s))).toList()..shuffle();
    options = [song, ...other.take(3)]..shuffle();
    chosen = null;
    earned = 0;
    remaining = 10000;
    phase = Phase.ready;
  }

  Future<void> play() async {
    if (phase != Phase.ready && phase != Phase.failed) {
      return;
    }

    setState(() {
      phase = Phase.listening;
    });

    try {
      await _loadSong(audio, song, levelSeconds[widget.level]);

      if (!mounted || phase != Phase.listening) {
        return;
      }

      final completed = await audio.play();

      if (!mounted || phase != Phase.listening) {
        return;
      }

      if (!completed) {
        setState(() {
          phase = Phase.failed;
        });
        return;
      }

      // Ая дууссаны дараа хугацаа эхэлнэ.
      timer?.cancel();

      watch
        ..reset()
        ..start();

      setState(() {
        remaining = 10000;
        phase = Phase.answering;
      });

      timer = Timer.periodic(const Duration(milliseconds: 25), (t) {
        if (!mounted || phase != Phase.answering) {
          t.cancel();
          return;
        }

        final elapsed = elapsedMs;

        if (elapsed >= 10000) {
          finish(null);
          return;
        }

        setState(() {
          remaining = (10000 - elapsed).clamp(0, 10000).toInt();
        });
      });
    } catch (e) {
      if (mounted && phase == Phase.listening) {
        setState(() {
          phase = Phase.failed;
        });
      }
    }
  }

  void finish(DemoSong? answer) {
    if (phase != Phase.answering) return;
    final elapsed = elapsedMs;
    watch.stop();
    timer?.cancel();
    final valid = elapsed < 10000 && answer?.id == song.id;
    setState(() {
      chosen = elapsed < 10000 ? answer?.id : null;
      remaining = (10000 - elapsed).clamp(0, 10000).toInt();
      earned = QuickScore.calculate(elapsed, valid);
      total += earned;
      if (valid) correctCount++;
      results.add(earned);
      details.add({'songId': song.id, 'solved': valid, 'score': earned});
      phase = Phase.feedback;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      if (phase == Phase.answering) {
        finish(null);
      } else if (phase == Phase.listening) {
        setState(() => phase = Phase.failed);
        unawaited(audio.stop());
      }
    }
  }

  void next() {
    if (phase != Phase.feedback || navigating) return;
    if (index + 1 < widget.songs.length) {
      setState(() {
        index++;
        prepare();
      });
    } else {
      navigating = true;
      final savedId = gameId;
      final savedScore = total;
      final savedCorrect = correctCount;
      final savedRounds = widget.rounds ?? widget.songs.length;
      final savedLevel = widget.level + 1;
      final savedDetails = List<Map<String, dynamic>>.of(details);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => QuickResult(
            total: total,
            correct: correctCount,
            scores: List.of(results),
            save: savedId == null ? null : () => ScoreService().save(
              gameId: savedId, mode: 'quick_play', score: savedScore,
              rounds: savedRounds, level: savedLevel, correctCount: savedCorrect,
              songCount: savedDetails.length, details: savedDetails,
            ),
          ),
        ),
      );
    }
  }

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
    final answering = phase == Phase.answering;
    final feedback = phase == Phase.feedback;
    final listening = phase == Phase.listening;

    return Scaffold(
      appBar: AppBar(
        title: Text('Хурдан хариулт • ${index + 1}/${widget.songs.length}'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            LinearProgressIndicator(
              value: (index + 1) / widget.songs.length,
              color: orange,
            ),

            const SizedBox(height: 16),

            Text('${levelNames[widget.level]} • Нийт $total оноо'),

            const SizedBox(height: 24),

            StreamBuilder<Duration>(
              key: ValueKey('$index-${phase.name}'),
              stream: listening ? audio.position : null,
              initialData: Duration.zero,
              builder: (context, snapshot) {
                final clipMs = levelSeconds[widget.level] * 1000;

                final positionMs = snapshot.data?.inMilliseconds ?? 0;

                final clipRemaining = (clipMs - positionMs)
                    .clamp(0, clipMs)
                    .toInt();

                final double progress = listening
                    ? clipRemaining / clipMs
                    : answering
                    ? remaining / 10000
                    : 1.0;

                return Center(
                  child: SizedBox(
                    width: 180,
                    height: 180,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 8,
                            color: orange,
                            backgroundColor: surface,
                            strokeCap: StrokeCap.round,
                          ),
                        ),

                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              listening
                                  ? (clipRemaining / 1000).toStringAsFixed(1)
                                  : answering
                                  ? (remaining / 1000).toStringAsFixed(1)
                                  : feedback
                                  ? '$earned'
                                  : '${levelSeconds[widget.level]}',
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Text(
                              listening
                                  ? 'Секунд'
                                  : answering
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
                );
              },
            ),

            const SizedBox(height: 24),

            if (phase == Phase.ready || phase == Phase.failed)
              GradientButton(
                phase == Phase.failed ? 'Ая дахин ачаалах' : 'Ая сонсох',
                play,
              ),

            if (listening) const Center(child: Text('Ая тоглож байна…')),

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
                  color: feedback && options[i].id == song.id
                      ? const Color(0xff164332)
                      : feedback && options[i].id == chosen
                      ? const Color(0xff512333)
                      : surface,
                  child: ListTile(
                    enabled: answering,
                    leading: CircleAvatar(
                      child: Text(String.fromCharCode(65 + i)),
                    ),
                    title: Text(options[i].title),
                    subtitle: Text(options[i].artist),
                    onTap: answering ? () => finish(options[i]) : null,
                  ),
                ),

              if (feedback) ...[
                Text('Зөв хариулт: ${song.title}'),

                const SizedBox(height: 12),

                GradientButton('Дараах →', next),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class QuickResult extends StatelessWidget {
  const QuickResult({
    super.key,
    required this.total,
    required this.correct,
    required this.scores,
    this.save,
  });
  final int total, correct;
  final List<int> scores;
  final Future<void> Function()? save;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Үр дүн')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.emoji_events, color: orange, size: 80),
          const Center(
            child: Text(
              'Тоглоом дууслаа!',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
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
              '${scores.length * 1000} боломжит онооноос • $correct/${scores.length} зөв',
            ),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < scores.length; i++)
            ListTile(
              title: Text('Дуу ${i + 1}'),
              trailing: Text('+${scores[i]}'),
            ),
          if (save != null) QuickSaveStatus(save: save!),
          GradientButton(
            'Нүүр хуудас',
            () => Navigator.popUntil(context, (r) => r.isFirst),
          ),
        ],
      ),
    ),
  );
}


class QuickSaveStatus extends StatefulWidget {
  const QuickSaveStatus({super.key, required this.save});
  final Future<void> Function() save;
  @override
  State<QuickSaveStatus> createState() => _QuickSaveStatusState();
}
class _QuickSaveStatusState extends State<QuickSaveStatus> {
  bool busy = true;
  String? error;
  @override
  void initState() { super.initState(); unawaited(store()); }
  Future<void> store() async {
    setState(() { busy = true; error = null; });
    try {
      await widget.save();
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    if (busy) return const ListTile(title: Text('Оноо хадгалж байна…'));
    if (error != null) {
      return Column(children: [
      Text('Оноо хадгалж чадсангүй: $error'),
      TextButton(onPressed: store, child: const Text('Дахин хадгалах')),
    ]);
    }
    return const ListTile(leading: Icon(Icons.check_circle, color: green), title: Text('Оноо хадгалагдсан'));
  }
}
