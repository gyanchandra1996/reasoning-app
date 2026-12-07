import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../reasoning_models/reasoning_question.dart';
import '../reasoning_progress/reasoning_provider.dart';
import '../reasoning_widgets/arena_theme.dart';
import 'drag_drop_puzzle_bank.dart';

class DragDropArenaScreen extends StatefulWidget {
  final DragDropGameType gameType;

  const DragDropArenaScreen({super.key, required this.gameType});

  @override
  State<DragDropArenaScreen> createState() => _DragDropArenaScreenState();
}

class _DragDropArenaScreenState extends State<DragDropArenaScreen> {
  late final List<DragDropRound> _rounds;
  int _roundIndex = 0;
  int _correctRounds = 0;
  int _combo = 0;
  int _elapsedSeconds = 0;
  Timer? _timer;

  bool _submitted = false;
  bool _roundCorrect = false;
  bool _showHint = false;
  bool _finished = false;
  String? _selectedTapItem;

  // State per game type
  late List<String?> _rankSlots;
  late List<String> _shuffledPool;
  late Map<String, String?> _bucketAssignments; // item -> bucketName
  late List<String?> _operatorSlots;
  late Map<String, String?> _pairAssignments; // leftKey -> rightValue

  DragDropRound get _current => _rounds[_roundIndex];

  @override
  void initState() {
    super.initState();
    _rounds = List<DragDropRound>.from(DragDropPuzzleBank.roundsFor(widget.gameType));
    _initRoundState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_finished) {
        setState(() => _elapsedSeconds++);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _initRoundState() {
    _submitted = false;
    _roundCorrect = false;
    _showHint = false;
    _selectedTapItem = null;

    final r = _current;
    final rng = Random(r.id.hashCode + _roundIndex * 17);

    switch (r.type) {
      case DragDropGameType.rankSorter:
        _rankSlots = List<String?>.filled(r.orderedItems.length, null);
        _shuffledPool = List<String>.from(r.orderedItems)..shuffle(rng);
        _bucketAssignments = {};
        _operatorSlots = [];
        _pairAssignments = {};
        break;
      case DragDropGameType.categoryBuckets:
        _rankSlots = [];
        _shuffledPool = r.itemToBucket.keys.toList()..shuffle(rng);
        _bucketAssignments = {for (final k in _shuffledPool) k: null};
        _operatorSlots = [];
        _pairAssignments = {};
        break;
      case DragDropGameType.equationBuilder:
        _rankSlots = [];
        _shuffledPool = const ['+', '-', '×', '÷'];
        _bucketAssignments = {};
        _operatorSlots = List<String?>.filled(max(0, r.numbers.length - 1), null);
        _pairAssignments = {};
        break;
      case DragDropGameType.pairMatcher:
        _rankSlots = [];
        _shuffledPool = r.pairs.values.toList()..shuffle(rng);
        _bucketAssignments = {};
        _operatorSlots = [];
        _pairAssignments = {for (final k in r.pairs.keys) k: null};
        break;
    }
  }

  void _haptic(ReasoningProvider provider, {bool heavy = false}) {
    if (!provider.hapticEnabled) return;
    if (heavy) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  bool get _canSubmit {
    switch (_current.type) {
      case DragDropGameType.rankSorter:
        return !_rankSlots.any((s) => s == null);
      case DragDropGameType.categoryBuckets:
        return !_bucketAssignments.values.any((v) => v == null);
      case DragDropGameType.equationBuilder:
        return !_operatorSlots.any((s) => s == null);
      case DragDropGameType.pairMatcher:
        return !_pairAssignments.values.any((v) => v == null);
    }
  }

  double? _evaluateBodmas(List<int> nums, List<String?> ops) {
    if (nums.isEmpty || ops.any((o) => o == null)) return null;
    final values = nums.map((e) => e.toDouble()).toList();
    final operators = ops.map((e) => e!).toList();

    // First pass: × and ÷ left-to-right
    int i = 0;
    while (i < operators.length) {
      final op = operators[i];
      if (op == '×' || op == '÷') {
        final a = values[i];
        final b = values[i + 1];
        if (op == '÷' && b == 0) return null;
        final res = op == '×' ? a * b : a / b;
        values[i] = res;
        values.removeAt(i + 1);
        operators.removeAt(i);
      } else {
        i++;
      }
    }

    // Second pass: + and - left-to-right
    double total = values.first;
    for (int j = 0; j < operators.length; j++) {
      if (operators[j] == '+') {
        total += values[j + 1];
      } else {
        total -= values[j + 1];
      }
    }
    return total;
  }

  void _checkRound(ReasoningProvider provider) {
    if (!_canSubmit || _submitted) return;
    bool ok = false;
    switch (_current.type) {
      case DragDropGameType.rankSorter:
        ok = true;
        for (int i = 0; i < _current.orderedItems.length; i++) {
          if (_rankSlots[i] != _current.orderedItems[i]) {
            ok = false;
            break;
          }
        }
        break;
      case DragDropGameType.categoryBuckets:
        ok = true;
        for (final entry in _current.itemToBucket.entries) {
          if (_bucketAssignments[entry.key] != entry.value) {
            ok = false;
            break;
          }
        }
        break;
      case DragDropGameType.equationBuilder:
        final val = _evaluateBodmas(_current.numbers, _operatorSlots);
        ok = val != null && (val - _current.targetValue).abs() < 1e-6;
        break;
      case DragDropGameType.pairMatcher:
        ok = true;
        for (final entry in _current.pairs.entries) {
          if (_pairAssignments[entry.key] != entry.value) {
            ok = false;
            break;
          }
        }
        break;
    }

    _haptic(provider, heavy: true);
    setState(() {
      _submitted = true;
      _roundCorrect = ok;
      if (ok) {
        _correctRounds++;
        _combo++;
      } else {
        _combo = 0;
      }
    });
  }

  Future<void> _nextOrFinish(ReasoningProvider provider) async {
    if (_roundIndex + 1 < _rounds.length) {
      setState(() {
        _roundIndex++;
        _initRoundState();
      });
      return;
    }

    _timer?.cancel();
    final xp = _correctRounds * 15 + (_correctRounds >= 4 ? 20 : 5);
    final coins = _correctRounds * 5 + 5;
    await provider.completeDragDropGame(
      gameId: widget.gameType.id,
      totalRounds: _rounds.length,
      correctRounds: _correctRounds,
      timeSeconds: _elapsedSeconds,
      xpEarned: xp,
      coinsEarned: coins,
    );
    if (!mounted) return;
    setState(() => _finished = true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReasoningProvider>();
    final lang = provider.language;

    if (_finished) {
      return _buildCompletionScreen(provider);
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang == AppLanguage.hindi ? widget.gameType.titleHi : widget.gameType.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              'Drag & Drop Arena • Round ${_roundIndex + 1} / ${_rounds.length}',
              style: const TextStyle(fontSize: 11.5, color: ArenaTheme.textMuted),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Reset Round',
            onPressed: _submitted
                ? null
                : () => setState(() {
                      _initRoundState();
                    }),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress & Timer Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: widget.gameType.color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Round ${_roundIndex + 1}/${_rounds.length}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: widget.gameType.color,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (_combo >= 2)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: ArenaTheme.accentOrange.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '🔥 x$_combo',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: ArenaTheme.accentOrange,
                            ),
                          ),
                        ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.timer_rounded, size: 14, color: ArenaTheme.primaryBlue),
                            const SizedBox(width: 4),
                            Text(
                              '${_elapsedSeconds}s',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: ArenaTheme.primaryBlue,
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
                      value: (_roundIndex + 1) / _rounds.length,
                      minHeight: 7,
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor: AlwaysStoppedAnimation<Color>(widget.gameType.color),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Prompt Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: ArenaTheme.borderLight),
                        boxShadow: ArenaTheme.cardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.touch_app_rounded, size: 16, color: widget.gameType.color),
                              const SizedBox(width: 6),
                              Text(
                                'Drag & Drop (or tap chip then slot)',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: widget.gameType.color,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _current.localizedPrompt(lang),
                            style: TextStyle(
                              fontSize: 15 * provider.questionFontScale,
                              fontWeight: FontWeight.w700,
                              height: 1.38,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildInteractiveStage(provider),
                    if (_showHint) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Text(
                          '💡 Hint: ${_current.hint}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                    if (_submitted) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _roundCorrect
                              ? const Color(0xFFF0FDF4)
                              : const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _roundCorrect
                                ? const Color(0xFFBBF7D0)
                                : const Color(0xFFFECACA),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  _roundCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                                  color: _roundCorrect ? ArenaTheme.success : ArenaTheme.error,
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _roundCorrect ? 'Perfect Match! +15 XP' : 'Not quite right!',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: _roundCorrect ? ArenaTheme.success : ArenaTheme.error,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _current.explanation,
                              style: const TextStyle(fontSize: 13, height: 1.4),
                            ),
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
                    onPressed: _submitted ? null : () => setState(() => _showHint = true),
                    icon: const Icon(Icons.lightbulb_outline_rounded, size: 17),
                    label: const Text('Hint'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: widget.gameType.color),
                      onPressed: _submitted
                          ? () => _nextOrFinish(provider)
                          : (_canSubmit ? () => _checkRound(provider) : null),
                      icon: Icon(
                        _submitted
                            ? (_roundIndex + 1 < _rounds.length
                                ? Icons.arrow_forward_rounded
                                : Icons.emoji_events_rounded)
                            : Icons.check_rounded,
                      ),
                      label: Text(
                        _submitted
                            ? (_roundIndex + 1 < _rounds.length ? 'Next Puzzle' : 'Finish Game')
                            : 'Check Answer',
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

  Widget _buildInteractiveStage(ReasoningProvider provider) {
    switch (_current.type) {
      case DragDropGameType.rankSorter:
        return _buildRankSorterStage(provider);
      case DragDropGameType.categoryBuckets:
        return _buildCategoryBucketsStage(provider);
      case DragDropGameType.equationBuilder:
        return _buildEquationBuilderStage(provider);
      case DragDropGameType.pairMatcher:
        return _buildPairMatcherStage(provider);
    }
  }

  Widget _buildDraggableChip(String label, {Color? accent}) {
    final c = accent ?? widget.gameType.color;
    final isSelected = _selectedTapItem == label;
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: isSelected ? c : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c, width: isSelected ? 2 : 1.5),
        boxShadow: ArenaTheme.cardShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.drag_indicator_rounded, size: 15, color: isSelected ? Colors.white : c),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isSelected ? Colors.white : ArenaTheme.textDark,
            ),
          ),
        ],
      ),
    );

    if (_submitted) return chip;

    return Draggable<String>(
      data: label,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(scale: 1.06, child: chip),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: chip),
      child: GestureDetector(
        onTap: () => setState(() {
          _selectedTapItem = isSelected ? null : label;
        }),
        child: chip,
      ),
    );
  }

  // 1. RANK & SEQUENCE SORTER
  Widget _buildRankSorterStage(ReasoningProvider provider) {
    final remaining = _shuffledPool.where((item) => !_rankSlots.contains(item)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cards Tray (Drag into numbered slots):',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: ArenaTheme.textMuted),
        ),
        const SizedBox(height: 8),
        if (remaining.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'All cards placed! Tap a slot to remove or drag to reorder.',
              style: TextStyle(fontSize: 12, color: ArenaTheme.textMuted),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: remaining.map((item) => _buildDraggableChip(item)).toList(),
          ),
        const SizedBox(height: 16),
        ...List.generate(_rankSlots.length, (idx) {
          final placed = _rankSlots[idx];
          final expected = _current.orderedItems[idx];
          final slotCorrect = _submitted && placed == expected;
          final slotWrong = _submitted && placed != expected;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DragTarget<String>(
              onWillAcceptWithDetails: (_) => !_submitted,
              onAcceptWithDetails: (details) {
                _haptic(provider);
                setState(() {
                  final prevIdx = _rankSlots.indexOf(details.data);
                  final displaced = _rankSlots[idx];
                  if (prevIdx != -1) {
                    _rankSlots[prevIdx] = displaced;
                  }
                  _rankSlots[idx] = details.data;
                  _selectedTapItem = null;
                });
              },
              builder: (context, candidate, _) {
                final hovering = candidate.isNotEmpty;
                Color borderCol = hovering
                    ? widget.gameType.color
                    : (placed != null ? widget.gameType.color.withOpacity(0.6) : ArenaTheme.borderLight);
                Color bgCol = hovering
                    ? widget.gameType.color.withOpacity(0.1)
                    : Colors.white;
                if (slotCorrect) {
                  borderCol = ArenaTheme.success;
                  bgCol = ArenaTheme.success.withOpacity(0.08);
                } else if (slotWrong) {
                  borderCol = ArenaTheme.error;
                  bgCol = ArenaTheme.error.withOpacity(0.08);
                }

                return GestureDetector(
                  onTap: _submitted
                      ? null
                      : () {
                          if (_selectedTapItem != null) {
                            _haptic(provider);
                            setState(() {
                              final prevIdx = _rankSlots.indexOf(_selectedTapItem);
                              final displaced = _rankSlots[idx];
                              if (prevIdx != -1) _rankSlots[prevIdx] = displaced;
                              _rankSlots[idx] = _selectedTapItem;
                              _selectedTapItem = null;
                            });
                          } else if (placed != null) {
                            setState(() => _rankSlots[idx] = null);
                          }
                        },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: bgCol,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderCol, width: hovering || _submitted ? 2 : 1.3),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 15,
                          backgroundColor: slotCorrect
                              ? ArenaTheme.success
                              : (slotWrong ? ArenaTheme.error : widget.gameType.color),
                          child: Text(
                            '${idx + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: placed == null
                              ? const Text(
                                  'Drop item here',
                                  style: TextStyle(color: ArenaTheme.textMuted, fontSize: 13),
                                )
                              : Draggable<String>(
                                  data: placed,
                                  maxSimultaneousDrags: _submitted ? 0 : 1,
                                  feedback: Material(
                                    color: Colors.transparent,
                                    child: _buildDraggableChip(placed),
                                  ),
                                  child: Text(
                                    placed,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                        ),
                        if (_submitted && slotWrong)
                          Text(
                            '→ $expected',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: ArenaTheme.success,
                            ),
                          )
                        else if (placed != null && !_submitted)
                          const Icon(Icons.close_rounded, size: 18, color: ArenaTheme.textMuted),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }

  // 2. CATEGORY BUCKET SORTER
  Widget _buildCategoryBucketsStage(ReasoningProvider provider) {
    final unplaced = _shuffledPool.where((item) => _bucketAssignments[item] == null).toList();
    const bucketColors = [ArenaTheme.primaryBlue, ArenaTheme.primaryPurple, ArenaTheme.accentTeal];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Items to Classify (Drag into a bucket below):',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: ArenaTheme.textMuted),
        ),
        const SizedBox(height: 8),
        if (unplaced.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Every item classified! Tap a placed item to move it back.',
              style: TextStyle(fontSize: 12, color: ArenaTheme.textMuted),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: unplaced.map((item) => _buildDraggableChip(item)).toList(),
          ),
        const SizedBox(height: 16),
        ...List.generate(_current.bucketNames.length, (bIdx) {
          final bucket = _current.bucketNames[bIdx];
          final bColor = bucketColors[bIdx % bucketColors.length];
          final itemsInBucket = _bucketAssignments.entries
              .where((e) => e.value == bucket)
              .map((e) => e.key)
              .toList();

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DragTarget<String>(
              onWillAcceptWithDetails: (_) => !_submitted,
              onAcceptWithDetails: (details) {
                _haptic(provider);
                setState(() {
                  _bucketAssignments[details.data] = bucket;
                  _selectedTapItem = null;
                });
              },
              builder: (context, candidate, _) {
                final hovering = candidate.isNotEmpty;
                return GestureDetector(
                  onTap: _submitted
                      ? null
                      : () {
                          if (_selectedTapItem != null) {
                            _haptic(provider);
                            setState(() {
                              _bucketAssignments[_selectedTapItem!] = bucket;
                              _selectedTapItem = null;
                            });
                          }
                        },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 92),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: hovering ? bColor.withOpacity(0.1) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: hovering ? bColor : bColor.withOpacity(0.45),
                        width: hovering ? 2.2 : 1.4,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.folder_special_rounded, size: 18, color: bColor),
                            const SizedBox(width: 6),
                            Text(
                              bucket,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: bColor,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${itemsInBucket.length} items',
                              style: const TextStyle(fontSize: 11, color: ArenaTheme.textMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (itemsInBucket.isEmpty)
                          const Text(
                            'Drop matching cards here...',
                            style: TextStyle(fontSize: 12, color: ArenaTheme.textMuted),
                          )
                        else
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: itemsInBucket.map((item) {
                              final correctBucket = _current.itemToBucket[item];
                              final ok = _submitted && correctBucket == bucket;
                              final bad = _submitted && correctBucket != bucket;
                              final chipCol = ok
                                  ? ArenaTheme.success
                                  : (bad ? ArenaTheme.error : bColor);
                              return InputChip(
                                label: Text(
                                  bad ? '$item ($correctBucket)' : item,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: chipCol,
                                  ),
                                ),
                                backgroundColor: chipCol.withOpacity(0.1),
                                side: BorderSide(color: chipCol.withOpacity(0.45)),
                                onDeleted: _submitted
                                    ? null
                                    : () => setState(() => _bucketAssignments[item] = null),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }

  // 3. BODMAS EQUATION BUILDER
  Widget _buildEquationBuilderStage(ReasoningProvider provider) {
    final evaluated = _evaluateBodmas(_current.numbers, _operatorSlots);
    final evalDisplay = evaluated == null
        ? '?'
        : (evaluated == evaluated.roundToDouble()
            ? '${evaluated.round()}'
            : evaluated.toStringAsFixed(2));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Operator Tile Tray
        const Text(
          'Operator Tiles (Drag into ? slots — tiles can be reused):',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: ArenaTheme.textMuted),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _shuffledPool.map((op) {
            final selected = _selectedTapItem == op;
            final tile = Container(
              width: 58,
              height: 58,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? widget.gameType.color : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: widget.gameType.color, width: 2),
                boxShadow: ArenaTheme.cardShadow,
              ),
              child: Text(
                op,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: selected ? Colors.white : widget.gameType.color,
                ),
              ),
            );
            if (_submitted) return tile;
            return Draggable<String>(
              data: op,
              feedback: Material(color: Colors.transparent, child: tile),
              child: GestureDetector(
                onTap: () => setState(() => _selectedTapItem = selected ? null : op),
                child: tile,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        // Equation Workspace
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
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.center,
                children: [
                  for (int i = 0; i < _current.numbers.length; i++) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_current.numbers[i]}',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                    ),
                    if (i < _operatorSlots.length)
                      DragTarget<String>(
                        onWillAcceptWithDetails: (_) => !_submitted,
                        onAcceptWithDetails: (details) {
                          _haptic(provider);
                          setState(() {
                            _operatorSlots[i] = details.data;
                            _selectedTapItem = null;
                          });
                        },
                        builder: (context, candidate, _) {
                          final op = _operatorSlots[i];
                          final hovering = candidate.isNotEmpty;
                          return GestureDetector(
                            onTap: _submitted
                                ? null
                                : () {
                                    if (_selectedTapItem != null) {
                                      _haptic(provider);
                                      setState(() {
                                        _operatorSlots[i] = _selectedTapItem;
                                        _selectedTapItem = null;
                                      });
                                    } else if (op != null) {
                                      setState(() => _operatorSlots[i] = null);
                                    }
                                  },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 48,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: op != null
                                    ? widget.gameType.color.withOpacity(0.14)
                                    : (hovering
                                        ? widget.gameType.color.withOpacity(0.22)
                                        : const Color(0xFFFFF7ED)),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: hovering || op != null
                                      ? widget.gameType.color
                                      : const Color(0xFFFDBA74),
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                op ?? '?',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: op != null
                                      ? widget.gameType.color
                                      : ArenaTheme.textMuted,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                  const Text('=', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: ArenaTheme.primaryBlue.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_current.targetValue}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: ArenaTheme.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Live BODMAS Value: $evalDisplay   (Target: ${_current.targetValue})',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: evaluated != null &&
                            (evaluated - _current.targetValue).abs() < 1e-6
                        ? ArenaTheme.success
                        : ArenaTheme.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 4. PAIR & CODE MATCHER
  Widget _buildPairMatcherStage(ReasoningProvider provider) {
    final placedRights = _pairAssignments.values.whereType<String>().toSet();
    final remaining = _shuffledPool.where((v) => !placedRights.contains(v)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Answer Tiles (Drag onto matching clue on the left):',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: ArenaTheme.textMuted),
        ),
        const SizedBox(height: 8),
        if (remaining.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'All pairs matched! Tap a matched card to swap or clear.',
              style: TextStyle(fontSize: 12, color: ArenaTheme.textMuted),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: remaining.map((val) => _buildDraggableChip(val)).toList(),
          ),
        const SizedBox(height: 16),
        ..._current.pairs.keys.map((leftKey) {
          final assigned = _pairAssignments[leftKey];
          final expected = _current.pairs[leftKey];
          final ok = _submitted && assigned == expected;
          final bad = _submitted && assigned != expected;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DragTarget<String>(
              onWillAcceptWithDetails: (_) => !_submitted,
              onAcceptWithDetails: (details) {
                _haptic(provider);
                setState(() {
                  // Swap if details.data was already placed elsewhere
                  String? oldKey;
                  for (final entry in _pairAssignments.entries) {
                    if (entry.value == details.data) {
                      oldKey = entry.key;
                      break;
                    }
                  }
                  final displaced = _pairAssignments[leftKey];
                  if (oldKey != null) {
                    _pairAssignments[oldKey] = displaced;
                  }
                  _pairAssignments[leftKey] = details.data;
                  _selectedTapItem = null;
                });
              },
              builder: (context, candidate, _) {
                final hovering = candidate.isNotEmpty;
                Color border = hovering ? widget.gameType.color : ArenaTheme.borderLight;
                Color bg = hovering ? widget.gameType.color.withOpacity(0.08) : Colors.white;
                if (ok) {
                  border = ArenaTheme.success;
                  bg = ArenaTheme.success.withOpacity(0.08);
                } else if (bad) {
                  border = ArenaTheme.error;
                  bg = ArenaTheme.error.withOpacity(0.08);
                }

                return GestureDetector(
                  onTap: _submitted
                      ? null
                      : () {
                          if (_selectedTapItem != null) {
                            _haptic(provider);
                            setState(() {
                              String? oldKey;
                              for (final entry in _pairAssignments.entries) {
                                if (entry.value == _selectedTapItem) {
                                  oldKey = entry.key;
                                  break;
                                }
                              }
                              final displaced = _pairAssignments[leftKey];
                              if (oldKey != null) _pairAssignments[oldKey] = displaced;
                              _pairAssignments[leftKey] = _selectedTapItem;
                              _selectedTapItem = null;
                            });
                          } else if (assigned != null) {
                            setState(() => _pairAssignments[leftKey] = null);
                          }
                        },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border, width: hovering || _submitted ? 2 : 1.3),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: widget.gameType.color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              leftKey,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: widget.gameType.color,
                              ),
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(Icons.arrow_forward_rounded, size: 18, color: ArenaTheme.textMuted),
                        ),
                        Expanded(
                          flex: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: assigned != null
                                  ? const Color(0xFFF8FAFC)
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: assigned != null
                                    ? widget.gameType.color.withOpacity(0.5)
                                    : ArenaTheme.borderLight,
                              ),
                            ),
                            child: Text(
                              assigned == null
                                  ? 'Drop match'
                                  : (bad ? '$assigned → $expected' : assigned),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: assigned != null ? FontWeight.w800 : FontWeight.w500,
                                color: bad
                                    ? ArenaTheme.error
                                    : (assigned != null
                                        ? ArenaTheme.textDark
                                        : ArenaTheme.textMuted),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCompletionScreen(ReasoningProvider provider) {
    final xp = _correctRounds * 15 + (_correctRounds >= 4 ? 20 : 5);
    final coins = _correctRounds * 5 + 5;
    final acc = (_correctRounds / _rounds.length * 100).round();

    return Scaffold(
      appBar: AppBar(title: Text(widget.gameType.title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: ArenaTheme.heroGradient,
              borderRadius: BorderRadius.circular(28),
              boxShadow: ArenaTheme.cardShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events_rounded, size: 64, color: Colors.amber),
                const SizedBox(height: 12),
                const Text(
                  'Drag & Drop Complete!',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  '$_correctRounds / ${_rounds.length} Rounds Solved ($acc%) • ${_elapsedSeconds}s',
                  style: const TextStyle(fontSize: 14, color: Colors.white70, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _rewardBadge('+$xp XP', Icons.bolt_rounded),
                    const SizedBox(width: 12),
                    _rewardBadge('+$coins Coins', Icons.monetization_on_rounded),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Back to Arcade'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: ArenaTheme.primaryBlue,
                        ),
                        onPressed: () {
                          _timer?.cancel();
                          setState(() {
                            _roundIndex = 0;
                            _correctRounds = 0;
                            _combo = 0;
                            _elapsedSeconds = 0;
                            _finished = false;
                            _initRoundState();
                            _timer = Timer.periodic(const Duration(seconds: 1), (_) {
                              if (mounted && !_finished) {
                                setState(() => _elapsedSeconds++);
                              }
                            });
                          });
                        },
                        child: const Text('Play Again'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _rewardBadge(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.amber, size: 18),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
