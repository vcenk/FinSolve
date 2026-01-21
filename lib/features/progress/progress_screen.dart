import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/user_profile.dart';
import '../../shared/constants/app_constants.dart';
import '../../shared/theme/app_theme.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // TODO: Replace with actual data from provider
    final stats = UserStats(
      totalProblemsSolved: 312,
      problemsThisWeek: 47,
      studyTimeMinutes: 192,
      currentStreak: 5,
      longestStreak: 12,
      overallAccuracy: 78,
      topicProgress: [
        TopicProgress(
          id: '1',
          userId: '',
          topic: 'Time Value of Money',
          problemsAttempted: 85,
          problemsCorrect: 72,
        ),
        TopicProgress(
          id: '2',
          userId: '',
          topic: 'Fixed Income',
          problemsAttempted: 60,
          problemsCorrect: 42,
        ),
        TopicProgress(
          id: '3',
          userId: '',
          topic: 'Derivatives',
          problemsAttempted: 40,
          problemsCorrect: 16,
        ),
        TopicProgress(
          id: '4',
          userId: '',
          topic: 'Equity Valuation',
          problemsAttempted: 50,
          problemsCorrect: 39,
        ),
        TopicProgress(
          id: '5',
          userId: '',
          topic: 'Portfolio Management',
          problemsAttempted: 45,
          problemsCorrect: 27,
        ),
        TopicProgress(
          id: '6',
          userId: '',
          topic: 'Ethics',
          problemsAttempted: 32,
          problemsCorrect: 29,
        ),
      ],
      weakestTopic: 'Derivatives',
      strongestTopic: 'Ethics',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Weekly Stats
            _buildWeeklyStats(context, stats),
            const SizedBox(height: 24),

            // Topic Mastery
            _buildTopicMasterySection(context, stats),
            const SizedBox(height: 24),

            // Focus Area
            if (stats.weakestTopic != null)
              _buildFocusArea(context, stats.weakestTopic!),
            const SizedBox(height: 24),

            // Monthly Stats
            _buildMonthlyStats(context, stats),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyStats(BuildContext context, UserStats stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This Week',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Problems Solved',
                    stats.problemsThisWeek.toString(),
                    Icons.check_circle_outline,
                    AppTheme.primaryColor,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Study Time',
                    stats.formattedStudyTime,
                    Icons.timer_outlined,
                    AppTheme.secondaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Streak
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.local_fire_department,
                    color: AppTheme.accentColor,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${stats.currentStreak} day streak!',
                    style: const TextStyle(
                      color: AppTheme.accentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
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

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildTopicMasterySection(BuildContext context, UserStats stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Topic Mastery',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: stats.topicProgress.map((topic) {
                return _buildTopicProgressItem(context, topic);
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopicProgressItem(BuildContext context, TopicProgress topic) {
    final accuracy = topic.accuracy;
    final color = _getAccuracyColor(accuracy);
    final isWeak = accuracy < 50;
    final isStrong = accuracy >= 90;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  topic.topic,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (isWeak)
                const Icon(
                  Icons.warning_amber,
                  color: AppTheme.warningColor,
                  size: 18,
                ),
              if (isStrong)
                const Icon(
                  Icons.star,
                  color: AppTheme.accentColor,
                  size: 18,
                ),
              const SizedBox(width: 8),
              Text(
                '${accuracy.toStringAsFixed(0)}%',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: accuracy / 100,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Color _getAccuracyColor(double accuracy) {
    if (accuracy >= 80) return AppTheme.successColor;
    if (accuracy >= 60) return AppTheme.secondaryColor;
    if (accuracy >= 40) return AppTheme.warningColor;
    return AppTheme.errorColor;
  }

  Widget _buildFocusArea(BuildContext context, String topic) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.warningColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.warningColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber,
            color: AppTheme.warningColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Focus Area',
                  style: TextStyle(
                    color: AppTheme.warningColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  topic,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // Start practice session for weak topic
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.warningColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Practice'),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyStats(BuildContext context, UserStats stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(
                    '${stats.totalProblemsSolved}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    'Total Problems',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: Colors.grey[300],
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    '${stats.overallAccuracy.toStringAsFixed(0)}%',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _getAccuracyColor(stats.overallAccuracy),
                        ),
                  ),
                  Text(
                    'Accuracy',
                    style: Theme.of(context).textTheme.bodySmall,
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
