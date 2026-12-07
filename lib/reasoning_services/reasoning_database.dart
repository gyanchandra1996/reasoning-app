import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../reasoning_models/game_session_result.dart';
import '../reasoning_models/player_progress.dart';
import '../reasoning_models/reasoning_question.dart';
import 'reasoning_question_bank.dart';

class ReasoningDatabase {
  static final ReasoningDatabase instance = ReasoningDatabase._();
  ReasoningDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'reasoning_arena.db');
    _db = await openDatabase(
      fullPath,
      version: 2,
      onUpgrade: (db, oldVersion, newVersion) async {
        _db = db;
        await seedBuiltInQuestions();
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE questions (
            id TEXT PRIMARY KEY,
            content_hash TEXT UNIQUE,
            topic_id TEXT NOT NULL,
            subtopic TEXT NOT NULL,
            question TEXT NOT NULL,
            question_hi TEXT,
            options_json TEXT NOT NULL,
            options_hi_json TEXT,
            correct_index INTEGER NOT NULL,
            explanation TEXT,
            explanation_hi TEXT,
            shortcut_trick TEXT,
            shortcut_trick_hi TEXT,
            difficulty TEXT NOT NULL,
            hint TEXT,
            hint_hi TEXT,
            figure_spec_json TEXT,
            time_limit_seconds INTEGER NOT NULL DEFAULT 45,
            exam_category TEXT,
            language TEXT,
            mechanic_override TEXT,
            is_imported INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE topic_progress (
            topic_id TEXT PRIMARY KEY,
            unlocked_level INTEGER NOT NULL DEFAULT 1,
            completed_levels INTEGER NOT NULL DEFAULT 0,
            games_played INTEGER NOT NULL DEFAULT 0,
            total_questions INTEGER NOT NULL DEFAULT 0,
            correct_answers INTEGER NOT NULL DEFAULT 0,
            best_score INTEGER NOT NULL DEFAULT 0,
            xp_earned INTEGER NOT NULL DEFAULT 0,
            last_played TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE mistake_notebook (
            question_id TEXT PRIMARY KEY,
            topic_id TEXT NOT NULL,
            wrong_count INTEGER NOT NULL DEFAULT 1,
            selected_index INTEGER NOT NULL DEFAULT -1,
            last_attempted TEXT NOT NULL,
            mastered INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE game_sessions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            topic_id TEXT NOT NULL,
            mode TEXT NOT NULL,
            level INTEGER NOT NULL,
            difficulty TEXT NOT NULL,
            total_questions INTEGER NOT NULL,
            correct_count INTEGER NOT NULL,
            incorrect_count INTEGER NOT NULL,
            skipped_count INTEGER NOT NULL,
            time_seconds INTEGER NOT NULL,
            xp_earned INTEGER NOT NULL,
            coins_earned INTEGER NOT NULL,
            score INTEGER NOT NULL,
            completed_at TEXT NOT NULL
          )
        ''');
      },
    );
    await seedBuiltInQuestions();
    return _db!;
  }

  Future<void> seedBuiltInQuestions() async {
    final db = _db;
    if (db == null) return;
    final batch = db.batch();
    for (final q in ReasoningQuestionBank.builtInQuestions) {
      batch.insert(
        'questions',
        q.toDbMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<ReasoningQuestion>> getAllQuestions() async {
    final db = await database;
    final rows = await db.query('questions');
    return rows.map(ReasoningQuestion.fromDbMap).toList();
  }

  Future<int> insertImportedQuestions(List<ReasoningQuestion> items) async {
    if (items.isEmpty) return 0;
    final db = await database;
    int inserted = 0;
    for (final q in items) {
      final existing = await db.query(
        'questions',
        columns: ['id'],
        where: 'id = ? OR content_hash = ?',
        whereArgs: [q.id, q.contentHash],
        limit: 1,
      );
      if (existing.isEmpty) {
        await db.insert(
          'questions',
          q.toDbMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
        inserted++;
      }
    }
    return inserted;
  }

  Future<Map<String, TopicProgress>> getAllTopicProgress() async {
    final db = await database;
    final rows = await db.query('topic_progress');
    final map = <String, TopicProgress>{};
    for (final r in rows) {
      final tp = TopicProgress.fromDbMap(r);
      map[tp.topicId] = tp;
    }
    return map;
  }

  Future<void> upsertTopicProgress(TopicProgress progress) async {
    final db = await database;
    await db.insert(
      'topic_progress',
      progress.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<MistakeRecord>> getMistakes({bool includeMastered = false}) async {
    final db = await database;
    final rows = await db.query(
      'mistake_notebook',
      where: includeMastered ? null : 'mastered = 0',
      orderBy: 'last_attempted DESC',
    );
    return rows.map(MistakeRecord.fromDbMap).toList();
  }

  Future<void> recordMistake(String questionId, String topicId, int selectedIndex) async {
    final db = await database;
    final existing = await db.query(
      'mistake_notebook',
      where: 'question_id = ?',
      whereArgs: [questionId],
      limit: 1,
    );
    final now = DateTime.now().toIso8601String();
    if (existing.isEmpty) {
      await db.insert('mistake_notebook', {
        'question_id': questionId,
        'topic_id': topicId,
        'wrong_count': 1,
        'selected_index': selectedIndex,
        'last_attempted': now,
        'mastered': 0,
      });
    } else {
      final count = (existing.first['wrong_count'] as num?)?.toInt() ?? 1;
      await db.update(
        'mistake_notebook',
        {
          'wrong_count': count + 1,
          'selected_index': selectedIndex,
          'last_attempted': now,
          'mastered': 0,
        },
        where: 'question_id = ?',
        whereArgs: [questionId],
      );
    }
  }

  Future<void> markMistakeMastered(String questionId) async {
    final db = await database;
    await db.update(
      'mistake_notebook',
      {'mastered': 1},
      where: 'question_id = ?',
      whereArgs: [questionId],
    );
  }

  Future<void> deleteMistake(String questionId) async {
    final db = await database;
    await db.delete(
      'mistake_notebook',
      where: 'question_id = ?',
      whereArgs: [questionId],
    );
  }

  Future<void> recordGameSession(GameSessionResult result) async {
    final db = await database;
    await db.insert('game_sessions', {
      'topic_id': result.topicId,
      'mode': result.mode.name,
      'level': result.level,
      'difficulty': result.difficulty.name,
      'total_questions': result.totalQuestions,
      'correct_count': result.correctCount,
      'incorrect_count': result.incorrectCount,
      'skipped_count': result.skippedCount,
      'time_seconds': result.totalTimeSeconds,
      'xp_earned': result.xpEarned,
      'coins_earned': result.coinsEarned,
      'score': result.score,
      'completed_at': result.completedAt.toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getRecentSessions({int limit = 20}) async {
    final db = await database;
    return db.query('game_sessions', orderBy: 'completed_at DESC', limit: limit);
  }

  Future<int> clearImportedQuestions() async {
    final db = await database;
    return db.delete('questions', where: 'is_imported = 1');
  }

  Future<void> resetUserProgress() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('topic_progress');
      await txn.delete('mistake_notebook');
      await txn.delete('game_sessions');
    });
  }
}
