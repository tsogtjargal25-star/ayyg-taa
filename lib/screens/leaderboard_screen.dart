import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../logic/six_clues_engine.dart';
import '../services/score_service.dart';
import 'demo_catalog.dart' show levelNames;

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});
  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  String _mode = 'six_clues';
  int? _rounds; // null = бүх round
  int? _level; // зөвхөн quick_play; клиент талд шүүнэ
  late Future<List<ScoreEntry>> _future = _load();

  Future<List<ScoreEntry>> _load() => ScoreService().top(mode: _mode, rounds: _rounds);

  void _reload() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Чансаа'), actions: [
        IconButton(onPressed: _reload, icon: const Icon(Icons.refresh), tooltip: 'Шинэчлэх'),
      ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'six_clues', label: Text('Six Clues')),
              ButtonSegment(value: 'quick_play', label: Text('Quick Play')),
            ],
            selected: {_mode},
            onSelectionChanged: (v) {
              _mode = v.first;
              _level = null;
              _reload();
            },
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: const Text('Бүх round'),
                selected: _rounds == null,
                onSelected: (_) {
                  _rounds = null;
                  _reload();
                },
              ),
            ),
            for (final r in roundOptions)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(r == 0 ? 'Бүх дуу' : '$r'),
                  selected: _rounds == r,
                  onSelected: (_) {
                    _rounds = r;
                    _reload();
                  },
                ),
              ),
          ]),
        ),
        if (_mode == 'quick_play')
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8),
            child: Row(children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: const Text('Бүх түвшин'),
                  selected: _level == null,
                  onSelected: (_) => setState(() => _level = null),
                ),
              ),
              // level утга 1..5 гэж үзсэн: 1-р гишүүнтэй тохирно
              for (var i = 0; i < levelNames.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(levelNames[i]),
                    selected: _level == i + 1,
                    onSelected: (_) => setState(() => _level = i + 1),
                  ),
                ),
            ]),
          ),
        const Divider(height: 1),
        Expanded(
          child: FutureBuilder<List<ScoreEntry>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                debugPrint('Leaderboard error: ${snap.error}'); // index алдаа бол линкийг энд харна
                return Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Text('Чансаа ачаалж чадсангүй'),
                    TextButton(onPressed: _reload, child: const Text('Дахин оролдох')),
                  ]),
                );
              }
              // хэрэглэгч бүрийн хамгийн өндөр оноо л үлдээнэ
              final seen = <String>{};
              final rows = <ScoreEntry>[];
              for (final e in snap.data!) {
                if (_mode == 'quick_play' && _level != null && e.level != _level) continue;
                if (seen.add(e.userId)) rows.add(e);
              }
              if (rows.isEmpty) return const Center(child: Text('Одоогоор оноо алга'));
              final myIdx = rows.indexWhere((e) => e.userId == uid);
              final top = rows.take(20).toList();
              return ListView(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), children: [
                for (var i = 0; i < top.length; i++) _row(i + 1, top[i], top[i].userId == uid),
                if (myIdx >= 20) ...[
                  const Divider(),
                  _row(myIdx + 1, rows[myIdx], true),
                ] else if (myIdx < 0 && uid != null)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Таны оноо энэ нөхцөлд шилдэг 100-д ороогүй байна.'),
                  ),
              ]);
            },
          ),
        ),
      ]),
    );
  }

  Widget _row(int rank, ScoreEntry e, bool me) => Card(
        child: ListTile(
        selected: me,
        leading: CircleAvatar(child: Text('$rank')),
        title: Text(me ? '${e.username} (та)' : e.username),
        subtitle: Text('Round ${e.roundsLabel} • ${e.correctCount}/${e.songCount} зөв'),
        trailing: Text('${e.score}', style: const TextStyle(color: Color(0xffffaa35), fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      );
}
