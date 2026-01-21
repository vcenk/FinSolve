import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/calculators/financial_calculator.dart';
import '../theme/app_theme.dart';

/// Widget to display calculation results with step-by-step breakdown
class CalculationResultView extends StatelessWidget {
  const CalculationResultView({
    required this.result,
    super.key,
  });

  final CalculationResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Result Header
        Container(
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
                'Result',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppTheme.successColor,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                _formatValue(result.value),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppTheme.successColor,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              if (result.interpretation != null) ...[
                const SizedBox(height: 8),
                Text(
                  result.interpretation!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.successColor.withValues(alpha: 0.8),
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Formula (if available)
        if (result.formula != null) ...[
          _buildSectionHeader(context, 'Formula'),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              result.formula!,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Step-by-Step Solution
        _buildSectionHeader(context, 'Step-by-Step Solution'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: result.steps.asMap().entries.map((entry) {
                final index = entry.key;
                final step = entry.value;
                return _buildStepItem(context, index, step);
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Copy Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _copyToClipboard(context),
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy Solution'),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppTheme.textSecondary,
            ),
      ),
    );
  }

  Widget _buildStepItem(BuildContext context, int index, String step) {
    // Check if this is a header line (ends with :)
    final isHeader = step.endsWith(':') || step.startsWith('Given') || step.startsWith('Formula') || step.startsWith('Step');
    final isResult = step.contains('=') && (step.contains('PV =') || step.contains('FV =') || step.contains('NPV =') || step.contains('ROE ='));

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        step,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isHeader || isResult ? FontWeight.w600 : FontWeight.normal,
          color: isResult ? AppTheme.successColor : AppTheme.textPrimary,
          fontFamily: step.contains('=') ? 'monospace' : null,
        ),
      ),
    );
  }

  String _formatValue(double value) {
    // Check if value is a percentage (between -1 and 1 but not a large number)
    if (value.abs() < 1 && value != 0) {
      return '${(value * 100).toStringAsFixed(2)}%';
    }

    // Large numbers
    if (value.abs() >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(2)}M';
    }

    // Regular currency format
    if (value.abs() >= 100) {
      return '\$${value.toStringAsFixed(2)}';
    }

    // Small numbers (could be ratios)
    if (value.abs() >= 0.01) {
      return value.toStringAsFixed(4);
    }

    return value.toStringAsFixed(6);
  }

  void _copyToClipboard(BuildContext context) {
    final buffer = StringBuffer();

    if (result.formula != null) {
      buffer.writeln('Formula: ${result.formula}');
      buffer.writeln();
    }

    buffer.writeln('Solution:');
    for (final step in result.steps) {
      buffer.writeln(step);
    }

    buffer.writeln();
    buffer.writeln('Result: ${_formatValue(result.value)}');

    if (result.interpretation != null) {
      buffer.writeln(result.interpretation);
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
