import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/providers/auth_provider.dart';
import '../../shared/constants/app_constants.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/calculator_card.dart';
import '../../shared/widgets/recent_problem_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            // Open drawer or settings
            context.push(AppRoutes.settings);
          },
        ),
        title: const Text('FinSolve'),
        actions: [
          userProfile.when(
            data: (profile) {
              if (profile.subscriptionTier != SubscriptionTier.free) {
                return Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.accentColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: AppTheme.accentColor, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        profile.subscriptionTier.displayName,
                        style: const TextStyle(
                          color: AppTheme.accentColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return TextButton(
                onPressed: () {
                  // Navigate to upgrade screen
                },
                child: const Text('Upgrade'),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting Section
            _buildGreetingSection(context, ref),
            const SizedBox(height: 24),

            // Scan Problem Card
            _buildScanCard(context),
            const SizedBox(height: 24),

            // Quick Calculators Section
            _buildQuickCalculatorsSection(context),
            const SizedBox(height: 24),

            // Recent Problems Section
            _buildRecentProblemsSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildGreetingSection(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider);

    return userProfile.when(
      data: (profile) {
        final hour = DateTime.now().hour;
        String greeting;
        if (hour < 12) {
          greeting = 'Good morning';
        } else if (hour < 17) {
          greeting = 'Good afternoon';
        } else {
          greeting = 'Good evening';
        }

        final name = profile.displayName ?? 'there';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$greeting, $name!',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            if (profile.targetExam != null) ...[
              Row(
                children: [
                  Text(
                    profile.targetExam!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: AppTheme.textTertiary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${profile.remainingSolves} solves remaining',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ] else ...[
              Text(
                '${profile.remainingSolves} solves remaining this month',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ],
          ],
        );
      },
      loading: () => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welcome!'),
        ],
      ),
      error: (_, __) => const Text('Welcome to FinSolve!'),
    );
  }

  Widget _buildScanCard(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(AppRoutes.scan),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.primaryColor, Color(0xFF3B82F6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Tap to scan a problem',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Take a photo or upload from gallery',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildScanOption(Icons.camera_alt, 'Camera'),
                const SizedBox(width: 24),
                _buildScanOption(Icons.photo_library, 'Gallery'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanOption(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickCalculatorsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Quick Calculators',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            TextButton(
              onPressed: () => context.push(AppRoutes.calculators),
              child: const Text('See all'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            CalculatorCard(
              icon: Icons.trending_up,
              label: 'TVM',
              color: const Color(0xFF3B82F6),
              onTap: () => context.push(AppRoutes.tvmCalculator),
            ),
            CalculatorCard(
              icon: Icons.show_chart,
              label: 'Bond',
              color: const Color(0xFF10B981),
              onTap: () => context.push(AppRoutes.bondCalculator),
            ),
            CalculatorCard(
              icon: Icons.attach_money,
              label: 'NPV',
              color: const Color(0xFFF59E0B),
              onTap: () => context.push(AppRoutes.npvCalculator),
            ),
            CalculatorCard(
              icon: Icons.analytics,
              label: 'CAPM',
              color: const Color(0xFF8B5CF6),
              onTap: () => context.push(AppRoutes.capmCalculator),
            ),
            CalculatorCard(
              icon: Icons.pie_chart,
              label: 'Ratios',
              color: const Color(0xFFEC4899),
              onTap: () => context.push(AppRoutes.ratioCalculator),
            ),
            CalculatorCard(
              icon: Icons.more_horiz,
              label: 'More',
              color: const Color(0xFF6B7280),
              onTap: () => context.push(AppRoutes.calculators),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentProblemsSection(BuildContext context) {
    // TODO: Load from actual history
    final recentProblems = <Map<String, dynamic>>[
      {
        'title': 'Bond Pricing - YTM',
        'type': 'Fixed Income',
        'time': '2h ago',
      },
      {
        'title': 'NPV Calculation',
        'type': 'Time Value of Money',
        'time': '5h ago',
      },
      {
        'title': 'CAPM Expected Return',
        'type': 'Portfolio Management',
        'time': '1d ago',
      },
    ];

    if (recentProblems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Problems',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Card(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recentProblems.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final problem = recentProblems[index];
              return RecentProblemTile(
                title: problem['title'] as String,
                type: problem['type'] as String,
                time: problem['time'] as String,
                onTap: () {
                  // Navigate to problem solution
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
