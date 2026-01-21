import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../shared/constants/app_constants.dart';
import '../../shared/theme/app_theme.dart';

class CalculatorsScreen extends StatelessWidget {
  const CalculatorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Calculators'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        children: [
          _buildCategory(
            context,
            'Time Value of Money',
            Icons.timeline,
            AppTheme.primaryColor,
            [
              _CalculatorItem(
                'TVM Calculator',
                'PV, FV, PMT, N, I/Y',
                () => context.push(AppRoutes.tvmCalculator),
              ),
              _CalculatorItem(
                'NPV Calculator',
                'Net Present Value',
                () => context.push(AppRoutes.npvCalculator),
              ),
              _CalculatorItem(
                'IRR Calculator',
                'Internal Rate of Return',
                () {},
              ),
              _CalculatorItem(
                'Perpetuity',
                'Perpetual cash flows',
                () {},
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildCategory(
            context,
            'Fixed Income',
            Icons.show_chart,
            AppTheme.secondaryColor,
            [
              _CalculatorItem(
                'Bond Price',
                'Price from YTM and coupon',
                () => context.push(AppRoutes.bondCalculator),
              ),
              _CalculatorItem(
                'Duration',
                'Macaulay & Modified',
                () {},
              ),
              _CalculatorItem(
                'Convexity',
                'Bond price sensitivity',
                () {},
              ),
              _CalculatorItem(
                'Current Yield',
                'Annual coupon / price',
                () {},
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildCategory(
            context,
            'Portfolio Management',
            Icons.pie_chart,
            const Color(0xFF8B5CF6),
            [
              _CalculatorItem(
                'CAPM',
                'Expected return from beta',
                () => context.push(AppRoutes.capmCalculator),
              ),
              _CalculatorItem(
                'Sharpe Ratio',
                'Risk-adjusted return',
                () {},
              ),
              _CalculatorItem(
                'Portfolio Beta',
                'Weighted average beta',
                () {},
              ),
              _CalculatorItem(
                "Jensen's Alpha",
                'Excess return',
                () {},
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildCategory(
            context,
            'Financial Ratios',
            Icons.analytics,
            const Color(0xFFEC4899),
            [
              _CalculatorItem(
                'Ratio Calculator',
                'All financial ratios',
                () => context.push(AppRoutes.ratioCalculator),
              ),
              _CalculatorItem(
                'DuPont Analysis',
                '3 & 5 factor decomposition',
                () {},
              ),
              _CalculatorItem(
                'Liquidity Ratios',
                'Current, Quick, Cash',
                () {},
              ),
              _CalculatorItem(
                'Valuation Ratios',
                'P/E, P/B, EV/EBITDA',
                () {},
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildCategory(
            context,
            'Derivatives',
            Icons.candlestick_chart,
            const Color(0xFFF59E0B),
            [
              _CalculatorItem(
                'Black-Scholes',
                'Option pricing model',
                () {},
              ),
              _CalculatorItem(
                'Put-Call Parity',
                'Option relationship',
                () {},
              ),
              _CalculatorItem(
                'Option Greeks',
                'Delta, Gamma, Theta, Vega',
                () {},
              ),
              _CalculatorItem(
                'Binomial Model',
                'Multi-period pricing',
                () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategory(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    List<_CalculatorItem> items,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  ListTile(
                    title: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(item.subtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: item.onTap,
                  ),
                  if (index < items.length - 1) const Divider(height: 1),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _CalculatorItem {
  const _CalculatorItem(this.title, this.subtitle, this.onTap);

  final String title;
  final String subtitle;
  final VoidCallback onTap;
}
