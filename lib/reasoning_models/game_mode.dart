import 'package:flutter/material.dart';
import 'reasoning_question.dart';

enum GameModeType {
  quickPlay,
  timeChallenge,
  levelMode,
  dailyChallenge,
  practiceMode,
  examMode,
  brainBattle,
  mistakeChallenge,
}

extension GameModeTypeExt on GameModeType {
  String get title {
    switch (this) {
      case GameModeType.quickPlay:
        return 'Quick Play';
      case GameModeType.timeChallenge:
        return 'Time Challenge';
      case GameModeType.levelMode:
        return 'Level Mode';
      case GameModeType.dailyChallenge:
        return 'Daily Challenge';
      case GameModeType.practiceMode:
        return 'Practice Mode';
      case GameModeType.examMode:
        return 'Exam Mode';
      case GameModeType.brainBattle:
        return 'Brain Battle';
      case GameModeType.mistakeChallenge:
        return 'Mistake Challenge';
    }
  }

  String get subtitle {
    switch (this) {
      case GameModeType.quickPlay:
        return 'Solve 10 curated questions';
      case GameModeType.timeChallenge:
        return 'Beat the countdown clock';
      case GameModeType.levelMode:
        return 'Progress Easy → Expert levels';
      case GameModeType.dailyChallenge:
        return 'Fresh daily brain challenge';
      case GameModeType.practiceMode:
        return 'Unlimited untimed practice';
      case GameModeType.examMode:
        return 'SSC / Railway / Banking pattern';
      case GameModeType.brainBattle:
        return 'Beat your personal best score';
      case GameModeType.mistakeChallenge:
        return 'Replay saved wrong questions';
    }
  }

  IconData get icon {
    switch (this) {
      case GameModeType.quickPlay:
        return Icons.flash_on_rounded;
      case GameModeType.timeChallenge:
        return Icons.timer_rounded;
      case GameModeType.levelMode:
        return Icons.stairs_rounded;
      case GameModeType.dailyChallenge:
        return Icons.today_rounded;
      case GameModeType.practiceMode:
        return Icons.self_improvement_rounded;
      case GameModeType.examMode:
        return Icons.assignment_turned_in_rounded;
      case GameModeType.brainBattle:
        return Icons.sports_mma_rounded;
      case GameModeType.mistakeChallenge:
        return Icons.replay_circle_filled_rounded;
    }
  }

  Color get color {
    switch (this) {
      case GameModeType.quickPlay:
        return const Color(0xFF2563EB);
      case GameModeType.timeChallenge:
        return const Color(0xFFEA580C);
      case GameModeType.levelMode:
        return const Color(0xFF7C3AED);
      case GameModeType.dailyChallenge:
        return const Color(0xFF0D9488);
      case GameModeType.practiceMode:
        return const Color(0xFF16A34A);
      case GameModeType.examMode:
        return const Color(0xFF4F46E5);
      case GameModeType.brainBattle:
        return const Color(0xFFDB2777);
      case GameModeType.mistakeChallenge:
        return const Color(0xFFD97706);
    }
  }

  bool get hasTimer {
    switch (this) {
      case GameModeType.timeChallenge:
      case GameModeType.examMode:
      case GameModeType.dailyChallenge:
      case GameModeType.brainBattle:
        return true;
      case GameModeType.quickPlay:
      case GameModeType.levelMode:
      case GameModeType.practiceMode:
      case GameModeType.mistakeChallenge:
        return false;
    }
  }

  int get questionCount {
    switch (this) {
      case GameModeType.quickPlay:
        return 10;
      case GameModeType.timeChallenge:
        return 10;
      case GameModeType.levelMode:
        return 8;
      case GameModeType.dailyChallenge:
        return 10;
      case GameModeType.practiceMode:
        return 15;
      case GameModeType.examMode:
        return 20;
      case GameModeType.brainBattle:
        return 10;
      case GameModeType.mistakeChallenge:
        return 10;
    }
  }
}

class LevelTierInfo {
  final String tierName;
  final DifficultyLevel difficulty;
  final Color color;

  const LevelTierInfo({
    required this.tierName,
    required this.difficulty,
    required this.color,
  });

  static LevelTierInfo forLevel(int level) {
    if (level <= 10) {
      return const LevelTierInfo(
        tierName: 'Beginner',
        difficulty: DifficultyLevel.easy,
        color: Color(0xFF16A34A),
      );
    } else if (level <= 25) {
      return const LevelTierInfo(
        tierName: 'Intermediate',
        difficulty: DifficultyLevel.medium,
        color: Color(0xFF2563EB),
      );
    } else if (level <= 50) {
      return const LevelTierInfo(
        tierName: 'Advanced',
        difficulty: DifficultyLevel.hard,
        color: Color(0xFF7C3AED),
      );
    } else {
      return const LevelTierInfo(
        tierName: 'Expert',
        difficulty: DifficultyLevel.hard,
        color: Color(0xFFEA580C),
      );
    }
  }
}
