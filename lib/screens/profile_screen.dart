import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/score_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<List<ScoreEntry>>? _scores;
  String? _uid;

  Future<void> _editName(String current) async {
    final ctl = TextEditingController(text: current);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Нэр засах'),
        content: TextField(controller: ctl, maxLength: 30, decoration: const InputDecoration(labelText: 'Хэрэглэгчийн нэр')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Болих')),
          FilledButton(onPressed: () => Navigator.pop(context, ctl.text), child: const Text('Хадгалах')),
        ],
      ),
    );
    ctl.dispose();
    if (name == null) return;
    try {
      await AuthService().updateUsername(name);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Хадгалж чадсангүй: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox.shrink();
    if (_uid != user.uid) {
      _uid = user.uid;
      _scores = ScoreService().userScores(user.uid);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Профайл'), actions: [
        IconButton(
          onPressed: () => setState(() => _scores = ScoreService().userScores(user.uid)),
          icon: const Icon(Icons.refresh),
          tooltip: 'Шинэчлэх',
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Center(child: CircleAvatar(radius: 40, backgroundColor: Color(0xff382b20), child: Icon(Icons.person, size: 40, color: Color(0xffffaa35)))),
        const SizedBox(height: 12),
        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: AuthService().userStream(user.uid),
          builder: (context, snap) {
            final name = (snap.data?.data()?['username'] ?? user.displayName ?? 'Тоглогч').toString();
            return Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(name, style: Theme.of(context).textTheme.headlineSmall),
                IconButton(onPressed: () => _editName(name), icon: const Icon(Icons.edit, size: 20), tooltip: 'Нэр засах'),
              ]),
              Text(user.email ?? ''),
            ]);
          },
        ),
        const SizedBox(height: 16),
        FutureBuilder<List<ScoreEntry>>(
          future: _scores,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
            }
            if (snap.hasError) {
              debugPrint('Profile scores error: ${snap.error}');
              return const Text('Түүх ачаалж чадсангүй');
            }
            final list = snap.data!;
            final best = list.fold<int>(0, (m, e) => e.score > m ? e.score : m);
            final correct = list.fold<int>(0, (s, e) => s + e.correctCount);
            final songs = list.fold<int>(0, (s, e) => s + e.songCount);
            final pct = songs == 0 ? 0 : (correct * 100 / songs).round();
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: _Stat('Тоглолт', '${list.length}')),
                Expanded(child: _Stat('Дээд оноо', '$best')),
                Expanded(child: _Stat('Зөв хариулт', '$pct%')),
              ]),
              const SizedBox(height: 16),
              Text('Тоглолтын түүх', style: Theme.of(context).textTheme.titleMedium),
              if (list.isEmpty) const Padding(padding: EdgeInsets.all(8), child: Text('Түүх хоосон байна')),
              for (final e in list.take(30))
                Card(child: ListTile(
                  title: Text('${e.score} оноо • ${e.mode == 'six_clues' ? 'Six Clues' : 'Quick Play'}'),
                  subtitle: Text('Round ${e.roundsLabel} • ${e.correctCount}/${e.songCount} зөв\n${e.dateLabel}'),
                  isThreeLine: true,
                )),
            ]);
          },
        ),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Гарах'),
          onTap: () => AuthService().logout(),
        ),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat(this.label, this.value);
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          ]),
        ),
      );
}
