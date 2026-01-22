import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../shared/theme/app_theme.dart';

class CalculatorsScreen extends StatefulWidget {
  const CalculatorsScreen({super.key});

  @override
  State<CalculatorsScreen> createState() => _CalculatorsScreenState();
}

class _CalculatorsScreenState extends State<CalculatorsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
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
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: CustomScrollView(
        slivers: [
          // Custom App Bar
          SliverAppBar(
            floating: true,
            backgroundColor: AppTheme.backgroundLight,
            elevation: 0,
            expandedHeight: 120,
            flexibleSpace: FlexibleSpaceBar(
              background: Padding(
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Financial Calculators',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Professional tools for CFA, CPA & CMA exams',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Calculator Categories
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  children: [
                    _buildCategory(
                      context,
                      'Time Value of Money',
                      'Core TVM calculations',
                      Icons.timeline_rounded,
                      AppTheme.primaryGradient,
                      [
                        _CalculatorItem(
                          'TVM Calculator',
                          'PV, FV, PMT, N, I/Y',
                          Icons.calculate_rounded,
                          () => context.push(AppRoutes.tvmCalculator),
                        ),
                        _CalculatorItem(
                          'NPV Calculator',
                          'Net Present Value',
                          Icons.trending_up_rounded,
                          () => context.push(AppRoutes.npvCalculator),
                        ),
                        _CalculatorItem(
                          'IRR Calculator',
                          'Internal Rate of Return',
                          Icons.show_chart_rounded,
                          () {},
                        ),
                        _CalculatorItem(
                          'Perpetuity',
                          'Perpetual cash flows',
                          Icons.all_inclusive_rounded,
                          () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildCategory(
                      context,
                      'Fixed Income',
                      'Bond analysis tools',
                      Icons.account_balance_rounded,
                      AppTheme.successGradient,
                      [
                        _CalculatorItem(
                          'Bond Price',
                          'Price from YTM & coupon',
                          Icons.price_change_rounded,
                          () => context.push(AppRoutes.bondCalculator),
                        ),
                        _CalculatorItem(
                          'Duration',
                          'Macaulay & Modified',
                          Icons.timer_rounded,
                          () {},
                        ),
                        _CalculatorItem(
                          'Convexity',
                          'Price sensitivity',
                          Icons.graphic_eq_rounded,
                          () {},
                        ),
                        _CalculatorItem(
                          'Current Yield',
                          'Annual coupon / price',
                          Icons.percent_rounded,
                          () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildCategory(
                      context,
                      'Portfolio Management',
                      'Risk & return analysis',
                      Icons.pie_chart_rounded,
                      const LinearGradient(
                        colors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      [
                        _CalculatorItem(
                          'CAPM',
                          'Expected return from beta',
                          Icons.trending_up_rounded,
                          () => context.push(AppRoutes.capmCalculator),
                        ),
                        _CalculatorItem(
                          'Sharpe Ratio',
                          'Risk-adjusted return',
                          Icons.assessment_rounded,
                          () {},
                        ),
                        _CalculatorItem(
                          'Portfolio Beta',
                          'Weighted average beta',
                          Icons.balance_rounded,
                          () {},
                        ),
                        _CalculatorItem(
                          "Jensen's Alpha",
                          'Excess return',
                          Icons.add_chart_rounded,
                          () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildCategory(
                      context,
                      'Financial Ratios',
                      'Comprehensive ratio analysis',
                      const LinearGradient(
                        colors: [Color(0xFFEC4899), Color(0xFFF472B6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      const LinearGradient(
                        colors: [Color(0xFFEC4899), Color(0xFFF472B6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      [
                        _CalculatorItem(
                          'Ratio Calculator',
                          'All financial ratios',
                          Icons.analytics_rounded,
                          () => context.push(AppRoutes.ratioCalculator),
                        ),
                        _CalculatorItem(
                          'DuPont Analysis',
                          '3 & 5 factor decomposition',
                          Icons.account_tree_rounded,
                          () {},
                        ),
                        _CalculatorItem(
                          'Liquidity Ratios',
                          'Current, Quick, Cash',
                          Icons.water_drop_rounded,
                          () {},
                        ),
                        _CalculatorItem(
                          'Valuation Ratios',
                          'P/E, P/B, EV/EBITDA',
                          Icons.monetization_on_rounded,
                          () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildCategory(
                      context,
                      'Derivatives',
                      'Option pricing models',
                      AppTheme.warmGradient,
                      AppTheme.warmGradient,
                      [
                        _CalculatorItem(
                          'Black-Scholes',
                          'Option pricing model',
                          Icons.candlestick_chart_rounded,
                          () {},
                        ),
                        _CalculatorItem(
                          'Put-Call Parity',
                          'Option relationship',
                          Icons.compare_arrows_rounded,
                          () {},
                        ),
                        _CalculatorItem(
                          'Option Greeks',
                          'Delta, Gamma, Theta, Vega',
                          Icons.functions_rounded,
                          () {},
                        ),
                        _CalculatorItem(
                          'Binomial Model',
                          'Multi-period pricing',
                          Icons.grid_view_rounded,
                          () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategory(
    BuildContext context,
    String title,
    String subtitle,
    dynamic iconGradient,
    LinearGradient gradient,
    List<_CalculatorItem> items,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: gradient.colors.first.withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  iconGradient is LinearGradient
                      ? Icons.category_rounded
                      : (title.contains('Time')
                          ? Icons.timeline_rounded
                          : title.contains('Fixed')
                              ? Icons.account_balance_rounded
                              : title.contains('Portfolio')
                                  ? Icons.pie_chart_rounded
                                  : title.contains('Ratios')
                                      ? Icons.analytics_rounded
                                      : Icons.candlestick_chart_rounded),
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  '${items.length} tools',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Calculator Items
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppTheme.softShadow,
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isLast = index == items.length - 1;
              return _buildCalculatorTile(context, item, isLast, gradient);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCalculatorTile(
    BuildContext context,
    _CalculatorItem item,
    bool isLast,
    LinearGradient gradient,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          item.onTap();
        },
        borderRadius: BorderRadius.vertical(
          top: isLast ? Radius.zero : const Radius.circular(0),
          bottom: isLast ? const Radius.circular(20) : Radius.zero,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // Icon
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          gradient.colors.first.withOpacity(0.15),
                          gradient.colors.last.withOpacity(0.08),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      item.icon,
                      color: gradient.colors.first,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.subtitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Arrow
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.backgroundLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppTheme.textTertiary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            if (!isLast)
              Divider(
                height: 1,
                indent: 74,
                endIndent: 16,
                color: Colors.grey.withOpacity(0.1),
              ),
          ],
        ),
      ),
    );
  }
}

class _CalculatorItem {
  const _CalculatorItem(
    this.title,
    this.subtitle,
    this.icon,
    this.onTap,
  );

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
}
