import 'package:material_ui/material_ui.dart';

import 'db/database.dart';
import 'db/repo.dart';
import 'plan_screen.dart';
import 'plan_store.dart';
import 'ui/home_screen.dart';
import 'ui/lock_gate.dart';
import 'ui/theme.dart';

export 'plan_screen.dart';

void main() => runApp(const HisaabApp());

class HisaabApp extends StatefulWidget {
  const HisaabApp({super.key});

  @override
  State<HisaabApp> createState() => _HisaabAppState();
}

class _HisaabAppState extends State<HisaabApp> {
  // Open the encrypted DB while the lock prompt is on screen.
  late final Future<HisaabRepo> _repo = openAppDb().then(HisaabRepo.new);

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Hisaab',
    theme: hisaabTheme(Brightness.light),
    darkTheme: hisaabTheme(Brightness.dark),
    home: LockGate(
      child: FutureBuilder<HisaabRepo>(
        future: _repo,
        builder: (c, s) => s.hasData
            ? HomeScreen(repo: s.data!)
            : Scaffold(
                body: Center(
                  child: s.hasError
                      ? Text('Could not open your data: ${s.error}')
                      : const SizedBox(),
                ),
              ),
      ),
    ),
  );
}

Route<void> planRoute({PlanStore store = const SecurePlanStore(), DateTime? today}) =>
    MaterialPageRoute(builder: (_) => PlanScreen(store: store, today: today));
