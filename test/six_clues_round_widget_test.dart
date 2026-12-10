import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ayyg_taa/screens/demo_catalog.dart';
import 'package:ayyg_taa/screens/six_clues_round_screen.dart';

List<DemoSong> songs(int n) => [
      for (var i = 0; i < n; i++) DemoSong('s$i', 'Дуу $i', 'Уран $i', 'Поп', const [], audioUrl: 'https://x/$i.mp3'),
    ];

bool enabled(WidgetTester t, String label) =>
    t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).onSelected != null;

void main() {
  testWidgets('4 дуутай үед 3 ба "Бүх дуу" идэвхтэй, 5+ идэвхгүй', (tester) async {
    await tester.pumpWidget(MaterialApp(home: SixCluesRoundScreen(pool: songs(4))));
    expect(enabled(tester, '3'), isTrue);
    expect(enabled(tester, 'Бүх дуу'), isTrue);
    for (final l in ['5', '7', '10', '15', '20']) {
      expect(enabled(tester, l), isFalse, reason: 'round $l');
    }
  });

  testWidgets('25 дуутай үед бүх сонголт идэвхтэй', (tester) async {
    await tester.pumpWidget(MaterialApp(home: SixCluesRoundScreen(pool: songs(25))));
    for (final l in ['3', '5', '7', '10', '15', '20', 'Бүх дуу']) {
      expect(enabled(tester, l), isTrue, reason: 'round $l');
    }
  });
}
