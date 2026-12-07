import 'game_mode.dart';
import 'reasoning_question.dart';

class QuestionAttempt {
  final ReasoningQuestion question;
  final int? selectedIndex;
  final bool isSkipped;
  final bool usedHint;
  final int timeSpentSeconds;

  const QuestionAttempt({
    required this.question,
    required this.selectedIndex,
    required this.isSkipped,
    required this.usedHint,
    required this.timeSpentSeconds,
  });

  bool get isCorrect => !isSkipped && selectedIndex == question.correctIndex;
}

class GameSessionResult {
  final String topicId;
  final String topicTitle;
  final GameModeType mode;
  final int level;
  final DifficultyLevel difficulty;
  final List<QuestionAttempt> attempts;
  final int totalTimeSeconds;
  final int xpEarned;
  final int coinsEarned;
  final int accuracyBonusXp;
  final int speedBonusXp;
  final int comboBonusXp;
  final int maxCombo;
  final int score;
  final bool unlockedNextLevel;
  final int recommendedNextLevel;
  final bool beatPersonalBest;
  final DateTime completedAt;

  const GameSessionResult({
    required this.topicId,
    required this.topicTitle,
    required this.mode,
    required this.level,
    required this.difficulty,
    required this.attempts,
    required this.totalTimeSeconds,
    required this.xpEarned,
    required this.coinsEarned,
    required this.accuracyBonusXp,
    required this.speedBonusXp,
    required this.comboBonusXp,
    required this.maxCombo,
    required this.score,
    required this.unlockedNextLevel,
    required this.recommendedNextLevel,
    required this.beatPersonalBest,
    required this.completedAt,
  });

  int get totalQuestions => attempts.length;
  int get correctCount => attempts.where((a) => a.isCorrect).length;
  int get skippedCount => attempts.where((a) => a.isSkipped).length;
  int get incorrectCount =>
      attempts.where((a) => !a.isSkipped && !a.isCorrect).length;

  double get accuracyPercent =>
      totalQuestions == 0 ? 0 : (correctCount / totalQuestions) * 100;
}
