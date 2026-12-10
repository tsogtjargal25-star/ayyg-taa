# 2-р гишүүн: нэмэх дараалал (Git: feature/six-clues)

Нууц түлхүүр, service account JSON-ыг GitHub-д оруулахгүй. 1-р гишүүний файл
(member_one_*, audio_service, demo_catalog, quick_score) болон main.dart, pubspec.yaml-д
тохиролцохоос өмнө хүрэхгүй.

## 1. Firebase rules + indexes (repo-ийн root)
firestore.rules, firestore.indexes.json-ыг хуулаад:
    firebase deploy --only firestore:rules,firestore:indexes --project ayiig-taa-25282
(Index "Building" -> Enabled болтол 1-5 минут хүлээнэ.)

## 2. lib/ дотор нэмэх файлууд
logic/six_clues_engine.dart
models/artist.dart, models/category.dart
services/{auth_service,firestore_service,score_service}.dart
screens/{login,register,app_shell,six_clues_round,six_clues_game,result,leaderboard,profile}_screen.dart
member_two_main.dart
test/ -> six_clues_engine_test.dart, six_clues_round_widget_test.dart

Хуучин (өмнөх патчийн) logic/six_clues_logic.dart, services/game_service.dart,
screens/history_screen.dart, screens/home_screen.dart, round_select_screen.dart,
models/song.dart, services/song_service.dart байвал УСТГАНА.

## 3. Ажиллуулах, тест
    flutter run -d chrome -t lib/member_two_main.dart
    flutter test
    flutter analyze

## 4. Нэгтгэх
1-р гишүүнтэй main.dart-ыг тохирно: MaterialApp-ийн home-ийг member_two_main.dart дахь
StreamBuilder (Login -> AppShell)-ээр солино. Дараа нь Pull Request -> develop.
