/// Application constants for FinGenius
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'FinGenius';
  static const String appVersion = '1.0.0';

  // Supabase Configuration
  // Values loaded from environment variables at build time
  // See main.dart for validation
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://your-project.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'your-anon-key',
  );

  // API Endpoints
  static const String solveProblemEndpoint = '/functions/v1/solve-problem';
  static const String followUpEndpoint = '/functions/v1/follow-up';

  // Subscription Tiers
  static const int freeTierSolves = 20;
  static const int starterTierSolves = 300;
  static const int proTierSolves = 1000;
  static const int unlimitedTierSolves = 3000;

  // Follow-up limits per problem
  static const int freeFollowUps = 2;
  static const int starterFollowUps = 5;
  static const int proFollowUps = -1; // Unlimited

  // Pricing (USD)
  static const double starterPrice = 9.99;
  static const double proPrice = 19.99;
  static const double unlimitedPrice = 34.99;
  static const double annualPrice = 149.99;

  // Cache Settings
  static const int maxCachedProblems = 1000;
  static const Duration cacheDuration = Duration(days: 30);

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 12.0;
  static const double cardElevation = 2.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Problem Types
  static const List<String> problemCategories = [
    'Time Value of Money',
    'Fixed Income',
    'Derivatives',
    'Equity Valuation',
    'Portfolio Management',
    'Financial Ratios',
    'Accounting',
    'Tax',
    'Ethics',
  ];

  // Supported Exams
  static const List<String> supportedExams = [
    'CFA Level 1',
    'CFA Level 2',
    'CFA Level 3',
    'CPA FAR',
    'CPA AUD',
    'CPA REG',
    'CPA BEC',
    'CMA Part 1',
    'CMA Part 2',
    'FRM Part 1',
    'FRM Part 2',
    'ACCA',
  ];
}

/// Subscription tier enum
enum SubscriptionTier {
  free('free', 'Free', 20, 2),
  starter('starter', 'Starter', 300, 5),
  pro('pro', 'Pro', 1000, -1),
  unlimited('unlimited', 'Unlimited', 3000, -1);

  const SubscriptionTier(
    this.id,
    this.displayName,
    this.monthlysolves,
    this.followUpsPerProblem,
  );

  final String id;
  final String displayName;
  final int monthlysolves;
  final int followUpsPerProblem;

  bool get hasUnlimitedFollowUps => followUpsPerProblem == -1;
}

/// Problem type classification
enum ProblemType {
  tvm('TVM', 'Time Value of Money'),
  fixedIncome('FIXED_INCOME', 'Fixed Income'),
  derivatives('DERIVATIVES', 'Derivatives'),
  equity('EQUITY', 'Equity Valuation'),
  portfolio('PORTFOLIO', 'Portfolio Management'),
  ratios('RATIOS', 'Financial Ratios'),
  accounting('ACCOUNTING', 'Accounting'),
  tax('TAX', 'Tax'),
  ethics('ETHICS', 'Ethics'),
  unknown('UNKNOWN', 'Other');

  const ProblemType(this.id, this.displayName);

  final String id;
  final String displayName;
}

/// AI Model types for routing
enum AIModel {
  builtIn('built-in', 'Built-in Calculator', 0),
  cache('cache', 'Cached Response', 0),
  deepseek('deepseek', 'DeepSeek V3', 0.001),
  gemini('gemini', 'Gemini Flash', 0.003),
  gpt4o('gpt4o', 'GPT-4o', 0.015),
  claude('claude', 'Claude Haiku', 0.002);

  const AIModel(this.id, this.displayName, this.costPerProblem);

  final String id;
  final String displayName;
  final double costPerProblem;
}
