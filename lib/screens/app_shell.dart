import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/member_one_catalog.dart';
import 'leaderboard_screen.dart';
import 'member_one_ui.dart';
import 'profile_screen.dart';
import 'six_clues_round_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _i = 0;

  @override
  void initState() {
    super.initState();
    AuthService().ensureUserDoc().catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _i, children: [
        // 1-р гишүүний Home; "Зургаан сэжүүр" дарахад манай дэлгэц нээгдэнэ
        MemberOneHome(
          loadCatalog: MemberOneCatalog().fetch,
          openSixClues: (pool, catalog) => SixCluesRoundScreen(pool: pool, catalog: catalog),
        ),
        const LeaderboardScreen(),
        const ProfileScreen(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (v) => setState(() => _i = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.play_circle), label: 'Тоглох'),
          NavigationDestination(icon: Icon(Icons.leaderboard), label: 'Чансаа'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Профайл'),
        ],
      ),
    );
  }
}
