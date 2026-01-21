import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/problem.dart';
import '../../core/router/app_router.dart';
import '../../core/services/problem_solver_service.dart';
import '../../shared/constants/app_constants.dart';
import '../../shared/theme/app_theme.dart';

class SolutionScreen extends ConsumerWidget {
  const SolutionScreen({
    this.problemId,
    super.key,
  });

  final String? problemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(problemSolverProvider);

    if (state.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Solving...'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final solvedProblem = state.solvedProblem;
    if (solvedProblem == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Solution'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: AppTheme.errorColor,
              ),
              const SizedBox(height: 16),
              Text(
                state.error ?? 'No solution available',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.scan),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Solution'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: () => _copySolution(context, solvedProblem.solution),
            tooltip: 'Copy solution',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'practice':
                  // Navigate to practice similar problems
                  break;
                case 'save':
                  // Save to favorites
                  break;
                case 'share':
                  // Share solution
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'practice',
                child: ListTile(
                  leading: Icon(Icons.refresh),
                  title: Text('Practice Similar'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'save',
                child: ListTile(
                  leading: Icon(Icons.bookmark_outline),
                  title: Text('Save'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'share',
                child: ListTile(
                  leading: Icon(Icons.share),
                  title: Text('Share'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Problem Card
            _buildProblemCard(context, solvedProblem.problem),
            const SizedBox(height: 20),

            // Answer Card
            _buildAnswerCard(context, solvedProblem.solution),
            const SizedBox(height: 20),

            // Step-by-Step Solution
            _buildStepsSection(context, solvedProblem.solution),
            const SizedBox(height: 20),

            // Concept Explanation (if available)
            if (solvedProblem.solution.concept != null)
              _buildConceptCard(context, solvedProblem.solution.concept!),

            const SizedBox(height: 24),

            // Action Buttons
            _buildActionButtons(context, ref, solvedProblem),
          ],
        ),
      ),
    );
  }

  Widget _buildProblemCard(BuildContext context, Problem problem) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Problem',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    problem.type.displayName,
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              problem.text,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerCard(BuildContext context, Solution solution) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.successColor.withValues(alpha: 0.1),
            AppTheme.successColor.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.successColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Answer',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppTheme.successColor,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            solution.answer,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppTheme.successColor,
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          if (solution.interpretation != null) ...[
            const SizedBox(height: 8),
            Text(
              solution.interpretation!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.successColor.withValues(alpha: 0.8),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStepsSection(BuildContext context, Solution solution) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Step-by-Step Solution',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            _buildModelBadge(context, solution.model),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Formula (if available)
                if (solution.formula != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Formula',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          solution.formula!,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Given values (if available)
                if (solution.givenValues != null &&
                    solution.givenValues!.isNotEmpty) ...[
                  const Text(
                    'Given',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: solution.givenValues!.entries.map((entry) {
                      return Chip(
                        label: Text(
                          '${entry.key} = ${entry.value}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: Colors.grey[100],
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],

                // Steps
                ...solution.steps.map((step) => _buildStep(context, step)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep(BuildContext context, SolutionStep step) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${step.stepNumber}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  step.content,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                ),
                if (step.calculation != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      step.calculation!,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModelBadge(BuildContext context, AIModel model) {
    final color = switch (model) {
      AIModel.builtIn => AppTheme.successColor,
      AIModel.cache => AppTheme.successColor,
      AIModel.deepseek => const Color(0xFF6366F1),
      AIModel.gemini => const Color(0xFF4285F4),
      AIModel.gpt4o => const Color(0xFF10A37F),
      AIModel.claude => const Color(0xFFD97706),
    };

    final cost = model.costPerProblem > 0
        ? '\$${model.costPerProblem.toStringAsFixed(3)}'
        : 'Free';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            model == AIModel.builtIn || model == AIModel.cache
                ? Icons.bolt
                : Icons.auto_awesome,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            cost,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConceptCard(BuildContext context, String concept) {
    return Card(
      color: AppTheme.infoColor.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: AppTheme.infoColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Key Concept',
                  style: TextStyle(
                    color: AppTheme.infoColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              concept,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    WidgetRef ref,
    SolvedProblem solvedProblem,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  // Navigate to practice similar
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Practice Similar'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  // Navigate to save
                },
                icon: const Icon(Icons.bookmark_outline),
                label: const Text('Save'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              context.push(
                AppRoutes.tutor,
                extra: solvedProblem.problem.id,
              );
            },
            icon: const Icon(Icons.chat),
            label: const Text('Ask Follow-up Question'),
          ),
        ),
      ],
    );
  }

  void _copySolution(BuildContext context, Solution solution) {
    final buffer = StringBuffer();
    buffer.writeln('Problem: ${solution.problemId}');
    buffer.writeln('');
    buffer.writeln('Answer: ${solution.answer}');
    buffer.writeln('');
    buffer.writeln('Steps:');
    for (final step in solution.steps) {
      buffer.writeln('${step.stepNumber}. ${step.title}');
      buffer.writeln('   ${step.content}');
    }

    Clipboard.setData(ClipboardData(text: buffer.toString()));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Solution copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
