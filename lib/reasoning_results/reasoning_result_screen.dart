import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../reasoning_games/reasoning_game_screen.dart';
import '../reasoning_models/game_mode.dart';
import '../reasoning_models/game_session_result.dart';
import '../reasoning_models/reasoning_topic.dart';
import '../reasoning_progress/reasoning_provider.dart';
import '../reasoning_widgets/arena_theme.dart';

class ReasoningResultScreen extends StatelessWidget {
  final ReasoningTopic topic;
  final GameSessionResult result;

  const ReasoningResultScreen({
    super.key,
    required this.topic,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReasoningProvider>();
    final lang = provider.language;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Summary', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Animated Hero Score Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: ArenaTheme.heroGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: ArenaTheme.cardShadow,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (result.beatPersonalBest)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              '🏆 New Personal Best!',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: result.accuracyPercent),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (context, animAcc, _) {
                        return SizedBox(
                          width: 128,
                          height: 128,
                          child: CustomPaint(
                            painter: _AccuracyRingPainter(percent: animAcc),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${animAcc.round()}%',
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const Text(
                                    'Accuracy',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Score: ${result.score}  •  +${result.xpEarned} XP  •  +${result.coinsEarned} Coins',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Accuracy Bonus +${result.accuracyBonusXp} XP • Speed +${result.speedBonusXp} XP • Combo +${result.comboBonusXp} XP',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11.5, color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Summary Metrics Grid
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                childAspectRatio: 1.45,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                children: [
                  _metricTile('Total', '${result.totalQuestions}', ArenaTheme.primaryBlue),
                  _metricTile('Correct', '${result.correctCount}', ArenaTheme.success),
                  _metricTile('Wrong', '${result.incorrectCount}', ArenaTheme.error),
                  _metricTile('Skipped', '${result.skippedCount}', ArenaTheme.warning),
                  _metricTile('Time', '${result.totalTimeSeconds}s', ArenaTheme.primaryPurple),
                  _metricTile('Next Lv', 'Lv ${result.recommendedNextLevel}', ArenaTheme.accentTeal),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final qs = provider.buildQuestionsForSession(
                          topicId: topic.id,
                          mode: result.mode,
                          difficulty: result.difficulty,
                          level: result.level,
                        );
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => ReasoningGameScreen(
                              topic: topic,
                              mode: result.mode,
                              level: result.level,
                              difficulty: result.difficulty,
                              questions: qs,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Retry'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        final nextLvl = result.recommendedNextLevel;
                        final qs = provider.buildQuestionsForSession(
                          topicId: topic.id,
                          mode: GameModeType.levelMode,
                          difficulty: LevelTierInfo.forLevel(nextLvl).difficulty,
                          level: nextLvl,
                        );
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => ReasoningGameScreen(
                              topic: topic,
                              mode: GameModeType.levelMode,
                              level: nextLvl,
                              difficulty: LevelTierInfo.forLevel(nextLvl).difficulty,
                              questions: qs,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text('Play Lv ${result.recommendedNextLevel}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Answer Review & Shortcut Tricks',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              ...result.attempts.asMap().entries.map((entry) {
                final idx = entry.key;
                final a = entry.value;
                final q = a.question;
                final opts = q.localizedOptions(lang);
                final statusColor = a.isCorrect
                    ? ArenaTheme.success
                    : a.isSkipped
                        ? ArenaTheme.warning
                        : ArenaTheme.error;
                final statusText = a.isCorrect
                    ? 'Correct'
                    : a.isSkipped
                        ? 'Skipped'
                        : 'Saved to Mistake Notebook';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: statusColor.withOpacity(0.45)),
                    boxShadow: ArenaTheme.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Q${idx + 1}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              statusText,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        q.localizedQuestion(lang),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Correct Answer: ${opts[q.correctIndex]}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: ArenaTheme.success,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        q.localizedExplanation(lang),
                        style: const TextStyle(fontSize: 12.5, color: ArenaTheme.textDark),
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
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metricTile(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ArenaTheme.borderLight),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: ArenaTheme.textMuted, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _AccuracyRingPainter extends CustomPainter {
  final double percent;
  _AccuracyRingPainter({required this.percent});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    final track = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke;

    final arc = Paint()
      ..color = Colors.white
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, track);
    final sweep = (percent.clamp(0, 100) / 100.0) * 2 * pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweep,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _AccuracyRingPainter oldDelegate) =>
      oldDelegate.percent != percent;
}
