import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reasoning_arena/reasoning_dashboard/reasoning_arena_dashboard.dart';
import 'package:reasoning_arena/reasoning_games/drag_drop_arena_screen.dart';
import 'package:reasoning_arena/reasoning_games/drag_drop_puzzle_bank.dart';
import 'package:reasoning_arena/reasoning_games/reasoning_game_screen.dart';
import 'package:reasoning_arena/reasoning_models/game_mode.dart';
import 'package:reasoning_arena/reasoning_models/game_session_result.dart';
import 'package:reasoning_arena/reasoning_models/reasoning_question.dart';
import 'package:reasoning_arena/reasoning_models/reasoning_topic.dart';
import 'package:reasoning_arena/reasoning_progress/reasoning_provider.dart';
import 'package:reasoning_arena/reasoning_progress/settings_screen.dart';
import 'package:reasoning_arena/reasoning_services/master_excel_service.dart';
import 'package:reasoning_arena/reasoning_services/reasoning_game_engine.dart';
import 'package:reasoning_arena/reasoning_services/reasoning_question_bank.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('All 70 topics exist and each topic has 20 valid bilingual questions (1400 total)', () {
    expect(ReasoningTopicsCatalog.allTopics.length, 70);
    for (final cat in ReasoningCategory.values) {
      expect(ReasoningTopicsCatalog.byCategory(cat).isNotEmpty, true);
    }

    final builtIn = ReasoningQuestionBank.builtInQuestions;
    expect(builtIn.length, 1400);

    final seenIds = <String>{};
    for (final q in builtIn) {
      expect(seenIds.add(q.id), true, reason: 'Duplicate question id ${q.id}');
      expect(q.options.length, 4, reason: 'Question ${q.id} must have 4 options');
      expect(
        q.options.toSet().length,
        4,
        reason: 'Question ${q.id} options must be distinct: ${q.options}',
      );
      expect(q.correctIndex >= 0 && q.correctIndex < 4, true);
      expect(q.question.isNotEmpty, true);
      expect(q.questionHi.isNotEmpty, true);
      expect(q.explanation.isNotEmpty, true);
      expect(q.shortcutTrick.isNotEmpty, true);
      expect(q.hint.isNotEmpty, true);
    }

    for (final topic in ReasoningTopicsCatalog.allTopics) {
      final topicCount = builtIn.where((q) => q.topicId == topic.id).length;
      expect(
        topicCount,
        20,
        reason: 'Topic ${topic.id} should have exactly 20 built-in questions',
      );
      final session = ReasoningQuestionBank.buildSessionQuestions(
        topicId: topic.id,
        availableDbQuestions: builtIn,
        targetCount: 20,
      );
      expect(session.length, 20);
    }
  });

  test('Game engine prioritizes accuracy and computes level tiers', () {
    expect(LevelTierInfo.forLevel(1).tierName, 'Beginner');
    expect(LevelTierInfo.forLevel(15).tierName, 'Intermediate');
    expect(LevelTierInfo.forLevel(35).tierName, 'Advanced');
    expect(LevelTierInfo.forLevel(55).tierName, 'Expert');

    final q = ReasoningQuestionBank.builtInQuestions.first;
    final accurateAttempts = List.generate(
      4,
      (_) => QuestionAttempt(
        question: q,
        selectedIndex: q.correctIndex,
        isSkipped: false,
        usedHint: false,
        timeSpentSeconds: 15,
      ),
    );

    final fastWrongAttempts = List.generate(
      4,
      (_) => QuestionAttempt(
        question: q,
        selectedIndex: (q.correctIndex + 1) % 4,
        isSkipped: false,
        usedHint: false,
        timeSpentSeconds: 2,
      ),
    );

    final accurateRes = ReasoningGameEngine.evaluateSession(
      topicId: q.topicId,
      topicTitle: 'Analogy',
      mode: GameModeType.quickPlay,
      level: 1,
      difficulty: DifficultyLevel.easy,
      attempts: accurateAttempts,
      totalTimeSeconds: 60,
      previousBestScore: 0,
      currentUnlockedLevel: 1,
    );

    final wrongRes = ReasoningGameEngine.evaluateSession(
      topicId: q.topicId,
      topicTitle: 'Analogy',
      mode: GameModeType.quickPlay,
      level: 1,
      difficulty: DifficultyLevel.easy,
      attempts: fastWrongAttempts,
      totalTimeSeconds: 8,
      previousBestScore: 0,
      currentUnlockedLevel: 1,
    );

    expect(accurateRes.accuracyPercent, 100);
    expect(accurateRes.unlockedNextLevel, true);
    expect(accurateRes.score > wrongRes.score, true);
    expect(accurateRes.xpEarned > wrongRes.xpEarned, true);
  });

  test('MasterExcelService parses CSV and maps topic names', () {
    const csv = 'Question ID,Topic,Subtopic,Question,Option A,Option B,Option C,Option D,Correct Answer,Difficulty\n'
        'q1,Syllogism,All+Some,All A are B,Yes,No,Maybe,None,A,Medium\n';
    final bytes = Uint8List.fromList(utf8.encode(csv));
    final parsed = MasterExcelService.parseBytes(bytes, 'sample.csv');

    expect(parsed.questions.length, 1);
    expect(parsed.questions.first.topicId, 'syllogism');
    expect(parsed.questions.first.correctIndex, 0);
    expect(parsed.questions.first.difficulty, DifficultyLevel.medium);
  });

  testWidgets('ReasoningArenaDashboard renders hero banner and sections', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final provider = ReasoningProvider();
    await provider.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider<ReasoningProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: ReasoningArenaDashboard(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reasoning Arena'), findsOneWidget);
    expect(find.text('Train Your Brain'), findsOneWidget);
    expect(find.text('All Reasoning Topics'), findsOneWidget);
  });

  testWidgets('Syllogism interactive game screen renders Venn Lab and validates answer', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final provider = ReasoningProvider();
    await provider.initialize();

    final sylTopic = ReasoningTopicsCatalog.findById('syllogism')!;
    final qs = provider.buildQuestionsForSession(
      topicId: 'syllogism',
      mode: GameModeType.quickPlay,
      difficulty: DifficultyLevel.easy,
      level: 1,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<ReasoningProvider>.value(
        value: provider,
        child: MaterialApp(
          home: ReasoningGameScreen(
            topic: sylTopic,
            mode: GameModeType.quickPlay,
            level: 1,
            difficulty: DifficultyLevel.easy,
            questions: qs,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 950));

    expect(find.text('Syllogism Venn Lab'), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);

    await tester.tap(find.text('A'));
    await tester.pump();
    await tester.tap(find.text('Submit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Solution & Explanation'), findsOneWidget);
  });

  test('DragDropPuzzleBank has 5 valid bilingual rounds for every game type', () {
    for (final type in DragDropGameType.values) {
      final rounds = DragDropPuzzleBank.roundsFor(type);
      expect(rounds.length, 5, reason: 'Expected 5 rounds for ${type.name}');
      for (final r in rounds) {
        expect(r.prompt.isNotEmpty, true);
        expect(r.promptHi.isNotEmpty, true);
        expect(r.hint.isNotEmpty, true);
        expect(r.explanation.isNotEmpty, true);
      }
    }
  });

  test('Provider persists profile, settings, bookmarks, and drag-drop rewards', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = ReasoningProvider();
    await provider.initialize();

    await provider.updateProfile(name: 'Gyan', avatarIdx: 3, exam: 'Banking');
    expect(provider.playerName, 'Gyan');
    expect(provider.avatarIndex, 3);
    expect(provider.targetExam, 'Banking');

    await provider.updateSettings(
      dailyGoal: 30,
      haptic: false,
      autoTrick: false,
      timerMult: 1.5,
      fontScale: 1.15,
    );
    expect(provider.dailyGoalQuestions, 30);
    expect(provider.hapticEnabled, false);
    expect(provider.autoShowTrick, false);
    expect(provider.timerMultiplier, 1.5);
    expect(provider.questionFontScale, 1.15);

    final firstQ = ReasoningQuestionBank.builtInQuestions.first;
    await provider.toggleBookmark(firstQ.id);
    expect(provider.isBookmarked(firstQ.id), true);
    expect(provider.bookmarkedQuestions.length, 1);

    await provider.completeDragDropGame(
      gameId: 'dd_rankSorter',
      totalRounds: 5,
      correctRounds: 4,
      timeSeconds: 45,
      xpEarned: 80,
      coinsEarned: 25,
    );
    expect(provider.totalXp, 80);
    expect(provider.coins, 75);
    expect(provider.todayQuestionsSolved, 5);

    await provider.resetAllProgress();
    expect(provider.totalXp, 0);
    expect(provider.bookmarkedIds.isEmpty, true);
  });

  testWidgets('Dashboard navigates to Drag & Drop, Profile, and Settings screens', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final provider = ReasoningProvider();
    await provider.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider<ReasoningProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: ReasoningArenaDashboard(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.touch_app_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Drag & Drop Reasoning Games'), findsOneWidget);
    expect(find.text('Rank & Sequence Sorter'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Daily Practice Goal'), findsOneWidget);
    expect(find.text('Category Mastery Breakdown'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Settings & Preferences'), findsOneWidget);
    expect(find.text('Haptic Feedback'), findsOneWidget);
  });

  testWidgets('DragDropArenaScreen allows placing items and checking Rank Sorter', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final provider = ReasoningProvider();
    await provider.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider<ReasoningProvider>.value(
        value: provider,
        child: const MaterialApp(
          home: DragDropArenaScreen(gameType: DragDropGameType.rankSorter),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Rank & Sequence Sorter'), findsOneWidget);
    expect(find.text('Check Answer'), findsOneWidget);

    // Place all 5 items in exact order via tap-to-slot
    final order = ['Seed', 'Plant', 'Tree', 'Flower', 'Fruit'];
    for (int i = 0; i < order.length; i++) {
      await tester.tap(find.text(order[i]));
      await tester.pump();
      await tester.tap(find.text('Drop item here').first);
      await tester.pump();
    }

    await tester.tap(find.text('Check Answer'));
    await tester.pump();
    expect(find.text('Perfect Match! +15 XP'), findsOneWidget);
  });
}
