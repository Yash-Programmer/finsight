import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/learn_hub_models.dart';
import 'topic_detail_screen.dart';
import '../utils/theme.dart';

enum TopicStatus { all, started, completed }

class LearnHubScreenEnhanced extends StatefulWidget {
  const LearnHubScreenEnhanced({super.key});

  @override
  State<LearnHubScreenEnhanced> createState() => _LearnHubScreenEnhancedState();
}

class _LearnHubScreenEnhancedState extends State<LearnHubScreenEnhanced>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _heroAnimationController;

  UserProgress _userProgress = UserProgress();
  bool _isLoading = true;
  final List<LearningTopic> _allTopics = LearnHubData.getAllTopics();

  // Filters
  String _searchQuery = '';
  String? _selectedTag;
  TopicStatus _statusFilter = TopicStatus.all;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _heroAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _loadUserProgress();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    _heroAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProgress() async {
    try {
      final box = await Hive.openBox('learn_progress');
      final progressData = Map<String, double>.from(
        box.get('topicProgress') ?? {},
      );
      final scoresData = Map<String, int>.from(box.get('topicScores') ?? {});
      final completionData = Map<String, DateTime>.from(
        box.get('completionDates') ?? {},
      );

      setState(() {
        _userProgress = UserProgress(
          topicProgress: progressData,
          topicScores: scoresData,
          completionDates: completionData,
          totalXP: box.get('totalXP') ?? 0,
          achievements: List<String>.from(box.get('achievements') ?? []),
          streakDays: box.get('streakDays') ?? 0,
          lastActivityDate: box.get('lastActivityDate'),
        );
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
    _animationController.forward();
    _heroAnimationController.forward();
  }

  Future<void> _updateProgress(
    String topicId,
    double progress,
    int score,
  ) async {
    try {
      final box = await Hive.openBox('learn_progress');

      final newTopicProgress = Map<String, double>.from(
        _userProgress.topicProgress,
      );
      final newTopicScores = Map<String, int>.from(_userProgress.topicScores);
      final newCompletionDates = Map<String, DateTime>.from(
        _userProgress.completionDates,
      );

      newTopicProgress[topicId] = progress;
      newTopicScores[topicId] = score;

      if (progress >= 100.0) {
        newCompletionDates[topicId] = DateTime.now();
      }

      await box.put('topicProgress', newTopicProgress);
      await box.put('topicScores', newTopicScores);
      await box.put('completionDates', newCompletionDates);

      setState(() {
        _userProgress = _userProgress.copyWith(
          topicProgress: newTopicProgress,
          topicScores: newTopicScores,
          completionDates: newCompletionDates,
        );
      });
    } catch (e) {
      // Handle error
    }
  }

  List<LearningTopic> _getTopicsForLevel(SkillLevel level) {
    return _allTopics.where((topic) => topic.level == level).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const AnimatedPremiumBackground(speedSeconds: 16),
          _isLoading
              ? _buildLoadingScreen()
              : FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      _buildSimplifiedAppBar(),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildLevelView(SkillLevel.basic),
                            _buildLevelView(SkillLevel.intermediate),
                            _buildLevelView(SkillLevel.advanced),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildSimplifiedAppBar() {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryNavy,
            AppTheme.accentSkyBlue,
            AppTheme.secondaryEmerald.withOpacity(0.8),
          ],
          stops: const [0.0, 0.6, 1.0],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Header with back button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                ],
              ),
            ),

            // Learn Hub Title Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: const Text(
                  'Learn Hub',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Description Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Financial Education',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Master your financial future',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Tab Bar
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                indicatorPadding: EdgeInsets.zero,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white.withOpacity(0.7),
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 10,
                ),
                dividerColor: Colors.transparent,
                tabs: [
                  _buildCleanTab(SkillLevel.basic),
                  _buildCleanTab(SkillLevel.intermediate),
                  _buildCleanTab(SkillLevel.advanced),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCleanTab(SkillLevel level) {
    return Tab(
      height: 36,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(level.icon, size: 12),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                level.title,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryNavy.withOpacity(0.8),
            AppTheme.accentSkyBlue.withOpacity(0.6),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Loading Learn Hub...',
              style: AppTheme.bodyLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelView(SkillLevel level) {
    final topics = _getTopicsForLevel(level);
    final overallProgress = _userProgress.getOverallProgress(level, topics);
    final completedCount = _userProgress.getCompletedTopicsCount(level, topics);

    final filtered = _filterTopics(topics);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildEnhancedLevelHeader(
            level,
            overallProgress,
            completedCount,
            topics.length,
          ),
          const SizedBox(height: 12),
          _buildSearchAndFilters(level, topics),
          const SizedBox(height: 12),
          _buildEnhancedTopicsGrid(filtered),
        ],
      ),
    );
  }

  Widget _buildEnhancedLevelHeader(
    SkillLevel level,
    double progress,
    int completed,
    int total,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            level.color.withOpacity(0.08),
            level.color.withOpacity(0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: level.color.withOpacity(0.15),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: level.color.withOpacity(0.1),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      level.color.withOpacity(0.2),
                      level.color.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: level.color.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Icon(level.icon, color: level.color, size: 32),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      level.description,
                      style: AppTheme.heading2.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      level.subtitle,
                      style: AppTheme.bodyLarge.copyWith(
                        fontSize: 14,
                        color: AppTheme.textMedium,
                        fontWeight: FontWeight.w400,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildCleanProgressChip(
                '${(progress).round()}% Complete',
                level.color,
                Icons.trending_up,
              ),
              const SizedBox(width: 12),
              _buildCleanProgressChip(
                '$completed/$total Topics',
                level.color,
                Icons.checklist_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCleanProgressChip(String text, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: AppTheme.bodyMedium.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedTopicsGrid(List<LearningTopic> topics) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Learning Topics',
              style: AppTheme.heading2.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
                height: 1.2,
              ),
            ),
            const Spacer(),
            if (_selectedTag != null)
              _clearTagButton(),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.0,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: topics.length,
          itemBuilder: (context, index) {
            return _buildEnhancedTopicCard(topics[index], index);
          },
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildEnhancedTopicCard(LearningTopic topic, int index) {
    final progress = _userProgress.topicProgress[topic.id] ?? 0.0;
    final score = _userProgress.topicScores[topic.id];
    final isCompleted = progress >= 100.0;
    final hasStarted = progress > 0.0;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(
            0,
            (1 - _animationController.value) * 50 * (index % 3 + 1),
          ),
          child: Opacity(
            opacity: _animationController.value,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isCompleted
                      ? Colors.green.withOpacity(0.3)
                      : hasStarted
                      ? topic.level.color.withOpacity(0.3)
                      : AppTheme.cardLightGray.withOpacity(0.5),
                  width: isCompleted ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isCompleted
                        ? Colors.green.withOpacity(0.12)
                        : hasStarted
                        ? topic.level.color.withOpacity(0.12)
                        : Colors.black.withOpacity(0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _openTopicDetail(topic),
                  child: Column(
                    children: [
                      // Header section with icon and tag
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: isCompleted
                                      ? [
                                          Colors.green.withOpacity(0.2),
                                          Colors.green.withOpacity(0.1),
                                        ]
                                      : hasStarted
                                      ? [
                                          topic.level.color.withValues(
                                            alpha: 0.2,
                                          ),
                                          topic.level.color.withValues(
                                            alpha: 0.1,
                                          ),
                                        ]
                                      : [
                                          AppTheme.cardLightGray.withValues(
                                            alpha: 0.3,
                                          ),
                                          AppTheme.cardLightGray.withValues(
                                            alpha: 0.1,
                                          ),
                                        ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                isCompleted ? Icons.check_circle : topic.icon,
                                color: isCompleted
                                    ? Colors.green
                                    : hasStarted
                                    ? topic.level.color
                                    : AppTheme.textMedium,
                                size: 20,
                              ),
                            ),
                            const Spacer(),
                            if (topic.tags.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: topic.level.color.withValues(
                                    alpha: 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  topic.tags.first,
                                  style: AppTheme.bodySmall.copyWith(
                                    fontSize: 9,
                                    color: topic.level.color,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Content section
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                topic.title,
                                style: AppTheme.heading3.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                  color: AppTheme.textDark,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Expanded(
                                child: Text(
                                  topic.description,
                                  style: AppTheme.bodyMedium.copyWith(
                                    fontSize: 11,
                                    color: AppTheme.textMedium,
                                    height: 1.3,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Footer section
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                        child: Column(
                          children: [
                            if (hasStarted) ...[
                              Container(
                                height: 3,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(2),
                                  color: AppTheme.cardLightGray,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(2),
                                  child: LinearProgressIndicator(
                                    value: progress / 100,
                                    backgroundColor: Colors.transparent,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      isCompleted
                                          ? Colors.green
                                          : topic.level.color,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time_outlined,
                                  size: 12,
                                  color: AppTheme.textLight,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  topic.estimatedTime,
                                  style: AppTheme.bodySmall.copyWith(
                                    fontSize: 11,
                                    color: AppTheme.textLight,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Spacer(),
                                if (score != null)
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.star,
                                        size: 12,
                                        color: Colors.amber[600],
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        '$score%',
                                        style: AppTheme.bodySmall.copyWith(
                                          fontSize: 11,
                                          color: Colors.amber[600],
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  )
                                else if (isCompleted)
                                  Text(
                                    'Completed',
                                    style: AppTheme.bodySmall.copyWith(
                                      fontSize: 11,
                                      color: Colors.green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )
                                else if (hasStarted)
                                  Text(
                                    '${progress.round()}%',
                                    style: AppTheme.bodySmall.copyWith(
                                      fontSize: 11,
                                      color: topic.level.color,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _openTopicDetail(LearningTopic topic) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            TopicDetailScreen(
              topic: topic,
              userProgress: _userProgress.topicProgress[topic.id] ?? 0.0,
              onProgressUpdate: (progress, score) =>
                  _updateProgress(topic.id, progress, score),
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));

          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  // ---- Filters & Search ----
  Widget _buildSearchAndFilters(
    SkillLevel level,
    List<LearningTopic> topics,
  ) {
    final tags = _uniqueTags(topics);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search field
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
            boxShadow: AppTheme.cardShadow,
          ),
          child: TextField(
            onChanged: (v) => setState(() => _searchQuery = v.trim()),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search topics, tags…',
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingM,
                vertical: 0,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Status pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _statusChip('All', TopicStatus.all),
              const SizedBox(width: 8),
              _statusChip('In progress', TopicStatus.started),
              const SizedBox(width: 8),
              _statusChip('Completed', TopicStatus.completed),
            ],
          ),
        ),
        if (tags.isNotEmpty) ...[
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final t in tags) _tagChip(t),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Set<String> _uniqueTags(List<LearningTopic> topics) {
    final s = <String>{};
    for (final t in topics) {
      s.addAll(t.tags);
    }
    return s;
  }

  List<LearningTopic> _filterTopics(List<LearningTopic> topics) {
    return topics.where((t) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          t.title.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q) ||
          t.tags.any((tag) => tag.toLowerCase().contains(q));

      final matchesTag = _selectedTag == null || t.tags.contains(_selectedTag);

      final prog = _userProgress.topicProgress[t.id] ?? 0.0;
      final matchesStatus = _statusFilter == TopicStatus.all ||
          (_statusFilter == TopicStatus.started && prog > 0 && prog < 100) ||
          (_statusFilter == TopicStatus.completed && prog >= 100);

      return matchesSearch && matchesTag && matchesStatus;
    }).toList();
  }

  Widget _statusChip(String label, TopicStatus status) {
    final selected = _statusFilter == status;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _statusFilter = status),
      selectedColor: AppTheme.accentSkyBlue.withOpacity(0.15),
      labelStyle: AppTheme.bodySmall.copyWith(
        color: selected ? AppTheme.primaryNavy : AppTheme.textMedium,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: selected
              ? AppTheme.accentSkyBlue
              : AppTheme.cardLightGray,
        ),
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _tagChip(String tag) {
    final selected = _selectedTag == tag;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(tag),
        selected: selected,
        onSelected: (_) => setState(() => _selectedTag = selected ? null : tag),
        selectedColor: AppTheme.secondaryEmerald.withOpacity(0.15),
        labelStyle: AppTheme.bodySmall.copyWith(
          color: selected ? AppTheme.primaryNavy : AppTheme.textMedium,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: selected
                ? AppTheme.secondaryEmerald
                : AppTheme.cardLightGray,
          ),
        ),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Widget _clearTagButton() {
    return GestureDetector(
      onTap: () => setState(() => _selectedTag = null),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.close, size: 14, color: AppTheme.textMedium),
            SizedBox(width: 6),
            Text('Clear tag', style: TextStyle(fontSize: 12, color: AppTheme.textMedium)),
          ],
        ),
      ),
    );
  }
}

class BackgroundPatternPainter extends CustomPainter {
  final double animation;

  BackgroundPatternPainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.fill;

    const radius = 40.0;
    final spacing = radius * 2.5;

    for (double x = -radius; x < size.width + radius; x += spacing) {
      for (double y = -radius; y < size.height + radius; y += spacing) {
        final offset = Offset(x + (animation * 20), y + (animation * 30));
        canvas.drawCircle(offset, radius * (0.5 + animation * 0.5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
