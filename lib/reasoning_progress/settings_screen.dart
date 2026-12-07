import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../reasoning_models/reasoning_question.dart';
import '../reasoning_models/reasoning_topic.dart';
import '../reasoning_widgets/arena_theme.dart';
import 'profile_screen.dart';
import 'reasoning_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReasoningProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Preferences', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
        children: [
          _sectionHeader('Exam & Language'),
          _card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.translate_rounded, color: ArenaTheme.primaryBlue),
                  title: const Text('Question Language', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(provider.language.label),
                  trailing: DropdownButton<AppLanguage>(
                    value: provider.language,
                    underline: const SizedBox.shrink(),
                    items: AppLanguage.values
                        .map((l) => DropdownMenuItem(value: l, child: Text(l.label)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) provider.setLanguage(val);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.school_rounded, color: ArenaTheme.primaryPurple),
                  title: const Text('Target Exam', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('Focused prep: ${provider.targetExam}'),
                  trailing: DropdownButton<String>(
                    value: ProfileAvatars.examOptions.contains(provider.targetExam)
                        ? provider.targetExam
                        : ProfileAvatars.examOptions.first,
                    underline: const SizedBox.shrink(),
                    items: ProfileAvatars.examOptions
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        provider.updateProfile(
                          name: provider.playerName,
                          avatarIdx: provider.avatarIndex,
                          exam: val,
                        );
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.flag_rounded, color: ArenaTheme.accentTeal),
                  title: const Text('Daily Question Goal', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${provider.dailyGoalQuestions} questions per day'),
                  trailing: DropdownButton<int>(
                    value: [10, 20, 30, 50].contains(provider.dailyGoalQuestions)
                        ? provider.dailyGoalQuestions
                        : 20,
                    underline: const SizedBox.shrink(),
                    items: const [10, 20, 30, 50]
                        .map((g) => DropdownMenuItem(value: g, child: Text('$g Qs')))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) provider.updateSettings(dailyGoal: val);
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          _sectionHeader('Gameplay & Accessibility'),
          _card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.vibration_rounded, color: ArenaTheme.primaryBlue),
                  title: const Text('Haptic Feedback', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Vibrate gently on option tap & drag-drop'),
                  value: provider.hapticEnabled,
                  onChanged: (v) => provider.updateSettings(haptic: v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.bolt_rounded, color: ArenaTheme.primaryPurple),
                  title: const Text('Show Shortcut Tricks', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Display exam shortcut trick after submitting'),
                  value: provider.autoShowTrick,
                  onChanged: (v) => provider.updateSettings(autoTrick: v),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.timer_rounded, color: ArenaTheme.accentOrange),
                  title: const Text('Timer Pace', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Adjust time per question in timed modes'),
                  trailing: DropdownButton<double>(
                    value: [0.75, 1.0, 1.5].contains(provider.timerMultiplier)
                        ? provider.timerMultiplier
                        : 1.0,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 0.75, child: Text('Sprint (0.75x)')),
                      DropdownMenuItem(value: 1.0, child: Text('Normal (1.0x)')),
                      DropdownMenuItem(value: 1.5, child: Text('Relaxed (1.5x)')),
                    ],
                    onChanged: (val) {
                      if (val != null) provider.updateSettings(timerMult: val);
                    },
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.text_fields_rounded, color: ArenaTheme.accentTeal),
                  title: const Text('Question Text Size', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Adjust reading comfort during quizzes'),
                  trailing: DropdownButton<double>(
                    value: [1.0, 1.15, 1.28].contains(provider.questionFontScale)
                        ? provider.questionFontScale
                        : 1.0,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 1.0, child: Text('Normal')),
                      DropdownMenuItem(value: 1.15, child: Text('Large')),
                      DropdownMenuItem(value: 1.28, child: Text('Extra Large')),
                    ],
                    onChanged: (val) {
                      if (val != null) provider.updateSettings(fontScale: val);
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          _sectionHeader('Question Bank & Data'),
          _card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.storage_rounded, color: ArenaTheme.primaryBlue),
                  title: const Text('Question Bank Summary', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${provider.allQuestions.length} questions (${ReasoningTopicsCatalog.allTopics.length} topics • ${provider.importedQuestionsCount} imported)',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_sweep_rounded, color: ArenaTheme.warning),
                  title: const Text('Clear Imported Excel Questions', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${provider.importedQuestionsCount} custom questions stored'),
                  onTap: provider.importedQuestionsCount == 0
                      ? null
                      : () async {
                          final confirm = await _confirmDialog(
                            context,
                            title: 'Clear Imported Questions?',
                            body: 'This removes all custom Excel/CSV imported questions while keeping the 1400 built-in questions.',
                          );
                          if (confirm == true) {
                            await provider.clearImportedQuestions();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Cleared imported questions.')),
                              );
                            }
                          }
                        },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restart_alt_rounded, color: ArenaTheme.error),
                  title: const Text(
                    'Reset All Progress',
                    style: TextStyle(fontWeight: FontWeight.w700, color: ArenaTheme.error),
                  ),
                  subtitle: const Text('Clears XP, streaks, bookmarks, mistakes & level history'),
                  onTap: () async {
                    final confirm = await _confirmDialog(
                      context,
                      title: 'Reset All Progress?',
                      body: 'Your XP, streak, level unlocks, bookmarks, and mistake history will be reset to zero.',
                    );
                    if (confirm == true) {
                      await provider.resetAllProgress();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('All user progress has been reset.')),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          _sectionHeader('About'),
          _card(
            child: const ListTile(
              leading: Icon(Icons.psychology_rounded, color: ArenaTheme.primaryBlue),
              title: Text('Reasoning Arena v1.1.0', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(
                '70 Reasoning Topics • 1400+ Bilingual Questions • 4 Drag & Drop Games • Excel Import • Mistake Notebook',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w900,
          color: ArenaTheme.textMuted,
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ArenaTheme.borderLight),
        boxShadow: ArenaTheme.cardShadow,
      ),
      child: child,
    );
  }

  Future<bool?> _confirmDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ArenaTheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
