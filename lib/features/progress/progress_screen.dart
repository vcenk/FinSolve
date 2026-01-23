import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/user_profile.dart';
import '../../shared/theme/app_theme.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  int _selectedTimeRange = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final stats = UserStats(
      totalProblemsSolved: 312,
      problemsThisWeek: 47,
      studyTimeMinutes: 7590,
      currentStreak: 5,
      longestStreak: 12,
      overallAccuracy: 84.2,
      topicProgress: [
        TopicProgress(id: '1', userId: '', topic: 'Ethics & Professional Standards', problemsAttempted: 124, problemsCorrect: 114),
        TopicProgress(id: '2', userId: '', topic: 'Quantitative Methods', problemsAttempted: 89, problemsCorrect: 66),
        TopicProgress(id: '3', userId: '', topic: 'Derivatives & Alternatives', problemsAttempted: 45, problemsCorrect: 22),
      ],
      weakestTopic: 'Derivatives & Alternatives',
      strongestTopic: 'Ethics',
    );

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBackgroundColor : AppTheme.backgroundLight,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: CustomScrollView(
          slivers: [
            _buildAppBar(context, isDark),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildExamCountdown(context, isDark),
                  _buildQuickStats(context, stats, isDark),
                  _buildPerformanceTrend(context, isDark),
                  _buildTopicMastery(context, stats, isDark),
                  _buildAIRecommendations(context, isDark),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar(BuildContext context, bool isDark) {
    return SliverAppBar(
      floating: true,
      backgroundColor: isDark
          ? AppTheme.darkBackgroundColor.withOpacity(0.8)
          : AppTheme.backgroundLight.withOpacity(0.8),
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.chevron_left, color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary, size: 28),
        onPressed: () => context.pop(),
      ),
      title: Column(
        children: [
          Text('CFA Level I', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary)),
          Text('STUDY ANALYTICS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: isDark ? AppTheme.darkTextSecondary : AppTheme.textTertiary)),
        ],
      ),
      centerTitle: true,
      actions: [
        IconButton(icon: Icon(Icons.share, color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary), onPressed: () {}),
      ],
    );
  }

  Widget _buildExamCountdown(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('EXAM COUNTDOWN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryColor, letterSpacing: 0.5)),
                  const SizedBox(height: 4),
                  Text('42 Days Left', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary)),
                ],
              ),
            ),
            Container(width: 2, height: 40, color: AppTheme.primaryColor.withOpacity(0.2)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('TARGET SCORE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryColor, letterSpacing: 0.5)),
                  const SizedBox(height: 4),
                  Text('75%', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context, UserStats stats, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCardColor : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppTheme.darkBorderColor : Colors.grey.withOpacity(0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('READINESS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5, color: isDark ? AppTheme.darkTextSecondary : AppTheme.textTertiary)),
                      Icon(Icons.trending_up, size: 16, color: AppTheme.emeraldAccent),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('${stats.overallAccuracy.toStringAsFixed(1)}%', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary)),
                  const SizedBox(height: 4),
                  Text('+5.4% this week', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.emeraldAccent)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCardColor : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppTheme.darkBorderColor : Colors.grey.withOpacity(0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('STUDY TIME', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5, color: isDark ? AppTheme.darkTextSecondary : AppTheme.textTertiary)),
                      Icon(Icons.schedule, size: 16, color: AppTheme.primaryColor),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('126.5h', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary)),
                  const SizedBox(height: 4),
                  Text('12.4h avg/week', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkTextSecondary : AppTheme.textTertiary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceTrend(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Performance Trend', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary)),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: ['W', 'M', '6M'].asMap().entries.map((entry) {
                    final isSelected = _selectedTimeRange == entry.key;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedTimeRange = entry.key),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? (isDark ? AppTheme.darkCardColor : Colors.white) : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))] : null,
                        ),
                        child: Text(entry.value, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isSelected ? (isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary) : (isDark ? AppTheme.darkTextSecondary : AppTheme.textTertiary))),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkCardColor : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? AppTheme.darkBorderColor : Colors.grey.withOpacity(0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('78%', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary)),
                    const SizedBox(width: 8),
                    Row(children: [Icon(Icons.arrow_upward, size: 14, color: AppTheme.emeraldAccent), Text('8.4%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.emeraldAccent))]),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Mock exam average over 30 days', style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextSecondary : AppTheme.textTertiary)),
                const SizedBox(height: 16),
                SizedBox(height: 160, child: CustomPaint(size: const Size(double.infinity, 160), painter: _ChartPainter(isDark: isDark, primaryColor: AppTheme.primaryColor))),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Week 1', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkTextSecondary : AppTheme.textTertiary)),
                    Text('Week 2', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkTextSecondary : AppTheme.textTertiary)),
                    Text('Week 3', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                    Text('Week 4', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkTextSecondary : AppTheme.textTertiary)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicMastery(BuildContext context, UserStats stats, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Topic Mastery', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary)),
          const SizedBox(height: 16),
          ...stats.topicProgress.map((topic) {
            final accuracy = topic.accuracy;
            final status = accuracy >= 90 ? _TopicStatus.mastered : accuracy >= 70 ? _TopicStatus.improving : _TopicStatus.needsReview;
            return _buildTopicItem(context, topic, status, isDark);
          }),
        ],
      ),
    );
  }

  Widget _buildTopicItem(BuildContext context, TopicProgress topic, _TopicStatus status, bool isDark) {
    final accuracy = topic.accuracy;
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (status) {
      case _TopicStatus.mastered:
        statusColor = AppTheme.emeraldAccent;
        statusIcon = Icons.verified;
        statusText = 'Mastered';
        break;
      case _TopicStatus.improving:
        statusColor = AppTheme.primaryColor;
        statusIcon = Icons.analytics;
        statusText = 'Improving';
        break;
      case _TopicStatus.needsReview:
        statusColor = AppTheme.amberAccent;
        statusIcon = Icons.warning;
        statusText = 'Needs Review';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCardColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppTheme.darkBorderColor : Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [Icon(statusIcon, size: 20, color: statusColor), const SizedBox(width: 8), Flexible(child: Text(topic.topic, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary), overflow: TextOverflow.ellipsis))]),
              Text('${accuracy.toStringAsFixed(0)}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: statusColor)),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            height: 8,
            decoration: BoxDecoration(color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
            child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: accuracy / 100, child: Container(decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(4)))),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${topic.problemsAttempted} Qs Solved', style: TextStyle(fontSize: 10, color: isDark ? AppTheme.darkTextSecondary : AppTheme.textTertiary)),
              Text(statusText, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAIRecommendations(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 8))],
        ),
        child: Stack(
          children: [
            Positioned(right: -16, top: -16, child: Icon(Icons.bolt, size: 96, color: Colors.white.withOpacity(0.2))),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [Icon(Icons.auto_awesome, size: 18, color: Colors.white), const SizedBox(width: 8), Text('AI INSIGHT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.white.withOpacity(0.8)))]),
                const SizedBox(height: 12),
                Text('Boost your score in Fixed Income by 12%', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 8),
                Text('Based on your recent mock results, practicing 20 "Duration & Convexity" questions will likely push your readiness score above 85%.', style: TextStyle(fontSize: 14, height: 1.5, color: Colors.white.withOpacity(0.9))),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => HapticFeedback.mediumImpact(),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Text('Practice Recommended Qs', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)), const SizedBox(width: 8), Icon(Icons.arrow_forward, size: 16, color: AppTheme.primaryColor)],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _TopicStatus { mastered, improving, needsReview }

class _ChartPainter extends CustomPainter {
  final bool isDark;
  final Color primaryColor;

  _ChartPainter({required this.isDark, required this.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round..color = primaryColor;
    final fillPaint = Paint()..style = PaintingStyle.fill..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [primaryColor.withOpacity(0.3), primaryColor.withOpacity(0.0)]).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final points = [Offset(0, size.height * 0.8), Offset(size.width * 0.2, size.height * 0.85), Offset(size.width * 0.4, size.height * 0.55), Offset(size.width * 0.6, size.height * 0.65), Offset(size.width * 0.8, size.height * 0.25), Offset(size.width, size.height * 0.15)];

    final fillPath = Path();
    fillPath.moveTo(points[0].dx, size.height);
    fillPath.lineTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final current = points[i];
      final next = points[i + 1];
      final controlX = (current.dx + next.dx) / 2;
      fillPath.quadraticBezierTo(controlX, current.dy, controlX, (current.dy + next.dy) / 2);
      fillPath.quadraticBezierTo(controlX, next.dy, next.dx, next.dy);
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();
    canvas.drawPath(fillPath, fillPaint);

    final linePath = Path();
    linePath.moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final current = points[i];
      final next = points[i + 1];
      final controlX = (current.dx + next.dx) / 2;
      linePath.quadraticBezierTo(controlX, current.dy, controlX, (current.dy + next.dy) / 2);
      linePath.quadraticBezierTo(controlX, next.dy, next.dx, next.dy);
    }
    canvas.drawPath(linePath, paint);

    final dotPaint = Paint()..style = PaintingStyle.fill..color = primaryColor;
    final whiteDotPaint = Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = Colors.white;
    for (int i = 2; i < points.length; i++) {
      canvas.drawCircle(points[i], 4, dotPaint);
      canvas.drawCircle(points[i], 4, whiteDotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
