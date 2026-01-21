import 'package:flutter/material.dart';

import '../../core/calculators/portfolio_calculator.dart';
import '../../core/calculators/financial_calculator.dart';
import '../../shared/constants/app_constants.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/calculation_result_view.dart';

class CAPMCalculatorScreen extends StatefulWidget {
  const CAPMCalculatorScreen({super.key});

  @override
  State<CAPMCalculatorScreen> createState() => _CAPMCalculatorScreenState();
}

class _CAPMCalculatorScreenState extends State<CAPMCalculatorScreen> {
  final _riskFreeRateController = TextEditingController();
  final _marketReturnController = TextEditingController();
  final _betaController = TextEditingController();
  final _actualReturnController = TextEditingController();
  final _portfolioReturnController = TextEditingController();
  final _stdDevController = TextEditingController();

  String _calculationType = 'capm';
  CalculationResult? _result;

  @override
  void dispose() {
    _riskFreeRateController.dispose();
    _marketReturnController.dispose();
    _betaController.dispose();
    _actualReturnController.dispose();
    _portfolioReturnController.dispose();
    _stdDevController.dispose();
    super.dispose();
  }

  void _calculate() {
    final riskFreeRate =
        (double.tryParse(_riskFreeRateController.text) ?? 0) / 100;
    final marketReturn =
        (double.tryParse(_marketReturnController.text) ?? 0) / 100;
    final beta = double.tryParse(_betaController.text) ?? 0;
    final actualReturn =
        (double.tryParse(_actualReturnController.text) ?? 0) / 100;
    final portfolioReturn =
        (double.tryParse(_portfolioReturnController.text) ?? 0) / 100;
    final stdDev = (double.tryParse(_stdDevController.text) ?? 0) / 100;

    CalculationResult? result;

    switch (_calculationType) {
      case 'capm':
        result = PortfolioCalculator.calculateCAPM(
          riskFreeRate: riskFreeRate,
          marketReturn: marketReturn,
          beta: beta,
        );
        break;
      case 'alpha':
        result = PortfolioCalculator.calculateJensensAlpha(
          actualReturn: actualReturn,
          riskFreeRate: riskFreeRate,
          marketReturn: marketReturn,
          beta: beta,
        );
        break;
      case 'sharpe':
        result = PortfolioCalculator.calculateSharpeRatio(
          portfolioReturn: portfolioReturn,
          riskFreeRate: riskFreeRate,
          standardDeviation: stdDev,
        );
        break;
      case 'treynor':
        result = PortfolioCalculator.calculateTreynorRatio(
          portfolioReturn: portfolioReturn,
          riskFreeRate: riskFreeRate,
          beta: beta,
        );
        break;
    }

    setState(() {
      _result = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CAPM & Portfolio'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Calculation Type
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Calculate',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('CAPM'),
                          selected: _calculationType == 'capm',
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _calculationType = 'capm');
                            }
                          },
                        ),
                        ChoiceChip(
                          label: const Text("Jensen's Alpha"),
                          selected: _calculationType == 'alpha',
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _calculationType = 'alpha');
                            }
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Sharpe Ratio'),
                          selected: _calculationType == 'sharpe',
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _calculationType = 'sharpe');
                            }
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Treynor Ratio'),
                          selected: _calculationType == 'treynor',
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _calculationType = 'treynor');
                            }
                          },
                        ),
                      ],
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
                  children: [
                    TextField(
                      controller: _riskFreeRateController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Risk-Free Rate (Rf)',
                        suffixText: '%',
                        helperText: 'e.g., Treasury bill rate',
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_calculationType == 'capm' ||
                        _calculationType == 'alpha') ...[
                      TextField(
                        controller: _marketReturnController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Market Return (Rm)',
                          suffixText: '%',
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (_calculationType != 'sharpe') ...[
                      TextField(
                        controller: _betaController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Beta (β)',
                          helperText: 'Systematic risk measure',
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (_calculationType == 'alpha') ...[
                      TextField(
                        controller: _actualReturnController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Actual Portfolio Return',
                          suffixText: '%',
                        ),
                      ),
                    ],
                    if (_calculationType == 'sharpe' ||
                        _calculationType == 'treynor') ...[
                      TextField(
                        controller: _portfolioReturnController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Portfolio Return (Rp)',
                          suffixText: '%',
                        ),
                      ),
                    ],
                    if (_calculationType == 'sharpe') ...[
                      const SizedBox(height: 16),
                      TextField(
                        controller: _stdDevController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Standard Deviation (σ)',
                          suffixText: '%',
                        ),
                      ),
                    ],
                  ],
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
}
