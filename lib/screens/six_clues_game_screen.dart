import 'package:flutter/material.dart';
import '../logic/six_clues_engine.dart';
import '../services/audio_service.dart';
import '../services/score_service.dart';
import 'demo_catalog.dart';
import 'member_one_ui.dart' show GradientButton, green, pink, surface;
import 'result_screen.dart';

class SixCluesGameScreen extends StatefulWidget {
  final List<DemoSong> pool;
  final int rounds; // 0 = бүх дуу
  const SixCluesGameScreen({super.key, required this.pool, required this.rounds});
  @override
  State<SixCluesGameScreen> createState() => _SixCluesGameScreenState();
}

class _SixCluesGameScreenState extends State<SixCluesGameScreen> with WidgetsBindingObserver {
  final _audio = AudioService();
  final _search = TextEditingController();
  late final Map<String, DemoSong> _byId;
  late final List<DemoSong> _candidates; // хайлтын сан: бүх дуу (хариуг нууцлахын тулд)
  late final SixCluesSession _s;
  late final String _gameId;

  DemoSong? _selected;
  String _query = '';
  int _token = 0;
  bool _playing = false;
  String? _audioError;

  DemoSong get _song => _byId[_s.current.id]!;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final songs = buildRound<DemoSong>(widget.pool, widget.rounds, (s) => s.id);
    _byId = {for (final s in songs) s.id: s};
    _s = SixCluesSession([for (final s in songs) SongRef(s.id, s.title, s.artist)]);
    final all = demoSongs.isNotEmpty ? demoSongs : widget.pool;
    final seen = <String>{};
    _candidates = [for (final s in all) if (seen.add(s.id)) s]..sort((a, b) => a.title.compareTo(b.title));
    _gameId = ScoreService().newGameId();
    WidgetsBinding.instance.addPostFrameCallback((_) => _playClue());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _audio.pause();
  }

  /// Одоогийн сэжүүрийг дууны ижил эхлэлээс (clipStartMs) тоглуулна.
  /// Дахин сонсох, аудио алдаа гарсан үед оноо, оролдлого өөрчлөгдөхгүй.
  Future<void> _playClue() async {
    final token = ++_token;
    if (mounted) {
      setState(() {
        _playing = true;
        _audioError = null;
      });
    }
    try {
      await _audio.loadUrl(_song.audioUrl, startMs: _song.clipStartMs, seconds: _s.seconds);
      if (token != _token) return;
      await _audio.play();
    } catch (e) {
      if (mounted && token == _token) {
        setState(() => _audioError = 'Аудио ачаалж чадсангүй. Оролдлого, оноо хасагдаагүй.');
      }
    } finally {
      if (mounted && token == _token) setState(() => _playing = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
  }

  bool _isCorrect(DemoSong pick) {
    final cur = _song;
    return pick.id == cur.id ||
        (normalize(pick.title) == normalize(cur.title) && normalize(pick.artist) == normalize(cur.artist));
  }

  void _confirm() {
    final pick = _selected;
    if (pick == null || _s.songDone) return;
    final outcome = _s.guess(_isCorrect(pick));
    switch (outcome) {
      case GuessOutcome.correct:
      case GuessOutcome.failed:
        _token++;
        _audio.stop();
        setState(() => _playing = false);
      case GuessOutcome.wrongNextClue:
        setState(() {
          _selected = null;
          _search.clear();
          _query = '';
        });
        _snack('Буруу. Дараагийн сэжүүр нээгдлээ');
        _playClue();
      case GuessOutcome.ignored:
        break;
    }
  }

  void _moreClue() {
    if (_s.more()) {
      setState(() {});
      _playClue();
    }
  }

  Future<void> _next() async {
    if (_s.next()) {
      setState(() {
        _selected = null;
        _search.clear();
        _query = '';
        _audioError = null;
      });
      _playClue();
    } else {
      _token++;
      await _audio.stop();
      if (!mounted) return;
      final r = List<SongResult>.of(_s.results);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            results: r,
            save: () => ScoreService().save(
              gameId: _gameId,
              mode: 'six_clues',
              score: _s.totalScore,
              rounds: widget.rounds,
              correctCount: _s.correctCount,
              songCount: r.length,
              details: [for (final x in r) x.toMap()],
            ),
          ),
        ),
      );
    }
  }

  Future<void> _confirmExit() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Тоглолтыг орхих уу?'),
        content: const Text('Дуусаагүй тоглолтын оноо хадгалагдахгүй.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Үргэлжлүүлэх')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Орхих')),
        ],
      ),
    );
    if (ok == true && mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _token++;
    _audio.dispose();
    _search.dispose();
    super.dispose();
  }

  List<DemoSong> get _suggestions {
    final q = normalize(_query);
    if (q.isEmpty) return const [];
    return _candidates.where((s) => normalize(s.title).contains(q)).take(6).toList();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final last = _s.lastResult;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Дуу ${_s.index + 1} / ${_s.songs.length}'),
          actions: [
            Padding(padding: const EdgeInsets.only(right: 16), child: Center(child: Text('${_s.totalScore} оноо'))),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            // 6 сэжүүрийн төлөв
            Row(children: [
              for (int i = 0; i < 6; i++)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    height: 8,
                    decoration: BoxDecoration(
                      color: i <= _s.clue ? primary : surface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 12),
            Text('Сэжүүр ${_s.clue + 1}: ${_s.seconds} сек • Зөв таавал ${_s.possiblePoints} оноо'),
            const SizedBox(height: 16),
            // аяны progress
            StreamBuilder<Duration>(
              stream: _audio.position,
              builder: (context, snap) {
                final ms = (snap.data ?? Duration.zero).inMilliseconds;
                final v = _playing ? (ms / (_s.seconds * 1000)).clamp(0.0, 1.0) : 0.0;
                return LinearProgressIndicator(value: v);
              },
            ),
            const SizedBox(height: 16),
            IconButton.filledTonal(
              iconSize: 56,
              tooltip: 'Дахин сонсох (оноо хасахгүй)',
              icon: Icon(_playing ? Icons.graphic_eq : Icons.replay),
              onPressed: _s.songDone ? null : _playClue,
            ),
            if (_audioError != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: pink.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Expanded(child: Text(_audioError!)),
                  TextButton(onPressed: _playClue, child: const Text('Дахин ачаалах')),
                ]),
              ),
            ],
            const SizedBox(height: 20),
            if (!_s.songDone) ...[
              TextField(
                controller: _search,
                onChanged: (v) => setState(() {
                  _query = v;
                  _selected = null;
                }),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  labelText: 'Дууны нэр хайх',
                  border: OutlineInputBorder(),
                ),
              ),
              for (final s in _suggestions)
                ListTile(
                  dense: true,
                  title: Text(s.title),
                  subtitle: Text(s.artist),
                  trailing: _selected?.id == s.id ? const Icon(Icons.check_circle, color: green) : null,
                  onTap: () => setState(() {
                    _selected = s;
                    _search.text = s.title;
                    _search.selection = TextSelection.collapsed(offset: s.title.length);
                    _query = s.title;
                  }),
                ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _s.canMore ? _moreClue : null,
                    child: const Text('Илүү сонсох'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _selected == null ? null : _confirm,
                    child: const Text('Баталгаажуулах'),
                  ),
                ),
              ]),
              if (_selected == null && _query.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Жагсаалтаас дууг сонгоно уу', style: Theme.of(context).textTheme.bodySmall),
                ),
            ] else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ((last?.solved ?? false) ? green : pink).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(children: [
                  Text((last?.solved ?? false) ? 'Зөв! +${last!.score}' : 'Таалгүй. 0 оноо',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(_song.title, style: Theme.of(context).textTheme.titleMedium),
                  Text(_song.artist),
                  const SizedBox(height: 16),
                  GradientButton(_s.isLastSong ? 'Үр дүн харах' : 'Дараагийн дуу', _next),
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}
