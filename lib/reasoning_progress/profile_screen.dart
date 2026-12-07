import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../reasoning_models/reasoning_topic.dart';
import '../reasoning_widgets/arena_theme.dart';
import 'bookmarks_screen.dart';
import 'mistake_notebook_screen.dart';
import 'reasoning_provider.dart';
import 'settings_screen.dart';

class ProfileAvatars {
  static const List<IconData> icons = [
    Icons.psychology_rounded,
    Icons.school_rounded,
    Icons.emoji_events_rounded,
    Icons.rocket_launch_rounded,
    Icons.bolt_rounded,
    Icons.workspace_premium_rounded,
    Icons.auto_awesome_rounded,
    Icons.shield_rounded,
  ];

  static const List<Color> colors = [
    ArenaTheme.primaryBlue,
    ArenaTheme.primaryPurple,
    ArenaTheme.accentTeal,
    ArenaTheme.accentOrange,
    Color(0xFF4F46E5),
    Color(0xFFDB2777),
    Color(0xFF059669),
    Color(0xFF0284C7),
  ];

  static const List<String> examOptions = [
    'SSC',
    'Railway',
    'Banking',
    'Police',
    'CTET',
    'State Exams',
    'UPSC CSAT',
  ];

  static IconData iconAt(int idx) => icons[idx.clamp(0, icons.length - 1)];
  static Color colorAt(int idx) => colors[idx.clamp(0, colors.length - 1)];
}

class ProfileScreen extends StatefulWidget {
  final bool showAppBar;

  const ProfileScreen({super.key, this.showAppBar = true});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Map<String, dynamic>> _recentSessions = [];
  bool _loadingSessions = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    final provider = context.read<ReasoningProvider>();
    final rows = await provider.getRecentSessionsSafe(limit: 8);
    if (!mounted) return;
    setState(() {
      _recentSessions = rows;
      _loadingSessions = false;
    });
  }

  Future<void> _showEditProfileDialog(BuildContext context, ReasoningProvider provider) async {
    final controller = TextEditingController(text: provider.playerName);
    int chosenAvatar = provider.avatarIndex;
    String chosenExam = provider.targetExam;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.w800)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    labelText: 'Aspirant Name',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Choose Avatar', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(ProfileAvatars.icons.length, (i) {
                    final selected = chosenAvatar == i;
                    final col = ProfileAvatars.colorAt(i);
                    return GestureDetector(
                      onTap: () => setDialogState(() => chosenAvatar = i),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: selected ? col : col.withOpacity(0.12),
                        child: Icon(
                          ProfileAvatars.iconAt(i),
                          color: selected ? Colors.white : col,
                          size: 20,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 14),
                const Text('Target Exam', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: ProfileAvatars.examOptions.map((exam) {
                    return ChoiceChip(
                      label: Text(exam, style: const TextStyle(fontSize: 11.5)),
                      selected: chosenExam == exam,
                      onSelected: (_) => setDialogState(() => chosenExam = exam),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await provider.updateProfile(
                  name: controller.text,
                  avatarIdx: chosenAvatar,
                  exam: chosenExam,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 300), controller.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReasoningProvider>();
    final avatarColor = ProfileAvatars.colorAt(provider.avatarIndex);
    final unlockedBadges = provider.achievements.where((a) => a.unlocked).length;

    final content = ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
      children: [
        // Profile Banner Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: ArenaTheme.heroGradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: ArenaTheme.cardShadow,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: avatarColor.withOpacity(0.15),
                      child: Icon(
                        ProfileAvatars.iconAt(provider.avatarIndex),
                        color: avatarColor,
                        size: 30,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider.playerName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Target: ${provider.targetExam} • Rank Lv ${provider.playerLevel}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Edit Profile',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _showEditProfileDialog(context, provider),
                    icon: const Icon(Icons.edit_rounded, size: 19),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: provider.levelProgressPercent,
                  minHeight: 8,
                  backgroundColor: Colors.white.withOpacity(0.22),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${provider.totalXp} XP Total',
                    style: const TextStyle(fontSize: 11.5, color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${provider.xpToNextLevel} XP to Lv ${provider.playerLevel + 1}',
                    style: const TextStyle(fontSize: 11.5, color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Daily Goal Progress Card
        Container(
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
                  const Icon(Icons.flag_rounded, color: ArenaTheme.accentTeal, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Daily Practice Goal',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  Text(
                    '${provider.todayQuestionsSolved} / ${provider.dailyGoalQuestions} Qs',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: ArenaTheme.accentTeal,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: provider.dailyGoalProgress,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(ArenaTheme.accentTeal),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Quick Stats Grid
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 1.25,
          children: [
            _statTile('Games', '${provider.totalGamesPlayed}', Icons.sports_esports_rounded, ArenaTheme.primaryBlue),
            _statTile('Solved', '${provider.totalQuestionsSolved}', Icons.quiz_rounded, ArenaTheme.primaryPurple),
            _statTile('Accuracy', '${provider.overallAccuracy.round()}%', Icons.track_changes_rounded, ArenaTheme.success),
            _statTile('Streak', '${provider.dailyStreak}d', Icons.local_fire_department_rounded, ArenaTheme.accentOrange),
            _statTile('Coins', '${provider.coins}', Icons.monetization_on_rounded, ArenaTheme.warning),
            _statTile('Badges', '$unlockedBadges/${provider.achievements.length}', Icons.military_tech_rounded, ArenaTheme.accentTeal),
          ],
        ),
        const SizedBox(height: 14),

        // Quick Action Tiles (Bookmarks, Mistake Notebook, Settings)
        Row(
          children: [
            Expanded(
              child: _quickActionCard(
                icon: Icons.bookmark_rounded,
                color: ArenaTheme.primaryPurple,
                title: 'Saved (${provider.bookmarkedIds.length})',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BookmarksScreen()),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _quickActionCard(
                icon: Icons.menu_book_rounded,
                color: ArenaTheme.error,
                title: 'Mistakes (${provider.mistakes.length})',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MistakeNotebookScreen()),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _quickActionCard(
                icon: Icons.settings_rounded,
                color: ArenaTheme.primaryBlue,
                title: 'Settings',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Category Mastery Breakdown
        Container(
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
              const Text(
                'Category Mastery Breakdown',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              ...ReasoningCategory.values.map((cat) {
                final topics = ReasoningTopicsCatalog.byCategory(cat);
                int totalQ = 0;
                int correctQ = 0;
                for (final t in topics) {
                  final p = provider.progressFor(t.id);
                  totalQ += p.totalQuestions;
                  correctQ += p.correctAnswers;
                }
                final acc = totalQ == 0 ? 0.0 : (correctQ / totalQ) * 100.0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(cat.icon, size: 16, color: cat.primaryColor),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              cat.title,
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            totalQ == 0 ? 'Not played' : '${acc.round()}% ($correctQ/$totalQ)',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: totalQ == 0 ? ArenaTheme.textMuted : cat.primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: (acc / 100.0).clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: const Color(0xFFE2E8F0),
                          valueColor: AlwaysStoppedAnimation<Color>(cat.primaryColor),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Recent Sessions
        Container(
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
              Row(
                children: [
                  const Text(
                    'Recent Activity',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    onPressed: _loadSessions,
                  ),
                ],
              ),
              if (_loadingSessions)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                )
              else if (_recentSessions.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Play a reasoning game or Drag & Drop round to see your session history here!',
                    style: TextStyle(fontSize: 12.5, color: ArenaTheme.textMuted),
                  ),
                )
              else
                ..._recentSessions.map((row) {
                  final topicId = row['topic_id']?.toString() ?? '';
                  final topic = ReasoningTopicsCatalog.findById(topicId);
                  final correct = (row['correct_count'] as num?)?.toInt() ?? 0;
                  final total = (row['total_questions'] as num?)?.toInt() ?? 0;
                  final xp = (row['xp_earned'] as num?)?.toInt() ?? 0;
                  final title = topic?.title ??
                      (topicId.startsWith('dd_') ? 'Drag & Drop Arena' : topicId);
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 17,
                      backgroundColor: ArenaTheme.primaryBlue.withOpacity(0.1),
                      child: Icon(
                        topic?.icon ?? Icons.touch_app_rounded,
                        size: 18,
                        color: ArenaTheme.primaryBlue,
                      ),
                    ),
                    title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '$correct / $total correct • ${row['mode'] ?? ''}',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    trailing: Text(
                      '+$xp XP',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: ArenaTheme.success,
                        fontSize: 12.5,
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );

    if (!widget.showAppBar) return content;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: content,
    );
  }

  Widget _statTile(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ArenaTheme.borderLight),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
          Text(label, style: const TextStyle(fontSize: 10.5, color: ArenaTheme.textMuted)),
        ],
      ),
    );
  }

  Widget _quickActionCard({
    required IconData icon,
    required Color color,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ArenaTheme.borderLight),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
