import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../logic/six_clues_engine.dart';
import 'member_one_ui.dart' show GradientButton, green, pink;

class ResultScreen extends StatefulWidget {
  final List<SongResult> results;
  final Future<void> Function() save; // retry хийхэд аюулгүй (gameId-тай)
  const ResultScreen({super.key, required this.results, required this.save});
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

enum _SaveState { saving, saved, failed }

class _ResultScreenState extends State<ResultScreen> {
  _SaveState _state = _SaveState.saving;

  @override
  void initState() {
    super.initState();
    _save();
  }

  Future<void> _save() async {
    setState(() => _state = _SaveState.saving);
    try {
      await widget.save();
      if (mounted) setState(() => _state = _SaveState.saved);
    } catch (_) {
      if (mounted) setState(() => _state = _SaveState.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.results;
    final total = r.fold<int>(0, (s, x) => s + x.score);
    final correct = r.where((x) => x.solved).length;
    final pct = r.isEmpty ? 0 : (correct * 100 / r.length).round();

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(title: const Text('Үр дүн'), automaticallyImplyLeading: false),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          const Icon(Icons.emoji_events, color: TuneColors.orange, size: 80),
          const Center(child: Text('Тоглоом дууслаа!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold))),
          Center(child: Text('$total', style: const TextStyle(fontSize: 56, color: TuneColors.orange, fontWeight: FontWeight.bold))),
          Center(child: Text('${r.length * 1000} боломжит онооноос • $correct/${r.length} зөв')),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _Box('Зөв', '$correct')),
            Expanded(child: _Box('Буруу', '${r.length - correct}')),
            Expanded(child: _Box('Амжилт', '$pct%')),
          ]),
          const SizedBox(height: 8),
          switch (_state) {
            _SaveState.saving => const Center(child: Text('Хадгалж байна...')),
            _SaveState.saved => const Center(child: Text('Үр дүн хадгалагдлаа ✓')),
            _SaveState.failed => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('Хадгалж чадсангүй'),
                TextButton(onPressed: _save, child: const Text('Дахин хадгалах')),
              ]),
          },
          const SizedBox(height: 8),
          for (final x in r)
            ListTile(
              leading: Icon(x.solved ? Icons.check_circle : Icons.cancel, color: x.solved ? green : pink),
              title: Text(x.title),
              subtitle: Text('${x.artist} • ${x.attempts} оролдлого'),
              trailing: Text('${x.score}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          const SizedBox(height: 16),
          GradientButton('Нүүр хуудас', () => Navigator.of(context).popUntil((route) => route.isFirst)),
        ]),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  final String label, value;
  const _Box(this.label, this.value);
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [Text(value, style: Theme.of(context).textTheme.headlineSmall), Text(label)]),
        ),
      );
}
