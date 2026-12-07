import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../reasoning_models/game_mode.dart';
import '../reasoning_models/game_session_result.dart';
import '../reasoning_models/player_progress.dart';
import '../reasoning_models/reasoning_question.dart';
import '../reasoning_models/reasoning_topic.dart';
import '../reasoning_services/reasoning_database.dart';
import '../reasoning_services/reasoning_game_engine.dart';
import '../reasoning_services/reasoning_question_bank.dart';

class ReasoningProvider extends ChangeNotifier {
  bool isLoading = true;
  String? errorMessage;

  String playerName = 'Aspirant';
  int totalXp = 0;
  int coins = 50;
  int dailyStreak = 1;
  int totalGamesPlayed = 0;
  int totalQuestionsSolved = 0;
  int totalCorrectAnswers = 0;
  int masteredMistakesCount = 0;
  bool dailyChallengeDoneToday = false;

  AppLanguage language = AppLanguage.bilingual;
  String searchQuery = '';
  ReasoningCategory? selectedCategory;
  DifficultyLevel? selectedDifficulty;

  List<ReasoningQuestion> _allQuestions = [];
  Map<String, TopicProgress> _topicProgress = {};
  List<MistakeRecord> _mistakes = [];
  List<ContinuePlayingItem> _continuePlaying = [];

  List<ReasoningQuestion> get allQuestions => _allQuestions;
  Map<String, TopicProgress> get topicProgressMap => _topicProgress;
  List<MistakeRecord> get mistakes => _mistakes;
  List<ContinuePlayingItem> get continuePlaying => _continuePlaying;

  int get playerLevel => (totalXp ~/ 250) + 1;
  double get levelProgressPercent => ((totalXp % 250) / 250.0).clamp(0.0, 1.0);
  int get xpToNextLevel => 250 - (totalXp % 250);

  double get overallAccuracy =>
      totalQuestionsSolved == 0 ? 0 : (totalCorrectAnswers / totalQuestionsSolved) * 100.0;

  int get totalCompletedLevels =>
      _topicProgress.values.fold<int>(0, (sum, p) => sum + p.completedLevels);

  List<AchievementBadge> get achievements => ReasoningGameEngine.computeAchievements(
        totalGames: totalGamesPlayed,
        totalXp: totalXp,
        streak: dailyStreak,
        overallAccuracy: overallAccuracy,
        completedLevels: totalCompletedLevels,
        masteredMistakes: masteredMistakesCount,
      );

  List<LeaderboardEntry> get leaderboard => ReasoningGameEngine.buildWeeklyLeaderboard(
        userName: playerName,
        userXp: totalXp,
        userAccuracy: overallAccuracy,
        userStreak: dailyStreak,
      );

  List<ReasoningTopic> get filteredTopics {
    return ReasoningTopicsCatalog.allTopics.where((t) {
      if (selectedCategory != null && t.category != selectedCategory) return false;
      if (searchQuery.trim().isNotEmpty) {
        final q = searchQuery.trim().toLowerCase();
        final matches = t.title.toLowerCase().contains(q) ||
            t.titleHi.toLowerCase().contains(q) ||
            t.subtitle.toLowerCase().contains(q) ||
            t.category.title.toLowerCase().contains(q);
        if (!matches) return false;
      }
      if (selectedDifficulty != null) {
        final hasDiff = _allQuestions.any(
          (qu) => qu.topicId == t.id && qu.difficulty == selectedDifficulty,
        );
        // Allow procedural topics to appear for any difficulty
        if (!hasDiff && _allQuestions.any((qu) => qu.topicId == t.id)) {
          return true;
        }
      }
      return true;
    }).toList();
  }

  TopicProgress progressFor(String topicId) =>
      _topicProgress[topicId] ?? TopicProgress(topicId: topicId);

  ReasoningTopic get dailyChallengeTopic {
    final now = DateTime.now();
    final daySeed = now.year * 1000 + now.month * 40 + now.day;
    final list = ReasoningTopicsCatalog.popularTopics;
    return list[daySeed % list.length];
  }

  Future<void> initialize() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      playerName = prefs.getString('ra_player_name') ?? 'Aspirant';
      totalXp = prefs.getInt('ra_total_xp') ?? 0;
      coins = prefs.getInt('ra_coins') ?? 50;
      dailyStreak = prefs.getInt('ra_streak') ?? 1;
      totalGamesPlayed = prefs.getInt('ra_games_played') ?? 0;
      totalQuestionsSolved = prefs.getInt('ra_questions_solved') ?? 0;
      totalCorrectAnswers = prefs.getInt('ra_correct_answers') ?? 0;
      masteredMistakesCount = prefs.getInt('ra_mastered_mistakes') ?? 0;

      final langCode = prefs.getString('ra_language') ?? 'bi';
      language = AppLanguage.values.firstWhere(
        (l) => l.code == langCode,
        orElse: () => AppLanguage.bilingual,
      );

      final todayStr = _todayKey();
      final lastActive = prefs.getString('ra_last_active');
      if (lastActive != null && lastActive != todayStr) {
        final lastDate = DateTime.tryParse(lastActive);
        final todayDate = DateTime.tryParse(todayStr);
        if (lastDate != null && todayDate != null) {
          final diff = todayDate.difference(lastDate).inDays;
          if (diff == 1) {
            dailyStreak += 1;
          } else if (diff > 1) {
            dailyStreak = 1;
          }
        }
      }
      await prefs.setString('ra_last_active', todayStr);
      await prefs.setInt('ra_streak', dailyStreak);

      dailyChallengeDoneToday = prefs.getString('ra_daily_done') == todayStr;

      final contRaw = prefs.getString('ra_continue_playing');
      if (contRaw != null && contRaw.isNotEmpty) {
        final decoded = jsonDecode(contRaw) as List;
        _continuePlaying = decoded.map((e) {
          final m = e as Map<String, dynamic>;
          return ContinuePlayingItem(
            topicId: m['topicId']?.toString() ?? 'analogy',
            mode: GameModeType.values.firstWhere(
              (gm) => gm.name == m['mode'],
              orElse: () => GameModeType.quickPlay,
            ),
            level: (m['level'] as num?)?.toInt() ?? 1,
            difficulty: DifficultyLevelExt.fromString(m['difficulty']?.toString() ?? 'easy'),
            timestamp: DateTime.tryParse(m['ts']?.toString() ?? '') ?? DateTime.now(),
          );
        }).toList();
      }

      _allQuestions = await ReasoningDatabase.instance.getAllQuestions();
      _topicProgress = await ReasoningDatabase.instance.getAllTopicProgress();
      _mistakes = await ReasoningDatabase.instance.getMistakes();
    } catch (e) {
      if (!e.toString().contains('MissingPluginException')) {
        errorMessage = 'Could not load Arena data: $e';
      }
      _allQuestions = ReasoningQuestionBank.builtInQuestions;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void setCategory(ReasoningCategory? category) {
    selectedCategory = category;
    notifyListeners();
  }

  void setDifficulty(DifficultyLevel? diff) {
    selectedDifficulty = diff;
    notifyListeners();
  }

  Future<void> cycleLanguage() async {
    final nextIdx = (language.index + 1) % AppLanguage.values.length;
    language = AppLanguage.values[nextIdx];
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ra_language', language.code);
  }

  List<ReasoningQuestion> buildQuestionsForSession({
    required String topicId,
    required GameModeType mode,
    required DifficultyLevel difficulty,
    required int level,
  }) {
    if (mode == GameModeType.mistakeChallenge) {
      final mistakeIds = _mistakes.map((m) => m.questionId).toSet();
      final topicMistakes = _allQuestions
          .where((q) => mistakeIds.contains(q.id) && (topicId == 'all_mistakes' || q.topicId == topicId))
          .toList();
      if (topicMistakes.isNotEmpty) {
        return topicMistakes.take(mode.questionCount).toList();
      }
    }

    final now = DateTime.now();
    final seed = mode == GameModeType.dailyChallenge
        ? (now.year * 10000 + now.month * 100 + now.day)
        : (topicId.hashCode + level * 101 + now.millisecond);

    return ReasoningQuestionBank.buildSessionQuestions(
      topicId: topicId,
      availableDbQuestions: _allQuestions,
      targetCount: mode.questionCount,
      difficultyFilter: mode == GameModeType.levelMode
          ? LevelTierInfo.forLevel(level).difficulty
          : difficulty,
      seed: seed,
    );
  }

  Future<GameSessionResult> completeSession({
    required String topicId,
    required GameModeType mode,
    required int level,
    required DifficultyLevel difficulty,
    required List<QuestionAttempt> attempts,
    required int totalTimeSeconds,
  }) async {
    final topic = ReasoningTopicsCatalog.findById(topicId);
    final prevProgress = progressFor(topicId);

    final result = ReasoningGameEngine.evaluateSession(
      topicId: topicId,
      topicTitle: topic?.title ?? 'Reasoning Challenge',
      mode: mode,
      level: level,
      difficulty: difficulty,
      attempts: attempts,
      totalTimeSeconds: totalTimeSeconds,
      previousBestScore: prevProgress.bestScore,
      currentUnlockedLevel: prevProgress.unlockedLevel,
    );

    // Update totals
    totalXp += result.xpEarned;
    coins += result.coinsEarned;
    totalGamesPlayed += 1;
    totalQuestionsSolved += result.totalQuestions;
    totalCorrectAnswers += result.correctCount;

    // Update mistakes
    for (final a in attempts) {
      if (!a.isSkipped && !a.isCorrect) {
        await ReasoningDatabase.instance.recordMistake(
          a.question.id,
          a.question.topicId,
          a.selectedIndex ?? -1,
        );
      } else if (a.isCorrect && _mistakes.any((m) => m.questionId == a.question.id)) {
        await ReasoningDatabase.instance.markMistakeMastered(a.question.id);
        masteredMistakesCount += 1;
      }
    }

    // Update TopicProgress
    final nextUnlocked = result.unlockedNextLevel
        ? (prevProgress.unlockedLevel + 1)
        : prevProgress.unlockedLevel;
    final nextCompleted = (result.accuracyPercent >= 60 && level > prevProgress.completedLevels)
        ? level
        : prevProgress.completedLevels;

    final updatedTopicProgress = TopicProgress(
      topicId: topicId,
      unlockedLevel: nextUnlocked,
      completedLevels: nextCompleted,
      gamesPlayed: prevProgress.gamesPlayed + 1,
      totalQuestions: prevProgress.totalQuestions + result.totalQuestions,
      correctAnswers: prevProgress.correctAnswers + result.correctCount,
      bestScore: result.score > prevProgress.bestScore ? result.score : prevProgress.bestScore,
      xpEarned: prevProgress.xpEarned + result.xpEarned,
      lastPlayed: DateTime.now(),
    );

    await ReasoningDatabase.instance.upsertTopicProgress(updatedTopicProgress);
    await ReasoningDatabase.instance.recordGameSession(result);
    _topicProgress[topicId] = updatedTopicProgress;
    _mistakes = await ReasoningDatabase.instance.getMistakes();

    // Update Continue Playing
    _continuePlaying.removeWhere((c) => c.topicId == topicId);
    _continuePlaying.insert(
      0,
      ContinuePlayingItem(
        topicId: topicId,
        mode: mode,
        level: result.recommendedNextLevel,
        difficulty: difficulty,
        timestamp: DateTime.now(),
      ),
    );
    if (_continuePlaying.length > 5) {
      _continuePlaying = _continuePlaying.take(5).toList();
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('ra_total_xp', totalXp);
    await prefs.setInt('ra_coins', coins);
    await prefs.setInt('ra_games_played', totalGamesPlayed);
    await prefs.setInt('ra_questions_solved', totalQuestionsSolved);
    await prefs.setInt('ra_correct_answers', totalCorrectAnswers);
    await prefs.setInt('ra_mastered_mistakes', masteredMistakesCount);
    if (mode == GameModeType.dailyChallenge) {
      dailyChallengeDoneToday = true;
      await prefs.setString('ra_daily_done', _todayKey());
    }
    await prefs.setString(
      'ra_continue_playing',
      jsonEncode(
        _continuePlaying
            .map((c) => {
                  'topicId': c.topicId,
                  'mode': c.mode.name,
                  'level': c.level,
                  'difficulty': c.difficulty.name,
                  'ts': c.timestamp.toIso8601String(),
                })
            .toList(),
      ),
    );

    notifyListeners();
    return result;
  }

  Future<int> importExcelQuestions(List<ReasoningQuestion> parsed) async {
    final inserted = await ReasoningDatabase.instance.insertImportedQuestions(parsed);
    _allQuestions = await ReasoningDatabase.instance.getAllQuestions();
    notifyListeners();
    return inserted;
  }

  Future<void> markMistakeReviewed(String questionId) async {
    await ReasoningDatabase.instance.markMistakeMastered(questionId);
    masteredMistakesCount += 1;
    _mistakes = await ReasoningDatabase.instance.getMistakes();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('ra_mastered_mistakes', masteredMistakesCount);
    notifyListeners();
  }

  Future<void> updatePlayerName(String name) async {
    if (name.trim().isEmpty) return;
    playerName = name.trim();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ra_player_name', playerName);
  }

  ReasoningQuestion? findQuestionById(String id) {
    for (final q in _allQuestions) {
      if (q.id == id) return q;
    }
    return null;
  }

  String _todayKey() {
    final n = DateTime.now();
    return '${n.year.toString().padLeft(4, '0')}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }
}
