import 'package:flutter/material.dart';
import 'game_mode.dart';
import 'reasoning_question.dart';

class TopicProgress {
  final String topicId;
  final int unlockedLevel;
  final int completedLevels;
  final int gamesPlayed;
  final int totalQuestions;
  final int correctAnswers;
  final int bestScore;
  final int xpEarned;
  final DateTime? lastPlayed;

  const TopicProgress({
    required this.topicId,
    this.unlockedLevel = 1,
    this.completedLevels = 0,
    this.gamesPlayed = 0,
    this.totalQuestions = 0,
    this.correctAnswers = 0,
    this.bestScore = 0,
    this.xpEarned = 0,
    this.lastPlayed,
  });

  double get masteryPercent {
    if (totalQuestions == 0) return 0;
    final accuracyFactor = (correctAnswers / totalQuestions).clamp(0.0, 1.0);
    final levelFactor = (completedLevels / 20.0).clamp(0.0, 1.0);
    return ((accuracyFactor * 0.6 + levelFactor * 0.4) * 100).clamp(0, 100);
  }

  double get accuracyPercent =>
      totalQuestions == 0 ? 0 : (correctAnswers / totalQuestions) * 100;

  Map<String, dynamic> toDbMap() => {
        'topic_id': topicId,
        'unlocked_level': unlockedLevel,
        'completed_levels': completedLevels,
        'games_played': gamesPlayed,
        'total_questions': totalQuestions,
        'correct_answers': correctAnswers,
        'best_score': bestScore,
        'xp_earned': xpEarned,
        'last_played': lastPlayed?.toIso8601String(),
      };

  factory TopicProgress.fromDbMap(Map<String, dynamic> map) => TopicProgress(
        topicId: map['topic_id']?.toString() ?? '',
        unlockedLevel: (map['unlocked_level'] as num?)?.toInt() ?? 1,
        completedLevels: (map['completed_levels'] as num?)?.toInt() ?? 0,
        gamesPlayed: (map['games_played'] as num?)?.toInt() ?? 0,
        totalQuestions: (map['total_questions'] as num?)?.toInt() ?? 0,
        correctAnswers: (map['correct_answers'] as num?)?.toInt() ?? 0,
        bestScore: (map['best_score'] as num?)?.toInt() ?? 0,
        xpEarned: (map['xp_earned'] as num?)?.toInt() ?? 0,
        lastPlayed: map['last_played'] != null
            ? DateTime.tryParse(map['last_played'].toString())
            : null,
      );
}

class MistakeRecord {
  final String questionId;
  final String topicId;
  final int wrongCount;
  final int selectedIndex;
  final DateTime lastAttempted;
  final bool mastered;

  const MistakeRecord({
    required this.questionId,
    required this.topicId,
    this.wrongCount = 1,
    this.selectedIndex = -1,
    required this.lastAttempted,
    this.mastered = false,
  });

  Map<String, dynamic> toDbMap() => {
        'question_id': questionId,
        'topic_id': topicId,
        'wrong_count': wrongCount,
        'selected_index': selectedIndex,
        'last_attempted': lastAttempted.toIso8601String(),
        'mastered': mastered ? 1 : 0,
      };

  factory MistakeRecord.fromDbMap(Map<String, dynamic> map) => MistakeRecord(
        questionId: map['question_id']?.toString() ?? '',
        topicId: map['topic_id']?.toString() ?? '',
        wrongCount: (map['wrong_count'] as num?)?.toInt() ?? 1,
        selectedIndex: (map['selected_index'] as num?)?.toInt() ?? -1,
        lastAttempted: DateTime.tryParse(map['last_attempted']?.toString() ?? '') ??
            DateTime.now(),
        mastered: (map['mastered'] as num?)?.toInt() == 1,
      );
}

class AchievementBadge {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool unlocked;

  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.unlocked,
  });
}

class LeaderboardEntry {
  final int rank;
  final String name;
  final int xp;
  final double accuracy;
  final int streak;
  final bool isCurrentUser;

  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.xp,
    required this.accuracy,
    required this.streak,
    this.isCurrentUser = false,
  });
}

class ContinuePlayingItem {
  final String topicId;
  final GameModeType mode;
  final int level;
  final DifficultyLevel difficulty;
  final DateTime timestamp;

  const ContinuePlayingItem({
    required this.topicId,
    required this.mode,
    required this.level,
    required this.difficulty,
    required this.timestamp,
  });
}
