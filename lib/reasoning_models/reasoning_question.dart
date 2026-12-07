import 'dart:convert';
import 'reasoning_topic.dart';

enum DifficultyLevel { easy, medium, hard }

extension DifficultyLevelExt on DifficultyLevel {
  String get label {
    switch (this) {
      case DifficultyLevel.easy:
        return 'Easy';
      case DifficultyLevel.medium:
        return 'Medium';
      case DifficultyLevel.hard:
        return 'Hard';
    }
  }

  String get labelHi {
    switch (this) {
      case DifficultyLevel.easy:
        return 'आसान';
      case DifficultyLevel.medium:
        return 'मध्यम';
      case DifficultyLevel.hard:
        return 'कठिन';
    }
  }

  int get baseXp {
    switch (this) {
      case DifficultyLevel.easy:
        return 15;
      case DifficultyLevel.medium:
        return 25;
      case DifficultyLevel.hard:
        return 40;
    }
  }

  static DifficultyLevel fromString(String value) {
    final v = value.trim().toLowerCase();
    if (v.contains('hard') || v.contains('expert') || v.contains('adv') || v == 'कठिन') {
      return DifficultyLevel.hard;
    }
    if (v.contains('med') || v.contains('inter') || v == 'मध्यम') {
      return DifficultyLevel.medium;
    }
    return DifficultyLevel.easy;
  }
}

enum AppLanguage { english, hindi, bilingual }

extension AppLanguageExt on AppLanguage {
  String get code {
    switch (this) {
      case AppLanguage.english:
        return 'en';
      case AppLanguage.hindi:
        return 'hi';
      case AppLanguage.bilingual:
        return 'bi';
    }
  }

  String get label {
    switch (this) {
      case AppLanguage.english:
        return 'EN';
      case AppLanguage.hindi:
        return 'हिंदी';
      case AppLanguage.bilingual:
        return 'EN+हिं';
    }
  }
}

class ReasoningQuestion {
  final String id;
  final String topicId;
  final String subtopic;
  final String question;
  final String questionHi;
  final List<String> options;
  final List<String> optionsHi;
  final int correctIndex;
  final String explanation;
  final String explanationHi;
  final String shortcutTrick;
  final String shortcutTrickHi;
  final DifficultyLevel difficulty;
  final String hint;
  final String hintHi;
  final Map<String, dynamic>? figureSpec;
  final int timeLimitSeconds;
  final String examCategory;
  final String language;
  final GameMechanic? mechanicOverride;
  final bool isImported;

  const ReasoningQuestion({
    required this.id,
    required this.topicId,
    required this.subtopic,
    required this.question,
    this.questionHi = '',
    required this.options,
    this.optionsHi = const [],
    required this.correctIndex,
    required this.explanation,
    this.explanationHi = '',
    this.shortcutTrick = '',
    this.shortcutTrickHi = '',
    this.difficulty = DifficultyLevel.medium,
    this.hint = '',
    this.hintHi = '',
    this.figureSpec,
    this.timeLimitSeconds = 45,
    this.examCategory = 'SSC',
    this.language = 'bilingual',
    this.mechanicOverride,
    this.isImported = false,
  });

  String get contentHash =>
      '${topicId.toLowerCase()}::${question.trim().toLowerCase()}::${options.join('|').toLowerCase()}';

  String localizedQuestion(AppLanguage lang) {
    if (lang == AppLanguage.hindi && questionHi.isNotEmpty) return questionHi;
    if (lang == AppLanguage.bilingual && questionHi.isNotEmpty && questionHi != question) {
      return '$question\n$questionHi';
    }
    return question;
  }

  List<String> localizedOptions(AppLanguage lang) {
    if (lang == AppLanguage.hindi && optionsHi.length == options.length) {
      return optionsHi;
    }
    if (lang == AppLanguage.bilingual && optionsHi.length == options.length) {
      return List.generate(
        options.length,
        (i) => optionsHi[i] == options[i] || optionsHi[i].isEmpty
            ? options[i]
            : '${options[i]} (${optionsHi[i]})',
      );
    }
    return options;
  }

  String localizedExplanation(AppLanguage lang) {
    if (lang == AppLanguage.hindi && explanationHi.isNotEmpty) return explanationHi;
    if (lang == AppLanguage.bilingual && explanationHi.isNotEmpty && explanationHi != explanation) {
      return '$explanation\n\nहिंदी: $explanationHi';
    }
    return explanation;
  }

  String localizedTrick(AppLanguage lang) {
    if (lang == AppLanguage.hindi && shortcutTrickHi.isNotEmpty) return shortcutTrickHi;
    return shortcutTrick.isNotEmpty ? shortcutTrick : shortcutTrickHi;
  }

  String localizedHint(AppLanguage lang) {
    if (lang == AppLanguage.hindi && hintHi.isNotEmpty) return hintHi;
    return hint.isNotEmpty ? hint : hintHi;
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'content_hash': contentHash,
      'topic_id': topicId,
      'subtopic': subtopic,
      'question': question,
      'question_hi': questionHi,
      'options_json': jsonEncode(options),
      'options_hi_json': jsonEncode(optionsHi),
      'correct_index': correctIndex,
      'explanation': explanation,
      'explanation_hi': explanationHi,
      'shortcut_trick': shortcutTrick,
      'shortcut_trick_hi': shortcutTrickHi,
      'difficulty': difficulty.name,
      'hint': hint,
      'hint_hi': hintHi,
      'figure_spec_json': figureSpec == null ? null : jsonEncode(figureSpec),
      'time_limit_seconds': timeLimitSeconds,
      'exam_category': examCategory,
      'language': language,
      'mechanic_override': mechanicOverride?.name,
      'is_imported': isImported ? 1 : 0,
    };
  }

  factory ReasoningQuestion.fromDbMap(Map<String, dynamic> map) {
    List<String> decodeList(dynamic raw) {
      if (raw is String && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) return decoded.map((e) => e.toString()).toList();
      }
      return [];
    }

    Map<String, dynamic>? decodeFigure(dynamic raw) {
      if (raw is String && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) return decoded;
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      }
      return null;
    }

    GameMechanic? parseMechanic(String? raw) {
      if (raw == null || raw.isEmpty) return null;
      for (final m in GameMechanic.values) {
        if (m.name == raw) return m;
      }
      return null;
    }

    return ReasoningQuestion(
      id: map['id']?.toString() ?? '',
      topicId: map['topic_id']?.toString() ?? 'analogy',
      subtopic: map['subtopic']?.toString() ?? 'General',
      question: map['question']?.toString() ?? '',
      questionHi: map['question_hi']?.toString() ?? '',
      options: decodeList(map['options_json']),
      optionsHi: decodeList(map['options_hi_json']),
      correctIndex: (map['correct_index'] as num?)?.toInt() ?? 0,
      explanation: map['explanation']?.toString() ?? '',
      explanationHi: map['explanation_hi']?.toString() ?? '',
      shortcutTrick: map['shortcut_trick']?.toString() ?? '',
      shortcutTrickHi: map['shortcut_trick_hi']?.toString() ?? '',
      difficulty: DifficultyLevelExt.fromString(map['difficulty']?.toString() ?? 'medium'),
      hint: map['hint']?.toString() ?? '',
      hintHi: map['hint_hi']?.toString() ?? '',
      figureSpec: decodeFigure(map['figure_spec_json']),
      timeLimitSeconds: (map['time_limit_seconds'] as num?)?.toInt() ?? 45,
      examCategory: map['exam_category']?.toString() ?? 'SSC',
      language: map['language']?.toString() ?? 'bilingual',
      mechanicOverride: parseMechanic(map['mechanic_override']?.toString()),
      isImported: (map['is_imported'] as num?)?.toInt() == 1,
    );
  }
}
