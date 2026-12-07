import 'package:flutter/material.dart';
import '../reasoning_models/game_mode.dart';
import '../reasoning_models/game_session_result.dart';
import '../reasoning_models/player_progress.dart';
import '../reasoning_models/reasoning_question.dart';

class ReasoningGameEngine {
  /// Evaluates a completed game session with accuracy-first weighting.
  /// Speed bonus is only awarded on accurate answers so accuracy stays paramount.
  static GameSessionResult evaluateSession({
    required String topicId,
    required String topicTitle,
    required GameModeType mode,
    required int level,
    required DifficultyLevel difficulty,
    required List<QuestionAttempt> attempts,
    required int totalTimeSeconds,
    required int previousBestScore,
    required int currentUnlockedLevel,
  }) {
    int correct = 0;
    int baseXpSum = 0;
    int speedBonus = 0;
    int currentCombo = 0;
    int maxCombo = 0;

    for (final a in attempts) {
      if (a.isCorrect) {
        correct++;
        currentCombo++;
        if (currentCombo > maxCombo) maxCombo = currentCombo;
        final qXp = a.question.difficulty.baseXp;
        baseXpSum += qXp;
        // Speed bonus only on correct answers, capped modestly compared to accuracy
        if (a.timeSpentSeconds <= (a.question.timeLimitSeconds * 0.5)) {
          speedBonus += 4;
        }
      } else {
        currentCombo = 0;
      }
    }

    final total = attempts.length;
    final accuracy = total == 0 ? 0.0 : (correct / total) * 100.0;

    // Accuracy-first multiplier & bonus
    int accuracyBonus = 0;
    if (accuracy >= 90) {
      accuracyBonus = 45;
    } else if (accuracy >= 75) {
      accuracyBonus = 25;
    } else if (accuracy >= 60) {
      accuracyBonus = 10;
    }

    final comboBonus = maxCombo >= 3 ? maxCombo * 5 : 0;
    final xpEarned = baseXpSum + accuracyBonus + speedBonus + comboBonus;
    final coinsEarned = correct * 4 + (accuracy >= 80 ? 15 : 5);

    // Score out of 1000+ strongly weighted toward accuracy (80% weight) + speed/combo (20%)
    final accuracyScore = (accuracy * 8).round();
    final speedComboScore = (speedBonus * 2 + comboBonus * 2).clamp(0, 200);
    final score = accuracyScore + speedComboScore;

    final passed = accuracy >= 60.0 && total > 0;
    final unlockedNext = passed && level >= currentUnlockedLevel;
    final recommendedNext = passed ? level + 1 : level;
    final beatBest = score > previousBestScore && score > 0;

    return GameSessionResult(
      topicId: topicId,
      topicTitle: topicTitle,
      mode: mode,
      level: level,
      difficulty: difficulty,
      attempts: attempts,
      totalTimeSeconds: totalTimeSeconds,
      xpEarned: xpEarned,
      coinsEarned: coinsEarned,
      accuracyBonusXp: accuracyBonus,
      speedBonusXp: speedBonus,
      comboBonusXp: comboBonus,
      maxCombo: maxCombo,
      score: score,
      unlockedNextLevel: unlockedNext,
      recommendedNextLevel: recommendedNext,
      beatPersonalBest: beatBest,
      completedAt: DateTime.now(),
    );
  }

  static List<AchievementBadge> computeAchievements({
    required int totalGames,
    required int totalXp,
    required int streak,
    required double overallAccuracy,
    required int completedLevels,
    required int masteredMistakes,
  }) {
    return [
      AchievementBadge(
        id: 'first_spark',
        title: 'First Spark',
        description: 'Complete your first Reasoning Arena game',
        icon: Icons.bolt_rounded,
        color: const Color(0xFF2563EB),
        unlocked: totalGames >= 1,
      ),
      AchievementBadge(
        id: 'accuracy_ace',
        title: 'Accuracy Ace',
        description: 'Maintain 80%+ overall accuracy',
        icon: Icons.verified_rounded,
        color: const Color(0xFF16A34A),
        unlocked: totalGames >= 2 && overallAccuracy >= 80,
      ),
      AchievementBadge(
        id: 'streak_flame',
        title: 'Streak Flame',
        description: 'Build a 3-day daily reasoning streak',
        icon: Icons.local_fire_department_rounded,
        color: const Color(0xFFEA580C),
        unlocked: streak >= 3,
      ),
      AchievementBadge(
        id: 'level_climber',
        title: 'Level Climber',
        description: 'Complete 10 progressive levels',
        icon: Icons.stairs_rounded,
        color: const Color(0xFF7C3AED),
        unlocked: completedLevels >= 10,
      ),
      AchievementBadge(
        id: 'xp_titan',
        title: 'XP Scholar',
        description: 'Earn 500+ total XP points',
        icon: Icons.workspace_premium_rounded,
        color: const Color(0xFFD97706),
        unlocked: totalXp >= 500,
      ),
      AchievementBadge(
        id: 'mistake_crusher',
        title: 'Mistake Crusher',
        description: 'Master 5 questions from Mistake Notebook',
        icon: Icons.psychology_rounded,
        color: const Color(0xFF0D9488),
        unlocked: masteredMistakes >= 5,
      ),
    ];
  }

  static List<LeaderboardEntry> buildWeeklyLeaderboard({
    required String userName,
    required int userXp,
    required double userAccuracy,
    required int userStreak,
  }) {
    final raw = <LeaderboardEntry>[
      const LeaderboardEntry(
        rank: 0,
        name: 'Aarav Sharma (SSC)',
        xp: 1420,
        accuracy: 91.5,
        streak: 12,
      ),
      const LeaderboardEntry(
        rank: 0,
        name: 'Priya Verma (Banking)',
        xp: 1180,
        accuracy: 88.2,
        streak: 9,
      ),
      const LeaderboardEntry(
        rank: 0,
        name: 'Rohan Patel (RRB)',
        xp: 890,
        accuracy: 84.0,
        streak: 6,
      ),
      const LeaderboardEntry(
        rank: 0,
        name: 'Ananya Singh (CTET)',
        xp: 620,
        accuracy: 81.4,
        streak: 5,
      ),
      const LeaderboardEntry(
        rank: 0,
        name: 'Vikram Yadav (Police)',
        xp: 310,
        accuracy: 76.0,
        streak: 3,
      ),
      LeaderboardEntry(
        rank: 0,
        name: '$userName (You)',
        xp: userXp,
        accuracy: userAccuracy,
        streak: userStreak,
        isCurrentUser: true,
      ),
    ];

    raw.sort((a, b) => b.xp.compareTo(a.xp));
    return List.generate(
      raw.length,
      (i) => LeaderboardEntry(
        rank: i + 1,
        name: raw[i].name,
        xp: raw[i].xp,
        accuracy: raw[i].accuracy,
        streak: raw[i].streak,
        isCurrentUser: raw[i].isCurrentUser,
      ),
    );
  }
}
