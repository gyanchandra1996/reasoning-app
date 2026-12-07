import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../reasoning_games/drag_drop_arena_screen.dart';
import '../reasoning_games/drag_drop_games_tab.dart';
import '../reasoning_games/drag_drop_puzzle_bank.dart';
import '../reasoning_games/reasoning_game_screen.dart';
import '../reasoning_models/game_mode.dart';
import '../reasoning_models/reasoning_question.dart';
import '../reasoning_models/reasoning_topic.dart';
import '../reasoning_progress/bookmarks_screen.dart';
import '../reasoning_progress/mistake_notebook_screen.dart';
import '../reasoning_progress/profile_screen.dart';
import '../reasoning_progress/reasoning_provider.dart';
import '../reasoning_progress/settings_screen.dart';
import '../reasoning_widgets/arena_theme.dart';
import 'excel_import_sheet.dart';
import 'game_mode_sheet.dart';

class ReasoningArenaDashboard extends StatefulWidget {
  const ReasoningArenaDashboard({super.key});

  @override
  State<ReasoningArenaDashboard> createState() => _ReasoningArenaDashboardState();
}

class _ReasoningArenaDashboardState extends State<ReasoningArenaDashboard> {
  final TextEditingController _searchController = TextEditingController();
  int _tabIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReasoningProvider>();
    final screenWidth = MediaQuery.of(context).size.width;
    final gridCols = screenWidth >= 820 ? 3 : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: ArenaTheme.primaryBlue,
              child: Icon(Icons.psychology_rounded, color: Colors.white, size: 20),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reasoning Arena',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                Text(
                  'SSC • Railway • Banking • Police • CTET',
                  style: TextStyle(fontSize: 10.5, color: ArenaTheme.textMuted),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Language (${provider.language.label})',
            onPressed: provider.cycleLanguage,
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: ArenaTheme.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                provider.language.label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: ArenaTheme.primaryBlue,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Mistake Notebook',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MistakeNotebookScreen()),
            ),
            icon: Badge(
              isLabelVisible: provider.mistakes.isNotEmpty,
              label: Text('${provider.mistakes.length}'),
              child: const Icon(Icons.menu_book_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Master Excel Import',
            onPressed: () => ExcelImportSheet.show(context),
            icon: const Icon(Icons.upload_file_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Arena',
          ),
          NavigationDestination(
            icon: Icon(Icons.touch_app_outlined),
            selectedIcon: Icon(Icons.touch_app_rounded),
            label: 'Drag & Drop',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined),
            selectedIcon: Icon(Icons.auto_stories_rounded),
            label: 'Revision',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildTabBody(context, provider, gridCols),
    );
  }

  Widget _buildTabBody(BuildContext context, ReasoningProvider provider, int gridCols) {
    if (_tabIndex == 1) {
      return const DragDropGamesTab();
    }
    if (_tabIndex == 2) {
      return _buildRevisionHub(context, provider);
    }
    if (_tabIndex == 3) {
      return const ProfileScreen(showAppBar: false);
    }

    return RefreshIndicator(
              onRefresh: provider.initialize,
              child: CustomScrollView(
                slivers: [
                  if (provider.errorMessage != null)
                    SliverToBoxAdapter(
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ArenaTheme.warning.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          provider.errorMessage!,
                          style: const TextStyle(fontSize: 12, color: ArenaTheme.warning),
                        ),
                      ),
                    ),
                  // Hero Banner + Stats
                  SliverToBoxAdapter(child: _buildHeroBanner(context, provider)),
                  // Search + Category + Difficulty Filters
                  SliverToBoxAdapter(child: _buildSearchAndFilters(provider)),
                  // 1. Continue Playing
                  if (provider.continuePlaying.isNotEmpty && provider.searchQuery.isEmpty)
                    SliverToBoxAdapter(child: _buildContinuePlaying(context, provider)),
                  // 2. Daily Reasoning Challenge
                  if (provider.searchQuery.isEmpty)
                    SliverToBoxAdapter(child: _buildDailyChallengeCard(context, provider)),
                  // 2b. Drag & Drop Reasoning Arcade Showcase
                  if (provider.searchQuery.isEmpty)
                    SliverToBoxAdapter(child: _buildDragDropShowcase(context)),
                  // 3. Popular Games
                  if (provider.searchQuery.isEmpty && provider.selectedCategory == null)
                    SliverToBoxAdapter(child: _buildPopularGames(context, provider)),
                  // 4. All Reasoning Topics Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                      child: Row(
                        children: [
                          const Text(
                            'All Reasoning Topics',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: ArenaTheme.primaryBlue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${provider.filteredTopics.length}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: ArenaTheme.primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (provider.filteredTopics.isEmpty)
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: Center(
                          child: Text(
                            'No matching reasoning games found. Try clearing filters!',
                            style: TextStyle(color: ArenaTheme.textMuted),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: gridCols,
                          childAspectRatio: 1.02,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, idx) {
                            final topic = provider.filteredTopics[idx];
                            return _TopicGameCard(
                              topic: topic,
                              progress: provider.progressFor(topic.id),
                              lang: provider.language,
                              onTap: () => GameModeSheet.show(context, topic),
                            );
                          },
                          childCount: provider.filteredTopics.length,
                        ),
                      ),
                    ),
                  // 5. Daily Leaderboard
                  SliverToBoxAdapter(child: _buildLeaderboard(provider)),
                  // 6. My Achievements
                  SliverToBoxAdapter(child: _buildAchievements(provider)),
                  const SliverToBoxAdapter(child: SizedBox(height: 30)),
                ],
              ),
            );
  }

  Widget _buildDragDropShowcase(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              const Text(
                'Drag & Drop Games',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: ArenaTheme.primaryPurple.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'NEW',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: ArenaTheme.primaryPurple,
                  ),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() => _tabIndex = 1),
                child: const Text('See All'),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 118,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: DragDropGameType.values.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, idx) {
              final game = DragDropGameType.values[idx];
              return GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => DragDropArenaScreen(gameType: game)),
                ),
                child: Container(
                  width: 168,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: game.color.withOpacity(0.35)),
                    boxShadow: ArenaTheme.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 17,
                            backgroundColor: game.color.withOpacity(0.12),
                            child: Icon(game.icon, color: game.color, size: 18),
                          ),
                          const Spacer(),
                          Icon(Icons.touch_app_rounded, size: 16, color: game.color),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        game.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRevisionHub(BuildContext context, ReasoningProvider provider) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: ArenaTheme.heroGradient,
            borderRadius: BorderRadius.circular(22),
            boxShadow: ArenaTheme.cardShadow,
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 25,
                backgroundColor: Colors.white24,
                child: Icon(Icons.auto_stories_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Revision & Study Hub',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Daily Goal: ${provider.todayQuestionsSolved}/${provider.dailyGoalQuestions} Qs • ${provider.targetExam} Prep',
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _hubTile(
                context,
                icon: Icons.menu_book_rounded,
                color: ArenaTheme.error,
                title: 'Mistake Notebook',
                subtitle: '${provider.mistakes.length} pending mistakes',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MistakeNotebookScreen()),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _hubTile(
                context,
                icon: Icons.bookmark_rounded,
                color: ArenaTheme.primaryPurple,
                title: 'Saved Bookmarks',
                subtitle: '${provider.bookmarkedIds.length} saved questions',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BookmarksScreen()),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildLeaderboard(provider),
        _buildAchievements(provider),
      ],
    );
  }

  Widget _hubTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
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
            CircleAvatar(
              radius: 20,
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 11.5, color: ArenaTheme.textMuted)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner(BuildContext context, ReasoningProvider provider) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: ArenaTheme.heroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: ArenaTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Train Your Brain',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Level ${provider.playerLevel} • ${provider.xpToNextLevel} XP to next rank',
                      style: const TextStyle(fontSize: 12.5, color: Colors.white70, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_fire_department_rounded, color: Colors.amber, size: 17),
                    const SizedBox(width: 4),
                    Text(
                      '${provider.dailyStreak}d Streak',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: provider.levelProgressPercent,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.22),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _heroStat('Games', '${ReasoningTopicsCatalog.allTopics.length}'),
              _heroStat('Today', '${provider.todayQuestionsSolved}/${provider.dailyGoalQuestions}'),
              _heroStat('XP', '${provider.totalXp}'),
              _heroStat('Accuracy', '${provider.overallAccuracy.round()}%'),
              _heroStat('Coins', '${provider.coins}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroStat(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Colors.white70, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(ReasoningProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: provider.setSearchQuery,
            decoration: InputDecoration(
              hintText: 'Search 70 reasoning games (Syllogism, Dice, Clock...)',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: provider.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchController.clear();
                        provider.setSearchQuery('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: ArenaTheme.borderLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: ArenaTheme.borderLight),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: provider.selectedCategory == null,
                  onSelected: (_) => provider.setCategory(null),
                ),
                const SizedBox(width: 6),
                ...ReasoningCategory.values.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(cat.shortCode),
                      selected: provider.selectedCategory == cat,
                      onSelected: (_) => provider.setCategory(
                        provider.selectedCategory == cat ? null : cat,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                'Difficulty:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ArenaTheme.textMuted),
              ),
              const SizedBox(width: 8),
              ...DifficultyLevel.values.map(
                (d) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(d.label, style: const TextStyle(fontSize: 11.5)),
                    selected: provider.selectedDifficulty == d,
                    onSelected: (_) => provider.setDifficulty(
                      provider.selectedDifficulty == d ? null : d,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContinuePlaying(BuildContext context, ReasoningProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Continue Playing',
            style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900),
          ),
        ),
        SizedBox(
          height: 92,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: provider.continuePlaying.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, idx) {
              final item = provider.continuePlaying[idx];
              final topic = ReasoningTopicsCatalog.findById(item.topicId);
              if (topic == null) return const SizedBox.shrink();
              return GestureDetector(
                onTap: () {
                  final qs = provider.buildQuestionsForSession(
                    topicId: topic.id,
                    mode: item.mode,
                    difficulty: item.difficulty,
                    level: item.level,
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ReasoningGameScreen(
                        topic: topic,
                        mode: item.mode,
                        level: item.level,
                        difficulty: item.difficulty,
                        questions: qs,
                      ),
                    ),
                  );
                },
                child: Container(
                  width: 220,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: ArenaTheme.borderLight),
                    boxShadow: ArenaTheme.cardShadow,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: topic.category.lightBgColor,
                        child: Icon(topic.icon, color: topic.category.primaryColor),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              topic.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                            ),
                            Text(
                              '${item.mode.title} • Lv ${item.level}',
                              style: const TextStyle(fontSize: 11, color: ArenaTheme.textMuted),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.play_circle_fill_rounded, color: ArenaTheme.primaryBlue, size: 28),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDailyChallengeCard(BuildContext context, ReasoningProvider provider) {
    final topic = provider.dailyChallengeTopic;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D9488), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: ArenaTheme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(topic.icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.dailyChallengeDoneToday
                      ? 'Daily Reasoning Challenge ✓'
                      : 'Daily Reasoning Challenge',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Today: ${topic.title} • 10 Questions • +Bonus XP',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: ArenaTheme.accentTeal,
            ),
            onPressed: () {
              final qs = provider.buildQuestionsForSession(
                topicId: topic.id,
                mode: GameModeType.dailyChallenge,
                difficulty: DifficultyLevel.medium,
                level: 1,
              );
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ReasoningGameScreen(
                    topic: topic,
                    mode: GameModeType.dailyChallenge,
                    level: 1,
                    difficulty: DifficultyLevel.medium,
                    questions: qs,
                  ),
                ),
              );
            },
            child: Text(provider.dailyChallengeDoneToday ? 'Replay' : 'Play'),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularGames(BuildContext context, ReasoningProvider provider) {
    final popular = ReasoningTopicsCatalog.popularTopics;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Popular Games',
            style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900),
          ),
        ),
        SizedBox(
          height: 126,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: popular.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, idx) {
              final topic = popular[idx];
              return GestureDetector(
                onTap: () => GameModeSheet.show(context, topic),
                child: Container(
                  width: 148,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: ArenaTheme.borderLight),
                    boxShadow: ArenaTheme.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: topic.category.lightBgColor,
                        child: Icon(topic.icon, color: topic.category.primaryColor, size: 20),
                      ),
                      const Spacer(),
                      Text(
                        topic.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        topic.category.shortCode,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: topic.category.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboard(ReasoningProvider provider) {
    final entries = provider.leaderboard;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
      child: Container(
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
            const Row(
              children: [
                Icon(Icons.leaderboard_rounded, color: ArenaTheme.primaryPurple),
                SizedBox(width: 8),
                Text(
                  'Daily & Weekly Leaderboard',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...entries.map(
              (e) => Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: e.isCurrentUser
                      ? ArenaTheme.primaryBlue.withOpacity(0.08)
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: e.isCurrentUser ? ArenaTheme.primaryBlue : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      '#${e.rank}',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: e.rank <= 3 ? ArenaTheme.accentOrange : ArenaTheme.textMuted,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        e.name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: e.isCurrentUser ? FontWeight.w900 : FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${e.xp} XP',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: ArenaTheme.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievements(ReasoningProvider provider) {
    final badges = provider.achievements;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Achievements',
            style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: badges.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.25,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemBuilder: (_, idx) {
              final b = badges[idx];
              return Opacity(
                opacity: b.unlocked ? 1.0 : 0.48,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: b.unlocked ? b.color : ArenaTheme.borderLight,
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 17,
                        backgroundColor: b.color.withOpacity(0.14),
                        child: Icon(b.icon, color: b.color, size: 18),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              b.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              b.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 9.5, color: ArenaTheme.textMuted),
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
        ],
      ),
    );
  }
}

class _TopicGameCard extends StatelessWidget {
  final ReasoningTopic topic;
  final dynamic progress;
  final AppLanguage lang;
  final VoidCallback onTap;

  const _TopicGameCard({
    required this.topic,
    required this.progress,
    required this.lang,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final mastery = (progress.masteryPercent as double).clamp(0.0, 100.0);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          gradient: ArenaTheme.softCardGradient,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ArenaTheme.borderLight),
          boxShadow: ArenaTheme.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: topic.category.lightBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(topic.icon, color: topic.category.primaryColor, size: 20),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: topic.category.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Lv ${progress.unlockedLevel}',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: topic.category.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              lang == AppLanguage.hindi ? topic.titleHi : topic.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: ArenaTheme.textDark,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              topic.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10.5, color: ArenaTheme.textMuted),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: mastery / 100.0,
                minHeight: 5,
                backgroundColor: const Color(0xFFE2E8F0),
                valueColor: AlwaysStoppedAnimation<Color>(topic.category.primaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
