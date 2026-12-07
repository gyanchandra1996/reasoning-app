import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../reasoning_games/reasoning_game_screen.dart';
import '../reasoning_models/game_mode.dart';
import '../reasoning_models/reasoning_question.dart';
import '../reasoning_models/reasoning_topic.dart';
import '../reasoning_widgets/arena_theme.dart';
import 'reasoning_provider.dart';

class MistakeNotebookScreen extends StatelessWidget {
  const MistakeNotebookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReasoningProvider>();
    final mistakes = provider.mistakes;
    final lang = provider.language;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mistake Notebook', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (mistakes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: () {
                  final qs = mistakes
                      .map((m) => provider.findQuestionById(m.questionId))
                      .whereType<ReasoningQuestion>()
                      .toList();
                  if (qs.isEmpty) return;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ReasoningGameScreen(
                        topic: ReasoningTopicsCatalog.allTopics.first,
                        mode: GameModeType.mistakeChallenge,
                        level: 1,
                        difficulty: DifficultyLevel.medium,
                        questions: qs,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.replay_rounded, size: 16),
                label: const Text('Replay All'),
              ),
            ),
        ],
      ),
      body: mistakes.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_stories_rounded,
                      size: 64,
                      color: ArenaTheme.primaryBlue.withOpacity(0.45),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Your Mistake Notebook is clean!',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Any wrong answers during games are automatically saved here with explanations and shortcut tricks for fast revision.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: ArenaTheme.textMuted),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: mistakes.length,
              itemBuilder: (context, i) {
                final rec = mistakes[i];
                final q = provider.findQuestionById(rec.questionId);
                if (q == null) return const SizedBox.shrink();
                final topic = ReasoningTopicsCatalog.findById(q.topicId);
                final opts = q.localizedOptions(lang);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: ArenaTheme.borderLight),
                    boxShadow: ArenaTheme.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: (topic?.category.lightBgColor) ?? const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              topic?.title ?? q.topicId,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: topic?.category.primaryColor ?? ArenaTheme.primaryBlue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Missed ${rec.wrongCount}x',
                            style: const TextStyle(
                              fontSize: 11,
                              color: ArenaTheme.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => provider.markMistakeReviewed(rec.questionId),
                            child: const Text('Mark Mastered'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        q.localizedQuestion(lang),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Answer: ${opts[q.correctIndex]}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: ArenaTheme.success,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        q.localizedExplanation(lang),
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      if (q.localizedTrick(lang).isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          '⚡ Trick: ${q.localizedTrick(lang)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: ArenaTheme.primaryPurple,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }
}
