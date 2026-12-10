import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../logic/six_clues_engine.dart';
import 'demo_catalog.dart';
import 'member_one_ui.dart' show GradientButton;
import 'six_clues_game_screen.dart';

/// 1-р гишүүний сонгосон дууны сан (pool) энд ирнэ.
class SixCluesRoundScreen extends StatefulWidget {
  final List<DemoSong> pool;
  final List<DemoSong>? catalog;
  const SixCluesRoundScreen({super.key, required this.pool, this.catalog});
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
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Сонгосон дууны сан: $_n дуу', style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 20),
            const Text('Round сонголт', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Нэг round = нэг дуу', style: TextStyle(color: Colors.white54)),
            const SizedBox(height: 12),
            LayoutBuilder(builder: (context, constraints) {
              final width = ((constraints.maxWidth - 24) / 3).floorToDouble();
              return Wrap(spacing: 12, runSpacing: 12, children: [
                for (final r in roundOptions.where((r) => r != 0))
                  SizedBox(width: width, height: 86, child: _roundChip(r)),
                SizedBox(width: constraints.maxWidth, height: 56, child: _roundChip(0)),
              ]);
            }),
            const SizedBox(height: 16),
            Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
              color: TuneColors.surface, borderRadius: BorderRadius.circular(18),
              border: Border.all(color: TuneColors.border),
            ), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$real round • ${real * 6} оролдлого'),
              const SizedBox(height: 4),
              Text('Дээд ${real * 1000} оноо', style: const TextStyle(
                color: TuneColors.orange, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Тоглолт дуустал нь л оноо хадгалагдана; дунд нь гарвал хадгалагдахгүй.',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
            ])),
            const SizedBox(height: 20),
            GradientButton('Тоглох', _n == 0 ? null : () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => SixCluesGameScreen(
                pool: widget.pool, rounds: _rounds, catalog: widget.catalog)),
            )),
          ],
        )),
      ))),
    );
  }

  Widget _roundChip(int r) {
    final available = roundEnabled(r, _n);
    final selected = _rounds == r;
    final color = !available ? Colors.white38 : selected ? TuneColors.orange : Colors.white;
    return ChoiceChip(
      label: SizedBox(width: double.infinity, child: Column(
        mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(r == 0 ? 'Бүх дуу' : '$r', style: TextStyle(
            color: color, fontSize: r == 0 ? 16 : 28, fontWeight: FontWeight.bold)),
          if (r != 0) const Text('Дуу', style: TextStyle(color: Colors.white54, fontSize: 12)),
        ],
      )),
      selected: selected, showCheckmark: false,
      backgroundColor: TuneColors.surface,
      selectedColor: TuneColors.orange.withAlpha(35),
      disabledColor: const Color(0xff16161c),
      side: BorderSide(color: selected ? TuneColors.orange : TuneColors.border, width: selected ? 2 : 1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: available ? (_) => setState(() => _rounds = r) : null,
    );
  }
}
