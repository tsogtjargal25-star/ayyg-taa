import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ayyg_taa/member_one/member_one_ui.dart';
import 'package:ayyg_taa/member_one/demo_catalog.dart';
import 'package:ayyg_taa/services/audio_service.dart';

class TestAudio implements AudioService {
  final positions = StreamController<Duration>.broadcast();

  Completer<bool>? completion;

  int loadedSeconds = 0;

  @override
  Stream<Duration> get position => positions.stream;

  @override
  Future<void> loadAsset(
    String path, {
    int startMs = 0,
    required int seconds,
  }) async {
    loadedSeconds = seconds;
  }

  @override
  Future<bool> play() {
    completion = Completer<bool>();
    return completion!.future;
  }

  void complete(bool success) {
    completion!.complete(success);
  }

  @override
  Future<void> stop() async {
    if (completion != null && !completion!.isCompleted) {
      completion!.complete(false);
    }
  }

  @override
  Future<void> dispose() async {
    await stop();
    await positions.close();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

void largeScreen(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 1200);

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('Аудио, хугацаа, гурван round, нийт оноо', (tester) async {
    largeScreen(tester);

    final audio = TestAudio();
    var elapsed = 0;

    final songs = demoSongs.take(3).toList();

    await tester.pumpWidget(
      MaterialApp(
        home: QuickGame(
          songs: songs,
          level: 2,
          audioService: audio,
          elapsedMilliseconds: () => elapsed,
        ),
      ),
    );

    // ROUND 1: Ая тоглуулах.
    await tester.tap(find.text('Ая сонсох'));
    await tester.pump();

    expect(audio.loadedSeconds, 8);

    expect(find.text('Энэ ямар дуу вэ?'), findsNothing);

    // Аяны хугацаа багасаж байгаа эсэх.
    audio.positions.add(const Duration(seconds: 4));

    await tester.pump();

    expect(find.text('4.0'), findsOneWidget);

    // Ая дуусмагц 10 секунд эхэлнэ.
    audio.complete(true);
await tester.pump(Duration.zero);
await tester.pump();

    expect(find.text('10.0'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(4));

    // 2.5 секундэд зөв хариулна.
    elapsed = 2500;

    await tester.pump(const Duration(milliseconds: 25));

    expect(find.text('750 оноо'), findsOneWidget);

    // Давхар дарсан ч оноо нэг удаа нэмэгдэнэ.
    await tester.tap(find.text(songs[0].title));
    await tester.tap(find.text(songs[0].title));

    await tester.pump();

    expect(find.text('Зөв хариуллаа!'), findsOneWidget);

    await tester.tap(find.text('Дараах →'));
    await tester.pumpAndSettle();

    // ROUND 2: Буруу хариулт.
    elapsed = 0;

    await tester.tap(find.text('Ая сонсох'));
    await tester.pump();

    audio.complete(true);
await tester.pump(Duration.zero);
await tester.pump();

    elapsed = 1000;

    final wrong = tester
        .widgetList<ListTile>(find.byType(ListTile))
        .firstWhere((tile) => (tile.title as Text).data != songs[1].title);

    await tester.tap(find.byWidget(wrong));
    await tester.pump();

    expect(find.text('Буруу эсвэл хугацаа дууссан'), findsOneWidget);

    await tester.tap(find.text('Дараах →'));
    await tester.pumpAndSettle();

    // ROUND 3: Хугацаа дуусах.
    elapsed = 0;

    await tester.tap(find.text('Ая сонсох'));
    await tester.pump();

 audio.complete(true);
await tester.pump(Duration.zero);
await tester.pump();

    elapsed = 10000;

    await tester.pump(const Duration(milliseconds: 25));

    expect(find.text('Буруу эсвэл хугацаа дууссан'), findsOneWidget);

    await tester.tap(find.text('Дараах →'));
    await tester.pumpAndSettle();

    // Эцсийн үр дүн.
    expect(find.text('750'), findsOneWidget);

    expect(find.text('3000 боломжит онооноос • 1/3 зөв'), findsOneWidget);

    expect(find.text('+750'), findsOneWidget);
    expect(find.text('+0'), findsNWidgets(2));
  });

  testWidgets('Аудио алдаа гарвал дахин ачаалах', (tester) async {
    largeScreen(tester);

    final audio = TestAudio();

    await tester.pumpWidget(
      MaterialApp(
        home: QuickGame(
          songs: [demoSongs.first],
          level: 2,
          audioService: audio,
          elapsedMilliseconds: () => 0,
        ),
      ),
    );

    await tester.tap(find.text('Ая сонсох'));
    await tester.pump();

    audio.complete(false);
    await tester.pump();

    expect(find.text('Ая дахин ачаалах'), findsOneWidget);

    await tester.tap(find.text('Ая дахин ачаалах'));

    await tester.pump();

   audio.complete(true);
await tester.pump(Duration.zero);
await tester.pump();

    expect(find.text('10.0'), findsOneWidget);

    // Тестийн төгсгөлд timer-ийг цэвэрлэнэ.
    await tester.pumpWidget(const SizedBox.shrink());

    await tester.pump();
  });
}
