import 'package:flutter/material.dart';

import '../../core/calculators/ratio_calculator.dart';
import '../../core/calculators/financial_calculator.dart';
import '../../shared/constants/app_constants.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/calculation_result_view.dart';

class RatioCalculatorScreen extends StatefulWidget {
  const RatioCalculatorScreen({super.key});

  @override
  State<RatioCalculatorScreen> createState() => _RatioCalculatorScreenState();
}

class _RatioCalculatorScreenState extends State<RatioCalculatorScreen> {
  String _selectedCategory = 'liquidity';
  String _selectedRatio = 'current_ratio';
  CalculationResult? _result;

  final Map<String, TextEditingController> _controllers = {};

  final Map<String, List<_RatioOption>> _ratiosByCategory = {
    'liquidity': [
      _RatioOption('current_ratio', 'Current Ratio', ['currentAssets', 'currentLiabilities']),
      _RatioOption('quick_ratio', 'Quick Ratio', ['currentAssets', 'inventory', 'currentLiabilities']),
      _RatioOption('cash_ratio', 'Cash Ratio', ['cash', 'currentLiabilities']),
    ],
    'profitability': [
      _RatioOption('roe', 'Return on Equity (ROE)', ['netIncome', 'equity']),
      _RatioOption('roa', 'Return on Assets (ROA)', ['netIncome', 'totalAssets']),
      _RatioOption('gross_margin', 'Gross Profit Margin', ['revenue', 'cogs']),
      _RatioOption('net_margin', 'Net Profit Margin', ['netIncome', 'revenue']),
    ],
    'leverage': [
      _RatioOption('debt_equity', 'Debt-to-Equity', ['totalDebt', 'equity']),
      _RatioOption('interest_coverage', 'Interest Coverage', ['ebit', 'interestExpense']),
    ],
    'valuation': [
      _RatioOption('pe_ratio', 'P/E Ratio', ['stockPrice', 'eps']),
      _RatioOption('pb_ratio', 'P/B Ratio', ['stockPrice', 'bookValue']),
      _RatioOption('ev_ebitda', 'EV/EBITDA', ['marketCap', 'debt', 'cash', 'ebitda']),
    ],
    'dupont': [
      _RatioOption('dupont_3', '3-Factor DuPont', ['netIncome', 'revenue', 'totalAssets', 'equity']),
    ],
  };

  final Map<String, String> _fieldLabels = {
    'currentAssets': 'Current Assets',
    'currentLiabilities': 'Current Liabilities',
    'inventory': 'Inventory',
    'cash': 'Cash & Equivalents',
    'netIncome': 'Net Income',
    'equity': 'Shareholders\' Equity',
    'totalAssets': 'Total Assets',
    'revenue': 'Revenue',
    'cogs': 'Cost of Goods Sold',
    'totalDebt': 'Total Debt',
    'ebit': 'EBIT',
    'interestExpense': 'Interest Expense',
    'stockPrice': 'Stock Price',
    'eps': 'Earnings Per Share',
    'bookValue': 'Book Value Per Share',
    'marketCap': 'Market Cap',
    'debt': 'Total Debt',
    'ebitda': 'EBITDA',
  };

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    for (var label in _fieldLabels.keys) {
      _controllers[label] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  List<String> _getRequiredFields() {
    final ratios = _ratiosByCategory[_selectedCategory] ?? [];
    final ratio = ratios.firstWhere(
      (r) => r.id == _selectedRatio,
      orElse: () => ratios.first,
    );
    return ratio.fields;
  }

  void _calculate() {
    double _getValue(String field) =>
        double.tryParse(_controllers[field]?.text ?? '') ?? 0;

    CalculationResult? result;

    switch (_selectedRatio) {
      case 'current_ratio':
        result = RatioCalculator.calculateCurrentRatio(
          currentAssets: _getValue('currentAssets'),
          currentLiabilities: _getValue('currentLiabilities'),
        );
        break;
      case 'quick_ratio':
        result = RatioCalculator.calculateQuickRatio(
          currentAssets: _getValue('currentAssets'),
          inventory: _getValue('inventory'),
          currentLiabilities: _getValue('currentLiabilities'),
        );
        break;
      case 'cash_ratio':
        result = RatioCalculator.calculateCashRatio(
          cashAndEquivalents: _getValue('cash'),
          currentLiabilities: _getValue('currentLiabilities'),
        );
        break;
      case 'roe':
        result = RatioCalculator.calculateROE(
          netIncome: _getValue('netIncome'),
          shareholdersEquity: _getValue('equity'),
        );
        break;
      case 'roa':
        result = RatioCalculator.calculateROA(
          netIncome: _getValue('netIncome'),
          totalAssets: _getValue('totalAssets'),
        );
        break;
      case 'gross_margin':
        result = RatioCalculator.calculateGrossProfitMargin(
          revenue: _getValue('revenue'),
          costOfGoodsSold: _getValue('cogs'),
        );
        break;
      case 'net_margin':
        result = RatioCalculator.calculateNetProfitMargin(
          netIncome: _getValue('netIncome'),
          revenue: _getValue('revenue'),
        );
        break;
      case 'debt_equity':
        result = RatioCalculator.calculateDebtToEquity(
          totalDebt: _getValue('totalDebt'),
          shareholdersEquity: _getValue('equity'),
        );
        break;
      case 'interest_coverage':
        result = RatioCalculator.calculateInterestCoverage(
          ebit: _getValue('ebit'),
          interestExpense: _getValue('interestExpense'),
        );
        break;
      case 'pe_ratio':
        result = RatioCalculator.calculatePERatio(
          stockPrice: _getValue('stockPrice'),
          earningsPerShare: _getValue('eps'),
        );
        break;
      case 'pb_ratio':
        result = RatioCalculator.calculatePBRatio(
          stockPrice: _getValue('stockPrice'),
          bookValuePerShare: _getValue('bookValue'),
        );
        break;
      case 'ev_ebitda':
        result = RatioCalculator.calculateEVtoEBITDA(
          marketCap: _getValue('marketCap'),
          totalDebt: _getValue('debt'),
          cash: _getValue('cash'),
          ebitda: _getValue('ebitda'),
        );
        break;
      case 'dupont_3':
        result = RatioCalculator.calculateDuPont3Factor(
          netIncome: _getValue('netIncome'),
          revenue: _getValue('revenue'),
          totalAssets: _getValue('totalAssets'),
          shareholdersEquity: _getValue('equity'),
        );
        break;
    }

    setState(() {
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final requiredFields = _getRequiredFields();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Ratios'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Category',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildCategoryChip('liquidity', 'Liquidity'),
                        _buildCategoryChip('profitability', 'Profitability'),
                        _buildCategoryChip('leverage', 'Leverage'),
                        _buildCategoryChip('valuation', 'Valuation'),
                        _buildCategoryChip('dupont', 'DuPont'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Ratio Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ratio',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: (_ratiosByCategory[_selectedCategory] ?? [])
                          .map((ratio) => ChoiceChip(
                                label: Text(ratio.name),
                                selected: _selectedRatio == ratio.id,
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() => _selectedRatio = ratio.id);
                                  }
                                },
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Input Fields
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: requiredFields.map((field) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: TextField(
                        controller: _controllers[field],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: _fieldLabels[field] ?? field,
                          prefixText: '\$',
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Calculate Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _calculate,
                child: const Text('Calculate'),
              ),
            ),
            const SizedBox(height: 24),

            // Result
            if (_result != null) CalculationResultView(result: _result!),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String id, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _selectedCategory == id,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedCategory = id;
            final ratios = _ratiosByCategory[id];
            if (ratios != null && ratios.isNotEmpty) {
              _selectedRatio = ratios.first.id;
            }
          });
        }
      },
    );
  }
}

class _RatioOption {
  const _RatioOption(this.id, this.name, this.fields);

  final String id;
  final String name;
  final List<String> fields;
}
