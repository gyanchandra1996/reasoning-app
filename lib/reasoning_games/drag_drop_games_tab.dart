import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../reasoning_models/reasoning_question.dart';
import '../reasoning_progress/reasoning_provider.dart';
import '../reasoning_widgets/arena_theme.dart';
import 'drag_drop_arena_screen.dart';
import 'drag_drop_puzzle_bank.dart';

class DragDropGamesTab extends StatelessWidget {
  const DragDropGamesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReasoningProvider>();
    final lang = provider.language;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: ArenaTheme.cardShadow,
          ),
          child: const Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.white24,
                child: Icon(Icons.touch_app_rounded, color: Colors.white, size: 28),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Drag & Drop Reasoning Games',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Hands-on puzzle games: sort ranks, classify buckets, balance BODMAS equations & match cipher pairs!',
                      style: TextStyle(fontSize: 12, color: Colors.white70, height: 1.3),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...DragDropGameType.values.map((game) {
          final rounds = DragDropPuzzleBank.roundsFor(game).length;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: ArenaTheme.borderLight),
              boxShadow: ArenaTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: game.color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(game.icon, color: game.color, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lang == AppLanguage.hindi ? game.titleHi : game.title,
                            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
                          ),
                          if (lang == AppLanguage.bilingual)
                            Text(
                              game.titleHi,
                              style: const TextStyle(fontSize: 11.5, color: ArenaTheme.textMuted),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: game.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$rounds Rounds',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: game.color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  game.subtitle,
                  style: const TextStyle(fontSize: 12.5, color: ArenaTheme.textMuted),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _tagChip('Drag & Drop', Icons.drag_indicator_rounded, game.color),
                    const SizedBox(width: 8),
                    _tagChip('+95 XP Max', Icons.bolt_rounded, ArenaTheme.warning),
                    const Spacer(),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: game.color),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DragDropArenaScreen(gameType: game),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: const Text('Play'),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _tagChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}
