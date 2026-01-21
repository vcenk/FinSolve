import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// List tile for recent problems
class RecentProblemTile extends StatelessWidget {
  const RecentProblemTile({
    required this.title,
    required this.type,
    required this.time,
    required this.onTap,
    super.key,
  });

  final String title;
  final String type;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.calculate,
          color: AppTheme.primaryColor,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        type,
        style: const TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 12,
        ),
      ),
      trailing: Text(
        time,
        style: const TextStyle(
          color: AppTheme.textTertiary,
          fontSize: 12,
        ),
      ),
    );
  }
}
