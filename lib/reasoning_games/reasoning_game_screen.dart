import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../reasoning_models/game_mode.dart';
import '../reasoning_models/game_session_result.dart';
import '../reasoning_models/reasoning_question.dart';
import '../reasoning_models/reasoning_topic.dart';
import '../reasoning_progress/reasoning_provider.dart';
import '../reasoning_results/reasoning_result_screen.dart';
import '../reasoning_widgets/arena_theme.dart';
import 'game_mechanic_stage.dart';

class ReasoningGameScreen extends StatefulWidget {
  final ReasoningTopic topic;
  final GameModeType mode;
  final int level;
  final DifficultyLevel difficulty;
  final List<ReasoningQuestion> questions;

  const ReasoningGameScreen({
    super.key,
    required this.topic,
    required this.mode,
    required this.level,
    required this.difficulty,
    required this.questions,
  });

  @override
  State<ReasoningGameScreen> createState() => _ReasoningGameScreenState();
}

class _ReasoningGameScreenState extends State<ReasoningGameScreen> {
  int _index = 0;
  int? _selectedOption;
  bool _submitted = false;
  bool _showHint = false;
  int _combo = 0;
  int _questionSeconds = 0;
  int _totalElapsedSeconds = 0;
  int _remainingCountdown = 0;
  Timer? _timer;
  final List<QuestionAttempt> _attempts = [];

  ReasoningQuestion get _current => widget.questions[_index];

  @override
  void initState() {
    super.initState();
    final mult = context.read<ReasoningProvider>().timerMultiplier;
    _remainingCountdown = (_current.timeLimitSeconds * mult).round().clamp(10, 300);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _submitted) return;
      setState(() {
        _questionSeconds++;
        _totalElapsedSeconds++;
        if (widget.mode.hasTimer) {
          if (_remainingCountdown > 0) {
            _remainingCountdown--;
          } else {
            _skipQuestion();
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _selectOption(int idx) {
    if (_submitted) return;
    if (context.read<ReasoningProvider>().hapticEnabled) {
      HapticFeedback.selectionClick();
    }
    setState(() => _selectedOption = idx);
  }

  void _submitAnswer() {
    if (_selectedOption == null || _submitted) return;
    final correct = _selectedOption == _current.correctIndex;
    if (context.read<ReasoningProvider>().hapticEnabled) {
      if (correct) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.mediumImpact();
      }
    }
    setState(() {
      _submitted = true;
      _combo = correct ? _combo + 1 : 0;
      _attempts.add(
        QuestionAttempt(
          question: _current,
          selectedIndex: _selectedOption,
          isSkipped: false,
          usedHint: _showHint,
          timeSpentSeconds: _questionSeconds,
        ),
      );
    });
  }

  void _skipQuestion() {
    if (_submitted) return;
    if (context.read<ReasoningProvider>().hapticEnabled) {
      HapticFeedback.selectionClick();
    }
    _attempts.add(
      QuestionAttempt(
        question: _current,
        selectedIndex: null,
        isSkipped: true,
        usedHint: _showHint,
        timeSpentSeconds: _questionSeconds,
      ),
    );
    _advanceOrFinish();
  }

  Future<void> _advanceOrFinish() async {
    if (_index + 1 < widget.questions.length) {
      final mult = context.read<ReasoningProvider>().timerMultiplier;
      setState(() {
        _index++;
        _selectedOption = null;
        _submitted = false;
        _showHint = false;
        _questionSeconds = 0;
        _remainingCountdown = (_current.timeLimitSeconds * mult).round().clamp(10, 300);
      });
    } else {
      _timer?.cancel();
      final provider = Provider.of<ReasoningProvider>(context, listen: false);
      final result = await provider.completeSession(
        topicId: widget.topic.id,
        mode: widget.mode,
        level: widget.level,
        difficulty: widget.difficulty,
        attempts: _attempts,
        totalTimeSeconds: _totalElapsedSeconds,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ReasoningResultScreen(
            topic: widget.topic,
            result: result,
          ),
        ),
      );
    }
  }

  void _onCipherTyped(String typed) {
    if (_submitted || typed.isEmpty) return;
    final opts = _current.options;
    for (int i = 0; i < opts.length; i++) {
      if (opts[i].trim().toUpperCase() == typed.trim().toUpperCase()) {
        setState(() => _selectedOption = i);
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.topic.title)),
        body: const Center(
          child: Text('No questions available for this filter.'),
        ),
      );
    }

    final provider = context.watch<ReasoningProvider>();
    final lang = provider.language;
    final qText = _current.localizedQuestion(lang);
    final opts = _current.localizedOptions(lang);
    final hintText = _current.localizedHint(lang);
    final expText = _current.localizedExplanation(lang);
    final trickText = _current.localizedTrick(lang);
    final progress = (_index + 1) / widget.questions.length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.topic.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              '${widget.mode.title} • Lv ${widget.level} • ${_current.examCategory}',
              style: const TextStyle(fontSize: 11.5, color: ArenaTheme.textMuted),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: provider.isBookmarked(_current.id) ? 'Remove Bookmark' : 'Bookmark Question',
            onPressed: () => provider.toggleBookmark(_current.id),
            icon: Icon(
              provider.isBookmarked(_current.id)
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: provider.isBookmarked(_current.id)
                  ? ArenaTheme.primaryPurple
                  : null,
            ),
          ),
          IconButton(
            tooltip: 'Switch Language',
            onPressed: provider.cycleLanguage,
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: ArenaTheme.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                lang.label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: ArenaTheme.primaryBlue,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress + Timer + Combo Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        'Q ${_index + 1} / ${widget.questions.length}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: widget.topic.category.lightBgColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _current.difficulty.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: widget.topic.category.primaryColor,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (_combo >= 2)
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: ArenaTheme.accentOrange.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '🔥 Combo x$_combo',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: ArenaTheme.accentOrange,
                            ),
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: widget.mode.hasTimer && _remainingCountdown <= 10
                              ? ArenaTheme.error.withOpacity(0.12)
                              : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.timer_rounded,
                              size: 14,
                              color: widget.mode.hasTimer && _remainingCountdown <= 10
                                  ? ArenaTheme.error
                                  : ArenaTheme.primaryBlue,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.mode.hasTimer
                                  ? '${_remainingCountdown}s'
                                  : '${_questionSeconds}s',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: widget.mode.hasTimer && _remainingCountdown <= 10
                                    ? ArenaTheme.error
                                    : ArenaTheme.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        widget.topic.category.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Main Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Question Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: ArenaTheme.borderLight),
                        boxShadow: ArenaTheme.cardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _current.subtopic,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: widget.topic.category.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            qText,
                            style: TextStyle(
                              fontSize: 15.5 * provider.questionFontScale,
                              height: 1.4,
                              fontWeight: FontWeight.w700,
                              color: ArenaTheme.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Interactive Mechanic Stage
                    GameMechanicStage(
                      question: _current,
                      topic: widget.topic,
                      showHint: _showHint,
                      isSubmitted: _submitted,
                      onCipherTyped: _onCipherTyped,
                    ),
                    if (hintText.isNotEmpty && _showHint) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.lightbulb_rounded, color: ArenaTheme.warning, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Hint: $hintText',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF92400E),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    // Options
                    ...List.generate(opts.length, (i) {
                      final isSelected = _selectedOption == i;
                      final isCorrectOpt = _current.correctIndex == i;
                      Color bg = Colors.white;
                      Color border = ArenaTheme.borderLight;
                      Color textCol = ArenaTheme.textDark;

                      if (_submitted) {
                        if (isCorrectOpt) {
                          bg = ArenaTheme.success.withOpacity(0.1);
                          border = ArenaTheme.success;
                          textCol = ArenaTheme.success;
                        } else if (isSelected) {
                          bg = ArenaTheme.error.withOpacity(0.1);
                          border = ArenaTheme.error;
                          textCol = ArenaTheme.error;
                        }
                      } else if (isSelected) {
                        bg = ArenaTheme.primaryBlue.withOpacity(0.08);
                        border = ArenaTheme.primaryBlue;
                        textCol = ArenaTheme.primaryBlue;
                      }

                      const badges = ['A', 'B', 'C', 'D'];
                      return GestureDetector(
                        onTap: () => _selectOption(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: border, width: isSelected || (_submitted && isCorrectOpt) ? 1.8 : 1),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: border == ArenaTheme.borderLight
                                      ? const Color(0xFFF1F5F9)
                                      : border,
                                ),
                                child: Text(
                                  badges[i % 4],
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: border == ArenaTheme.borderLight
                                        ? ArenaTheme.textDark
                                        : Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  opts[i],
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: textCol,
                                  ),
                                ),
                              ),
                              if (_submitted && isCorrectOpt)
                                const Icon(Icons.check_circle_rounded, color: ArenaTheme.success),
                              if (_submitted && isSelected && !isCorrectOpt)
                                const Icon(Icons.cancel_rounded, color: ArenaTheme.error),
                            ],
                          ),
                        ),
                      );
                    }),
                    // Explanation + Shortcut Trick after submit
                    if (_submitted) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFBBF7D0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Solution & Explanation',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: ArenaTheme.success,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              expText,
                              style: const TextStyle(fontSize: 13, height: 1.4),
                            ),
                            if (trickText.isNotEmpty && provider.autoShowTrick) ...[
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '⚡ Shortcut Trick: $trickText',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: ArenaTheme.primaryPurple,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Bottom Action Bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: ArenaTheme.borderLight)),
              ),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _submitted || hintText.isEmpty
                        ? null
                        : () => setState(() => _showHint = true),
                    icon: const Icon(Icons.lightbulb_outline_rounded, size: 17),
                    label: const Text('Hint'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: _submitted ? null : _skipQuestion,
                    child: const Text('Skip'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _submitted
                          ? _advanceOrFinish
                          : (_selectedOption != null ? _submitAnswer : null),
                      icon: Icon(
                        _submitted
                            ? (_index + 1 < widget.questions.length
                                ? Icons.arrow_forward_rounded
                                : Icons.emoji_events_rounded)
                            : Icons.check_rounded,
                      ),
                      label: Text(
                        _submitted
                            ? (_index + 1 < widget.questions.length ? 'Next' : 'See Results')
                            : 'Submit',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
