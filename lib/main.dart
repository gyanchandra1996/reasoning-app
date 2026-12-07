import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'reasoning_dashboard/reasoning_arena_dashboard.dart';
import 'reasoning_progress/reasoning_provider.dart';
import 'reasoning_widgets/arena_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ReasoningArenaApp());
}

class ReasoningArenaApp extends StatelessWidget {
  const ReasoningArenaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ReasoningProvider()..initialize(),
      child: MaterialApp(
        title: 'Reasoning Arena',
        debugShowCheckedModeBanner: false,
        theme: ArenaTheme.buildTheme(),
        home: const ReasoningArenaDashboard(),
      ),
    );
  }
}
