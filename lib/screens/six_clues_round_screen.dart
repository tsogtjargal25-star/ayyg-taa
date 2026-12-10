import 'package:flutter/material.dart';
import '../logic/six_clues_engine.dart';
import 'demo_catalog.dart';
import 'member_one_ui.dart' show GradientButton;
import 'six_clues_game_screen.dart';

/// 1-р гишүүний сонгосон дууны сан (pool) энд ирнэ.
class SixCluesRoundScreen extends StatefulWidget {
  final List<DemoSong> pool;
  const SixCluesRoundScreen({super.key, required this.pool});
  @override
  State<SixCluesRoundScreen> createState() => _SixCluesRoundScreenState();
}

class _SixCluesRoundScreenState extends State<SixCluesRoundScreen> {
  late int _rounds;
  late final int _n;

  @override
  void initState() {
    super.initState();
    _n = widget.pool.map((s) => s.id).toSet().length; // давхардсан ID тоолохгүй
    _rounds = defaultRounds(_n);
  }

  @override
  Widget build(BuildContext context) {
    final real = _rounds == 0 ? _n : _rounds;
    return Scaffold(
      appBar: AppBar(title: const Text('Зургаан сэжүүр')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text('$_n дуу сонгосон', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        const Text('Round-ийн тоо (нэг round = нэг дуу)'),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final r in roundOptions)
            ChoiceChip(
              label: Text(r == 0 ? 'Бүх дуу' : '$r'),
              selected: _rounds == r,
              onSelected: roundEnabled(r, _n) ? (_) => setState(() => _rounds = r) : null,
            ),
        ]),
        const SizedBox(height: 12),
        Text('$real round • ${real * 6} оролдлого • дээд ${real * 1000} оноо'),
        const SizedBox(height: 4),
        Text('Тоглолт дуустал нь л оноо хадгалагдана; дунд нь гарвал хадгалагдахгүй.',
            style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 28),
        GradientButton(
          'Эхлэх',
          _n == 0
              ? null
              : () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SixCluesGameScreen(pool: widget.pool, rounds: _rounds)),
                  ),
        ),
      ]),
    );
  }
}
