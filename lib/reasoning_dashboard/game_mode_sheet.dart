import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../reasoning_games/reasoning_game_screen.dart';
import '../reasoning_models/game_mode.dart';
import '../reasoning_models/reasoning_question.dart';
import '../reasoning_models/reasoning_topic.dart';
import '../reasoning_progress/reasoning_provider.dart';
import '../reasoning_widgets/arena_theme.dart';

class GameModeSheet extends StatefulWidget {
  final ReasoningTopic topic;
  const GameModeSheet({super.key, required this.topic});

  static Future<void> show(BuildContext context, ReasoningTopic topic) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => GameModeSheet(topic: topic),
    );
  }

  @override
  State<GameModeSheet> createState() => _GameModeSheetState();
}

class _GameModeSheetState extends State<GameModeSheet> {
  GameModeType _selectedMode = GameModeType.quickPlay;
  DifficultyLevel _selectedDifficulty = DifficultyLevel.medium;
  int _selectedLevel = 1;

  @override
  void initState() {
    super.initState();
    final progress = context.read<ReasoningProvider>().progressFor(widget.topic.id);
    _selectedLevel = progress.unlockedLevel.clamp(1, 60);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReasoningProvider>();
    final progress = provider.progressFor(widget.topic.id);
    final tier = LevelTierInfo.forLevel(_selectedLevel);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: widget.topic.category.lightBgColor,
                        child: Icon(
                          widget.topic.icon,
                          color: widget.topic.category.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.topic.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${widget.topic.titleHi} • Mastery ${progress.masteryPercent.round()}% • Best ${progress.bestScore}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: ArenaTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Choose Game Mode',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: GameModeType.values.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.35,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemBuilder: (_, i) {
                      final m = GameModeType.values[i];
                      final selected = _selectedMode == m;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedMode = m),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected ? m.color.withOpacity(0.1) : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? m.color : ArenaTheme.borderLight,
                              width: selected ? 1.8 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(m.icon, size: 20, color: m.color),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: selected ? m.color : ArenaTheme.textDark,
                                      ),
                                    ),
                                    Text(
                                      m.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: ArenaTheme.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Difficulty',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: DifficultyLevel.values.map((d) {
                      final active = _selectedDifficulty == d;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: ChoiceChip(
                            label: Center(child: Text(d.label)),
                            selected: active,
                            onSelected: (_) => setState(() => _selectedDifficulty = d),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text(
                        'Progressive Level',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: tier.color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Lv $_selectedLevel • ${tier.tierName}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: tier.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 46,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 60,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (_, idx) {
                        final lvl = idx + 1;
                        final unlocked = lvl <= progress.unlockedLevel;
                        final selected = _selectedLevel == lvl;
                        return GestureDetector(
                          onTap: unlocked
                              ? () => setState(() => _selectedLevel = lvl)
                              : null,
                          child: Container(
                            width: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected
                                  ? ArenaTheme.primaryBlue
                                  : unlocked
                                      ? const Color(0xFFEFF6FF)
                                      : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? ArenaTheme.primaryBlue
                                    : unlocked
                                        ? const Color(0xFFBFDBFE)
                                        : ArenaTheme.borderLight,
                              ),
                            ),
                            child: unlocked
                                ? Text(
                                    '$lvl',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: selected ? Colors.white : ArenaTheme.primaryBlue,
                                    ),
                                  )
                                : const Icon(Icons.lock_rounded, size: 15, color: ArenaTheme.textMuted),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: () {
                        final questions = provider.buildQuestionsForSession(
                          topicId: widget.topic.id,
                          mode: _selectedMode,
                          difficulty: _selectedDifficulty,
                          level: _selectedLevel,
                        );
                        Navigator.of(context).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ReasoningGameScreen(
                              topic: widget.topic,
                              mode: _selectedMode,
                              level: _selectedLevel,
                              difficulty: _selectedDifficulty,
                              questions: questions,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(
                        'Start ${_selectedMode.title}',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
