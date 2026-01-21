import 'package:flutter/material.dart';

import '../../core/calculators/bond_calculator.dart';
import '../../shared/constants/app_constants.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/widgets/calculation_result_view.dart';
import '../../core/calculators/financial_calculator.dart';

class BondCalculatorScreen extends StatefulWidget {
  const BondCalculatorScreen({super.key});

  @override
  State<BondCalculatorScreen> createState() => _BondCalculatorScreenState();
}

class _BondCalculatorScreenState extends State<BondCalculatorScreen> {
  final _faceValueController = TextEditingController(text: '1000');
  final _couponRateController = TextEditingController();
  final _ytmController = TextEditingController();
  final _yearsController = TextEditingController();

  int _paymentsPerYear = 2;
  String _calculationType = 'price';
  CalculationResult? _result;

  @override
  void dispose() {
    _faceValueController.dispose();
    _couponRateController.dispose();
    _ytmController.dispose();
    _yearsController.dispose();
    super.dispose();
  }

  void _calculate() {
    final faceValue = double.tryParse(_faceValueController.text) ?? 1000;
    final couponRate = (double.tryParse(_couponRateController.text) ?? 0) / 100;
    final ytm = (double.tryParse(_ytmController.text) ?? 0) / 100;
    final years = int.tryParse(_yearsController.text) ?? 0;

    CalculationResult? result;

    switch (_calculationType) {
      case 'price':
        result = BondCalculator.calculateBondPrice(
          faceValue: faceValue,
          couponRate: couponRate,
          ytm: ytm,
          yearsToMaturity: years,
          paymentsPerYear: _paymentsPerYear,
        );
        break;
      case 'duration':
        result = BondCalculator.calculateMacaulayDuration(
          faceValue: faceValue,
          couponRate: couponRate,
          ytm: ytm,
          yearsToMaturity: years,
          paymentsPerYear: _paymentsPerYear,
        );
        break;
      case 'convexity':
        result = BondCalculator.calculateConvexity(
          faceValue: faceValue,
          couponRate: couponRate,
          ytm: ytm,
          yearsToMaturity: years,
          paymentsPerYear: _paymentsPerYear,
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
        title: const Text('Bond Calculator'),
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
                      children: [
                        ChoiceChip(
                          label: const Text('Price'),
                          selected: _calculationType == 'price',
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _calculationType = 'price');
                            }
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Duration'),
                          selected: _calculationType == 'duration',
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _calculationType = 'duration');
                            }
                          },
                        ),
                        ChoiceChip(
                          label: const Text('Convexity'),
                          selected: _calculationType == 'convexity',
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _calculationType = 'convexity');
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
                      controller: _faceValueController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Face Value',
                        prefixText: '\$',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _couponRateController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Coupon Rate',
                        suffixText: '%',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _ytmController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Yield to Maturity (YTM)',
                        suffixText: '%',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _yearsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Years to Maturity',
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: _paymentsPerYear,
                      decoration: const InputDecoration(
                        labelText: 'Payments per Year',
                      ),
                      items: const [
                        DropdownMenuItem(value: 1, child: Text('Annual')),
                        DropdownMenuItem(value: 2, child: Text('Semi-annual')),
                        DropdownMenuItem(value: 4, child: Text('Quarterly')),
                        DropdownMenuItem(value: 12, child: Text('Monthly')),
                      ],
                      onChanged: (value) {
                        setState(() => _paymentsPerYear = value ?? 2);
                      },
                    ),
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
            if (_result != null)
              CalculationResultView(result: _result!),
          ],
        ),
      ),
    );
  }
}
