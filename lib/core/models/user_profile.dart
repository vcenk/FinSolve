import 'package:equatable/equatable.dart';
import '../../shared/constants/app_constants.dart';

/// User profile model
class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    this.email,
    this.displayName,
    required this.subscriptionTier,
    this.subscriptionExpiresAt,
    required this.solvesUsedThisMonth,
    this.solvesResetDate,
    this.targetExam,
    this.createdAt,
  });

  final String id;
  final String? email;
  final String? displayName;
  final SubscriptionTier subscriptionTier;
  final DateTime? subscriptionExpiresAt;
  final int solvesUsedThisMonth;
  final DateTime? solvesResetDate;
  final String? targetExam;
  final DateTime? createdAt;

  /// Returns remaining solves this month
  int get remainingSolves {
    return subscriptionTier.monthlysolves - solvesUsedThisMonth;
  }

  /// Returns true if user has remaining solves
  bool get canSolve => remainingSolves > 0;

  /// Returns true if subscription is active
  bool get hasActiveSubscription {
    if (subscriptionTier == SubscriptionTier.free) return true;
    if (subscriptionExpiresAt == null) return false;
    return subscriptionExpiresAt!.isAfter(DateTime.now());
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      email: json['email'] as String?,
      displayName: json['display_name'] as String?,
      subscriptionTier: SubscriptionTier.values.firstWhere(
        (t) => t.id == json['subscription_tier'],
        orElse: () => SubscriptionTier.free,
      ),
      subscriptionExpiresAt: json['subscription_expires_at'] != null
          ? DateTime.parse(json['subscription_expires_at'] as String)
          : null,
      solvesUsedThisMonth: json['solves_used_this_month'] as int? ?? 0,
      solvesResetDate: json['solves_reset_date'] != null
          ? DateTime.parse(json['solves_reset_date'] as String)
          : null,
      targetExam: json['target_exam'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'display_name': displayName,
      'subscription_tier': subscriptionTier.id,
      'subscription_expires_at': subscriptionExpiresAt?.toIso8601String(),
      'solves_used_this_month': solvesUsedThisMonth,
      'solves_reset_date': solvesResetDate?.toIso8601String(),
      'target_exam': targetExam,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? id,
    String? email,
    String? displayName,
    SubscriptionTier? subscriptionTier,
    DateTime? subscriptionExpiresAt,
    int? solvesUsedThisMonth,
    DateTime? solvesResetDate,
    String? targetExam,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      subscriptionTier: subscriptionTier ?? this.subscriptionTier,
      subscriptionExpiresAt: subscriptionExpiresAt ?? this.subscriptionExpiresAt,
      solvesUsedThisMonth: solvesUsedThisMonth ?? this.solvesUsedThisMonth,
      solvesResetDate: solvesResetDate ?? this.solvesResetDate,
      targetExam: targetExam ?? this.targetExam,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Create a default anonymous profile
  factory UserProfile.anonymous() {
    return UserProfile(
      id: 'anonymous',
      subscriptionTier: SubscriptionTier.free,
      solvesUsedThisMonth: 0,
      createdAt: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        displayName,
        subscriptionTier,
        subscriptionExpiresAt,
        solvesUsedThisMonth,
        solvesResetDate,
        targetExam,
        createdAt,
      ];
}

/// User progress for a specific topic
class TopicProgress extends Equatable {
  const TopicProgress({
    required this.id,
    required this.userId,
    required this.topic,
    required this.problemsAttempted,
    required this.problemsCorrect,
    this.lastPracticedAt,
  });

  final String id;
  final String userId;
  final String topic;
  final int problemsAttempted;
  final int problemsCorrect;
  final DateTime? lastPracticedAt;

  /// Returns accuracy percentage (0-100)
  double get accuracy {
    if (problemsAttempted == 0) return 0;
    return (problemsCorrect / problemsAttempted) * 100;
  }

  /// Returns mastery level based on accuracy
  String get masteryLevel {
    if (accuracy >= 90) return 'Expert';
    if (accuracy >= 75) return 'Proficient';
    if (accuracy >= 60) return 'Intermediate';
    if (accuracy >= 40) return 'Beginner';
    return 'Needs Practice';
  }

  factory TopicProgress.fromJson(Map<String, dynamic> json) {
    return TopicProgress(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      topic: json['topic'] as String,
      problemsAttempted: json['problems_attempted'] as int? ?? 0,
      problemsCorrect: json['problems_correct'] as int? ?? 0,
      lastPracticedAt: json['last_practiced_at'] != null
          ? DateTime.parse(json['last_practiced_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'topic': topic,
      'problems_attempted': problemsAttempted,
      'problems_correct': problemsCorrect,
      'last_practiced_at': lastPracticedAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        topic,
        problemsAttempted,
        problemsCorrect,
        lastPracticedAt,
      ];
}

/// Overall user statistics
class UserStats extends Equatable {
  const UserStats({
    required this.totalProblemsSolved,
    required this.problemsThisWeek,
    required this.studyTimeMinutes,
    required this.currentStreak,
    required this.longestStreak,
    required this.overallAccuracy,
    required this.topicProgress,
    this.weakestTopic,
    this.strongestTopic,
  });

  final int totalProblemsSolved;
  final int problemsThisWeek;
  final int studyTimeMinutes;
  final int currentStreak;
  final int longestStreak;
  final double overallAccuracy;
  final List<TopicProgress> topicProgress;
  final String? weakestTopic;
  final String? strongestTopic;

  /// Returns study time formatted as hours and minutes
  String get formattedStudyTime {
    final hours = studyTimeMinutes ~/ 60;
    final minutes = studyTimeMinutes % 60;
    if (hours > 0) {
      return '$hours.${(minutes / 60 * 10).round()} hrs';
    }
    return '$minutes min';
  }

  factory UserStats.empty() {
    return const UserStats(
      totalProblemsSolved: 0,
      problemsThisWeek: 0,
      studyTimeMinutes: 0,
      currentStreak: 0,
      longestStreak: 0,
      overallAccuracy: 0,
      topicProgress: [],
    );
  }

  @override
  List<Object?> get props => [
        totalProblemsSolved,
        problemsThisWeek,
        studyTimeMinutes,
        currentStreak,
        longestStreak,
        overallAccuracy,
        topicProgress,
        weakestTopic,
        strongestTopic,
      ];
}
